import 'tt_dj_visuals.dart';
import 'tt_icons.dart';
import 'package:flutter/gestures.dart';
// ============================================================================
// TT MUSIC 桌面歌词 · 卫星窗口进程
// ----------------------------------------------------------------------------
// 这个文件是**第二个进程**的全部内容。它由主进程用同一个 exe + 一个命令行开关
// 拉起，然后在 main() 的最前面分叉过来 —— 分叉点必须在数据库、音频后端、托盘、
// 单实例通道之前，否则会出现双开 Isar、双份音频引擎、两个托盘图标。
//
// 卫星刻意保持极简：
// - 不初始化 TTPlayer / Isar / audio_service / 托盘 / 网络层；
// - 只用 window_manager（窗口）+ 一条环回 socket（数据）+ 少量 user32 FFI（壁纸层）；
// - 任何异常都不允许冒泡到 runApp 之外，宁可显示空歌词也不能崩窗。
//
// 交互设计要点：
// - 未锁定：整块区域可拖动，四角/四边可缩放，鼠标悬停浮出迷你控制条。
// - 已锁定：窗口仍可接收鼠标以提供可靠的组件内解锁入口，但拖动与缩放被禁用。
//
// 尺寸联动（自适应尺寸开启时）：
// - **字号 → 窗口**：在这里做。配置里任何影响内容高度的项变了，就按
//   TTDesktopLyricsMetrics 算出应有尺寸并 setBounds。
// - **窗口 → 字号**：不在这里做。拖动过程中的文字缩放完全由渲染层按自己拿到的
//   高度反解（见 tt_desktop_lyrics_view.dart 的 `_fitToBox`），这里只在**松手时**
//   把那一帧的实际字号写回配置。这样拖动期间没有任何 IPC 与平台调用，也不存在
//   「窗口改字号、字号又改窗口」的自激；写回值与屏幕上已显示的一致，松手瞬间
//   画面不跳。
// - 用户正在拖窗口时，一切程序化 setBounds 都必须让路（[_interactiveWindowOp]）：
//   在系统的模态拖动循环里改窗口矩形，窗口会在手底下抽动。
//
// 「字号 → 窗口」这一半必须守住三条不变量，缺一条就会在窗口贴着桌面边缘时抖成
// 一团（设置页的字号滑块每帧发一份配置，任何不稳定都会被放大到 60Hz）：
// 1. **目标矩形是纯函数**。它只由 `_config` + `_anchor` + `_widthUnits` + 工作区决定，
//    不读「上一份配置」也不读「上一帧宽度」。累加式的中间量（旧实现的
//    `width *= 新字号/旧字号`）会把每一次错帧的误差连乘放大。
// 2. **贴边关系是状态，不是每帧的测量值**。贴边判定带容差，逐帧按当前矩形测量在
//    阈值两侧是双稳的，会一帧钉边一帧居中地翻转。只在用户亲手摆过窗口时采样。
// 3. **窗口调用串行**（[_serializeWindowWork]）。每次几何对账都是若干次 await 的平台
//    通道往返；并发执行时各自在 await 之后读到已被别人改过的状态，最慢的那条会把
//    过期矩形写回窗口并回传宿主。
// 另外，宿主回推的配置里**几何是回声**，稳态下必须丢掉（见 [_mergeInboundGeometry]）。
// ============================================================================

import 'tt_desktop_lyrics_toolbar.dart';
import 'dart:async';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:window_manager/window_manager.dart';

import 'tt_typography_theme.dart';
import 'tt_app_typography.dart';
import 'tt_desktop_lyrics_channel.dart';
import 'tt_desktop_lyrics_clock.dart';
import 'tt_playback_theme.dart';
import 'tt_folia_desktop_stage.dart';
import 'tt_desktop_lyrics_lifecycle.dart';
import 'tt_desktop_lyrics_metrics.dart';
import 'tt_desktop_lyrics_prefs.dart';
import 'tt_desktop_lyrics_types.dart';
import 'tt_desktop_lyrics_view.dart';
import 'tt_desktop_lyrics_win32.dart';

/// 命令行开关。宿主拉起卫星时传入。
const String kTTDesktopLyricsFlag = '--tt-desktop-lyrics';

/// 握手文件路径参数前缀。
const String kTTDesktopLyricsEndpointArg = '--tt-desktop-lyrics-endpoint=';

/// 卫星窗口标题。用于 FindWindow 定位自己的 HWND，必须与主窗口区分开。
const String kTTDesktopLyricsWindowTitle = 'TT MUSIC Desktop Lyrics';

/// 如果本进程是桌面歌词卫星，就把它跑起来并返回 true；否则立刻返回 false。
///
/// 必须是 main() 里的第一个 await。返回 true 时调用方要立即 return，不能继续
/// 走主程序的启动链路。
Future<bool> ttTryBootDesktopLyricsSatellite(List<String> arguments) async {
  if (!arguments.contains(kTTDesktopLyricsFlag)) return false;
  // 移动端不可能走到这里（没有命令行），但仍然显式挡一道：window_manager 在
  // Android/iOS 上没有实现，误入会抛 MissingPluginException。
  if (!(Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
    return false;
  }

  String? endpointPath;
  for (final String argument in arguments) {
    if (argument.startsWith(kTTDesktopLyricsEndpointArg)) {
      endpointPath = argument.substring(kTTDesktopLyricsEndpointArg.length);
    }
  }

  WidgetsFlutterBinding.ensureInitialized();
  await windowManager.ensureInitialized();
  await TTAppTypography.initialize();

  // 先读一次磁盘配置：没有它，窗口会先以默认尺寸/默认白字闪一下，等第一帧
  // IPC 到达后再跳成用户的实际设置。
  final TTDesktopLyricsConfig storedBoot =
      await TTDesktopLyricsBootConfigReader.read();
  // 落盘的几何可能与字号对不上（老版本没有联动、换过显示器、改过 DPI），在建窗
  // 之前就修正：等窗口显示出来再纠正就是用户能看见的一次尺寸跳变。
  final TTDesktopLyricsConfig boot = storedBoot.copyWith(
    geometry: ttResolveDesktopLyricsGeometry(
      storedBoot,
      devicePixelRatio: windowManager.getDevicePixelRatio(),
    ),
  );

  final Size bootMinimum = TTDesktopLyricsMetrics.minWindowSize(boot);

  final WindowOptions options = WindowOptions(
    size: Size(boot.geometry.width, boot.geometry.height),
    minimumSize: bootMinimum,
    backgroundColor: Colors.transparent,
    skipTaskbar: true,
    title: kTTDesktopLyricsWindowTitle,
    titleBarStyle: TitleBarStyle.hidden,
    windowButtonVisibility: false,
    alwaysOnTop: boot.layer == TTDesktopLyricsLayer.top,
  );

  await windowManager.waitUntilReadyToShow(options, () async {
    await windowManager.setAsFrameless();
    await windowManager.setBackgroundColor(Colors.transparent);
    // 阴影必须关掉：透明窗口带阴影会在桌面上留下一个可见的矩形轮廓，桌面歌词
    // 立刻就「露馅」了。
    await windowManager.setHasShadow(false);
    await windowManager.setSkipTaskbar(true);
    // Keep the native close event inside Dart long enough to tell the host
    // that this is an intentional user close. The graceful-exit path releases
    // the guard immediately before sending WM_CLOSE.
    if (Platform.isWindows) {
      await windowManager.setPreventClose(true);
    }
    if (boot.layer == TTDesktopLyricsLayer.normal) {
      await windowManager.setAlwaysOnBottom(true);
    }
    if (boot.geometry.isPositioned) {
      await windowManager.setBounds(
        Rect.fromLTWH(
          boot.geometry.left,
          boot.geometry.top,
          boot.geometry.width,
          boot.geometry.height,
        ),
      );
    } else {
      // 首次启用：贴到主屏偏下方居中，这是桌面歌词的通用默认位置。
      await windowManager.setAlignment(const Alignment(0, 0.74));
    }
    await windowManager.show();
  });

  runApp(
    _TTDesktopLyricsSatelliteApp(bootConfig: boot, endpointPath: endpointPath),
  );
  return true;
}

/// 把配置里的窗口几何修正成「当前显示器上真正可用、并且与字号一致」的几何。
///
/// 三步，顺序不能换：
/// 1. 自适应尺寸下按字号算出应有高度（宽度只在不足最小宽度时才动 —— 宽度是用户
///    的自由维度，他把窗口拉宽是为了让长句不折行，不该被字号改动覆盖）；
/// 2. 按最小 / 最大尺寸夹一次；
/// 3. 保持贴边关系缩放，再夹进显示器工作区（排除任务栏）。
///
/// **幂等**：对已经一致的几何再跑一次得到同一个结果。所以启动、每次配置变更、
/// 每次拖动结束后都可以无条件调用，不需要记「有没有修正过」。
TTDesktopLyricsGeometry ttResolveDesktopLyricsGeometry(
  TTDesktopLyricsConfig config, {
  required double devicePixelRatio,
}) {
  final double dpr = devicePixelRatio.isFinite && devicePixelRatio > 0
      ? devicePixelRatio
      : 1.0;
  final TTDesktopLyricsGeometry current = config.geometry;
  final Rect bounds = Rect.fromLTWH(
    current.left,
    current.top,
    current.width,
    current.height,
  );
  final Rect? workArea = TTDesktopLyricsWin32.workAreaFor(
    bounds,
    devicePixelRatio: dpr,
  );

  Size size = Size(current.width, current.height);
  if (config.adaptiveSizing) {
    final double minWidth = TTDesktopLyricsMetrics.minWindowWidthFor(config);
    size = Size(
      size.width.isFinite && size.width >= minWidth
          ? size.width
          : math.max(minWidth, TTDesktopLyricsMetrics.windowWidthFor(config)),
      TTDesktopLyricsMetrics.windowHeightFor(config),
    );
  }
  size = TTDesktopLyricsMetrics.clampWindowSize(
    config,
    size,
    workAreaSize: workArea?.size,
  );

  // 没有历史位置：只定尺寸，位置交给 setAlignment 摆到主屏偏下方居中。
  if (!current.isPositioned) {
    return TTDesktopLyricsGeometry(
      left: current.left,
      top: current.top,
      width: size.width,
      height: size.height,
    );
  }

  Rect resolved = TTDesktopLyricsMetrics.resizeAnchored(
    current: bounds,
    target: size,
    workArea: workArea,
  );
  if (workArea != null) {
    resolved = TTDesktopLyricsMetrics.clampIntoWorkArea(
      resolved,
      workArea,
      snapTolerance: 0,
    );
  } else if (Platform.isWindows) {
    // 查不到工作区（多屏空洞、显示器刚被拔掉）时退回虚拟桌面兜底，至少保证
    // 用户能看到窗口并把它拖回来。
    resolved = TTDesktopLyricsWin32.clampToVirtualDesktop(
      resolved,
      devicePixelRatio: dpr,
      minWidth: TTDesktopLyricsMetrics.absoluteMinWidth,
      minHeight: TTDesktopLyricsMetrics.absoluteMinHeight,
    );
  }
  return TTDesktopLyricsGeometry(
    left: resolved.left,
    top: resolved.top,
    width: resolved.width,
    height: resolved.height,
  );
}

class _TTDesktopLyricsSatelliteApp extends StatelessWidget {
  const _TTDesktopLyricsSatelliteApp({
    required this.bootConfig,
    required this.endpointPath,
  });

  final TTDesktopLyricsConfig bootConfig;
  final String? endpointPath;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: TTAppTypography.family,
      builder: (context, family, child) {
        final fontFamily = TTAppTypography.effectiveFamily(family);
        return MaterialApp(
          debugShowCheckedModeBanner: false,
          title: kTTDesktopLyricsWindowTitle,
          // 整个 MaterialApp 必须彻底透明，任何一层不透明底色都会变成桌面上的一块
          // 灰板。
          color: const Color(0x00000000),
          theme: ttWithCupertinoTypography(
            ThemeData(
              brightness: Brightness.dark,
              scaffoldBackgroundColor: const Color(0x00000000),
              useMaterial3: true,
              fontFamily: fontFamily,
            ),
            fontFamily,
          ),
          home: _TTDesktopLyricsSatelliteShell(
            bootConfig: bootConfig,
            endpointPath: endpointPath,
          ),
        );
      },
    );
  }
}

