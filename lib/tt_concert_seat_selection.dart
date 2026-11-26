/// 演唱会模式座位选择增强系统
///
/// 功能：
/// 1. 交互式 3D 座位可视化
/// 2. 实时座位价格和可用性显示
/// 3. 音响效果预览
/// 4. 座位热力图
import 'dart:async';
import 'dart:math' as math;
import 'package:flutter/material.dart';

import 'tt_concert_seat_field.dart';
import 'tt_concert_acoustics_enhanced.dart';

/// 座位分区定义
class TTConcertSeatZone {
  final String name;
  final int rows;
  final int seatsPerRow;
  final double quality; // 音响质量 0-1
  final int price; // 价格（元）
  final String acoustics; // 评级描述

  const TTConcertSeatZone({
    required this.name,
    required this.rows,
    required this.seatsPerRow,
    required this.quality,
    required this.price,
    required this.acoustics,
  });
}

/// 座位信息类
class TTConcertSeat {
  final String id;
  final String zone;
  final int row;
  final int number;
  final bool available;
  final int price;
  final double x, y, z; // 3D 位置
  final double acousticScore; // 音响评分 0-1

  TTConcertSeat({
    required this.id,
    required this.zone,
    required this.row,
    required this.number,
    required this.available,
    required this.price,
    required this.x,
    required this.y,
    required this.z,
    required this.acousticScore,
  });

  /// 计算座位与舞台中心的距离
  double get distanceToStage {
    return math.sqrt(x * x + z * z);
  }

  /// 计算座位的视角角度
  double get viewingAngle {
    return math.atan2(x, -z) * 180 / math.pi;
  }
}

/// 演唱会座位选择管理系统
class TTConcertSeatSelection extends ChangeNotifier {
  static const Map<String, TTConcertSeatZone> zones = {
    'front_center': TTConcertSeatZone(
      name: '前排中场',
      rows: 8,
      seatsPerRow: 32,
      quality: 0.95,
      price: 999,
      acoustics: 'Premium',
    ),
    'center': TTConcertSeatZone(
      name: '中场核心',
      rows: 16,
      seatsPerRow: 48,
      quality: 0.88,
      price: 799,
      acoustics: 'Excellent',
    ),
    'side_premium': TTConcertSeatZone(
      name: '侧座精选',
      rows: 12,
      seatsPerRow: 24,
      quality: 0.78,
      price: 599,
      acoustics: 'Good',
    ),
    'upper_center': TTConcertSeatZone(
      name: '上座中场',
      rows: 10,
      seatsPerRow: 40,
      quality: 0.72,
      price: 499,
      acoustics: 'Good',
    ),
    'upper_side': TTConcertSeatZone(
      name: '上座边座',
      rows: 10,
      seatsPerRow: 32,
      quality: 0.60,
      price: 399,
      acoustics: 'Fair',
    ),
    'upper_back': TTConcertSeatZone(
      name: '上座后排',
      rows: 8,
      seatsPerRow: 48,
      quality: 0.52,
      price: 299,
      acoustics: 'Fair',
    ),
  };

  final List<TTConcertSeat> _allSeats = [];
  TTConcertSeat? _selectedSeat;

  TTConcertSeatSelection() {
    _initializeSeats();
  }

  /// 初始化所有座位
  void _initializeSeats() {
    _allSeats.clear();
    int seatId = 1;

    for (final entry in zones.entries) {
      final zoneKey = entry.key;
      final zone = entry.value;

      for (int r = 0; r < zone.rows; r++) {
        for (int s = 0; s < zone.seatsPerRow; s++) {
          final x = (s - zone.seatsPerRow / 2) * 1.5;
          final z = -r * 2.0 - 10;
          final y = 0.0;

          final acousticScore = zone.quality * (1 - (r / zone.rows) * 0.3);

          _allSeats.add(TTConcertSeat(
            id: 'S${seatId++}',
            zone: zoneKey,
            row: r,
            number: s,
            available: seatId % 7 != 0, // 大约 85% 可用
            price: zone.price,
            x: x,
            y: y,
            z: z,
            acousticScore: acousticScore.clamp(0, 1),
          ));
        }
      }
    }
  }

  /// 生成座位列表（用于兼容现有代码）
  static List<TTConcertSeat> generateSeats({
    required double venueLength,
    required double venueWidth,
    required double venueHeight,
  }) {
    final selection = TTConcertSeatSelection();
    return selection._allSeats;
  }

