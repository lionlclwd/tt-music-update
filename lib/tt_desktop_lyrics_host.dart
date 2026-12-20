// ============================================================================
// TT MUSIC 桌面歌词 · 桌面宿主控制器（主进程）
// ----------------------------------------------------------------------------
// 只负责「进程与通道的生命周期」：
// - 监听偏好开关，按需拉起/关闭卫星进程；
// - 把 TTDesktopLyricsPlayerSource 产出的帧塞进 socket；
// - 处理卫星回传（控制指令、几何、迷你工具条改的配置）。
//
// 播放器状态的读取与转换全部在 tt_desktop_lyrics_source.dart，和 Android 悬浮
// 窗共用同一份实现，因此两个平台不会出现行为漂移。
// ============================================================================

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'app_logger.dart';
import 'tt_desktop_lyrics_channel.dart';
import 'tt_playback_theme.dart';
import 'tt_audio_spectrum.dart';
import 'tt_desktop_lyrics_lifecycle.dart';
import 'tt_desktop_lyrics_prefs.dart';
import 'tt_desktop_lyrics_source.dart';
import 'tt_desktop_lyrics_types.dart';
import 'tt_desktop_lyrics_window_app.dart';

/// 桌面歌词运行状态。设置页据此显示「已开启 / 正在启动 / 当前平台不支持 /
/// 启动失败」，而不是只给一个开关让用户自己猜。
enum TTDesktopLyricsRuntimePhase {
  disabled,
  starting,
  running,

  /// 当前平台没有独立歌词窗口能力（移动端走系统悬浮窗，不走这里）。
  unsupported,

  /// 反复启动失败，已停止重试。
  failed,
}

@immutable
class TTDesktopLyricsRuntimeStatus {
  const TTDesktopLyricsRuntimeStatus({required this.phase, this.detail = ''});

  static const TTDesktopLyricsRuntimeStatus disabled =
      TTDesktopLyricsRuntimeStatus(phase: TTDesktopLyricsRuntimePhase.disabled);

  final TTDesktopLyricsRuntimePhase phase;
  final String detail;

  bool get isActive => phase == TTDesktopLyricsRuntimePhase.running;

  @override
  bool operator ==(Object other) =>
      other is TTDesktopLyricsRuntimeStatus &&
      other.phase == phase &&
      other.detail == detail;

  @override
  int get hashCode => Object.hash(phase, detail);
}

class TTDesktopLyricsHost {
  TTDesktopLyricsHost._();

  static final TTDesktopLyricsHost instance = TTDesktopLyricsHost._();

  /// 崩溃重启窗口与上限。超过就停手，避免无限重启把 CPU 打满。
  static const int _maxRestarts = 4;
  static const Duration _restartWindow = Duration(seconds: 60);

  final ValueNotifier<TTDesktopLyricsRuntimeStatus> status =
      ValueNotifier<TTDesktopLyricsRuntimeStatus>(
        TTDesktopLyricsRuntimeStatus.disabled,
      );

  /// 卫星请求打开桌面歌词设置页的次数。用计数而不是 bool：连点两次齿轮时
  /// 第二次也要能被监听到（值不变的赋值不会通知）。主页监听它并在内容区推页。
  final ValueNotifier<int> settingsRequests = ValueNotifier<int>(0);

  late final TTDesktopLyricsPlayerSource _source = TTDesktopLyricsPlayerSource(
    emit: _emit,
    configOf: () => TTDesktopLyricsPreferences.instance.config.value,
  );

  TTDesktopLyricsHostChannel? _channel;
  Process? _process;
  StreamSubscription<Map<String, Object?>>? _inbound;
  bool _initialized = false;
  bool _starting = false;
  bool _enabledTransition = false;
  bool _shuttingDown = false;
  Future<void> _transitionTail = Future<void>.value();
  Future<void>? _startTask;
  Future<void>? _teardownTask;
  Timer? _restartTimer;
  final List<DateTime> _restarts = <DateTime>[];
  final TTDesktopLyricsSatelliteExitPolicy _satelliteExitPolicy =
      TTDesktopLyricsSatelliteExitPolicy();

  static bool get isSupportedPlatform =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  ValueListenable<TTDesktopLyricsConfig> get config =>
      TTDesktopLyricsPreferences.instance.config;

  /// 在 main() 里调用一次。只读偏好、注册监听，不会拉起窗口也不会创建播放器。
  Future<void> initialize({SharedPreferences? prefs}) async {
    if (_initialized) return;
    _initialized = true;
    await TTDesktopLyricsPreferences.instance.load(prefs: prefs);
    TTDesktopLyricsPreferences.instance.config.addListener(_onConfigChanged);
    TTPlaybackThemeStore.instance.addListener(_sendFoliaTheme);

    if (!isSupportedPlatform) {
      status.value = const TTDesktopLyricsRuntimeStatus(
        phase: TTDesktopLyricsRuntimePhase.unsupported,
      );
      return;
    }
    if (TTDesktopLyricsPreferences.instance.config.value.enabled) {
      await _start();
    }
  }

