// ============================================================================
// TT MUSIC 桌面歌词 · 进程间通道
// ----------------------------------------------------------------------------
// 桌面端的歌词窗口跑在**独立进程**里（同一个 exe，带 --tt-desktop-lyrics 参数
// 启动）。选独立进程而不是 desktop_multi_window 的理由：
//
// 1. **隔离**。主进程要开 Isar、audio_service、托盘、媒体后端；第二个 Flutter
//    引擎跑在同进程里会把 main() 整条启动链路再走一遍，双开数据库和音频后端
//    是真实会炸的。独立进程只需要在 main() 最前面分叉，什么都不初始化。
// 2. **健壮**。歌词窗口崩了只是歌词没了，播放不受影响；反过来主进程退出时
//    卫星会因为读不到宿主而自杀，不会留下孤儿窗口。
// 3. **零新依赖**。window_manager 已经在用，能力（无边框 / 透明 / 置顶 /
//    穿透 / 拖动）全都覆盖，不需要引入新插件或写 C++。
//
// 通道选择：环回 TCP + 换行分隔 JSON。
// - 只绑定 127.0.0.1，不可能被外网访问；
// - 额外用一次性随机 token 做握手，防止同机其它进程连上来伪造「下一首」这类
//   控制指令（环回端口对本机所有进程都是可见的，光靠 loopback 不够）；
// - token 写在用户目录下的握手文件里而不是命令行参数里：命令行在进程列表中
//   对同机其它进程可见，等于把 token 公开了。
// ============================================================================

import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

/// 帧类型常量。宿主与卫星各写一次字符串就会拼错，所以集中在这里。
class TTDesktopLyricsFrame {
  const TTDesktopLyricsFrame._();

  // 宿主 → 卫星
  static const String config = 'config';
  static const String track = 'track';
  static const String lyrics = 'lyrics';
  static const String clock = 'clock';
  static const String shutdown = 'shutdown';

  // 卫星 → 宿主
  static const String hello = 'hello';
  static const String command = 'command';
  static const String geometry = 'geometry';
  static const String configPatch = 'configPatch';
}

/// 卫星可以回传的控制指令。
class TTDesktopLyricsCommand {
  const TTDesktopLyricsCommand._();

  static const String playPause = 'playPause';
  static const String next = 'next';
  static const String previous = 'previous';

  /// 用户在歌词窗口上点了「关闭」：宿主要把总开关关掉并持久化，否则下次启动
  /// 又会自己弹出来。
  static const String disable = 'disable';

  /// 请求宿主把主窗口叫到前台（双击歌词）。
  static const String showMainWindow = 'showMainWindow';

  /// 用户点了控制条上的齿轮：宿主把主窗口叫到前台并打开桌面歌词设置页。
  static const String openSettings = 'openSettings';

  /// 用户点击了卫星窗口的系统关闭按钮。宿主需要先禁用并持久化歌词，
  /// 再结束卫星，避免把一次正常关闭误判为崩溃而自动重启。
  static const String closeWindow = 'closeWindow';
}

/// 握手信息。
@immutable
class TTDesktopLyricsEndpoint {
  const TTDesktopLyricsEndpoint({
    required this.port,
    required this.token,
    required this.hostPid,
    required this.protocol,
  });

  final int port;
  final String token;
  final int hostPid;
  final int protocol;

  Map<String, Object?> toJson() => <String, Object?>{
    'port': port,
    'token': token,
    'pid': hostPid,
    'protocol': protocol,
  };

  static TTDesktopLyricsEndpoint? fromJson(Object? raw) {
    if (raw is! Map) return null;
    final Object? port = raw['port'];
    final Object? token = raw['token'];
    if (port is! num || token is! String || token.isEmpty) return null;
    return TTDesktopLyricsEndpoint(
      port: port.toInt(),
      token: token,
      hostPid: raw['pid'] is num ? (raw['pid'] as num).toInt() : 0,
      protocol: raw['protocol'] is num ? (raw['protocol'] as num).toInt() : 0,
    );
  }

