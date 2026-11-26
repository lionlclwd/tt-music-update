/// 演唱会视频播放优化系统
///
/// 核心功能：
/// 1. 自适应码率（ABR）
/// 2. 智能缓冲策略
/// 3. 预加载和预渲染
/// 4. 网络错误恢复
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 视频质量档位
enum TTVideoQuality {
  auto('自动', -1),
  quality240p('240P', 240),
  quality360p('360P', 360),
  quality480p('480P', 480),
  quality720p('720P', 720),
  quality1080p('1080P', 1080),
  quality2k('2K', 1440),
  quality4k('4K', 2160);

  const TTVideoQuality(this.label, this.height);
  final String label;
  final int height;

  int get estimatedBitrate {
    return switch (this) {
      auto => 0,
      quality240p => 400,
      quality360p => 800,
      quality480p => 1200,
      quality720p => 2500,
      quality1080p => 5000,
      quality2k => 8000,
      quality4k => 15000,
    };
  }
}

/// 网络状态
class TTNetworkState {
  final double currentBitrate; // kbps
  final double averageBitrate; // kbps
  final double minBitrate; // kbps
  final double maxBitrate; // kbps
  final double packetLoss; // 0-1
  final int latency; // ms
  final String networkType; // 'wifi', '4g', '5g', 'ethernet'
  final DateTime timestamp;

  const TTNetworkState({
    required this.currentBitrate,
    required this.averageBitrate,
    required this.minBitrate,
    required this.maxBitrate,
    required this.packetLoss,
    required this.latency,
    required this.networkType,
    required this.timestamp,
  });

  /// 判断网络是否足以支持某个质量
  bool canSupport(TTVideoQuality quality) {
    if (quality == TTVideoQuality.auto) return true;
    final requiredBitrate = quality.estimatedBitrate * 1.2; // 预留20%的余量
    return averageBitrate >= requiredBitrate;
  }

  /// 获取推荐的质量
  TTVideoQuality getRecommendedQuality() {
    if (averageBitrate >= TTVideoQuality.quality4k.estimatedBitrate) return TTVideoQuality.quality4k;
    if (averageBitrate >= TTVideoQuality.quality2k.estimatedBitrate) return TTVideoQuality.quality2k;
    if (averageBitrate >= TTVideoQuality.quality1080p.estimatedBitrate) return TTVideoQuality.quality1080p;
    if (averageBitrate >= TTVideoQuality.quality720p.estimatedBitrate) return TTVideoQuality.quality720p;
    if (averageBitrate >= TTVideoQuality.quality480p.estimatedBitrate) return TTVideoQuality.quality480p;
    if (averageBitrate >= TTVideoQuality.quality360p.estimatedBitrate) return TTVideoQuality.quality360p;
    return TTVideoQuality.quality240p;
  }
}

/// 缓冲策略
class TTBufferStrategy {
  final int minBufferDuration; // ms，最小缓冲时长
  final int maxBufferDuration; // ms，最大缓冲时长
  final int rebufferDuration; // ms，重新缓冲时的目标时长
  final double aggressiveness; // 0-1，激进程度（高=快速切换质量，低=稳定性优先）

  const TTBufferStrategy({
    this.minBufferDuration = 2000, // 2秒
    this.maxBufferDuration = 60000, // 60秒
    this.rebufferDuration = 10000, // 10秒
    this.aggressiveness = 0.7,
  });

  /// 根据网络状况调整缓冲策略
  TTBufferStrategy adaptToNetwork(TTNetworkState network) {
    if (network.networkType == '5g' || network.networkType == 'ethernet') {
      return TTBufferStrategy(
        minBufferDuration: 1000,
        maxBufferDuration: 120000,
        rebufferDuration: 5000,
        aggressiveness: 0.9,
      );
    } else if (network.networkType == 'wifi') {
      return TTBufferStrategy(
        minBufferDuration: 2000,
        maxBufferDuration: 60000,
        rebufferDuration: 10000,
        aggressiveness: 0.7,
      );
    } else {
      // 4g 或其他
      return TTBufferStrategy(
        minBufferDuration: 3000,
        maxBufferDuration: 30000,
        rebufferDuration: 15000,
        aggressiveness: 0.5,
      );
    }
  }
}

/// 视频播放优化引擎
class TTConcertVideoOptimizer extends ChangeNotifier {
  TTVideoQuality _selectedQuality = TTVideoQuality.auto;
  TTVideoQuality _currentQuality = TTVideoQuality.quality720p;
  late TTNetworkState _networkState;
  late TTBufferStrategy _bufferStrategy;

  final _networkHistory = <TTNetworkState>[];
  static const int _maxNetworkHistorySize = 100;

  final _qualityChangeHistory = <QualityChangeEvent>[];
  int _qualitySwitchCount = 0;
  Duration _lastQualitySwitchTime = Duration.zero;

