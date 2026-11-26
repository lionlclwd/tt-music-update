import 'package:flutter/material.dart';
import 'tt_concert_acoustics.dart';

/// 演唱会分区听感对比工具
///
/// 用于实时对比近、中、远三个代表性席位的声学特征
class TTConcertZoneComparison extends StatelessWidget {
  const TTConcertZoneComparison({super.key});

  @override
  Widget build(BuildContext context) {
    // 三个代表性席位：
    // 近席：内场第2排中央 (7m)
    // 中席：2层看台中部 (45m)
    // 远席：5层看台后排 (110m)
    final zones = [
      _ZoneProfile(
        name: '近席 - 内场第2排',
        distance: 7,
        pan: 0.0,
        height: 2,
        side: 0.0,
        description: '高清晰度 · 精确定位 · 干声主导',
      ),
      _ZoneProfile(
        name: '中席 - 2层看台',
        distance: 45,
        pan: 0.15,
        height: 18,
        side: 0.0,
        description: '平衡感 · 适度空间 · 干湿均衡',
      ),
      _ZoneProfile(
        name: '远席 - 5层后排',
        distance: 110,
        pan: 0.25,
        height: 42,
        side: 0.0,
        description: '空间感 · 环绕包围 · 混响丰富',
      ),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          '演唱会分区听感对比',
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 16),
        for (final zone in zones) ...[
          _ZoneCard(zone: zone),
          const SizedBox(height: 12),
        ],
        const SizedBox(height: 8),
        const Text(
          '💡 提示：戴上耳机可以更清晰地体验各分区的听感差异',
          style: TextStyle(fontSize: 12),
        ),
      ],
    );
  }
}

class _ZoneProfile {
  const _ZoneProfile({
    required this.name,
    required this.distance,
    required this.pan,
    required this.height,
    required this.side,
    required this.description,
  });

  final String name;
  final double distance, pan, height, side;
  final String description;

  TTConcertAcoustics get acoustics => TTConcertAcoustics.fromPose([
        distance,
        pan,
        height,
        side,
      ])!;
}

class _ZoneCard extends StatelessWidget {
  const _ZoneCard({required this.zone});

  final _ZoneProfile zone;

  @override
  Widget build(BuildContext context) {
    final far = (zone.distance / 152).clamp(0.0, 1.0);

    // 计算声学参数用于可视化
    final directSound = (85 - far * 45).round(); // 直达声比例 85% -> 40%
    final reverbSound = (15 + far * 45).round(); // 混响比例 15% -> 60%
    final clarity = (95 - far * 50).round(); // 清晰度 95% -> 45%
    final spaciousness = (15 + far * 55).round(); // 空间感 15% -> 70%

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    zone.name,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Text(
                  '${zone.distance.round()}m',
                  style: TextStyle(
                    fontSize: 14,
                    color: Theme.of(context).colorScheme.secondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              zone.description,
              style: const TextStyle(fontSize: 13),
            ),
            const SizedBox(height: 12),
            _ParameterBar(
              label: '直达声',
              value: directSound,
              color: Colors.blue,
            ),
            const SizedBox(height: 6),
            _ParameterBar(
              label: '混响',
              value: reverbSound,
              color: Colors.purple,
            ),
            const SizedBox(height: 6),
            _ParameterBar(
              label: '清晰度',
              value: clarity,
              color: Colors.green,
            ),
            const SizedBox(height: 6),
            _ParameterBar(
              label: '空间感',
              value: spaciousness,
              color: Colors.orange,
            ),
          ],
        ),
      ),
    );
  }
}

class _ParameterBar extends StatelessWidget {
  const _ParameterBar({
    required this.label,
    required this.value,
    required this.color,
  });

  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        SizedBox(
          width: 60,
          child: Text(
            label,
            style: const TextStyle(fontSize: 12),
          ),
        ),
        Expanded(
          child: Stack(
            children: [
              Container(
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
              FractionallySizedBox(
                widthFactor: value / 100,
                child: Container(
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: 8),
        SizedBox(
          width: 35,
          child: Text(
            '$value%',
            style: const TextStyle(fontSize: 12),
            textAlign: TextAlign.right,
          ),
        ),
      ],
    );
  }
}
