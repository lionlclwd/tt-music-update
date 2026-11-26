/// 演唱会模式同步引擎优化
///
/// 核心功能：
/// 1. 高精度时间同步（video/audio/lyrics）
/// 2. 自适应同步补偿
/// 3. 网络抖动缓冲
/// 4. 播放状态管理
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

typedef SyncCallback = void Function(TTConcertSyncState state);

/// 同步状态
class TTConcertSyncState {
  final Duration videoTime;
  final Duration audioTime;
  final Duration lyricTime;
  final Duration wallclockTime;
  final double videoPlaybackRate;
  final bool isBuffering;
  final double bufferHealth; // 0-1
  final double networkLatency; // ms
  final int droppedFrames;
  final String syncStatus; // 'synced', 'syncing', 'ahead', 'behind'

  const TTConcertSyncState({
    required this.videoTime,
    required this.audioTime,
    required this.lyricTime,
    required this.wallclockTime,
    required this.videoPlaybackRate,
    required this.isBuffering,
    required this.bufferHealth,
    required this.networkLatency,
    required this.droppedFrames,
    required this.syncStatus,
  });

  /// 计算各流之间的时间差
  Duration get videoAudioDiff => videoTime - audioTime;
  Duration get videoLyricDiff => videoTime - lyricTime;
  Duration get audioLyricDiff => audioTime - lyricTime;

  /// 判断是否同步
  bool get isSynced => syncStatus == 'synced';

  /// 获取同步质量评分 0-1
  double get syncQuality {
    final timingError = (videoAudioDiff.inMilliseconds.abs() / 100).clamp(0.0, 1.0);
    final bufferingPenalty = isBuffering ? 0.5 : 0.0;
    return (1.0 - timingError) * (1.0 - bufferingPenalty);
  }
}

/// 高精度演唱会同步引擎
class TTConcertSyncEngine extends ChangeNotifier {
  // 时钟同步参数
  static const int _clockSyncInterval = 200; // ms
  static const int _maxClockSkew = 5000; // ms，允许的最大时钟偏差
  static const double _syncThreshold = 0.08; // 80ms 同步阈值

  final _syncCallbacks = <SyncCallback>[];
  late Timer _syncTimer;

  Duration _videoTime = Duration.zero;
  Duration _audioTime = Duration.zero;
  Duration _lyricTime = Duration.zero;
  Duration _lastWallclockTime = Duration.zero;
  double _videoPlaybackRate = 1.0;
  bool _isBuffering = false;
  double _bufferHealth = 1.0;
  double _networkLatency = 0.0;
  int _droppedFrames = 0;

  // 同步历史用于趋势分析
  final _timingHistory = <int>[];
  static const int _maxHistorySize = 100;

  // 自适应播放速率调整
  double _playbackRateAdjustment = 1.0;
  static const double _minPlaybackRate = 0.95;
  static const double _maxPlaybackRate = 1.05;
  static const double _rateChangeStep = 0.001;

  TTConcertSyncEngine() {
    _startSyncClock();
  }

  /// 启动同步时钟
  void _startSyncClock() {
    _syncTimer = Timer.periodic(
      Duration(milliseconds: _clockSyncInterval),
      (_) => _performSync(),
    );
  }

  /// 更新视频时间（来自视频播放器）
  void updateVideoTime(Duration time) {
    _videoTime = time;
    _recordTimingHistory();
  }

  /// 更新音频时间（来自音频引擎）
  void updateAudioTime(Duration time) {
    _audioTime = time;
  }

  /// 更新歌词时间
  void updateLyricTime(Duration time) {
    _lyricTime = time;
  }

  /// 更新缓冲状态
  void setBufferingState(bool buffering, double health) {
    _isBuffering = buffering;
    _bufferHealth = health.clamp(0.0, 1.0);
    if (!buffering && _shouldRecoverPlayback()) {
      _resetPlaybackRateAdjustment();
    }
  }

  /// 更新网络延迟
  void setNetworkLatency(double latencyMs) {
    _networkLatency = latencyMs;
  }

  /// 记录丢帧
  void recordDroppedFrame() {
    _droppedFrames++;
  }

