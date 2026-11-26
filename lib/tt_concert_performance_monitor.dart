/// 演唱会模式性能监控系统
///
/// 功能：
/// 1. 实时性能指标收集
/// 2. 性能分析和诊断
/// 3. 资源使用情况追踪
/// 4. 性能告警系统
import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// 性能指标数据
class TTPerformanceMetrics {
  final DateTime timestamp;
  final double cpuUsage; // 0-100
  final double memoryUsage; // MB
  final double memoryUsagePercent; // 0-100
  final int frameRate; // fps
  final double frameTime; // ms
  final int droppedFrames;
  final double gpuUsage; // 0-100（如果可用）
  final int networkBufferSize; // 字节
  final double networkBandwidth; // Mbps

  const TTPerformanceMetrics({
    required this.timestamp,
    required this.cpuUsage,
    required this.memoryUsage,
    required this.memoryUsagePercent,
    required this.frameRate,
    required this.frameTime,
    required this.droppedFrames,
    required this.gpuUsage,
    required this.networkBufferSize,
    required this.networkBandwidth,
  });

  /// 性能评级 'excellent', 'good', 'fair', 'poor'
  String get performanceGrade {
    final score = (frameRate / 60) * 0.4 +
        (1 - cpuUsage / 100) * 0.3 +
        (1 - memoryUsagePercent / 100) * 0.3;

    if (score >= 0.85) return 'excellent';
    if (score >= 0.70) return 'good';
    if (score >= 0.50) return 'fair';
    return 'poor';
  }

  Map<String, dynamic> toJson() => {
        'timestamp': timestamp.toIso8601String(),
        'cpu': cpuUsage.toStringAsFixed(1),
        'memory': memoryUsage.toStringAsFixed(0),
        'frameRate': frameRate,
        'frameTime': frameTime.toStringAsFixed(2),
        'droppedFrames': droppedFrames,
        'gpu': gpuUsage.toStringAsFixed(1),
        'networkBuffer': networkBufferSize,
        'networkBandwidth': networkBandwidth.toStringAsFixed(1),
        'grade': performanceGrade,
      };
}

/// 性能监控引擎
class TTPerformanceMonitor extends ChangeNotifier {
  final int sampleInterval; // ms
  final int maxHistorySize;

  late Timer _monitorTimer;
  final _metricsHistory = <TTPerformanceMetrics>[];
  final _performanceAlerts = <String>[];

  // 阈值设置
  static const double _cpuThreshold = 85.0;
  static const double _memoryThreshold = 80.0;
  static const int _fpsThreshold = 30;
  static const double _frameTimeThreshold = 33.0; // ms

  TTPerformanceMonitor({
    this.sampleInterval = 1000,
    this.maxHistorySize = 300, // 5分钟的数据（1秒采样间隔）
  }) {
    _startMonitoring();
  }

  /// 启动监控
  void _startMonitoring() {
    _monitorTimer = Timer.periodic(
      Duration(milliseconds: sampleInterval),
      (_) => _collectMetrics(),
    );
  }

  /// 收集性能指标
  Future<void> _collectMetrics() async {
    try {
      final cpuUsage = await _getCpuUsage();
      final memoryMetrics = await _getMemoryUsage();
      final frameRate = await _getFrameRate();
      final networkMetrics = await _getNetworkMetrics();

      final metrics = TTPerformanceMetrics(
        timestamp: DateTime.now(),
        cpuUsage: cpuUsage,
        memoryUsage: memoryMetrics['usage'] as double,
        memoryUsagePercent: memoryMetrics['percent'] as double,
        frameRate: frameRate,
        frameTime: 1000.0 / frameRate,
        droppedFrames: 0,
        gpuUsage: 0,
        networkBufferSize: networkMetrics['bufferSize'] as int,
        networkBandwidth: networkMetrics['bandwidth'] as double,
      );

      _metricsHistory.add(metrics);
      if (_metricsHistory.length > maxHistorySize) {
        _metricsHistory.removeAt(0);
      }

      _checkPerformanceAlerts(metrics);
      notifyListeners();
    } catch (e) {
      if (kDebugMode) print('性能监控错误: $e');
    }
  }

