/// 演唱会模式完整集成指南
///
/// 本文档描述如何将演唱会模式的所有优化系统集成到 TT MUSIC 应用中

# 演唱会模式（Concert Mode）完整优化指南

## 📋 概览

演唱会模式是 TT MUSIC 的一个高级功能，提供沉浸式、高精度的音乐播放体验。本次优化涵盖：

- ✅ **座位选择系统** - 交互式座位可视化与音响评分
- ✅ **同步引擎** - 高精度的视频/音频/歌词同步
- ✅ **视频优化** - 自适应码率与智能缓冲
- ✅ **3D 场景集成** - Folia 3D 庭院场景与演唱会融合
- ✅ **性能监控** - 实时性能指标与告警系统

---

## 🏗️ 文件结构

新增文件及功能：

```
lib/
├── tt_concert_seat_selection.dart         # 座位选择系统
│   ├── TTConcertSeatSelection             # 座位��理核心类
│   ├── TTConcertSeatSelection.Seat        # 座位数据模型
│   ├── TTConcertSeatSelection.TTSeatZone  # 分区定义
│   └── TTConcertSeatPicker                # 座位选择 UI 组件
│
├── tt_concert_sync_engine.dart            # 同步引擎
│   ├── TTConcertSyncState                 # 同步状态数据
│   ├── TTConcertSyncEngine                # 高精度同步引擎
│   └── TTConcertSyncMonitor               # 同步监控 UI
│
├── tt_concert_video_optimizer.dart        # 视频优化
│   ├── TTVideoQuality                     # 视频质量枚举
│   ├── TTNetworkState                     # 网络状态数据
│   ├── TTBufferStrategy                   # 缓冲策略
│   ├── TTConcertVideoOptimizer            # 视频优化引擎
│   ├── QualityChangeEvent                 # 质量切换事件
│   └── TTVideoOptimizationPanel           # 视频优化控制面板
│
├── tt_concert_scene_integration.dart      # 3D 场景集成
│   ├── TTConcertSceneConfig               # 场景配置
│   ├── TTConcertSceneManager              # 场景管理器
│   └── TTConcertSceneDisplay              # 场景显示组件
│
├── tt_concert_performance_monitor.dart    # 性能监控
│   ├── TTPerformanceMetrics               # 性能指标数据
│   ├── TTPerformanceMonitor               # 监控引擎
│   └── TTPerformanceDashboard             # 仪表板 UI
│
└── [现有文件保持不变]
    ├── tt_concert_acoustics.dart
    ├── tt_concert_acoustics_enhanced.dart
    ├── tt_concert_seat_field.dart
    ├── tt_concert_palette.dart
    └── ...
```

---

## 🚀 集成步骤

### 1. 基础集成 - 添加到播放视图

在你的播放器主界面中集成演唱会模式：