  /// 执行同步
  void _performSync() {
    _lastWallclockTime = Duration(
      milliseconds: DateTime.now().millisecondsSinceEpoch,
    );

    // 计算各流之间的时间差（ms）
    final videoAudioDiffMs = (_videoTime - _audioTime).inMilliseconds;
    final videoLyricDiffMs = (_videoTime - _lyricTime).inMilliseconds;

    // 确定同步状态
    final syncStatus = _determineSyncStatus(videoAudioDiffMs);

    // 计算自适应播放速率调整
    if (syncStatus != 'synced' && !_isBuffering) {
      _adjustPlaybackRate(videoAudioDiffMs);
    }

    // 通知所有监听者
    final state = TTConcertSyncState(
      videoTime: _videoTime,
      audioTime: _audioTime,
      lyricTime: _lyricTime,
      wallclockTime: _lastWallclockTime,
      videoPlaybackRate: _videoPlaybackRate * _playbackRateAdjustment,
      isBuffering: _isBuffering,
      bufferHealth: _bufferHealth,
      networkLatency: _networkLatency,
      droppedFrames: _droppedFrames,
      syncStatus: syncStatus,
    );

    notifyListeners();
    _notifySyncCallbacks(state);
  }

  /// 确定同步状态
  String _determineSyncStatus(int diffMs) {
    if (_isBuffering) return 'syncing';
    if (diffMs.abs() <= (_syncThreshold * 1000).toInt()) return 'synced';
    if (diffMs > 0) return 'ahead'; // 视频领先音频
    return 'behind'; // 视频滞后于音频
  }

  /// 自适应调整播放速率
  void _adjustPlaybackRate(int diffMs) {
    final absDiff = diffMs.abs();

    if (absDiff > (_syncThreshold * 1000).toInt()) {
      // 超出同步阈值，需要调整
      if (diffMs > 0) {
        // 视频领先，减速
        _playbackRateAdjustment = (_playbackRateAdjustment - _rateChangeStep)
            .clamp(_minPlaybackRate, _maxPlaybackRate);
      } else {
        // 视频滞后，加速
        _playbackRateAdjustment = (_playbackRateAdjustment + _rateChangeStep)
            .clamp(_minPlaybackRate, _maxPlaybackRate);
      }
    }
  }

  /// 判断是否应该恢复播放速率
  bool _shouldRecoverPlayback() {
    if (_timingHistory.isEmpty) return false;
    final recentAvg = _timingHistory.take(10).fold<double>(
          0,
          (sum, val) => sum + val,
        ) /
        math.min(10, _timingHistory.length);
    return recentAvg.abs() < (_syncThreshold * 1000 * 0.5);
  }

  /// 重置播放速率调整
  void _resetPlaybackRateAdjustment() {
    _playbackRateAdjustment = 1.0;
  }

  /// 记录时间历史用于分析
  void _recordTimingHistory() {
    final diff = (_videoTime - _audioTime).inMilliseconds;
    _timingHistory.add(diff);
    if (_timingHistory.length > _maxHistorySize) {
      _timingHistory.removeAt(0);
    }
  }

  /// 添加同步回调
  void addSyncCallback(SyncCallback callback) {
    _syncCallbacks.add(callback);
  }

  /// 移除同步回调
  void removeSyncCallback(SyncCallback callback) {
    _syncCallbacks.remove(callback);
  }

  void _notifySyncCallbacks(TTConcertSyncState state) {
    for (final callback in _syncCallbacks) {
      callback(state);
    }
  }

  /// 获取当前同步状态
  TTConcertSyncState get currentState => TTConcertSyncState(
        videoTime: _videoTime,
        audioTime: _audioTime,
        lyricTime: _lyricTime,
        wallclockTime: _lastWallclockTime,
        videoPlaybackRate: _videoPlaybackRate * _playbackRateAdjustment,
        isBuffering: _isBuffering,
        bufferHealth: _bufferHealth,
        networkLatency: _networkLatency,
        droppedFrames: _droppedFrames,
        syncStatus: _determineSyncStatus((_videoTime - _audioTime).inMilliseconds),
      );

  /// 获取同步统计信息
  Map<String, dynamic> getStats() {
    if (_timingHistory.isEmpty) {
      return {
        'avgDiff': 0,
        'maxDiff': 0,
        'minDiff': 0,
        'stdDev': 0,
        'syncQuality': 1.0,
      };
    }

    final avg =
        _timingHistory.fold<double>(0, (sum, val) => sum + val.abs()) /
            _timingHistory.length;
    final max = _timingHistory.map((v) => v.abs()).reduce((a, b) => a > b ? a : b);
    final min = _timingHistory.map((v) => v.abs()).reduce((a, b) => a < b ? a : b);

    // 标准差
    final variance = _timingHistory.fold<double>(
          0,
          (sum, val) => sum + math.pow(val - avg, 2),
        ) /
        _timingHistory.length;
    final stdDev = math.sqrt(variance);

    return {
      'avgDiff': avg.toStringAsFixed(2),
      'maxDiff': max,
      'minDiff': min,
      'stdDev': stdDev.toStringAsFixed(2),
      'syncQuality': currentState.syncQuality.toStringAsFixed(3),
      'playbackRateAdjustment': _playbackRateAdjustment.toStringAsFixed(4),
    };
  }