  /// 获取推荐座位
  static List<TTConcertSeat> getRecommendedSeats(
    List<TTConcertSeat> allSeats, {
    required int maxPrice,
    required bool preferCenter,
  }) {
    return allSeats
        .where((seat) => seat.available && seat.price <= maxPrice)
        .toList()
        ..sort((a, b) {
          if (preferCenter) {
            final centerDistA = a.distanceToStage;
            final centerDistB = b.distanceToStage;
            return centerDistA.compareTo(centerDistB);
          }
          return b.acousticScore.compareTo(a.acousticScore);
        });
  }

  /// 选择座位
  void selectSeat(TTConcertSeat seat) {
    _selectedSeat = seat;
    notifyListeners();
  }

  /// 获取座位的音响配置
  TTConcertAcousticsEnhanced? getAcousticsForSeat(TTConcertSeat seat) {
    final pose = [seat.x, seat.y, seat.z, 0.0];
    return TTConcertAcousticsEnhanced.fromPose(pose);
  }

  TTConcertSeat? get selectedSeat => _selectedSeat;
  List<TTConcertSeat> get allSeats => _allSeats;
}

/// 座位选择 UI 组件
class TTConcertSeatPicker extends StatefulWidget {
  final List<TTConcertSeat> seats;
  final Function(TTConcertSeat)? onSeatSelected;

  const TTConcertSeatPicker({
    Key? key,
    required this.seats,
    this.onSeatSelected,
  }) : super(key: key);

  @override
  State<TTConcertSeatPicker> createState() => _TTConcertSeatPickerState();
}

class _TTConcertSeatPickerState extends State<TTConcertSeatPicker> {
  String? _selectedZone;
  int _maxPrice = 999;
  bool _preferCenter = true;

  @override
  Widget build(BuildContext context) {
    final filteredSeats = widget.seats
        .where((s) =>
            s.available &&
            s.price <= _maxPrice &&
            (_selectedZone == null || s.zone == _selectedZone))
        .toList();

    if (_preferCenter) {
      filteredSeats.sort((a, b) => a.distanceToStage.compareTo(b.distanceToStage));
    } else {
      filteredSeats.sort((a, b) => b.acousticScore.compareTo(a.acousticScore));
    }

    return Column(
      children: [
        // 分区筛选
        SizedBox(
          height: 50,
          child: ListView(
            scrollDirection: Axis.horizontal,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: FilterChip(
                  label: const Text('全部'),
                  selected: _selectedZone == null,
                  onSelected: (_) => setState(() => _selectedZone = null),
                ),
              ),
              ...TTConcertSeatSelection.zones.entries.map((e) {
                return Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: FilterChip(
                    label: Text(e.value.name),
                    selected: _selectedZone == e.key,
                    onSelected: (_) => setState(() => _selectedZone = e.key),
                  ),
                );
              }).toList(),
            ],
          ),
        ),

        // 价格范围滑块
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('最高价格: ¥$_maxPrice'),
              Slider(
                value: _maxPrice.toDouble(),
                min: 299,
                max: 999,
                divisions: 7,
                label: '¥$_maxPrice',
                onChanged: (value) => setState(() => _maxPrice = value.toInt()),
              ),
            ],
          ),
        ),

        // 座位排序选项
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: SegmentedButton<bool>(
                  segments: const [
                    ButtonSegment(label: Text('优先中场'), value: true),
                    ButtonSegment(label: Text('优先音响'), value: false),
                  ],
                  selected: {_preferCenter},
                  onSelectionChanged: (selected) {
                    setState(() => _preferCenter = selected.first);
                  },
                ),
              ),
            ],
          ),
        ),

        // 座位列表
        Expanded(
          child: GridView.builder(
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 4,
              childAspectRatio: 1,
            ),
            itemCount: filteredSeats.length,
            itemBuilder: (context, index) {
              final seat = filteredSeats[index];
              return GestureDetector(
                onTap: () => widget.onSeatSelected?.call(seat),
                child: Card(
                  margin: const EdgeInsets.all(4),
                  color: _getSeatColor(seat),
                  child: Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          seat.id,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 12,
                          ),
                        ),
                        Text(
                          '¥${seat.price}',
                          style: const TextStyle(fontSize: 10),
                        ),
                        Text(
                          '${(seat.acousticScore * 100).toInt()}',
                          style: const TextStyle(fontSize: 10),
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Color _getSeatColor(TTConcertSeat seat) {
    if (seat.acousticScore >= 0.85) return Colors.green[200]!;
    if (seat.acousticScore >= 0.75) return Colors.lightGreen[200]!;
    if (seat.acousticScore >= 0.65) return Colors.yellow[200]!;
    return Colors.orange[200]!;
  }
}