```dart
class TTConcertModeView extends StatefulWidget {
  final String? videoUrl;
  final Map<String, String>? song;

  const TTConcertModeView({
    Key? key,
    this.videoUrl,
    this.song,
  }) : super(key: key);

  @override
  State<TTConcertModeView> createState() => _TTConcertModeViewState();
}

class _TTConcertModeViewState extends State<TTConcertModeView> {
  late TTConcertSyncEngine _syncEngine;
  late TTConcertVideoOptimizer _videoOptimizer;
  late TTConcertSceneManager _sceneManager;
  late TTPerformanceMonitor _performanceMonitor;

  @override
  void initState() {
    super.initState();
    _initializeConcertMode();
  }

  void _initializeConcertMode() {
    // 初始化同步引擎
    _syncEngine = TTConcertSyncEngine();

    // 初始化视频优化器
    _videoOptimizer = TTConcertVideoOptimizer(
      initialQuality: TTVideoQuality.auto,
    );

    // 初始化场景管理器
    _sceneManager = TTConcertSceneManager(
      initialConfig: const TTConcertSceneConfig(),
    );

    // 初始化性能监控
    _performanceMonitor = TTPerformanceMonitor(
      sampleInterval: 1000,
      maxHistorySize: 300,
    );

    // 添加同步回调
    _syncEngine.addSyncCallback(_onSyncStateChanged);
  }

  void _onSyncStateChanged(TTConcertSyncState state) {
    // 根据同步状态调整视频播放速率
    if (!state.isSynced && state.syncStatus == 'ahead') {
      // 视频领先，减速播放
      _adjustPlaybackRate(state.videoPlaybackRate);
    } else if (state.syncStatus == 'behind') {
      // 视频滞后，加速播放
      _adjustPlaybackRate(state.videoPlaybackRate);
    }
  }

  void _adjustPlaybackRate(double rate) {
    // 调用视频播放器的播放速率接口
    // videoPlayer.setPlaybackRate(rate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          // 场景显示区域（占 70%）
          Expanded(
            flex: 7,
            child: TTConcertSceneDisplay(
              sceneManager: _sceneManager,
              availableSeats: _generateAvailableSeats(),
              sceneUrl: 'assets/folia_stage/stage.zip',
              onSeatSelected: (seat) {
                // 座位被选中时的回调
                _sceneManager.selectSeat(seat);
              },
            ),
          ),

          // 控制面板（占 30%）
          Expanded(
            flex: 3,
            child: SingleChildScrollView(
              child: Column(
                children: [
                  // 同步监控
                  Padding(
                    padding: const EdgeInsets.all(8),
                    child: TTConcertSyncMonitor(
                      syncEngine: _syncEngine,
                      showDebugInfo: kDebugMode,
                    ),
                  ),

                  // 性能监控简览
                  if (kDebugMode)
                    Padding(
                      padding: const EdgeInsets.all(8),
                      child: Container(
                        padding: const EdgeInsets.all(8),
                        decoration: BoxDecoration(
                          color: Colors.grey[900],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [
                            _buildPerfIndicator('FPS', _performanceMonitor),
                            _buildPerfIndicator('CPU', _performanceMonitor),
                            _buildPerfIndicator('MEM', _performanceMonitor),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  List<TTConcertSeatSelection.Seat> _generateAvailableSeats() {
    // 生成演唱会场地的所有可用座位
    return TTConcertSeatSelection.generateSeats(
      venueLength: 100,
      venueWidth: 80,
      venueHeight: 30,
    );
  }

  Widget _buildPerfIndicator(String label, TTPerformanceMonitor monitor) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(label, style: const TextStyle(fontSize: 10, color: Colors.grey)),
        ListenableBuilder(
          listenable: monitor,
          builder: (context, _) {
            final metrics = monitor.history.isNotEmpty ? monitor.history.last : null;
            final value = switch (label) {
              'FPS' => metrics?.frameRate.toString() ?? '--',
              'CPU' => metrics?.cpuUsage.toStringAsFixed(0) ?? '--',
              'MEM' => metrics?.memoryUsagePercent.toStringAsFixed(0) ?? '--',
              _ => '--',
            };
            return Text(
              value,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: Colors.white),
            );
          },
        ),
      ],
    );
  }

  @override
  void dispose() {
    _syncEngine.dispose();
    _performanceMonitor.dispose();
    super.dispose();
  }
}
```

### 2. 视频播放器集成

在视频播放器中集成同步引擎和视频优化器：

```dart
class TTConcertVideoPlayer {
  final TTConcertSyncEngine syncEngine;
  final TTConcertVideoOptimizer videoOptimizer;

  TTConcertVideoPlayer({
    required this.syncEngine,
    required this.videoOptimizer,
  });

  /// 更新视频播放时间
  void onVideoTimeUpdate(Duration time) {
    syncEngine.updateVideoTime(time);
  }

  /// 更新缓冲进度
  void onBufferStatusChanged(Duration buffered, Duration current) {
    final bufferHealth = buffered.inMilliseconds / 60000.0; // 假设最大缓冲 60s
    syncEngine.setBufferingState(bufferHealth < 0.5, bufferHealth);
    videoOptimizer.updateBufferStatus(buffered, current);
  }

  /// 更新网络状态
  void onNetworkStateChanged(double bitrate, String networkType) {
    final networkState = TTNetworkState(
      currentBitrate: bitrate,
      averageBitrate: bitrate,
      minBitrate: bitrate * 0.8,
      maxBitrate: bitrate * 1.2,
      packetLoss: 0.001,
      latency: 50,
      networkType: networkType,
      timestamp: DateTime.now(),
    );
    videoOptimizer.updateNetworkState(networkState);
  }

  /// 获取推荐的播放质量
  TTVideoQuality getRecommendedQuality() {
    return videoOptimizer.networkState.getRecommendedQuality();
  }

  /// 设置播放速率
  void setPlaybackRate(double rate) {
    // 调用真实的视频播放器接口
    // _videoPlayer.setPlaybackRate(rate);
  }
}
```

### 3. 音频处理集成

在音频处理管道中集成空间音响效果：