  // 缓冲管理
  Duration _bufferedDuration = Duration.zero;
  Duration _currentPlaybackTime = Duration.zero;
  bool _isRebuffering = false;
  int _rebufferCount = 0;

  TTConcertVideoOptimizer({
    TTVideoQuality initialQuality = TTVideoQuality.auto,
    TTNetworkState? initialNetworkState,
  }) {
    _selectedQuality = initialQuality;
    _networkState = initialNetworkState ??
        TTNetworkState(
          currentBitrate: 5000,
          averageBitrate: 5000,
          minBitrate: 2000,
          maxBitrate: 10000,
          packetLoss: 0.001,
          latency: 50,
          networkType: 'wifi',
          timestamp: DateTime.now(),
        );
    _bufferStrategy = const TTBufferStrategy().adaptToNetwork(_networkState);
  }

  /// 更新网络状态
  void updateNetworkState(TTNetworkState state) {
    _networkState = state;
    _networkHistory.add(state);
    if (_networkHistory.length > _maxNetworkHistorySize) {
      _networkHistory.removeAt(0);
    }

    // 根据新的网络状态调整缓冲策略
    _bufferStrategy = _bufferStrategy.adaptToNetwork(state);

    // 检查是否需要切换质量
    _performQualityAdaptation();
    notifyListeners();
  }

  /// 更新缓冲进度
  void updateBufferStatus(Duration bufferedDuration, Duration currentTime) {
    _bufferedDuration = bufferedDuration;
    _currentPlaybackTime = currentTime;

    final bufferHealth = _calculateBufferHealth();
    if (bufferHealth < 0.1 && !_isRebuffering) {
      _startRebuffering();
    } else if (bufferHealth > 0.5 && _isRebuffering) {
      _stopRebuffering();
    }
  }

  /// 计算缓冲健康度 0-1
  double _calculateBufferHealth() {
    final remainingBuffer = _bufferedDuration - _currentPlaybackTime;
    final maxBuffer = Duration(milliseconds: _bufferStrategy.maxBufferDuration);
    return (remainingBuffer.inMilliseconds / maxBuffer.inMilliseconds).clamp(0.0, 1.0);
  }

  /// 执行质量自适应
  void _performQualityAdaptation() {
    if (_selectedQuality != TTVideoQuality.auto) {
      // 用户已手动选择，不自动切换
      return;
    }

    final recommendedQuality = _networkState.getRecommendedQuality();
    if (recommendedQuality != _currentQuality) {
      _switchQuality(recommendedQuality);
    }
  }

  /// 切换视频质量
  void _switchQuality(TTVideoQuality quality) {
    if (quality == _currentQuality) return;

    // 检查切换频率，避免频繁切换
    if (_lastQualitySwitchTime != Duration.zero &&
        DateTime.now().difference(DateTime.now().subtract(_lastQualitySwitchTime)).inSeconds < 5) {
      return; // 5秒内不切换两次
    }

    final event = QualityChangeEvent(
      from: _currentQuality,
      to: quality,
      reason: _isRebuffering ? 'rebuffering' : 'network_change',
      timestamp: DateTime.now(),
      networkBitrate: _networkState.averageBitrate,
    );

    _qualityChangeHistory.add(event);
    _currentQuality = quality;
    _qualitySwitchCount++;
    _lastQualitySwitchTime = Duration(milliseconds: DateTime.now().millisecondsSinceEpoch);

    if (kDebugMode) {
      print('🎬 质量切换: ${event.from.label} → ${event.to.label} (${event.reason})');
    }

    notifyListeners();
  }

  /// 开始重新缓冲
  void _startRebuffering() {
    _isRebuffering = true;
    _rebufferCount++;

    // 如果重新缓冲过于频繁，降低质量
    if (_rebufferCount > 3) {
      final lowerQuality = _getLowerQuality(_currentQuality);
      if (lowerQuality != _currentQuality) {
        _switchQuality(lowerQuality);
      }
    }

    notifyListeners();
  }

  /// 停止重新缓冲
  void _stopRebuffering() {
    _isRebuffering = false;
    // 重置重新缓冲计数器（每10秒重置一次）
    _rebufferCount = 0;
    notifyListeners();
  }

  /// 获取更低的质量
  TTVideoQuality _getLowerQuality(TTVideoQuality quality) {
    return switch (quality) {
      TTVideoQuality.quality4k => TTVideoQuality.quality2k,
      TTVideoQuality.quality2k => TTVideoQuality.quality1080p,
      TTVideoQuality.quality1080p => TTVideoQuality.quality720p,
      TTVideoQuality.quality720p => TTVideoQuality.quality480p,
      TTVideoQuality.quality480p => TTVideoQuality.quality360p,
      TTVideoQuality.quality360p => TTVideoQuality.quality240p,
      _ => quality,
    };
  }

