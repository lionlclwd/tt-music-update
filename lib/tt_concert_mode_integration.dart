/// 演唱会模式集成入口
///
/// 这个组件作为演唱会模式的主入口，集成所有优化系统到 TT MUSIC 播放器中
import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import 'tt_concert_seat_selection.dart';
import 'tt_concert_sync_engine.dart';
import 'tt_concert_video_optimizer.dart';
import 'tt_concert_scene_integration.dart';
import 'tt_concert_performance_monitor.dart';
import 'tt_playback_theme.dart';
import 'tt_player.dart';

/// 演唱会模式完整集成系统
class TTConcertModeIntegration extends ChangeNotifier {
  // 核心系统引擎
  late final TTConcertSyncEngine _syncEngine;
  late final TTConcertVideoOptimizer _videoOptimizer;
  late final TTConcertSceneManager _sceneManager;
  late final TTPerformanceMonitor _performanceMonitor;

  // 座位和场景数据
  final List<TTConcertSeat> _allSeats = [];
  TTConcertSeat? _selectedSeat;

  // 播放状态
  bool _enabled = false;
  bool _isPlaying = false;
  Duration _currentTime = Duration.zero;
  Duration _duration = Duration.zero;

  TTConcertModeIntegration() {
    _initializeSystems();
  }

  /// 初始化所有系统
  void _initializeSystems() {
    _syncEngine = TTConcertSyncEngine();
    _videoOptimizer = TTConcertVideoOptimizer();
    _sceneManager = TTConcertSceneManager(
      initialConfig: const TTConcertSceneConfig(),
    );
    _performanceMonitor = TTPerformanceMonitor(
      sampleInterval: 1000,
      maxHistorySize: 300,
    );

    // 生成演唱会场地的座位
    _allSeats.addAll(
      TTConcertSeatSelection.generateSeats(
        venueLength: 100,
        venueWidth: 80,
        venueHeight: 30,
      ),
    );

    // 添加同步回调
    _syncEngine.addSyncCallback(_onSyncStateChanged);

    // 监听性能监控
    _performanceMonitor.addListener(_onPerformanceUpdate);

    _enabled = true;
    notifyListeners();
  }

  /// 启用/禁用演唱会模式
  void setEnabled(bool enabled) {
    _enabled = enabled;
    notifyListeners();
  }

  /// 更新播放状态
  void updatePlaybackState({
    required Duration currentTime,
    required Duration duration,
    required bool isPlaying,
  }) {
    _currentTime = currentTime;
    _duration = duration;
    _isPlaying = isPlaying;

    // 更新同步引擎
    _syncEngine.updateVideoTime(currentTime);
    _syncEngine.updateLyricTime(currentTime);

    notifyListeners();
  }

  /// 更新缓冲状态
  void updateBufferStatus({
    required Duration buffered,
    required bool isBuffering,
  }) {
    final bufferHealth = buffered.inMilliseconds / 60000.0; // 假设最大缓冲 60s
    _syncEngine.setBufferingState(isBuffering, bufferHealth);
    _videoOptimizer.updateBufferStatus(buffered, _currentTime);
  }

  /// 更新网络状态
  void updateNetworkState({
    required double bitrate,
    required String networkType,
    required int latency,
  }) {
    final networkState = TTNetworkState(
      currentBitrate: bitrate,
      averageBitrate: bitrate,
      minBitrate: bitrate * 0.8,
      maxBitrate: bitrate * 1.2,
      packetLoss: 0.001,
      latency: latency,
      networkType: networkType,
      timestamp: DateTime.now(),
    );
    _videoOptimizer.updateNetworkState(networkState);
    _sceneManager.adaptToNetworkQuality(bitrate / 10000); // 归一化为 0-1
  }

  /// 更新主题配色
  void updateThemeColor(Color color) {
    _sceneManager.setThemeColor(color);
  }

  /// 更新音乐强度（用于驱动视觉效果）
  void updateMusicIntensity(double intensity) {
    _sceneManager.updateMusicIntensity(intensity);
  }

  /// 选择座位
  void selectSeat(TTConcertSeat seat) {
    _selectedSeat = seat;
    _sceneManager.selectSeat(seat);
    notifyListeners();
  }

  /// 获取推荐的座位列表
  List<TTConcertSeat> getRecommendedSeats({int maxPrice = 999}) {
    return TTConcertSeatSelection.getRecommendedSeats(
      _allSeats,
      maxPrice: maxPrice,
      preferCenter: true,
    );
  }

  /// 同步状态变化回调
  void _onSyncStateChanged(TTConcertSyncState state) {
    if (!_isPlaying) return;

    // 检查同步质量
    if (!state.isSynced) {
      // 可以在这里调整视频播放速率
      if (kDebugMode) {
        print('⚠️ 同步偏差: ${state.videoAudioDiff.inMilliseconds}ms');
      }
    }
  }

  /// 性能更新回调
  void _onPerformanceUpdate() {
    // 根据性能动态调整设置
    final metrics = _performanceMonitor.history.isNotEmpty
        ? _performanceMonitor.history.last
        : null;

    if (metrics != null && metrics.frameRate < 30) {
      // 低端设备：禁用不必要的视觉效果
      _sceneManager.adaptToNetworkQuality(0.3);
    }
  }