  /// 获取 CPU 使用率
  Future<double> _getCpuUsage() async {
    // 实现平台特定的 CPU 检测
    if (Platform.isAndroid) {
      // 通过 /proc/stat 获取 CPU 使用率
      try {
        final file = File('/proc/stat');
        final lines = await file.readAsLines();
        // 简化版本，实际需要更复杂的计算
        return 45.0; // 占位符
      } catch (_) {
        return 50.0;
      }
    } else if (Platform.isIOS || Platform.isMacOS || Platform.isWindows) {
      // 返回估计值
      return 45.0;
    }
    return 50.0;
  }

  /// 获取内存使用情况
  Future<Map<String, dynamic>> _getMemoryUsage() async {
    // 在实际应用中可以使用 dart:io 或 platform channel
    final info = await ProcessInfo.maxRss;
    final totalMemory = 4096.0; // MB（估计值）
    final usedMemory = info / 1024.0; // 转换为 MB
    final percent = (usedMemory / totalMemory) * 100;

    return {
      'usage': usedMemory,
      'percent': percent,
      'total': totalMemory,
    };
  }

  /// 获取帧率（需要集成到渲染引擎）
  Future<int> _getFrameRate() async {
    // 返回当前帧率（需要从引擎获取）
    return 60;
  }

  /// 获取网络指标
  Future<Map<String, dynamic>> _getNetworkMetrics() async {
    return {
      'bufferSize': 1024 * 1024, // 1MB
      'bandwidth': 5.0, // Mbps
    };
  }

  /// 检查性能告警
  void _checkPerformanceAlerts(TTPerformanceMetrics metrics) {
    _performanceAlerts.clear();

    if (metrics.cpuUsage > _cpuThreshold) {
      _performanceAlerts.add('CPU 使用率过高: ${metrics.cpuUsage.toStringAsFixed(1)}%');
    }

    if (metrics.memoryUsagePercent > _memoryThreshold) {
      _performanceAlerts.add('内存使用率过高: ${metrics.memoryUsagePercent.toStringAsFixed(1)}%');
    }

    if (metrics.frameRate < _fpsThreshold) {
      _performanceAlerts.add('帧率过低: ${metrics.frameRate} FPS');
    }

    if (metrics.frameTime > _frameTimeThreshold) {
      _performanceAlerts.add('帧时间过长: ${metrics.frameTime.toStringAsFixed(2)} ms');
    }
  }

  /// 获取平均性能指标
  TTPerformanceMetrics? getAverageMetrics() {
    if (_metricsHistory.isEmpty) return null;

    final avgCpu = _metricsHistory.map((m) => m.cpuUsage).reduce((a, b) => a + b) / _metricsHistory.length;
    final avgMemory =
        _metricsHistory.map((m) => m.memoryUsage).reduce((a, b) => a + b) / _metricsHistory.length;
    final avgMemoryPercent =
        _metricsHistory.map((m) => m.memoryUsagePercent).reduce((a, b) => a + b) / _metricsHistory.length;
    final avgFrameRate =
        _metricsHistory.map((m) => m.frameRate).reduce((a, b) => a + b) ~/ _metricsHistory.length;

    return TTPerformanceMetrics(
      timestamp: DateTime.now(),
      cpuUsage: avgCpu,
      memoryUsage: avgMemory,
      memoryUsagePercent: avgMemoryPercent,
      frameRate: avgFrameRate,
      frameTime: 1000.0 / avgFrameRate,
      droppedFrames: _metricsHistory.map((m) => m.droppedFrames).reduce((a, b) => a + b),
      gpuUsage: 0,
      networkBufferSize: 0,
      networkBandwidth: 0,
    );
  }

  /// 获取性能趋势
  Map<String, List<double>> getPerformanceTrend() {
    return {
      'cpu': _metricsHistory.map((m) => m.cpuUsage).toList(),
      'memory': _metricsHistory.map((m) => m.memoryUsagePercent).toList(),
      'frameRate': _metricsHistory.map((m) => m.frameRate.toDouble()).toList(),
      'frameTime': _metricsHistory.map((m) => m.frameTime).toList(),
    };
  }

  List<TTPerformanceMetrics> get history => _metricsHistory;
  List<String> get alerts => _performanceAlerts;

  @override
  void dispose() {
    _monitorTimer.cancel();
    super.dispose();
  }
}