  /// 握手文件路径。宿主写、卫星读。
  ///
  /// 放在应用支持目录而不是临时目录：临时目录会被系统清理工具在应用运行期间
  /// 清掉，那会让卫星在重连时突然找不到宿主。
  static Future<File> file() async {
    final Directory dir = await getApplicationSupportDirectory();
    return File('${dir.path}${Platform.pathSeparator}tt_desktop_lyrics.json');
  }
}

/// 宿主侧（主进程）通道。
class TTDesktopLyricsHostChannel {
  TTDesktopLyricsHostChannel({required this.protocolVersion});

  final int protocolVersion;

  ServerSocket? _server;
  Socket? _client;
  StreamSubscription<String>? _clientLines;
  File? _endpointFile;
  String _token = '';

  final StreamController<Map<String, Object?>> _commands =
      StreamController<Map<String, Object?>>.broadcast();

  /// 卫星回传的帧。
  Stream<Map<String, Object?>> get inbound => _commands.stream;

  bool get isListening => _server != null;

  /// 卫星是否已经完成握手。宿主用它决定要不要发时钟帧 —— 没有客户端时发帧
  /// 只是白白序列化。
  bool get hasClient => _client != null && _authenticated;
  bool _authenticated = false;

  /// 开始监听并写出握手文件。返回卫星进程需要的端点信息。
  Future<TTDesktopLyricsEndpoint> start() async {
    if (_server != null) {
      return TTDesktopLyricsEndpoint(
        port: _server!.port,
        token: _token,
        hostPid: pid,
        protocol: protocolVersion,
      );
    }

    // 端口 0 = 让系统分配空闲端口。写死端口会在多用户 / 多实例场景下冲突。
    final ServerSocket server = await ServerSocket.bind(
      InternetAddress.loopbackIPv4,
      0,
      shared: false,
    );
    _server = server;
    _token = _generateToken();

    final TTDesktopLyricsEndpoint endpoint = TTDesktopLyricsEndpoint(
      port: server.port,
      token: _token,
      hostPid: pid,
      protocol: protocolVersion,
    );

    final File file = await TTDesktopLyricsEndpoint.file();
    _endpointFile = file;
    await file.writeAsString(jsonEncode(endpoint.toJson()), flush: true);

    server.listen(
      _onConnection,
      onError: (Object error, StackTrace stackTrace) {
        debugPrint('【桌面歌词】监听异常: $error');
      },
      cancelOnError: false,
    );
    return endpoint;
  }

  void _onConnection(Socket socket) {
    // 只保留最新的一个卫星。旧连接可能是上一次没退干净的僵尸进程，继续给它
    // 发帧只是浪费，而且两个窗口会同时显示歌词。
    _dropClient();
    _client = socket;
    _authenticated = false;
    socket.setOption(SocketOption.tcpNoDelay, true);

    _clientLines = socket
        .cast<List<int>>()
        .transform(utf8.decoder)
        .transform(const LineSplitter())
        .listen(
          _onLine,
          onError: (Object error, StackTrace stackTrace) => _dropClient(),
          onDone: _dropClient,
          cancelOnError: true,
        );
  }

  void _onLine(String line) {
    if (line.trim().isEmpty) return;
    Map<String, Object?>? frame;
    try {
      final Object? decoded = jsonDecode(line);
      if (decoded is Map) frame = decoded.cast<String, Object?>();
    } catch (_) {
      // 坏帧直接断连：能发出非 JSON 的对端一定不是我们的卫星。
      _dropClient();
      return;
    }
    if (frame == null) return;

    if (!_authenticated) {
      // 握手之前只接受 hello，且 token 必须完全匹配。任何别的东西都当作
      // 非法连接处理。
      final bool ok =
          frame['type'] == TTDesktopLyricsFrame.hello &&
          frame['token'] == _token &&
          _token.isNotEmpty;
      if (!ok) {
        debugPrint('【桌面歌词】拒绝未通过握手的连接');
        _dropClient();
        return;
      }
      _authenticated = true;
    }

    if (!_commands.isClosed) _commands.add(frame);
  }