class _TTDesktopLyricsSatelliteShell extends StatefulWidget {
  const _TTDesktopLyricsSatelliteShell({
    required this.bootConfig,
    required this.endpointPath,
  });

  final TTDesktopLyricsConfig bootConfig;
  final String? endpointPath;

  @override
  State<_TTDesktopLyricsSatelliteShell> createState() =>
      _TTDesktopLyricsSatelliteShellState();
}

class _TTDesktopLyricsSatelliteShellState
    extends State<_TTDesktopLyricsSatelliteShell>
    with WindowListener {
  late TTDesktopLyricsConfig _config;
  TTPlaybackTheme? _foliaTheme;
  final _foliaBands = List<double>.filled(64, 0);
  bool _foliaAttached = false;
  bool get _foliaWallpaper => Platform.isWindows && _foliaTheme != null && _config.layer == TTDesktopLyricsLayer.wallpaper;
  late final TTDesktopLyricsClientChannel _channel;
  final TTDesktopLyricsClock _clock = TTDesktopLyricsClock();

  TTDesktopLyricDocument _document = TTDesktopLyricDocument.empty;
  TTDesktopLyricsTrack _track = TTDesktopLyricsTrack.empty;
  StreamSubscription<Map<String, Object?>>? _frames;
  Future<void>? _exitTask;

  bool _hovered = false;

  /// 选中态。悬停只是「路过」，选中是用户明确表达的「我要操作这块歌词」：
  /// 工具栏常驻、整窗压一层暗底，鼠标移开也不收回去。
  bool _selected = false;
  bool _playing = false;
  bool _djEnabled = false;
  TTDjEdgeStatus _djTransition = TTDjEdgeStatus.off;
  int _hwnd = 0;
  Timer? _geometryDebounce;
  Timer? _hoverSyncTimer;

  /// 用户正在用系统拖动 / 缩放循环操作窗口。
  ///
  /// 这期间任何程序化 setBounds 都要让路：在 WM_ENTERSIZEMOVE 的模态循环里改窗口
  /// 矩形，窗口会在鼠标底下抽动，松手后位置还可能和光标错开。
  bool _interactiveWindowOp = false;

  /// 拖动期间到达的配置需要重摆窗口，但被 [_interactiveWindowOp] 挡下了；
  /// 松手后补做一次。
  bool _geometryDirty = false;

  /// 松手后要不要把窗口高度换算回字号。只有缩放需要，纯移动不需要。
  bool _bakePending = false;

  /// 本次缩放抓的是哪条边。松手后按它决定钉住哪一侧，否则高度被量化修正时窗口
  /// 会往钉错的方向弹一两像素。
  ResizeEdge? _activeResizeEdge;

  /// 最近一次**主动**下发给窗口的矩形。用来跳过重复的 setBounds ——
  /// 拖设置页字号滑块时配置帧是每帧一发的，不去重就会把平台通道打满。
  Rect? _appliedBounds;

  /// 窗口相对工作区的贴边关系。只在**用户亲手摆过窗口**时刷新（启动读盘、拖动或
  /// 缩放松手、重置位置），程序化缩放一律读这份快照。
  ///
  /// 绝不能每帧按当前矩形重新测量：贴边判定带 6px 容差，逐帧测量在阈值两侧是双稳
  /// 的 —— 矩形被推出容差就切成中心扩张，中心扩张又把它推回容差内，于是一帧钉边
  /// 一帧居中地来回翻转。这正是「歌词贴着桌面边缘时改字号，窗口开始疯狂乱动」的
  /// 直接原因。
  TTDesktopLyricsAnchor _anchor = TTDesktopLyricsAnchor.center;

  /// 窗口宽度 ÷ 字号。与 [_anchor] 同一时机刷新，程序化缩放按它乘出宽度。
  ///
  /// 存比例而不是宽度，宽度就成了字号的纯函数，错帧与重复帧都不会让它漂移。
  double? _widthUnits;

  /// 是否已经接管几何的所有权。见 [_mergeInboundGeometry]。
  bool _geometryAdopted = false;

  /// 所有窗口级平台调用的单航道队尾。见 [_serializeWindowWork]。
  Future<void> _windowWorkTail = Future<void>.value();

  /// 队列里已经排着一次待执行的几何对账。
  final TTDesktopLyricsReconcileGate _reconcileGate =
      TTDesktopLyricsReconcileGate();

  Timer? _interactiveWatchdog;
  Timer? _fontClampDebounce;
  bool _windowCloseCommandSent = false;
  bool _nativeCloseAllowed = false;

  @override
  void initState() {
    super.initState();
    _config = widget.bootConfig;
    // 落盘的几何已经在建窗之前与字号对齐过，所以这里采到的贴边关系与宽度比例就是
    // 用户上次亲手摆出来的那一份。没有它，第一次改字号会按「悬空居中」处理，贴底的
    // 歌词会先往下探进任务栏再被夹回来。
    if (_config.geometry.isPositioned) {
      _captureUserPlacement(_configuredBounds);
    }
    windowManager.addListener(this);
    _channel = TTDesktopLyricsClientChannel(
      endpointPath: widget.endpointPath,
      protocolVersion: ttDesktopLyricsProtocolVersion,
    )..onHostLost = _selfTerminate;
    _frames = _channel.inbound.listen(_onFrame);
    _channel.start();

    // 窗口句柄要等第一帧之后才稳定存在，所以推迟到首帧回调里拿。
    WidgetsBinding.instance.addPostFrameCallback((_) => _bindNativeWindow());
  }

  @override
  void dispose() {
    windowManager.removeListener(this);
    _geometryDebounce?.cancel();
    _hoverSyncTimer?.cancel();
    _interactiveWatchdog?.cancel();
    _fontClampDebounce?.cancel();
    _frames?.cancel();
    _channel.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  void onWindowClose() {
    // The satellite window is independently closable. Tell the host first so
    // it persists disabled=true and treats the process exit as expected.
    if (_nativeCloseAllowed || _exitTask != null) return;
    if (_windowCloseCommandSent) return;
    _windowCloseCommandSent = true;
    _sendCommand(TTDesktopLyricsCommand.closeWindow);
    unawaited(_closeAfterUserRequest());
  }

  Future<void> _closeAfterUserRequest() async {
    await Future<void>.delayed(const Duration(milliseconds: 80));
    if (!mounted) return;
    await _gracefulExit();
  }

  /// 当前窗口的 DPI 缩放。窗口跨屏或系统改缩放后这个值会变，所以每次用时都重新
  /// 取，不缓存。
  double get _devicePixelRatio {
    final double value = windowManager.getDevicePixelRatio();
    return value.isFinite && value > 0 ? value : 1.0;
  }

  Rect? _workAreaFor(Rect bounds) => TTDesktopLyricsWin32.workAreaFor(
    bounds,
    devicePixelRatio: _devicePixelRatio,
  );

  Rect get _configuredBounds => Rect.fromLTWH(
    _config.geometry.left,
    _config.geometry.top,
    _config.geometry.width,
    _config.geometry.height,
  );

  Future<void> _bindNativeWindow() async {
    if (!Platform.isWindows) {
      await _applyWindowState(previous: null);
      return;
    }
    _hwnd = TTDesktopLyricsWin32.findOwnWindow(kTTDesktopLyricsWindowTitle);
    TTDesktopLyricsWin32.applyToolWindowStyle(_hwnd, interactive: true);
    await _applyWindowState(previous: null);
    _syncHoverFromCursor();
    // 窗口显示与 Flutter 首帧提交之间可能跨过一次消息循环；再检查几次，
    // 覆盖“启动时鼠标已经停在歌词窗口上、没有产生 PointerEnter”的情况。
    _hoverSyncTimer?.cancel();
    _hoverSyncTimer = Timer.periodic(const Duration(milliseconds: 180), (
      Timer timer,
    ) {
      if (!mounted || timer.tick > 4) {
        timer.cancel();
        return;
      }
      _syncHoverFromCursor();
    });
  }

  Future<void> _syncHoverFromCursor() async {
    if (!mounted || !Platform.isWindows || _hwnd == 0) return;
    try {
      final Offset? cursor = TTDesktopLyricsWin32.cursorPosition();
      if (cursor == null) return;
      final Rect bounds = await windowManager.getBounds();
      final double dpr = windowManager.getDevicePixelRatio();
      final double scale = dpr.isFinite && dpr > 0 ? dpr : 1.0;
      final bool inside =
          cursor.dx / scale >= bounds.left &&
          cursor.dx / scale <= bounds.right &&
          cursor.dy / scale >= bounds.top &&
          cursor.dy / scale <= bounds.bottom;
      if (inside != _hovered && mounted) setState(() => _hovered = inside);
    } catch (_) {
      // 鼠标位置同步只是启动期的容灾补偿，失败时仍由正常 MouseRegion 事件接管。
    }
  }

  void _selfTerminate() {
    // 宿主已经不在了。桌面上留一个永远不动的歌词窗口比没有歌词糟糕得多，
    // 所以直接结束进程。
    debugPrint('【桌面歌词】宿主已退出，卫星进程结束');
    unawaited(_gracefulExit());
  }

  /// 结束卫星进程。
  ///
  /// Windows 必须先关闭 HWND。window_manager 0.4.x 的 destroy 只发送 WM_QUIT，
  /// 会绕过 WM_DESTROY，使引擎在 runner 析构时仍收到窗口回调并异常退出。
  /// close 通过 WM_CLOSE 先拆除视图与引擎，再结束消息循环。
  Future<void> _gracefulExit() {
    final Future<void>? running = _exitTask;
    if (running != null) return running;

    final Future<void> task = _gracefulExitInternal();
    _exitTask = task;
    return task;
  }

  Future<void> _gracefulExitInternal() async {
    try {
      await windowManager.hide().timeout(const Duration(milliseconds: 250));
    } catch (error) {
      debugPrint('【桌面歌词】隐藏窗口失败，继续退出: $error');
    }
    try {
      if (Platform.isWindows) {
        _nativeCloseAllowed = true;
        await windowManager
            .setPreventClose(false)
            .timeout(const Duration(milliseconds: 250));
        await windowManager.close().timeout(const Duration(milliseconds: 450));
      } else {
        await windowManager.destroy().timeout(
          const Duration(milliseconds: 450),
        );
      }
      // 只有原生关闭没有终结进程时才走兜底，给光栅线程充分时间完成退出。
      await Future<void>.delayed(const Duration(seconds: 2));
    } catch (error) {
      debugPrint('【桌面歌词】窗口销毁失败，改为直接退出: $error');
    }
    exit(0);
  }

  void _onFrame(Map<String, Object?> frame) {
    switch (frame['type']) {
      case 'foliaBands':
        final samples = frame['bands'];
        if (samples is List && samples.length == _foliaBands.length) {
          for (var index = 0; index < samples.length; index++) {
            final value = samples[index];
            _foliaBands[index] = value is num && value.isFinite ? value.toDouble().clamp(0, 1) : 0;
          }
        }
      case 'foliaTheme':
        final theme = TTPlaybackTheme.fromWire(frame['theme']);
        final wasWallpaper = _foliaWallpaper;
        setState(() => _foliaTheme = theme);
        if (wasWallpaper != _foliaWallpaper) {
          _geometryDebounce?.cancel();
          _interactiveWindowOp = false;
          _appliedBounds = null;
          _applyWindowState(previous: null).ignore();
        }
      case kTTDesktopLyricsTypographyFrame:
        final Object? typography = frame[kTTDesktopLyricsTypographyFrame];
        if (typography is Map && typography['fontFamily'] is String) {
          TTAppTypography.family.value = TTAppTypography.normalize(
            typography['fontFamily'] as String,
          );
        }

      case TTDesktopLyricsFrame.config:
        final TTDesktopLyricsConfig decoded = TTDesktopLyricsConfig.fromJson(
          frame['config'],
        );
        final TTDesktopLyricsConfig merged = _mergeInboundGeometry(decoded);
        final TTDesktopLyricsConfig next = _safeConfig(merged);
        if (next.geometry != merged.geometry) {
          // 位置被自动修正后立即回写宿主，避免每次启动都重新落到屏幕外。
          _channel.send(TTDesktopLyricsFrame.geometry, <String, Object?>{
            'geometry': next.geometry.toJson(),
          });
        }
        final TTDesktopLyricsConfig previous = _config;
        if (next == previous) return;
        setState(() {
          _config = next;
          // 锁定是「我不要再动它了」。选中态的整窗暗底如果留在锁定状态上，
          // 桌面上就会一直压着一块暗色矩形，而用户已经表示不想再交互了。
          if (next.locked) _selected = false;
        });
        _applyWindowState(previous: previous).ignore();

      case TTDesktopLyricsFrame.track:
        final TTDesktopLyricsTrack next = TTDesktopLyricsTrack.fromJson(
          frame['track'],
        );
        final bool trackChanged = next.key != _track.key;
        setState(() {
          _track = next;
          // 切歌时立刻丢掉旧歌词：留着旧歌词直到新歌词到达，会在新歌开头高亮
          // 上一首的句子，比空白更糟。
          if (next.key != _document.trackKey) {
            _document = TTDesktopLyricDocument.empty;
          }
        });
        // 同曲目的封面取色 / 元信息补全也会重发 track，不能把进度重置到开头。
        if (trackChanged) _clock.reset();

      case TTDesktopLyricsFrame.lyrics:
        final TTDesktopLyricDocument next = TTDesktopLyricDocument.fromJson(
          frame['lyrics'],
        );
        // 迟到的旧版本歌词（例如逐字版已经到了，逐行版才姗姗来迟）必须丢弃。
        if (next.trackKey != _track.key ||
            (next.trackKey == _document.trackKey &&
                next.revision < _document.revision)) {
          return;
        }
        setState(() => _document = next);

      case TTDesktopLyricsFrame.clock:
        final TTDesktopLyricsClockSample sample =
            TTDesktopLyricsClockSample.fromJson(frame['clock']);
        _clock.absorb(sample);
        // 只有播放状态**翻转**时才 setState。时钟帧每 100ms 一发，无条件 setState
        // 会让整棵树每 100ms 重建一次，白白抵消掉「只重绘一个 CustomPaint」的
        // 全部收益。
        final transition = !sample.djTransition
            ? TTDjEdgeStatus.off
            : sample.djTransitionRunning
            ? TTDjEdgeStatus.running
            : TTDjEdgeStatus.paused;
        if (sample.playing != _playing ||
            sample.djEnabled != _djEnabled ||
            transition != _djTransition) {
          setState(() {
            _playing = sample.playing;
            _djEnabled = sample.djEnabled;
            _djTransition = transition;
          });
        }

      case TTDesktopLyricsFrame.shutdown:
        unawaited(_gracefulExit());
    }
  }

  /// 宿主下发的配置里，几何是**回声**而不是命令。
  ///
  /// 卫星是窗口矩形的唯一作者：每次程序化摆放都先更新本地 `_config`，再回传宿主。
  /// 宿主随后把整份配置（含几何）广播回来，那个几何要么与本地相同，要么比本地旧
  /// —— 设置页拖字号时配置帧每帧一发，而几何回传要多绕一趟 IPC，落后一两帧是常态。
  /// 采信它，下一次缩放就会从一个过期矩形出发，与本地状态互相推挤；窗口贴着桌面
  /// 边缘时这一推正好跨过贴边容差，钉边与居中扩张交替生效，表现就是歌词窗口疯狂
  /// 乱动。所以稳态下一律丢掉入站几何，保留本地的。
  ///
  /// 两个例外必须放行：
  /// - **首帧**：卫星刚起来，宿主内存里的几何可能比磁盘上的新（落盘有 350ms 防抖，
  ///   上一个卫星崩溃时最后一次移动可能还没写进文件）；
  /// - **`unset` 哨兵**：这是设置页「重置位置与大小」的显式命令，不是回声。
  TTDesktopLyricsConfig _mergeInboundGeometry(TTDesktopLyricsConfig incoming) {
    if (!_geometryAdopted) {
      _geometryAdopted = true;
      if (incoming.geometry.isPositioned &&
          incoming.geometry != _config.geometry) {
        // 宿主的几何比磁盘上的新：贴边关系与宽度比例要跟着它重采一次，否则第一次
        // 改字号仍会按磁盘上那份旧位置钉边。
        _captureUserPlacement(
          Rect.fromLTWH(
            incoming.geometry.left,
            incoming.geometry.top,
            incoming.geometry.width,
            incoming.geometry.height,
          ),
          fontSize: incoming.fontSize,
        );
      }
      return incoming;
    }
    if (!incoming.geometry.isPositioned) return incoming;
    if (incoming.geometry == _config.geometry) return incoming;
    return incoming.copyWith(geometry: _config.geometry);
  }

  /// 把宿主下发的配置里**明显不可用的位置**修掉。
  ///
  /// 只管位置，不管尺寸：尺寸的自适应换算在 [_reconcileGeometry] 里做，两处都改
  /// 会让「修正 → 回写宿主 → 宿主回推 → 又修正」多绕一圈 IPC。
  TTDesktopLyricsConfig _safeConfig(TTDesktopLyricsConfig value) {
    if (!Platform.isWindows || !value.geometry.isPositioned) return value;
    final Rect bounds = Rect.fromLTWH(
      value.geometry.left,
      value.geometry.top,
      value.geometry.width,
      value.geometry.height,
    );
    final Rect? workArea = _workAreaFor(bounds);
    final Rect safeBounds = workArea != null
        ? TTDesktopLyricsMetrics.clampIntoWorkArea(
            bounds,
            workArea,
            snapTolerance: 0,
          )
        : TTDesktopLyricsWin32.clampToVirtualDesktop(
            bounds,
            devicePixelRatio: _devicePixelRatio,
            minWidth: TTDesktopLyricsMetrics.absoluteMinWidth,
            minHeight: TTDesktopLyricsMetrics.absoluteMinHeight,
          );
    if (safeBounds == bounds) return value;
    return value.copyWith(
      geometry: TTDesktopLyricsGeometry(
        left: safeBounds.left,
        top: safeBounds.top,
        width: safeBounds.width,
        height: safeBounds.height,
      ),
    );
  }

  /// 把配置里的窗口级项目落到真实窗口上。
  ///
  /// [previous] 为 null 表示首次应用（此时无条件全部下发）；否则只下发真正
  /// 变化的项 —— 每次 setIgnoreMouseEvents / setAlwaysOnTop 都是一次平台通道
  /// 往返，配置面板拖滑块时会产生大量无关配置帧，无脑全量下发会把窗口打得
  /// 一顿一顿。
  ///
  /// 返回的 Future 只在**队列外**等待才有意义；从临界区里 await 它会自锁。
  Future<void> _applyWindowState({
    required TTDesktopLyricsConfig? previous,
    bool applyGeometry = true,
  }) {
    final Future<void> chrome = _serializeWindowWork(
      () => _applyChromeState(previous: previous),
    );
    if (!applyGeometry) return chrome;
    return chrome.then((_) => _scheduleGeometryReconcile());
  }

  /// 窗口级平台调用的单航道。
  ///
  /// 这些调用全是 await 的平台通道往返。不串行化的话，设置页拖字号时会有十几条
  /// `_applyWindowState` 同时在飞：每条在自己的 await 之后才去读 `_config` 与
  /// `_configuredBounds`，而那时状态早被后来的帧改过，于是最慢的那条把一个过期矩形
  /// 写回窗口并回传宿主，宿主再当成权威广播回来 —— 窗口就在两三个矩形之间反复
  /// 弹跳。串行化之后每条都在自己的临界区里独占地读写状态。
  Future<void> _serializeWindowWork(Future<void> Function() body) {
    final Future<void> task = _windowWorkTail.then((_) async {
      if (!mounted) return;
      await body();
    });
    // 失败不能毒化队列，否则一次异常之后窗口再也不响应任何配置变更。
    _windowWorkTail = task.catchError((Object error) {
      debugPrint('【桌面歌词】窗口操作失败: $error');
    });
    return task;
  }

  /// 排一次几何对账，已经排着就不再排。
  ///
  /// [_reconcileGeometry] 现在是 `_config` + [_anchor] + [_widthUnits] + 工作区的
  /// 纯函数，因此「最新一次」永远等价于「全部」：队列里留一条待执行的就够，它执行
  /// 时读到的必然是最新状态。滑块每帧一发的配置帧因此被自然合并成一次窗口调用。
  Future<void> _scheduleGeometryReconcile() {
    if (!_reconcileGate.claim()) return _windowWorkTail;
    final Future<void> task = _serializeWindowWork(() async {
      // 平台调用失败不能变成未捕获的异步异常：调用方多半没有 await 这条 Future。
      try {
        await _reconcileGeometry();
      } catch (error) {
        debugPrint('【桌面歌词】对账窗口几何失败: $error');
      } finally {
        _reconcileGate.release();
      }
    });
    // If the serialized queue skips work because the widget was disposed before
    // it reached the head, release the gate as well.
    unawaited(
      task.then<void>(
        (_) => _reconcileGate.release(),
        onError: (_, _) {
          _reconcileGate.release();
        },
      ),
    );
    return task;
  }

  Future<void> _applyChromeState({
    required TTDesktopLyricsConfig? previous,
  }) async {
    final TTDesktopLyricsConfig config = _config;
    try {
      if (previous == null || previous.locked != config.locked) {
        // 锁定是交互锁，不再启用原生鼠标穿透。穿透窗口无法提供组件内解锁，
        // 也会让用户误以为歌词已经失效。
        await windowManager.setIgnoreMouseEvents(false);
        if (Platform.isWindows) {
          TTDesktopLyricsWin32.applyToolWindowStyle(_hwnd, interactive: true);
        }
      }

      if (previous == null || previous.layer != config.layer) {
        await _applyLayer(config.layer);
      }

      // 尺寸约束必须在几何之前下发：先把可拖范围夹好，再摆位置，才不会出现
      // 「先摆到超限尺寸、下一次交互又被系统拽回来」的两段跳。队列保证了这个
      // 先后关系，不需要在这里再等几何。
      if (previous == null || previous.layer != config.layer || config.sizingDiffersFrom(previous)) {
        await _applySizeConstraints();
      }
    } catch (error) {
      debugPrint('【桌面歌词】应用窗口状态失败: $error');
    }
  }

  /// 下发窗口可拖动的尺寸边界。
  ///
  /// 这是「窗口约束」的落点：Windows 在 WM_GETMINMAXINFO 里读它，所以用户**物理
  /// 上拖不出**范围，而不是拖出去之后被我们弹回来 —— 后者手感很差。
  ///
  /// 自适应尺寸下三条边界各有出处：
  /// - 最小高度 = 最小字号（12pt）对应的高度；
  /// - 最大高度 = 最大字号（96pt）对应的高度，再被工作区高度夹一次；
  /// - 最小宽度 = **当前字号**下约 6.4 个全角字的宽度，防止拖成又高又窄导致每行
  ///   都是省略号。
  Future<void> _applySizeConstraints() async {
    if (_foliaWallpaper && _foliaAttached) {
      final monitor = TTDesktopLyricsWin32.workAreaFor(_configuredBounds, devicePixelRatio: _devicePixelRatio, fullMonitor: true);
      if (monitor != null) { await windowManager.setMinimumSize(const Size(1, 1)); await windowManager.setMaximumSize(monitor.size); return; }
    }
    final Size minimum;
    if (_config.adaptiveSizing) {
      minimum = Size(
        TTDesktopLyricsMetrics.minWindowWidthFor(_config),
        TTDesktopLyricsMetrics.windowHeightFor(
          _config,
          fontSize: TTDesktopLyricsConfig.fontSizeMin,
        ),
      );
    } else {
      minimum = TTDesktopLyricsMetrics.minWindowSize(_config);
    }
    final Rect? workArea = _workAreaFor(_configuredBounds);
    final Size maximum = TTDesktopLyricsMetrics.maxWindowSize(
      _config,
      workAreaSize: workArea?.size,
    );
    await windowManager.setMinimumSize(minimum);
    await windowManager.setMaximumSize(
      Size(
        math.max(minimum.width, maximum.width),
        math.max(minimum.height, maximum.height),
      ),
    );
  }

  /// 把窗口摆到与配置一致的位置和尺寸。自适应尺寸下这里就是「字号 → 窗口」那
  /// 一半联动。
  ///
  /// 只读 `_config` / [_anchor] / [_widthUnits] / 工作区，不看「上一份配置」：这四项
  /// 决定了唯一的目标矩形，因此本函数是幂等的纯映射，重复执行、乱序执行都得到同一
  /// 个结果。必须在 [_serializeWindowWork] 的临界区里调用。
  Future<void> _reconcileGeometry() async {
    if (_foliaWallpaper && TTDesktopLyricsWin32.isAttachedToWallpaperLayer(_hwnd)) {
      final monitor = TTDesktopLyricsWin32.workAreaFor(_configuredBounds, devicePixelRatio: _devicePixelRatio, fullMonitor: true);
      if (monitor != null) { await _applyBounds(monitor); return; }
    }
    if (_interactiveWindowOp) {
      // 用户手正按在边框上。记账，松手后补做。
      _geometryDirty = true;
      return;
    }
    final TTDesktopLyricsConfig requestedConfig = _config;
    final TTDesktopLyricsGeometry geometry = _config.geometry;
    if (!geometry.isPositioned) {
      // 「重置位置与大小」把几何清成哨兵值。以前这里直接 return，于是按钮在运行期
      // 什么都不做，非得重启才生效 —— 现在当场重摆。
      await _resetToDefaultPlacement();
      return;
    }

    Rect target = _configuredBounds;
    if (_config.adaptiveSizing) {
      final Rect? workArea = _workAreaFor(target);
      final double desiredHeight = TTDesktopLyricsMetrics.windowHeightFor(
        _config,
      );
      Size size = Size(_adaptiveWidth(), desiredHeight);
      size = TTDesktopLyricsMetrics.clampWindowSize(
        _config,
        size,
        workAreaSize: workArea?.size,
      );
      // 屏幕装不下这个字号：窗口被夹到工作区高度，随后把字号拉回真实值。
      if (size.height < desiredHeight - 1.0) {
        _scheduleAdaptiveFontClamp(size.height);
      } else {
        _fontClampDebounce?.cancel();
      }
      target = TTDesktopLyricsMetrics.resizeWithAnchor(
        current: target,
        target: size,
        anchor: _anchor,
        workArea: workArea,
      );
    } else {
      final double minHeight = TTDesktopLyricsMetrics.minWindowSize(
        _config,
      ).height;
      if (target.height < minHeight) {
        target = TTDesktopLyricsMetrics.resizeWithAnchor(
          current: target,
          target: Size(target.width, minHeight),
          anchor: _anchor,
          workArea: _workAreaFor(target),
        );
      }
    }

    await _applyBounds(target);
    if (!mounted) return;
    // 配置帧不在平台调用队列内：setBounds 等待期间可能已收到首帧位置或新字号。
    // 旧请求只能完成它自己的平台调用，不能把旧矩形覆盖回最新配置。
    if (!identical(requestedConfig, _config) || _interactiveWindowOp) {
      unawaited(_scheduleGeometryReconcile());
      return;
    }
    // 修正结果与配置不一致时把结果写回宿主，否则每次启动都要重新修正一遍，
    // 而且设置页显示的窗口尺寸会一直是旧值。
    if (!_sameBounds(target, _configuredBounds)) {
      _adoptGeometry(target);
    }
  }

  /// 把窗口按字号算出的尺寸摆到当前显示器偏下方居中，并把结果吸收回配置。
  ///
  /// 竖直系数 0.87 与 `Alignment(0, 0.74)` 等价（`(1 + 0.74) / 2`），保持与首次启用
  /// 时的默认位置一致；用工作区而不是屏幕算，所以不会压在任务栏底下。
  Future<void> _resetToDefaultPlacement() async {
    Rect? current;
    try {
      current = await windowManager.getBounds();
    } catch (_) {
      current = null;
    }
    if (!mounted) return;

    Size size = TTDesktopLyricsMetrics.windowSizeFor(_config);
    final Rect? workArea = _workAreaFor(
      current ?? Rect.fromLTWH(0, 0, size.width, size.height),
    );
    size = TTDesktopLyricsMetrics.clampWindowSize(
      _config,
      size,
      workAreaSize: workArea?.size,
    );

    if (workArea == null) {
      // 非 Windows / 查不到工作区：交给 window_manager 的对齐，再把落点读回来。
      await windowManager.setSize(size);
      await windowManager.setAlignment(const Alignment(0, 0.74));
      if (!mounted) return;
      final Rect placed = await windowManager.getBounds();
      if (!mounted) return;
      _appliedBounds = placed;
      _captureUserPlacement(placed);
      _adoptGeometry(placed);
      return;
    }

    final Rect target = TTDesktopLyricsMetrics.clampIntoWorkArea(
      Rect.fromLTWH(
        workArea.left + (workArea.width - size.width) / 2,
        workArea.top + (workArea.height - size.height) * 0.87,
        size.width,
        size.height,
      ),
      workArea,
      snapTolerance: 0,
    );
    await _applyBounds(target);
    if (!mounted) return;
    // 重置也是一次「用户摆窗口」：默认位置是悬空居中的，锚点与宽度比例都要跟着回到
    // 出厂状态，否则重置后改字号还会按上一次贴的那条边钉住。
    _captureUserPlacement(target);
    _adoptGeometry(target);
  }

  /// 屏幕装不下配置里的字号时，把「实际显示得出来的字号」写回配置。
  ///
  /// 例：11 行 × 2.4 行距 × 96pt 需要 6500px 高，1080p 屏的工作区只有 1032px。窗口
  /// 会被夹到工作区高度、渲染层也会把文字缩到装得下，但设置页仍然显示 96pt ——
  /// 「数字和眼睛对不上」正是 bug 报告的来源。这里把它拉回真实值，滑块在松手后
  /// 回落到这块屏幕能达到的最大档。
  ///
  /// 尾部防抖 600ms：拖字号滑块时配置帧是每帧一发的，立刻写回会把滑块从用户手里
  /// 拽走；等停手再写，手感上就是「松手后轻轻回弹一下」。
  void _scheduleAdaptiveFontClamp(double clampedHeight) {
    _fontClampDebounce?.cancel();
    _fontClampDebounce = Timer(const Duration(milliseconds: 600), () {
      if (!mounted || _interactiveWindowOp || !_config.adaptiveSizing) return;
      final double clamped = TTDesktopLyricsMetrics.quantizeFontSize(
        TTDesktopLyricsMetrics.fontSizeForWindowHeight(_config, clampedHeight),
      );
      // 只往下拉，不往上顶：往上顶会和「用户就是想要小字号」打架。
      if (clamped >= _config.fontSize - 0.05) return;
      // 宽度比例要跟着回落的字号重新记一次。窗口此刻的宽度是用户认可的，如果比例还
      // 记在被夹掉的那个大字号上，下一次任何配置变更都会把窗口按小字号重算成一条
      // 窄条 —— 用户会看到一次莫名其妙的收缩。
      _widthUnits = TTDesktopLyricsMetrics.widthUnitsOf(
        _configuredBounds.width,
        clamped,
      );
      // applyGeometry: false —— 窗口此刻已经是被夹好的尺寸，而且新字号换算出的
      // 高度就等于它，再摆一次是纯粹的浪费。
      _patchConfig(_config.copyWith(fontSize: clamped), applyGeometry: false);
    });
  }

  /// 自适应尺寸下窗口应有的宽度。
  ///
  /// 字号变大时宽度按同比例跟着走，让「一行大约放多少字」保持不变；否则把字号从 20
  /// 推到 60，行长不变的窗口会让每一行都折行或省略。
  ///
  /// 比例基准是 [_widthUnits]，它只在用户亲手拉过窗口宽度时刷新，所以宽度是**当前
  /// 字号的纯函数**。旧实现是在「上一帧宽度」上乘 `新字号/旧字号`，那是一个累加式
  /// 状态：配置帧每帧一发而几何回传要多绕一趟 IPC，只要有一帧错序或重复，比例就不
  /// 再首尾相接，误差连乘放大，宽度失控后撞上工作区夹取，窗口开始横跳。
  double _adaptiveWidth() =>
      TTDesktopLyricsMetrics.widthFromUnits(_config, _widthUnits);

  /// 记下「用户亲手把窗口摆在哪、拉成多宽」。
  ///
  /// [_anchor] 与 [_widthUnits] 是后续所有程序化缩放的基准，只在用户真正摆过窗口时
  /// 采样：启动读盘、拖动 / 缩放松手、重置位置。缩放松手那次要传松手后**换算出的新
  /// 字号**，否则宽度比例会记在旧字号上，下一次改字号窗口会跳一下。
  void _captureUserPlacement(Rect bounds, {double? fontSize}) {
    if (!bounds.width.isFinite || bounds.width <= 0) return;
    _anchor = TTDesktopLyricsMetrics.measureAnchor(
      bounds,
      _workAreaFor(bounds),
    );
    _widthUnits = TTDesktopLyricsMetrics.widthUnitsOf(
      bounds.width,
      fontSize ?? _config.fontSize,
    );
  }

  static bool _sameBounds(Rect a, Rect b, {double tolerance = 0.5}) =>
      (a.left - b.left).abs() <= tolerance &&
      (a.top - b.top).abs() <= tolerance &&
      (a.width - b.width).abs() <= tolerance &&
      (a.height - b.height).abs() <= tolerance;

  /// 真正写窗口矩形。壁纸层要走 SetWindowPos —— 挂进 WorkerW 之后
  /// window_manager 的 setBounds 用的是屏幕坐标，而窗口位置已经变成父窗口客户区
  /// 坐标，直接用会偏掉一整块屏幕。
  Future<void> _applyBounds(Rect target) async {
    // 非有限值必须挡在这里。setBounds 会把它们交给平台侧的 SetWindowPos，
    // Windows 会照着 NaN/Infinity 算出一个随机矩形，窗口直接飞出屏幕，而且没有
    // 任何异常可循。
    if (!target.left.isFinite ||
        !target.top.isFinite ||
        !target.width.isFinite ||
        !target.height.isFinite ||
        target.width <= 0 ||
        target.height <= 0) {
      return;
    }
    final Rect? applied = _appliedBounds;
    if (applied != null && _sameBounds(applied, target)) return;

    if (Platform.isWindows &&
        _config.layer == TTDesktopLyricsLayer.wallpaper &&
        TTDesktopLyricsWin32.isAttachedToWallpaperLayer(_hwnd)) {
      TTDesktopLyricsWin32.placeInWallpaperLayer(
        hwnd: _hwnd,
        left: target.left,
        top: target.top,
        width: target.width,
        height: target.height,
        devicePixelRatio: _devicePixelRatio,
      );
      _appliedBounds = target;
      return;
    }
    await windowManager.setBounds(target);
    _appliedBounds = target;
  }

  /// 把一个已经生效的窗口矩形吸收进本地配置并回传宿主。
  ///
  /// 先改本地再回传，是为了让宿主随后回推的同一份配置与 `_config` 值相等而被
  /// `_onFrame` 直接忽略 —— 少一轮「回推 → 再修正」的往返。
  void _adoptGeometry(Rect bounds) {
    final TTDesktopLyricsGeometry next = TTDesktopLyricsGeometry(
      left: bounds.left,
      top: bounds.top,
      width: bounds.width,
      height: bounds.height,
    );
    if (next == _config.geometry) return;
    setState(() => _config = _config.copyWith(geometry: next));
    _channel.send(TTDesktopLyricsFrame.geometry, <String, Object?>{
      'geometry': next.toJson(),
    });
  }

  Future<void> _applyLayer(TTDesktopLyricsLayer layer) async {
    if (layer != TTDesktopLyricsLayer.wallpaper) _foliaAttached = false;
    // 壁纸层的挂载 / 脱离会改变窗口矩形的坐标语义（屏幕坐标 ⇄ WorkerW 客户区
    // 坐标），去重缓存必须失效，否则切层之后第一次 setBounds 会被当成重复调用
    // 跳过，窗口就停在错误的位置上。
    _appliedBounds = null;
    switch (layer) {
      case TTDesktopLyricsLayer.top:
        if (Platform.isWindows) {
          TTDesktopLyricsWin32.detachFromWallpaperLayer(_hwnd);
        }
        await windowManager.setAlwaysOnBottom(false);
        await windowManager.setAlwaysOnTop(true);

      case TTDesktopLyricsLayer.normal:
        if (Platform.isWindows) {
          TTDesktopLyricsWin32.detachFromWallpaperLayer(_hwnd);
        }
        await windowManager.setAlwaysOnTop(false);
        await windowManager.setAlwaysOnBottom(true);

      case TTDesktopLyricsLayer.wallpaper:
        if (!Platform.isWindows) {
          await windowManager.setAlwaysOnTop(false);
          await windowManager.setAlwaysOnBottom(true);
          return;
        }
        final bool attached = TTDesktopLyricsWin32.attachToWallpaperLayer(
          _hwnd,
        );
        if (mounted && attached != _foliaAttached) setState(() => _foliaAttached = attached);
        if (attached) {
          await windowManager.setAlwaysOnTop(false);
          await windowManager.setAlwaysOnBottom(false);
        } else {
          // Explorer/桌面增强工具可能暂时没有可用的 WorkerW。普通层仍能
          // 满足“置顶关闭后不挡住其他软件”的核心承诺。
          await windowManager.setAlwaysOnTop(false);
          await windowManager.setAlwaysOnBottom(true);
        }
    }
    // 摆位置统一由紧随其后的 _reconcileGeometry 负责，这里不再各写一遍。
  }

  @override
  void onWindowBlur() {
    // 「点窗口外面取消选中」。卫星窗口是可激活的工具窗口（applyToolWindowStyle
    // 会清掉 WS_EX_NOACTIVATE），所以点到别的应用一定会走到这里。不能靠
    // MouseRegion.onExit：鼠标移开而不点击时选中态应该保留。
    if (_selected && mounted) setState(() => _selected = false);
  }

  @override
  void onWindowFocus() {
    // 普通层窗口被点击后，Windows 可能短暂把它提升到当前 Z 序；立即重申
    // always-on-bottom，避免歌词挡住用户正在操作的其他软件。
    if (_config.layer == TTDesktopLyricsLayer.normal) {
      unawaited(windowManager.setAlwaysOnBottom(true));
    }
  }

  // --- 交互式拖动 / 缩放 ---------------------------------------------------
  //
  // Windows 的事件序列：WM_MOVING / WM_SIZING 期间持续派发 move / resize，
  // WM_EXITSIZEMOVE 时派发一次 moved / resized。程序化 SetWindowPos **不会**派发
  // 这些事件，所以这里收到的一定是用户操作，不存在自己触发自己的回声。

  @override
  void onWindowResize() => _beginInteractiveWindowOp();

  @override
  void onWindowMove() => _beginInteractiveWindowOp();

  @override
  void onWindowResized() => _endInteractiveWindowOp(resized: true);

  @override
  void onWindowMoved() => _endInteractiveWindowOp(resized: false);

  void _beginInteractiveWindowOp() {
    if (_foliaWallpaper && _foliaAttached) return;
    _interactiveWindowOp = true;
    // 看门狗：正常情况下 WM_EXITSIZEMOVE 一定会来（按 Esc 取消拖动也会来），
    // 但如果某个平台漏派发结束事件，没有这道兜底联动就永久卡在「让路」状态，
    // 之后改字号窗口再也不动了。
    _interactiveWatchdog?.cancel();
    _interactiveWatchdog = Timer(const Duration(seconds: 4), () {
      if (_interactiveWindowOp) _endInteractiveWindowOp(resized: true);
    });
  }

  void _endInteractiveWindowOp({required bool resized}) {
    if (_foliaWallpaper && _foliaAttached) return;
    _interactiveWatchdog?.cancel();
    _interactiveWatchdog = null;
    _interactiveWindowOp = false;
    if (resized) _bakePending = true;
    _scheduleGeometrySettle();
  }

  /// 拖动 / 缩放结束后的收尾，尾部防抖。
  ///
  /// 防抖 200ms 的两个理由：
  /// - Windows 在同一个 WM_EXITSIZEMOVE 里可能同时派发 moved 与 resized，两条事件
  ///   要合并成一次收尾，否则会连着做两次 setBounds 和两次落盘；
  /// - Linux 上只有连续的 move/resize 没有结束事件，防抖让「停手 200ms」等价于
  ///   松手。
  void _scheduleGeometrySettle() {
    _geometryDebounce?.cancel();
    _geometryDebounce = Timer(const Duration(milliseconds: 200), () {
      unawaited(_serializeWindowWork(_settleWindowGeometry));
    });
  }

  /// 收尾：读真实几何 → 桌面边缘适配 → 把实际字号写回配置 → 回传宿主持久化。
  ///
  /// 必须在 [_serializeWindowWork] 的临界区里调用。
  Future<void> _settleWindowGeometry() async {
    if (_foliaWallpaper && _foliaAttached) return;
    if (!mounted || _interactiveWindowOp) return;
    final bool bake = _bakePending;
    _bakePending = false;
    final ResizeEdge? edge = _activeResizeEdge;
    _activeResizeEdge = null;

    try {
      final Rect observed = await windowManager.getBounds();
      if (!mounted) return;
      // 用户刚刚亲手摆过窗口，去重缓存里的旧目标已经没有意义。
      _appliedBounds = observed;

      Rect target = observed;
      double? bakedFontSize;

      if (bake && _config.adaptiveSizing) {
        // 「窗口 → 字号」的落盘点。屏幕上此刻显示的字号是渲染层按同一个高度反解
        // 出来的，所以这里算出的值与用户看到的一致，写回不会引起画面跳变。
        bakedFontSize = TTDesktopLyricsMetrics.quantizeFontSize(
          TTDesktopLyricsMetrics.fontSizeForWindowHeight(
            _config,
            observed.height,
          ),
        );
        final TTDesktopLyricsConfig probe = _config.copyWith(
          fontSize: bakedFontSize,
        );
        // 量化到 0.1pt 后回算高度，让窗口与字号严格一致（残差 ≤1px）。少了这一步
        // 就会留一个「宿主回推配置 → 发现不一致 → 又 setBounds」的抖动尾巴。
        // 宽度只补到最小宽度，不主动改窄或改宽：宽度是用户的自由维度。
        target = _anchorResize(
          observed: observed,
          edge: edge,
          size: Size(
            math.max(
              observed.width,
              TTDesktopLyricsMetrics.minWindowWidthFor(probe),
            ),
            TTDesktopLyricsMetrics.windowHeightFor(probe),
          ),
        );
      }

      // 桌面上下 / 左右边缘适配：贴近工作区边缘就吸附贴齐，并保证整块歌词不越界
      // 到任务栏底下或屏幕外。
      final Rect? workArea = _workAreaFor(target);
      if (workArea != null) {
        target = TTDesktopLyricsMetrics.clampIntoWorkArea(target, workArea);
      } else if (Platform.isWindows) {
        target = TTDesktopLyricsWin32.clampToVirtualDesktop(
          target,
          devicePixelRatio: _devicePixelRatio,
          minWidth: TTDesktopLyricsMetrics.absoluteMinWidth,
          minHeight: TTDesktopLyricsMetrics.absoluteMinHeight,
        );
      }

      if (!_sameBounds(target, observed)) await _applyBounds(target);
      if (!mounted) return;

      // 用户刚亲手摆完窗口：这是唯一该刷新贴边关系与宽度比例的时机。放在边缘适配
      // **之后**，锚点才反映吸附贴齐后的最终位置；带上 baked 字号，宽度比例才记在
      // 用户看到的那个字号上。
      _captureUserPlacement(target, fontSize: bakedFontSize);

      final TTDesktopLyricsGeometry geometry = TTDesktopLyricsGeometry(
        left: target.left,
        top: target.top,
        width: target.width,
        height: target.height,
      );
      if (bakedFontSize != null && bakedFontSize != _config.fontSize) {
        // 字号与几何必须**一起**落盘：分两帧发会让宿主中间存在一个「新字号 + 旧
        // 尺寸」的瞬间状态，那一帧的配置回推会触发一次多余的窗口跳动。
        _patchConfig(
          _config.copyWith(fontSize: bakedFontSize, geometry: geometry),
          applyGeometry: false,
        );
      } else if (geometry != _config.geometry) {
        setState(() => _config = _config.copyWith(geometry: geometry));
        _channel.send(TTDesktopLyricsFrame.geometry, <String, Object?>{
          'geometry': geometry.toJson(),
        });
      }

      // 拖动期间被挡下的配置变更（例如同时在设置页改了行数）现在补做。
      // 已经在临界区里，直接跑，不能再排队等自己。
      if (_geometryDirty) {
        _geometryDirty = false;
        await _reconcileGeometry();
      }
    } catch (error) {
      debugPrint('【桌面歌词】收尾窗口几何失败: $error');
    }
  }

  /// 按用户抓住的那条边决定钉住哪一侧。
  ///
  /// 拖上边框时系统钉的是**底边**；如果换算后的高度仍按左上角摆放，松手瞬间窗口
  /// 会往下弹一两像素 —— 一次很廉价但很显眼的「不精致」。
  Rect _anchorResize({
    required Rect observed,
    required ResizeEdge? edge,
    required Size size,
  }) {
    final bool anchorBottom =
        edge == ResizeEdge.top ||
        edge == ResizeEdge.topLeft ||
        edge == ResizeEdge.topRight;
    final bool anchorRight =
        edge == ResizeEdge.left ||
        edge == ResizeEdge.topLeft ||
        edge == ResizeEdge.bottomLeft;
    return Rect.fromLTWH(
      anchorRight ? observed.right - size.width : observed.left,
      anchorBottom ? observed.bottom - size.height : observed.top,
      size.width,
      size.height,
    );
  }

  void _sendCommand(String command, [Map<String, Object?> extra = const {}]) {
    _channel.send(TTDesktopLyricsFrame.command, <String, Object?>{
      'command': command,
      ...extra,
    });
  }

  /// 卫星侧改配置的统一出口。
  ///
  /// [applyGeometry] 为 false 表示窗口矩形此刻已经是正确的（拖动收尾那条路径），
  /// 只需要更新尺寸约束、不要再摆一次窗口 —— 否则「按字号变化同比缩放宽度」的
  /// 规则会把用户刚拖出来的宽度改掉。
  void _patchConfig(TTDesktopLyricsConfig next, {bool applyGeometry = true}) {
    if (next == _config) return;
    final TTDesktopLyricsConfig previous = _config;
    setState(() => _config = next);
    unawaited(
      _applyWindowState(previous: previous, applyGeometry: applyGeometry),
    );
    // 卫星侧的改动同样要回宿主落盘，否则重启后又变回去了。卫星自己不写
    // SharedPreferences：两个进程同时写同一个文件会互相覆盖。
    _channel.send(TTDesktopLyricsFrame.configPatch, <String, Object?>{
      'config': next.toJson(),
    });
  }

  @override
  Widget build(BuildContext context) {
    final bool interactive = !_config.locked;
    if (_foliaWallpaper && _foliaAttached) {
      return Material(color: Colors.transparent, child: _lyricsHidden ? const SizedBox.expand() : TTFoliaDesktopStage(
        theme: _foliaTheme!, document: _document, track: _track, clock: _clock, config: _config, playing: _playing, bands: _foliaBands));
    }
    return Scaffold(
      backgroundColor: const Color(0x00000000),
      body: MouseRegion(
        onEnter: (_) {
          if (!_hovered) setState(() => _hovered = true);
        },
        onExit: (_) {
          if (_hovered) setState(() => _hovered = false);
        },
        child: TTDesktopLyricsWindowFrame(
          lyrics: TTDesktopLyricsView(
            config: _config,
            document: _document,
            track: _track,
            positionMs: _clock,
            playing: _playing,
          ),
          controls: _config.locked
              ? _buildUnlockButton()
              : _config.showToolbar ? _buildToolbar() : null,
          controlsVisible: _chromeVisible,
          resizeHandles: interactive && _chromeVisible
              ? _buildResizeHandles()
              : const [],
          interactionLayers: <Widget>[
            // 选中时压一层暗底。歌词压在任意壁纸上，只把图标点亮并不够 ——
            // 亮壁纸下白色图标会糊掉；暗底同时给出「这块被选中了」的范围感。
            // 画在歌词之上、控制层之下，所以它既压暗歌词也压暗壁纸，但不会
            // 让工具栏跟着变灰。
            //
            // 两种情况下即使选中也不铺：
            // - 锁定态：用户锁定就是要它别再干扰桌面，此时点一下只把解锁入口
            //   留住，不该再压一块暗色矩形上去；
            // - 「暂停时隐藏歌词」已生效：歌词本身是透明的，只留一块暗底比什么
            //   都不显示更糟。
            IgnorePointer(
              child: AnimatedOpacity(
                opacity: _selected && !_config.locked && !_lyricsHidden
                    ? 1.0
                    : 0.0,
                duration: const Duration(milliseconds: 160),
                curve: Curves.easeOut,
                child: const DecoratedBox(
                  decoration: BoxDecoration(color: Color(0x59101012)),
                  child: SizedBox.expand(),
                ),
              ),
            ),
            if (!interactive)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: _toggleSelected,
                ),
              ),
            if (interactive)
              Positioned.fill(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  // 单击选中 / 取消选中。拖动由 onPanStart 接走，所以「点一下」
                  // 和「按住拖」不会互相抢手势。
                  onTap: _toggleSelected,
                  // 整块区域可拖动。startDragging 交给系统接管拖动循环，比自己
                  // 累加 delta + setPosition 平滑得多，也不会在高 DPI 下漂移。
                  supportedDevices: const {
                    PointerDeviceKind.mouse,
                    PointerDeviceKind.touch,
                    PointerDeviceKind.stylus,
                    PointerDeviceKind.invertedStylus,
                  },
                  onPanStart: (_) {
                    // 立刻进入「让路」状态，而不是等系统的第一条 WM_MOVING：
                    // 那之间还有一次消息循环，期间到达的配置帧会把窗口摆回旧
                    // 位置，表现为拖动刚起手窗口先跳一下。
                    _beginInteractiveWindowOp();
                    windowManager.startDragging();
                  },
                  onDoubleTap: () =>
                      _sendCommand(TTDesktopLyricsCommand.showMainWindow),
                ),
              ),
          ],
        ),
      ),
    );
  }

  void _toggleSelected() => setState(() => _selected = !_selected);

  /// 控制条是否可见。悬停是「路过时预览」，选中是「留在这儿」。
  bool get _chromeVisible => _hovered || _selected;

  /// 歌词此刻是否被「暂停时隐藏」隐掉了。与 [TTDesktopLyricsView] 里的同名判据
  /// 一致，两处必须同源，否则会出现「歌词没了但暗底还在」。
  bool get _lyricsHidden => _config.hideWhenPaused && !_playing;

  Widget _buildUnlockButton() {
    return TTDesktopLyricsIconButton(
      key: TTDesktopLyricsToolbar.buttonKey('unlock'),
      icon: TTIcons.lockUnlockLine,
      tooltip: '解锁桌面歌词',
      onTap: () => _patchConfig(_config.copyWith(locked: false)),
    );
  }

  Widget _buildToolbar() {
    return TTDesktopLyricsToolbar(
      playing: _playing,
      djEnabled: _djEnabled,
      transitionStatus: _djTransition,
      offsetMs: _config.offsetMs,
      offsetLimitMs: TTDesktopLyricsConfig.offsetMsLimit,
      onOpenPlayer: () => _sendCommand(TTDesktopLyricsCommand.showMainWindow),
      onOffset: (int next) => _patchConfig(
        _config.copyWith(offsetMs: next),
        // 校准不改尺寸，跳过整条几何对账省掉一次窗口往返。
        applyGeometry: false,
      ),
      onPrevious: () => _sendCommand(TTDesktopLyricsCommand.previous),
      onPlayPause: () => _sendCommand(TTDesktopLyricsCommand.playPause),
      onNext: () => _sendCommand(TTDesktopLyricsCommand.next),
      onOpenSettings: () => _sendCommand(TTDesktopLyricsCommand.openSettings),
      onLock: () => _patchConfig(_config.copyWith(locked: true)),
      onClose: () => _sendCommand(TTDesktopLyricsCommand.disable),
    );
  }

  /// 缩放热区。
  ///
  /// 只在悬停时挂上：常驻的话会在锁定/穿透之外再吃掉窗口边缘的点击，桌面图标就
  /// 点不到了。
  ///
  /// 自适应尺寸下这些热区同时是「缩放文字」的手柄：
  /// - 上 / 下边与四角改变高度 → 文字等比放大缩小；
  /// - 左 / 右边只改宽度 → 只影响一行能放多少字，字号不变。
  /// 这个分工是有意的：想改字号就拖高度或四角，想让长句不折行就拖两侧。
  List<Widget> _buildResizeHandles() {
    const double thickness = 7;
    const double corner = 18;
    return <Widget>[
      _resizeEdge(
        edge: ResizeEdge.left,
        cursor: SystemMouseCursors.resizeLeftRight,
        left: 0,
        top: corner,
        bottom: corner,
        width: thickness,
      ),
      _resizeEdge(
        edge: ResizeEdge.right,
        cursor: SystemMouseCursors.resizeLeftRight,
        right: 0,
        top: corner,
        bottom: corner,
        width: thickness,
      ),
      _resizeEdge(
        edge: ResizeEdge.top,
        cursor: SystemMouseCursors.resizeUpDown,
        top: 0,
        left: corner,
        right: corner,
        height: thickness,
      ),
      _resizeEdge(
        edge: ResizeEdge.bottom,
        cursor: SystemMouseCursors.resizeUpDown,
        bottom: 0,
        left: corner,
        right: corner,
        height: thickness,
      ),
      // 四角全部给齐。只做两个角会让用户在另外两个角上反复试探，是很容易被察觉
      // 的粗糙感。
      _resizeEdge(
        edge: ResizeEdge.topLeft,
        cursor: SystemMouseCursors.resizeUpLeftDownRight,
        left: 0,
        top: 0,
        width: corner,
        height: corner,
      ),
      _resizeEdge(
        edge: ResizeEdge.topRight,
        cursor: SystemMouseCursors.resizeUpRightDownLeft,
        right: 0,
        top: 0,
        width: corner,
        height: corner,
      ),
      _resizeEdge(
        edge: ResizeEdge.bottomLeft,
        cursor: SystemMouseCursors.resizeUpRightDownLeft,
        left: 0,
        bottom: 0,
        width: corner,
        height: corner,
      ),
      _resizeEdge(
        edge: ResizeEdge.bottomRight,
        cursor: SystemMouseCursors.resizeUpLeftDownRight,
        right: 0,
        bottom: 0,
        width: corner,
        height: corner,
      ),
    ];
  }

  Widget _resizeEdge({
    required ResizeEdge edge,
    required MouseCursor cursor,
    double? left,
    double? top,
    double? right,
    double? bottom,
    double? width,
    double? height,
  }) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      width: width,
      height: height,
      child: MouseRegion(
        cursor: cursor,
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          supportedDevices: const {
            PointerDeviceKind.mouse,
            PointerDeviceKind.touch,
            PointerDeviceKind.stylus,
            PointerDeviceKind.invertedStylus,
          },
          onPanStart: (_) {
            // 记下抓的是哪条边：收尾时要按它决定钉住哪一侧，否则高度被量化修正
            // 时窗口会往错的方向弹一两像素。
            _activeResizeEdge = edge;
            _beginInteractiveWindowOp();
            windowManager.startResizing(edge);
          },
        ),
      ),
    );
  }
}