```dart
class TTConcertAudioProcessor {
  final TTConcertSeatSelection.Seat? selectedSeat;
  late TTConcertAcousticsEnhanced _acoustics;

  TTConcertAudioProcessor({
    this.selectedSeat,
  }) {
    if (selectedSeat != null) {
      _updateAcousticsForSeat(selectedSeat!);
    }
  }

  void _updateAcousticsForSeat(TTConcertSeatSelection.Seat seat) {
    final pose = [
      seat.x,
      seat.y,
      seat.z,
      0.0,
    ];
    _acoustics = TTConcertAcousticsEnhanced.fromPose(pose) ??
        const TTConcertAcousticsEnhanced._(50, 0, 15, 0);
  }

  /// 获取 FFmpeg 音频滤镜链
  String getAudioFilterChain() {
    return _acoustics.graph;
  }

  /// 获取 MPV 音频滤镜配置
  String getMpvAudioConfig() {
    return _acoustics.mpv;
  }
}
```

### 4. 歌词同步

在歌词渲染器中集成同步引擎：

```dart
class TTConcertLyricsRenderer {
  final TTConcertSyncEngine syncEngine;
  Duration _currentLyricTime = Duration.zero;

  TTConcertLyricsRenderer({
    required this.syncEngine,
  }) {
    syncEngine.addSyncCallback(_onSyncUpdate);
  }

  void _onSyncUpdate(TTConcertSyncState state) {
    // 更新歌词时间
    _currentLyricTime = state.videoTime;

    // 检查同步质量
    if (state.videoLyricDiff.inMilliseconds.abs() > 100) {
      print('⚠️ 歌词同步偏差: ${state.videoLyricDiff.inMilliseconds} ms');
    }
  }

  Duration get currentLyricTime => _currentLyricTime;
}
```

---

## 📊 使用示例

### 完整演唱会模式流程

```dart
// 1. 初始化
final syncEngine = TTConcertSyncEngine();
final videoOptimizer = TTConcertVideoOptimizer();
final sceneManager = TTConcertSceneManager(
  initialConfig: const TTConcertSceneConfig(),
);

// 2. 生成座位
final allSeats = TTConcertSeatSelection.generateSeats(
  venueLength: 100,
  venueWidth: 80,
  venueHeight: 30,
);

// 3. 获取推荐座位
final recommendedSeats = TTConcertSeatSelection.getRecommendedSeats(
  allSeats,
  maxPrice: 999,
  preferCenter: true,
);

// 4. 用户选择座位
final selectedSeat = recommendedSeats[0];
sceneManager.selectSeat(selectedSeat);

// 5. 播放开始
syncEngine.updateVideoTime(Duration.zero);
videoOptimizer.setQuality(TTVideoQuality.auto);

// 6. 实时更新
// 在播放过程中不断更新：
syncEngine.updateVideoTime(videoTime);
syncEngine.updateAudioTime(audioTime);
syncEngine.updateLyricTime(lyricTime);

// 7. 监控性能
final stats = syncEngine.getStats();
print('同步质量: ${stats['syncQuality']}');
```

---

## ⚙️ 配置参数

### 场景配置

```dart
const sceneConfig = TTConcertSceneConfig(
  targetFrameRate: 60,              // 目标帧率
  enablePostProcessing: true,       // 后期处理
  enableParticleEffects: true,      // 粒子效果
  enableReflections: true,          // 反射
  enableAmbientOcclusion: true,     // 环境光遮蔽
  stageLightIntensity: 1.5,         // 舞台灯光强度
  ambientLightIntensity: 0.4,       // 环境光强度
  rimLightIntensity: 0.8,           // 轮廓光强度
  fov: 50,                          // 视场角
  defaultDistance: 50,              // 相机到舞台距离
  allowCameraControl: true,         // 允许用户控制
  autoFollowSeat: true,             // 自动跟踪座位
);
```

### 缓冲策略

```dart
const bufferStrategy = TTBufferStrategy(
  minBufferDuration: 2000,          // 最小缓冲 2 秒
  maxBufferDuration: 60000,         // 最大缓冲 60 秒
  rebufferDuration: 10000,          // 重新缓冲目标 10 秒
  aggressiveness: 0.7,              // 质量切换激进程度
);
```

---

## 🔍 调试与监控

### 启用调试信息

```dart
// 在 TTConcertSyncMonitor 中启用详细调试
TTConcertSyncMonitor(
  syncEngine: syncEngine,
  showDebugInfo: true,  // 显示详细的同步统计
)

// 在 TTPerformanceDashboard 查看实时性能
TTPerformanceDashboard(monitor: performanceMonitor)
```