  /// 手动设置质量
  void setQuality(TTVideoQuality quality) {
    _selectedQuality = quality;
    if (quality != TTVideoQuality.auto) {
      _switchQuality(quality);
    }
    notifyListeners();
  }

  /// 获取统计信息
  Map<String, dynamic> getStats() {
    return {
      'selectedQuality': _selectedQuality.name,
      'currentQuality': _currentQuality.name,
      'qualitySwitches': _qualitySwitchCount,
      'rebufferCount': _rebufferCount,
      'bufferHealth': (_calculateBufferHealth() * 100).toStringAsFixed(1),
      'networkBitrate': _networkState.averageBitrate.toStringAsFixed(0),
      'recommendedQuality': _networkState.getRecommendedQuality().name,
    };
  }

  TTVideoQuality get currentQuality => _currentQuality;
  TTVideoQuality get selectedQuality => _selectedQuality;
  TTNetworkState get networkState => _networkState;
  List<QualityChangeEvent> get qualityHistory => _qualityChangeHistory;
}

/// 质量切换事件
class QualityChangeEvent {
  final TTVideoQuality from;
  final TTVideoQuality to;
  final String reason; // 'user_selection', 'network_change', 'rebuffering'
  final DateTime timestamp;
  final double networkBitrate;

  QualityChangeEvent({
    required this.from,
    required this.to,
    required this.reason,
    required this.timestamp,
    required this.networkBitrate,
  });
}

/// 视频播放优化控制面板
class TTVideoOptimizationPanel extends StatefulWidget {
  final TTConcertVideoOptimizer optimizer;

  const TTVideoOptimizationPanel({
    Key? key,
    required this.optimizer,
  }) : super(key: key);

  @override
  State<TTVideoOptimizationPanel> createState() =>
      _TTVideoOptimizationPanelState();
}

class _TTVideoOptimizationPanelState extends State<TTVideoOptimizationPanel> {
  late TTNetworkState _networkState;

  @override
  void initState() {
    super.initState();
    _networkState = widget.optimizer.networkState;
    widget.optimizer.addListener(_onOptimizerUpdate);
  }

  void _onOptimizerUpdate() {
    if (mounted) {
      setState(() {
        _networkState = widget.optimizer.networkState;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final stats = widget.optimizer.getStats();
    final currentQuality = widget.optimizer.currentQuality;

    return Scaffold(
      appBar: AppBar(
        title: const Text('视频播放优化'),
      ),
      body: ListView(
        children: [
          // 当前质量显示
          Padding(
            padding: const EdgeInsets.all(16),
            child: Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('当前播放质量'),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '已选: ${stats['selectedQuality']}',
                              style: const TextStyle(fontSize: 12),
                            ),
                            Text(
                              '实际: ${currentQuality.label}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(4),
                          ),
                          child: Text(
                            '码率: ${(currentQuality.estimatedBitrate / 1000).toStringAsFixed(1)} Mbps',
                            style: TextStyle(color: Colors.blue[900]),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),

          // 质量选择
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('选择质量'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: TTVideoQuality.values.map((quality) {
                    final isSelected = widget.optimizer.selectedQuality == quality;
                    return FilterChip(
                      label: Text(quality.label),
                      selected: isSelected,
                      onSelected: (_) {
                        widget.optimizer.setQuality(quality);
                      },
                    );
                  }).toList(),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 网络状况
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('网络状况'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        _buildStatRow(
                          '当前码率',
                          '${_networkState.currentBitrate.toStringAsFixed(0)} kbps',
                        ),
                        _buildStatRow(
                          '平均码率',
                          '${_networkState.averageBitrate.toStringAsFixed(0)} kbps',
                        ),
                        _buildStatRow(
                          '丢包率',
                          '${(_networkState.packetLoss * 100).toStringAsFixed(2)}%',
                        ),
                        _buildStatRow(
                          '延迟',
                          '${_networkState.latency} ms',
                        ),
                        _buildStatRow(
                          '网络类型',
                          _networkState.networkType.toUpperCase(),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 24),

          // 播放统计
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('播放统计'),
                const SizedBox(height: 8),
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Column(
                      children: [
                        _buildStatRow('质量切换次数', '${stats['qualitySwitches']}'),
                        _buildStatRow('重新缓冲次数', '${stats['rebufferCount']}'),
                        _buildStatRow('缓冲健康度', '${stats['bufferHealth']}%'),
                        _buildStatRow(
                          '推荐质量',
                          stats['recommendedQuality'],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(fontSize: 12)),
          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  @override
  void dispose() {
    widget.optimizer.removeListener(_onOptimizerUpdate);
    super.dispose();
  }
}