  // Getters
  bool get enabled => _enabled;
  bool get isPlaying => _isPlaying;
  TTConcertSeat? get selectedSeat => _selectedSeat;
  List<TTConcertSeat> get allSeats => _allSeats;
  Duration get currentTime => _currentTime;
  Duration get duration => _duration;

  TTConcertSyncEngine get syncEngine => _syncEngine;
  TTConcertVideoOptimizer get videoOptimizer => _videoOptimizer;
  TTConcertSceneManager get sceneManager => _sceneManager;
  TTPerformanceMonitor get performanceMonitor => _performanceMonitor;

  Map<String, dynamic> getStats() {
    final syncStats = _syncEngine.getStats();
    final videoStats = _videoOptimizer.getStats();
    final perfStats = _performanceMonitor.history.isNotEmpty
        ? _performanceMonitor.history.last.toJson()
        : <String, dynamic>{};

    return {
      'sync': syncStats as Map<String, dynamic>,
      'video': videoStats as Map<String, dynamic>,
      'performance': perfStats as Map<String, dynamic>,
    };
  }

  @override
  void dispose() {
    _syncEngine.dispose();
    _performanceMonitor.dispose();
    super.dispose();
  }
}

/// 演唱会模式 UI 控制面板
class TTConcertModeControlPanel extends StatefulWidget {
  final TTConcertModeIntegration integration;
  final TTPlaybackTheme theme;

  const TTConcertModeControlPanel({
    Key? key,
    required this.integration,
    required this.theme,
  }) : super(key: key);

  @override
  State<TTConcertModeControlPanel> createState() =>
      _TTConcertModeControlPanelState();
}

class _TTConcertModeControlPanelState extends State<TTConcertModeControlPanel> {
  bool _showDebugInfo = false;
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.integration,
      builder: (context, _) {
        return Material(
          color: Colors.black87,
          child: Column(
            children: [
              // 顶部标签栏
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildTab('座位', 0),
                    _buildTab('同步', 1),
                    _buildTab('性能', 2),
                    _buildTab('调试', 3),
                  ],
                ),
              ),
              const Divider(height: 1),

              // 内容区域
              Expanded(
                child: _buildTabContent(_selectedTab),
              ),

              // 底部状态栏
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[700]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '同步质量: ${(widget.integration.syncEngine.currentState.syncQuality * 100).toStringAsFixed(0)}%',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '性能: ${widget.integration.performanceMonitor.history.isNotEmpty ? widget.integration.performanceMonitor.history.last.performanceGrade : "N/A"}',
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                    ElevatedButton(
                      onPressed: () {
                        setState(() => _showDebugInfo = !_showDebugInfo);
                      },
                      child: Text(_showDebugInfo ? '隐藏调试' : '显示调试'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTab(String label, int index) {
    final isSelected = _selectedTab == index;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: GestureDetector(
        onTap: () => setState(() => _selectedTab = index),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          decoration: BoxDecoration(
            border: Border(
              bottom: BorderSide(
                color: isSelected ? Colors.blue : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Text(
            label,
            style: TextStyle(
              color: isSelected ? Colors.blue : Colors.white70,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTabContent(int tab) {
    return switch (tab) {
      0 => _buildSeatContent(),
      1 => _buildSyncContent(),
      2 => _buildPerformanceContent(),
      3 => _buildDebugContent(),
      _ => const SizedBox(),
    };
  }

  Widget _buildSeatContent() {
    final recommended = widget.integration.getRecommendedSeats();
    return ListView.builder(
      itemCount: recommended.length,
      itemBuilder: (context, index) {
        final seat = recommended[index];
        final isSelected = widget.integration.selectedSeat?.id == seat.id;
        return ListTile(
          selected: isSelected,
          title: Text(seat.id),
          subtitle: Text('${seat.zone} • ¥${seat.price}'),
          trailing: Text('${(seat.acousticScore * 100).toStringAsFixed(0)}/100'),
          onTap: () => widget.integration.selectSeat(seat),
        );
      },
    );
  }

  Widget _buildSyncContent() {
    final state = widget.integration.syncEngine.currentState;
    return Padding(
      padding: const EdgeInsets.all(16),
      child: TTConcertSyncMonitor(
        syncEngine: widget.integration.syncEngine,
        showDebugInfo: _showDebugInfo,
      ),
    );
  }

  Widget _buildPerformanceContent() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: SingleChildScrollView(
        child: TTPerformanceDashboard(
          monitor: widget.integration.performanceMonitor,
        ),
      ),
    );
  }

  Widget _buildDebugContent() {
    final stats = widget.integration.getStats();
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _buildDebugSection('同步统计', stats['sync'] as Map<String, dynamic>? ?? {}),
          const SizedBox(height: 16),
          _buildDebugSection('视频优化', stats['video'] as Map<String, dynamic>? ?? {}),
          const SizedBox(height: 16),
          _buildDebugSection('性能监控', stats['performance'] as Map<String, dynamic>? ?? {}),
        ],
      ),
    );
  }

  Widget _buildDebugSection(String title, Map<String, dynamic> data) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[700]!),
        borderRadius: BorderRadius.circular(4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          ...data.entries.map((e) {
            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(e.key, style: const TextStyle(fontSize: 12)),
                  Text(
                    (e.value ?? 'N/A').toString(),
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      fontFamily: 'monospace',
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        ],
      ),
    );
  }
}