  Future<void> setEnabled(bool enabled) {
    final Future<void> task = _transitionTail.then(
      (_) => _setEnabledNow(enabled),
    );
    // A failed transition must not poison later user actions.
    _transitionTail = task.catchError((Object _) {});
    return task;
  }

  Future<void> _setEnabledNow(bool enabled) async {
    if (_shuttingDown) return;
    final TTDesktopLyricsPreferences prefs =
        TTDesktopLyricsPreferences.instance;
    _enabledTransition = true;
    try {
      if (prefs.config.value.enabled != enabled) {
        prefs.save(prefs.config.value.copyWith(enabled: enabled));
        // 开关是用户的明确意图，不走 350ms 防抖：万一此刻崩溃也不能丢。
        await prefs.flush();
      }
      // 显式等待生命周期完成，设置页不会显示“已开启”但窗口还没出现。
      if (enabled) {
        await _start();
      } else if (_channel != null || _process != null) {
        await _stop();
      }
    } finally {
      _enabledTransition = false;
    }
  }

  Future<void> toggle() =>
      setEnabled(!TTDesktopLyricsPreferences.instance.config.value.enabled);

  /// 数据源产出的裸内容加上 socket 信封。
  ///
  /// 卫星侧按 `frame[kind]` 取内容，所以键名必须与 type 一致。
  TTAudioSpectrumController? _foliaSpectrum;
  bool _foliaPlaying = false;
  void _emit(String kind, Map<String, Object?> payload) {
    if (kind == TTDesktopLyricsFrame.clock) {
      _foliaPlaying = payload['y'] == true;
      _syncFoliaSpectrum();
    }
    _channel?.send(kind, <String, Object?>{kind: payload});
  }

  void _syncFoliaSpectrum() {
    final active = _channel != null && _foliaPlaying && config.value.enabled &&
      config.value.layer == TTDesktopLyricsLayer.wallpaper &&
      TTPlaybackThemeStore.instance.value.active?.usesSpectrum == true &&
      TTPlaybackThemeStore.instance.value.active?.motion == true;
    if (active) {
      (_foliaSpectrum ??= TTAudioSpectrumController()..addListener(_sendFoliaBands)).setActive(true);
    } else { _foliaSpectrum?.setActive(false); }
  }

  void _sendFoliaBands() {
    final spectrum = _foliaSpectrum;
    if (spectrum != null && spectrum.isActive) _channel?.send('foliaBands', {'bands': spectrum.bands});
  }

  void _onConfigChanged() {
    _syncFoliaSpectrum();
    if (!isSupportedPlatform || _shuttingDown) return;
    final TTDesktopLyricsConfig config =
        TTDesktopLyricsPreferences.instance.config.value;
    // enabled 的生命周期由 setEnabled 统一串行管理；这里仅负责实时下发
    // 样式和窗口设置，避免 notifier 回调与显式启动相互竞态。
    if (_enabledTransition) return;
    if (!config.enabled) {
      unawaited(_stop());
      return;
    }
    if (_channel == null) {
      unawaited(_start());
      return;
    }
    // 已经在跑：把新配置推给卫星即可。这是设置页实时预览的通路。
    _channel?.send(TTDesktopLyricsFrame.config, <String, Object?>{
      'config': config.toJson(),
    });
  }

  void _sendFoliaTheme() {
    _syncFoliaSpectrum();
    _channel?.send('foliaTheme', {
    'theme': TTPlaybackThemeStore.instance.value.active?.toJson(),
    });
  }

  Future<void> _start() {
    if (_shuttingDown || _channel != null) return Future<void>.value();
    final Future<void>? running = _startTask;
    if (running != null) return running;
    final Future<void> task = _startImpl();
    _startTask = task;
    return task.whenComplete(() {
      if (identical(_startTask, task)) _startTask = null;
    });
  }