  /// 发送一帧。没有客户端时静默丢弃（不是错误：卫星还没起来或刚崩了）。
  void send(String type, Map<String, Object?> payload) {
    final Socket? socket = _client;
    if (socket == null || !_authenticated) return;
    try {
      socket.write(
        '${jsonEncode(<String, Object?>{'type': type, ...payload})}\n',
      );
    } catch (error) {
      debugPrint('【桌面歌词】发送失败，断开卫星连接: $error');
      _dropClient();
    }
  }

  void _dropClient() {
    _clientLines?.cancel();
    _clientLines = null;
    final Socket? socket = _client;
    _client = null;
    _authenticated = false;
    try {
      socket?.destroy();
    } catch (_) {
      // 对端已经消失，destroy 抛什么都无所谓。
    }
  }

  Future<void> stop() async {
    // 先礼貌通知卫星，它会自己 exit(0)；再关监听。顺序反了卫星会先看到连接
    // 断开，然后进入重连循环，白白重试几次。
    send(TTDesktopLyricsFrame.shutdown, const <String, Object?>{});
    await Future<void>.delayed(const Duration(milliseconds: 40));
    _dropClient();
    final ServerSocket? server = _server;
    _server = null;
    try {
      await server?.close();
    } catch (_) {
      // 忽略：进程即将退出。
    }
    try {
      // 删掉握手文件，避免下次启动时卫星连到一个早已不存在的端口上白等。
      final File? file = _endpointFile;
      _endpointFile = null;
      if (file != null && await file.exists()) await file.delete();
    } catch (_) {
      // 文件被杀软锁住之类的情况：留着也只是让卫星多重试几次。
    }
    if (!_commands.isClosed) await _commands.close();
  }

  static String _generateToken() {
    // Random.secure 由操作系统 CSPRNG 提供。这个 token 唯一的作用是阻止同机
    // 其它进程伪造控制指令，256 位足够，而且每次启动都换。
    final Random random = Random.secure();
    final List<int> bytes = List<int>.generate(
      32,
      (_) => random.nextInt(256),
      growable: false,
    );
    return base64Url.encode(bytes);
  }
}

/// 卫星侧（歌词窗口进程）通道。
///
/// 生命周期策略：卫星的存在意义完全依附于宿主，所以
/// - 连不上就退避重试（宿主可能正在启动）；
/// - 连上过又断了，同样重试（宿主可能在重启窗口）；
/// - 但只要累计失联超过 [hostLostTimeout]，就认定宿主已经没了并触发
///   [onHostLost] —— 卫星必须自己消失，绝不能在桌面上留一个永远不更新的
///   幽灵歌词窗口。
class TTDesktopLyricsClientChannel {
  TTDesktopLyricsClientChannel({
    this.endpointPath,
    required this.protocolVersion,
  });

  /// 命令行传进来的握手文件路径。为空时回落到默认位置。
  final String? endpointPath;
  final int protocolVersion;

  static const Duration hostLostTimeout = Duration(seconds: 45);

  /// 无帧超时。宿主每 ~100ms 就有时钟帧，静默 8s 一定不正常。
  static const Duration silenceTimeout = Duration(seconds: 8);

  final StreamController<Map<String, Object?>> _inbound =
      StreamController<Map<String, Object?>>.broadcast();

  final ValueNotifier<bool> connected = ValueNotifier<bool>(false);

  /// 宿主已确认消失。卫星应当在这里退出进程。
  VoidCallback? onHostLost;

  Socket? _socket;
  StreamSubscription<String>? _lines;
  Timer? _retry;
  Timer? _silence;
  DateTime? _lostSince;
  bool _disposed = false;
  int _attempt = 0;

  Stream<Map<String, Object?>> get inbound => _inbound.stream;

  Future<void> start() async {
    _lostSince ??= DateTime.now();
    await _attemptConnect();
  }