  @override
  void dispose() {
    _syncTimer.cancel();
    super.dispose();
  }
}

/// 同步监控组件
class TTConcertSyncMonitor extends StatefulWidget {
  final TTConcertSyncEngine syncEngine;
  final bool showDebugInfo;

  const TTConcertSyncMonitor({
    Key? key,
    required this.syncEngine,
    this.showDebugInfo = false,
  }) : super(key: key);

  @override
  State<TTConcertSyncMonitor> createState() => _TTConcertSyncMonitorState();
}

class _TTConcertSyncMonitorState extends State<TTConcertSyncMonitor> {
  late TTConcertSyncState _syncState;

  @override
  void initState() {
    super.initState();
    _syncState = widget.syncEngine.currentState;
    widget.syncEngine.addSyncCallback(_onSyncUpdate);
    widget.syncEngine.addListener(_onEngineUpdate);
  }

  void _onSyncUpdate(TTConcertSyncState state) {
    setState(() => _syncState = state);
  }

  void _onEngineUpdate() {
    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final quality = _syncState.syncQuality;
    final statusColor = switch (_syncState.syncStatus) {
      'synced' => Colors.green,
      'syncing' => Colors.orange,
      'ahead' => Colors.blue,
      'behind' => Colors.red,
      _ => Colors.grey,
    };

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.black87,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: statusColor, width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // 状态指示
          Row(
            children: [
              Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: statusColor,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _syncState.syncStatus.toUpperCase(),
                style: TextStyle(
                  color: statusColor,
                  fontWeight: FontWeight.bold,
                  fontSize: 12,
                ),
              ),
              const Spacer(),
              Text(
                '质量: ${(quality * 100).toStringAsFixed(0)}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),

          // 时间同步信息
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              _buildTimeDisplay('视频', _syncState.videoTime),
              _buildTimeDisplay('音频', _syncState.audioTime),
              _buildTimeDisplay('歌词', _syncState.lyricTime),
            ],
          ),
          const SizedBox(height: 8),

          // 同步质量进度条
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: quality,
              backgroundColor: Colors.grey[800],
              valueColor: AlwaysStoppedAnimation<Color>(
                quality > 0.8 ? Colors.green : quality > 0.5 ? Colors.orange : Colors.red,
              ),
              minHeight: 4,
            ),
          ),

          if (widget.showDebugInfo) ...[
            const SizedBox(height: 8),
            const Divider(color: Colors.grey, height: 1),
            const SizedBox(height: 8),
            _buildDebugInfo(),
          ],
        ],
      ),
    );
  }

  Widget _buildTimeDisplay(String label, Duration time) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: const TextStyle(color: Colors.grey, fontSize: 10),
        ),
        Text(
          _formatDuration(time),
          style: const TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
            fontSize: 12,
            fontFamily: 'monospace',
          ),
        ),
      ],
    );
  }

  Widget _buildDebugInfo() {
    final stats = widget.syncEngine.getStats();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _buildStatRow('平均差异', '${stats['avgDiff']} ms'),
        _buildStatRow('最大差异', '${stats['maxDiff']} ms'),
        _buildStatRow('标准差', '${stats['stdDev']} ms'),
        _buildStatRow('播放速率', '${stats['playbackRateAdjustment']}×'),
        _buildStatRow('缓冲健康度', '${(_syncState.bufferHealth * 100).toStringAsFixed(0)}%'),
        _buildStatRow('丢帧数', '${_syncState.droppedFrames}'),
        _buildStatRow('网络延迟', '${_syncState.networkLatency.toStringAsFixed(0)} ms'),
      ],
    );
  }

  Widget _buildStatRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label, style: const TextStyle(color: Colors.grey, fontSize: 10)),
          Text(value, style: const TextStyle(color: Colors.white70, fontSize: 10)),
        ],
      ),
    );
  }

  String _formatDuration(Duration d) {
    final minutes = d.inMinutes;
    final seconds = d.inSeconds % 60;
    final milliseconds = d.inMilliseconds % 1000;
    return '$minutes:${seconds.toString().padLeft(2, '0')}.${(milliseconds ~/ 10).toString().padLeft(2, '0')}';
  }

  @override
  void dispose() {
    widget.syncEngine.removeSyncCallback(_onSyncUpdate);
    widget.syncEngine.removeListener(_onEngineUpdate);
    super.dispose();
  }
}