  Future<void> _startImpl() async {
    if (_shuttingDown || _starting || _channel != null) return;
    _starting = true;
    status.value = const TTDesktopLyricsRuntimeStatus(
      phase: TTDesktopLyricsRuntimePhase.starting,
    );
    try {
      final TTDesktopLyricsHostChannel channel = TTDesktopLyricsHostChannel(
        protocolVersion: ttDesktopLyricsProtocolVersion,
      );
      final TTDesktopLyricsEndpoint endpoint = await channel.start();
      if (_shuttingDown) {
        await channel.stop();
        return;
      }
      _channel = channel;
      await TTPlaybackThemeStore.instance.load();
      _inbound = channel.inbound.listen(_onInboundFrame);
      await _spawnSatellite();
      if (_shuttingDown) {
        await _teardown();
        return;
      }
      _source.start();
      status.value = const TTDesktopLyricsRuntimeStatus(
        phase: TTDesktopLyricsRuntimePhase.running,
      );
      AppLogger.log(
        '桌面歌词已启动',
        tag: 'DESKTOP-LYRIC',
        details: <String, Object?>{'port': endpoint.port},
        showInUi: false,
      );
    } catch (error, stackTrace) {
      await _teardown();
      if (_shuttingDown) return;
      status.value = TTDesktopLyricsRuntimeStatus(
        phase: TTDesktopLyricsRuntimePhase.failed,
        detail: '$error',
      );
      AppLogger.error(
        '桌面歌词启动失败',
        tag: 'DESKTOP-LYRIC',
        error: error,
        stackTrace: stackTrace,
        showInUi: false,
      );
    } finally {
      _starting = false;
    }
  }

  Future<void> _spawnSatellite() async {
    if (_shuttingDown || _channel == null) return;
    final File endpointFile = await TTDesktopLyricsEndpoint.file();
    // 同一个可执行文件 + 一个开关。不需要额外分发任何二进制，安装包零增长。
    final Process process = await Process.start(
      Platform.resolvedExecutable,
      <String>[
        kTTDesktopLyricsFlag,
        '$kTTDesktopLyricsEndpointArg${endpointFile.path}',
      ],
      workingDirectory: File(Platform.resolvedExecutable).parent.path,
    );
    if (_shuttingDown || _channel == null) {
      await _terminateProcess(process);
      return;
    }
    _process = process;

    // 必须把子进程的 stdout/stderr 抽干。管道写满之后子进程的每次 print 都会
    // 阻塞，表现为歌词窗口莫名卡死 —— 这是 Process.start 最常见的坑。
    process.stdout.drain<void>().ignore();
    process.stderr.drain<void>().ignore();
    process.exitCode
        .then((int code) => _onSatelliteExit(process, code))
        .ignore();
  }

  void _onSatelliteExit(Process process, int code) {
    if (!identical(_process, process)) return;
    _process = null;
    if (_shuttingDown || _channel == null) return;

    if (_satelliteExitPolicy.consumeExpectedExit()) {
      // The close command may race the process exit. Finish teardown here if
      // the host has not already detached the channel.
      unawaited(_stop());
      return;
    }

    final DateTime now = DateTime.now();
    _restarts
      ..add(now)
      ..removeWhere((DateTime at) => now.difference(at) > _restartWindow);
    if (_restarts.length > _maxRestarts) {
      AppLogger.error(
        '桌面歌词窗口反复退出，已停止重启',
        tag: 'DESKTOP-LYRIC',
        error: 'exitCode=$code',
        showInUi: false,
      );
      _stop().then((_) {
        status.value = TTDesktopLyricsRuntimeStatus(
          phase: TTDesktopLyricsRuntimePhase.failed,
          detail: '歌词窗口反复退出（exit $code）',
        );
      });
      return;
    }

    AppLogger.log(
      '桌面歌词窗口退出，正在重启',
      tag: 'DESKTOP-LYRIC',
      details: <String, Object?>{'exitCode': code, 'attempt': _restarts.length},
      showInUi: false,
    );
    // 稍等再拉：进程刚退出时窗口句柄与端口可能还在回收。
    _restartTimer?.cancel();
    _restartTimer = Timer(const Duration(milliseconds: 600), () {
      _restartTimer = null;
      if (_shuttingDown || _channel == null) return;
      _spawnSatellite().catchError((Object error) {
        debugPrint('【桌面歌词】重启失败: $error');
      });
    });
  }

  Future<void> _stop() async {
    await _teardown();
    status.value = TTDesktopLyricsRuntimeStatus.disabled;
  }

  Future<void> _teardown() {
    final Future<void>? running = _teardownTask;
    if (running != null) return running;

    final Future<void> task = _teardownImpl();
    _teardownTask = task;
    return task.whenComplete(() {
      if (identical(_teardownTask, task)) _teardownTask = null;
    });
  }

  Future<void> _teardownImpl() async {
    _source.stop();
    _restartTimer?.cancel();
    _restartTimer = null;
    _restarts.clear();

    final TTDesktopLyricsHostChannel? channel = _channel;
    _channel = null;
    _foliaPlaying = false;
    _foliaSpectrum?.dispose();
    _foliaSpectrum = null;
    final StreamSubscription<Map<String, Object?>>? inbound = _inbound;
    _inbound = null;
    await inbound?.cancel();
    // 先发 shutdown 让卫星优雅退出，再兜底 kill。只 kill 会在 Windows 上偶发
    // 留下没销毁的窗口残影。
    await channel?.stop();

    final Process? process = _process;
    _process = null;
    if (process != null) {
      await _terminateProcess(process);
    }
    // Do not carry a user-close marker into a later satellite instance.
    _satelliteExitPolicy.consumeExpectedExit();
  }