  Future<void> _attemptConnect() async {
    if (_disposed) return;
    _attempt++;

    TTDesktopLyricsEndpoint? endpoint;
    try {
      final File file = endpointPath != null && endpointPath!.isNotEmpty
          ? File(endpointPath!)
          : await TTDesktopLyricsEndpoint.file();
      if (await file.exists()) {
        endpoint = TTDesktopLyricsEndpoint.fromJson(
          jsonDecode(await file.readAsString()),
        );
      }
    } catch (_) {
      // 宿主可能正在写这个文件，读到半截 JSON 是正常的，下一轮重试即可。
    }

    if (endpoint == null) {
      _scheduleRetry();
      return;
    }
    if (endpoint.protocol != protocolVersion) {
      // 协议不一致说明宿主已经升级过（安装包换了但卫星还是老进程）。这种情况
      // 硬撑着解析只会画出错乱的画面，直接退出，由新宿主拉起新卫星。
      debugPrint('【桌面歌词】协议版本不一致，卫星退出');
      onHostLost?.call();
      return;
    }

    try {
      final Socket socket = await Socket.connect(
        InternetAddress.loopbackIPv4,
        endpoint.port,
        timeout: const Duration(seconds: 3),
      );
      socket.setOption(SocketOption.tcpNoDelay, true);
      _socket = socket;
      _lines = socket
          .cast<List<int>>()
          .transform(utf8.decoder)
          .transform(const LineSplitter())
          .listen(
            _onLine,
            onError: (Object error, StackTrace stackTrace) => _onDisconnected(),
            onDone: _onDisconnected,
            cancelOnError: true,
          );
      socket.write(
        '${jsonEncode(<String, Object?>{'type': TTDesktopLyricsFrame.hello, 'token': endpoint.token, 'pid': pid})}\n',
      );
      connected.value = true;
      _attempt = 0;
      _lostSince = null;
      _armSilenceWatchdog();
    } catch (_) {
      _onDisconnected();
    }
  }

  void _onLine(String line) {
    if (_disposed || line.trim().isEmpty) return;
    _armSilenceWatchdog();
    try {
      final Object? decoded = jsonDecode(line);
      if (decoded is Map && !_inbound.isClosed) {
        _inbound.add(decoded.cast<String, Object?>());
      }
    } catch (_) {
      // 单帧解析失败不值得断连：丢一帧时钟没有任何后果。
    }
  }

  void _onDisconnected() {
    if (_disposed) return;
    connected.value = false;
    _silence?.cancel();
    _silence = null;
    _lines?.cancel();
    _lines = null;
    try {
      _socket?.destroy();
    } catch (_) {
      // 已经断了。
    }
    _socket = null;
    _lostSince ??= DateTime.now();
    _scheduleRetry();
  }

  void _scheduleRetry() {
    if (_disposed) return;
    final DateTime? lost = _lostSince;
    if (lost != null && DateTime.now().difference(lost) > hostLostTimeout) {
      debugPrint('【桌面歌词】宿主长时间不可达，卫星退出');
      onHostLost?.call();
      return;
    }
    // 指数退避但上限 2s：宿主重启窗口通常在 1~2s 内完成，退避太久会让歌词
    // 空白很明显。
    final int delayMs = (180 * (1 << (_attempt.clamp(0, 4)))).clamp(180, 2000);
    _retry?.cancel();
    _retry = Timer(Duration(milliseconds: delayMs), _attemptConnect);
  }

  void _armSilenceWatchdog() {
    _silence?.cancel();
    _silence = Timer(silenceTimeout, () {
      debugPrint('【桌面歌词】宿主静默超时，主动重连');
      _onDisconnected();
    });
  }

  void send(String type, Map<String, Object?> payload) {
    final Socket? socket = _socket;
    if (socket == null) return;
    try {
      socket.write(
        '${jsonEncode(<String, Object?>{'type': type, ...payload})}\n',
      );
    } catch (_) {
      _onDisconnected();
    }
  }

  Future<void> dispose() async {
    _disposed = true;
    _retry?.cancel();
    _silence?.cancel();
    await _lines?.cancel();
    try {
      _socket?.destroy();
    } catch (_) {
      // 忽略。
    }
    _socket = null;
    connected.dispose();
    if (!_inbound.isClosed) await _inbound.close();
  }
}