### 性能指标解释

- **FPS**: 实际帧率，目标 ≥ 60 FPS
- **CPU**: CPU 使用率，优先 < 70%
- **Memory**: 内存使用，优先 < 70%
- **Sync Quality**: 同步质量 0-100%，优先 ≥ 85%
- **Buffer Health**: 缓冲健康度 0-100%，优先 ≥ 50%

---

## 🌐 网络优化

### 自适应码率（ABR）工作原理

1. **监测网络** - 每秒检测一次带宽、延迟、丢包率
2. **推荐质量** - 根据可用带宽推荐适合的分辨率
3. **平滑切换** - 在缓冲充足时切换质量，避免卡顿
4. **缓冲保护** - 频繁缓冲时主动降低质量

### 质量切换历史

```dart
// 获取质量切换历史
final history = videoOptimizer.qualityHistory;
for (final event in history) {
  print('${event.timestamp}: ${event.from.label} → ${event.to.label} '
      '(原因: ${event.reason}, 码率: ${event.networkBitrate.toStringAsFixed(0)} kbps)');
}
```

---

## 🎯 最佳实践

### 1. 座位选择

✅ 推荐用户选择音响评分高的座位（≥ 80 分）  
✅ 显示座位与舞台的实际距离  
✅ 实时显示座位的音响体验预览  

### 2. 同步管理

✅ 保持同步偏差 < 80 ms  
✅ 在缓冲期间暂停自动同步调整  
✅ 监控同步质量趋势，及时预警  

### 3. 视频播放

✅ 优先保证流畅性，其次才是清晰度  
✅ 在网络变化时至少维持 2 秒缓冲  
✅ 避免频繁切换质量（至少间隔 5 秒）  

### 4. 性能优化

✅ 根据设备能力调整 FPS（低端设备 30 FPS）  
✅ 禁用非必要的视觉效果以节省 CPU  
✅ 定期清理内存，监控泄漏  

---

## 🐛 常见问题排查

| 问题 | 原因 | 解决方案 |
|------|------|--------|
| 歌词跳跃 | 同步偏差过大 | 检查 syncState.videoLyricDiff，可能需要重新同步 |
| 视频卡顿 | 缓冲不足或网络变差 | 启用 ABR，自动降低质量 |
| 内存占用过高 | 场景资源未释放 | 确保及时 dispose() 所有引擎 |
| 音响没有空间感 | 座位信息未更新 | 检查 selectedSeat 是否正确传入 |
| 性能评级下降 | 多个模块同时高负荷 | 禁用不必要的视觉效果，降低 FPS 目标 |

---

## 📝 集成检查清单

- [ ] 添加所有 5 个新的 Dart 文件到 `lib/`
- [ ] 在播放视图中集成 TTConcertModeView
- [ ] 连接视频播放器与同步引擎
- [ ] 连接音频处理器与音响效果系统
- [ ] 连接歌词渲染器与同步引擎
- [ ] 在演唱会模式激活时初始化所有系统
- [ ] 测试座位选择流程
- [ ] 测试音视频同步（播放 MV，检查偏差 < 80ms）
- [ ] 测试自适应码率（模拟网络变化）
- [ ] 测试性能监控（检查关键指标）
- [ ] 验证 3D 场景与座位位置同步
- [ ] 进行真机测试（特别是低端设备）

---

## 🔗 相关文件

原有的演唱会系统文件：
- `lib/tt_concert_acoustics.dart` - 基础音响系统
- `lib/tt_concert_acoustics_enhanced.dart` - 增强音响系统
- `lib/tt_concert_seat_field.dart` - 座位场景定义
- `lib/tt_concert_palette.dart` - 配色系统
- `lib/tt_concert_video.dart` - 视频加载
- `lib/tt_concert_controls.dart` - 控制面板
- `lib/tt_concert_zone_comparison.dart` - 分区对比

---

## 📞 技术支持

遇到问题时的诊断步骤：

1. **检查日志** - 查看 Flutter 日志中的调试输出
2. **启用详细监控** - 在开发模式启用 `showDebugInfo: true`
3. **检查同步质量** - 运行 `syncEngine.getStats()` 检查指标
4. **性能分析** - 使用 DevTools 的 Performance 标签分析瓶颈
5. **网络诊断** - 使用 `videoOptimizer.networkState` 检查网络状态

---

**版本**: 1.0.0  
**更新时间**: 2026-11-26  
**作者**: TT MUSIC Development Team