  Future<void> _terminateProcess(Process process) async {
    try {
      await process.exitCode.timeout(const Duration(milliseconds: 500));
      return;
    } catch (_) {}

    final bool killRequested = process.kill();
    if (killRequested) {
      try {
        await process.exitCode.timeout(const Duration(milliseconds: 350));
        return;
      } catch (_) {}
    }

    if (Platform.isWindows) {
      try {
        await Process.run('taskkill', <String>[
          '/PID',
          '${process.pid}',
          '/T',
          '/F',
        ]).timeout(const Duration(milliseconds: 600));
        await process.exitCode.timeout(const Duration(milliseconds: 250));
        return;
      } catch (_) {}
    }

    AppLogger.error(
      '桌面歌词进程未在退出时限内结束',
      tag: 'DESKTOP-LYRIC',
      error: 'pid=${process.pid}',
      showInUi: false,
    );
  }

  /// 应用退出前调用。必须等待完成，否则主进程一走卫星就成了孤儿窗口（它 45
  /// 秒后会自杀，但那 45 秒里桌面上有一块不动的歌词）。
  Future<void> shutdown() async {
    if (_shuttingDown) {
      await _teardown();
      return;
    }
    _shuttingDown = true;
    TTDesktopLyricsPreferences.instance.config.removeListener(_onConfigChanged);
    TTPlaybackThemeStore.instance.removeListener(_sendFoliaTheme);
    await TTDesktopLyricsPreferences.instance.flush();

    final Future<void>? startTask = _startTask;
    if (startTask != null) {
      try {
        await startTask.timeout(const Duration(milliseconds: 1200));
      } catch (_) {
        // 启动任务的收尾仍会看到 _shuttingDown 并自行回收新建资源。
      }
    }
    await _teardown();
  }

  void _onInboundFrame(Map<String, Object?> frame) {
    switch (frame['type']) {
      case TTDesktopLyricsFrame.hello:
        _sendFoliaTheme();
        // 握手完成：把当前全部状态一次性推给新卫星，让它第一帧就是正确画面。
        _channel?.send(TTDesktopLyricsFrame.config, <String, Object?>{
          'config': TTDesktopLyricsPreferences.instance.config.value.toJson(),
        });
        _source.resend();

      case TTDesktopLyricsFrame.command:
        _handleCommand('${frame['command']}');

      case TTDesktopLyricsFrame.geometry:
        final TTDesktopLyricsGeometry geometry =
            TTDesktopLyricsGeometry.fromJson(frame['geometry']);
        if (!geometry.isPositioned) return;
        TTDesktopLyricsPreferences.instance.patch(
          (TTDesktopLyricsConfig current) =>
              current.copyWith(geometry: geometry),
        );

      case TTDesktopLyricsFrame.configPatch:
        // 卫星（迷你工具条）改了配置。落盘后 config notifier 会把同一份配置再
        // 推回卫星一次；卫星按值相等直接忽略，所以这个回环是安全的，代价只有
        // 一帧几百字节。
        TTDesktopLyricsPreferences.instance.save(
          TTDesktopLyricsConfig.fromJson(frame['config']),
        );
    }
  }

  void _handleCommand(String command) {
    switch (command) {
      case TTDesktopLyricsCommand.disable:
        setEnabled(false);
      case TTDesktopLyricsCommand.closeWindow:
        _satelliteExitPolicy.markExpectedExit();
        unawaited(_disableAfterSatelliteClose());
      case TTDesktopLyricsCommand.showMainWindow:
        _bringMainWindowToFront();
      case TTDesktopLyricsCommand.openSettings:
        _bringMainWindowToFront();
        settingsRequests.value++;
      default:
        _source.handleTransportCommand(command);
    }
  }

  Future<void> _disableAfterSatelliteClose() async {
    try {
      await setEnabled(false);
    } catch (error, stackTrace) {
      _satelliteExitPolicy.consumeExpectedExit();
      AppLogger.error(
        '桌面歌词窗口主动关闭收口失败',
        tag: 'DESKTOP-LYRIC',
        error: error,
        stackTrace: stackTrace,
        showInUi: false,
      );
    }
  }

  Future<void> _bringMainWindowToFront() async {
    if (!isSupportedPlatform) return;
    try {
      if (await windowManager.isMinimized()) {
        await windowManager.restore();
      }
      await windowManager.show();
      await windowManager.focus();
    } catch (error) {
      debugPrint('【桌面歌词】唤起主窗口失败: $error');
    }
  }
}