/// 性能监控仪表板
class TTPerformanceDashboard extends StatefulWidget {
  final TTPerformanceMonitor monitor;

  const TTPerformanceDashboard({
    Key? key,
    required this.monitor,
  }) : super(key: key);

  @override
  State<TTPerformanceDashboard> createState() => _TTPerformanceDashboardState();
}

class _TTPerformanceDashboardState extends State<TTPerformanceDashboard> {
  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.monitor,
      builder: (context, _) {
        final currentMetrics = widget.monitor.history.isNotEmpty
            ? widget.monitor.history.last
            : null;
        final avgMetrics = widget.monitor.getAverageMetrics();

        return Scaffold(
          appBar: AppBar(
            title: const Text('性能监控'),
          ),
          body: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // 性能评级
                if (currentMetrics != null) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('当前性能', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              _buildGradeIndicator(currentMetrics.performanceGrade),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${currentMetrics.frameRate} FPS',
                                    style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                                  ),
                                  Text(
                                    '${currentMetrics.frameTime.toStringAsFixed(1)} ms/frame',
                                    style: const TextStyle(fontSize: 12, color: Colors.grey),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                ],

                // 实时指标
                if (currentMetrics != null) ...[
                  const Text('实时指标', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildMetricRow('CPU 使用率', '${currentMetrics.cpuUsage.toStringAsFixed(1)}%',
                      currentMetrics.cpuUsage / 100),
                  _buildMetricRow(
                    '内存使用率',
                    '${currentMetrics.memoryUsage.toStringAsFixed(0)} MB (${currentMetrics.memoryUsagePercent.toStringAsFixed(1)}%)',
                    currentMetrics.memoryUsagePercent / 100,
                  ),
                  _buildMetricRow('帧时间', '${currentMetrics.frameTime.toStringAsFixed(2)} ms',
                      (currentMetrics.frameTime / 33).clamp(0, 1)),
                  const SizedBox(height: 16),
                ],

                // 平均指标
                if (avgMetrics != null) ...[
                  const Text('平均指标', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 12),
                  _buildMetricRow('平均 CPU', '${avgMetrics.cpuUsage.toStringAsFixed(1)}%',
                      avgMetrics.cpuUsage / 100),
                  _buildMetricRow('平均内存', '${avgMetrics.memoryUsage.toStringAsFixed(0)} MB',
                      avgMetrics.memoryUsagePercent / 100),
                  _buildMetricRow('平均帧率', '${avgMetrics.frameRate} FPS', avgMetrics.frameRate / 60),
                  const SizedBox(height: 16),
                ],

                // 告警
                if (widget.monitor.alerts.isNotEmpty) ...[
                  const Text('⚠️ 性能告警', style: TextStyle(fontSize: 14, fontWeight: FontWeight.bold, color: Colors.orange)),
                  const SizedBox(height: 12),
                  ...widget.monitor.alerts.map((alert) => Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 8),
                        decoration: BoxDecoration(
                          color: Colors.orange[50],
                          borderRadius: BorderRadius.circular(4),
                          border: Border.all(color: Colors.orange),
                        ),
                        child: Text(
                          alert,
                          style: TextStyle(color: Colors.orange[900], fontSize: 12),
                        ),
                      )),
                ],
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGradeIndicator(String grade) {
    final color = switch (grade) {
      'excellent' => Colors.green,
      'good' => Colors.lightGreen,
      'fair' => Colors.yellow[700],
      'poor' => Colors.red,
      _ => Colors.grey,
    };

    final label = switch (grade) {
      'excellent' => '优秀',
      'good' => '良好',
      'fair' => '一般',
      'poor' => '不佳',
      _ => '未知',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(4),
      ),
      child: Text(
        label,
        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
      ),
    );
  }

  Widget _buildMetricRow(String label, String value, double normalized) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(label, style: const TextStyle(fontSize: 12)),
              Text(value, style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold)),
            ],
          ),
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(2),
            child: LinearProgressIndicator(
              value: normalized.clamp(0, 1),
              minHeight: 4,
              backgroundColor: Colors.grey[300],
              valueColor: AlwaysStoppedAnimation<Color>(
                normalized > 0.8 ? Colors.red : normalized > 0.6 ? Colors.orange : Colors.green,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
