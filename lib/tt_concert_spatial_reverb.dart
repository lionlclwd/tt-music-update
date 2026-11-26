import 'dart:math' as math;

/// 专业舞台空间混响引擎
///
/// 基于真实声学物理的混响算法：
/// - 早期反射 (Early Reflections): 前 80ms，空间感知
/// - 扩散尾 (Diffuse Tail): 80ms 后，混响能量衰减
/// - 几何声学: 基于实际场馆尺寸计算反射路径
class TTConcertSpatialReverb {
  /// 启德体育园声学参数 (实测数据)
  static const double venueWidth = 190.0; // 场馆宽度 (米)
  static const double venueDepth = 232.0; // 场馆深度 (米)
  static const double venueHeight = 88.0; // 天花板高度 (米)
  static const double soundSpeed = 343.0; // 声速 20°C (m/s)

  /// 生成分区专用的空间混响滤镜
  ///
  /// 参数：
  /// - [sectionId]: 分区编号 (102-533)
  /// - [distance]: 到舞台的距离 (米)
  /// - [height]: 座位高度 (米)
  /// - [laterality]: 左右侧向位置 (-1 到 1)
  static String buildReverbGraph({
    required String sectionId,
    required double distance,
    required double height,
    required double laterality,
  }) {
    // 归一化参数
    final normalizedDistance = (distance / 150).clamp(0.0, 1.0);
    final normalizedHeight = (height / 48).clamp(0.0, 1.0);

    // === 早期反射计算 (基于几何声学) ===

    // 地板反射 - 最早到达
    final floorReflection = _calculateReflectionTime(
      directPath: distance,
      reflectionHeight: height,
      targetHeight: 0,
    );

    // 天花板反射
    final ceilingReflection = _calculateReflectionTime(
      directPath: distance,
      reflectionHeight: height,
      targetHeight: venueHeight,
    );

    // 侧墙反射 (考虑左右位置)
    final lateralDistance = laterality.abs() * venueWidth / 2;
    final wallReflection = _calculateLateralReflectionTime(
      distance: distance,
      lateralOffset: lateralDistance,
    );

    // 后墙反射 (最远，能量最弱)
    final rearWallReflection = venueDepth + distance;

    // === 混响密度与衰减 ===

    // RT60 (混响时间) - 随距离和高度增加
    // 近席: 1.2s, 中席: 1.8s, 远席: 2.5s
    final rt60 = 1.2 + normalizedDistance * 1.3 + normalizedHeight * 0.4;

    // 早期反射增益 - 近席清晰，远席环绕
    final earlyGain = _computeEarlyGain(normalizedDistance);

    // 扩散尾增益 - 远席更强
    final lateGain = _computeLateGain(normalizedDistance);

    // === 频率相关的衰减 ===

    // 低频吸收系数 (大型场馆特征)
    final lowAbsorption = 0.15 + normalizedDistance * 0.25;

    // 高频吸收系数 (空气吸收 + 观众吸收)
    final highAbsorption = 0.35 + normalizedDistance * 0.45;

    // === FFmpeg 滤镜链组装 ===

    // 1. 分离干声和湿声
    final graph = StringBuffer('asplit=2[dry][wet];');

    // 2. 湿声处理链
    graph.write('[wet]');

    // 2.1 前置均衡 (模拟材料吸收)
    graph.write('highpass=f=80:poles=2,'); // 去除低频隆隆声
    graph.write('lowpass=f=${_computeReverbBrightness(normalizedDistance)}:poles=2,');

    // 2.2 早期反射网络 (4 个主要反射)
    final earlyReflections = [
      (time: floorReflection, gain: earlyGain * 0.45),
      (time: ceilingReflection, gain: earlyGain * 0.38),
      (time: wallReflection, gain: earlyGain * 0.42),
      (time: rearWallReflection, gain: earlyGain * 0.28),
    ];

    graph.write('aecho=1:0.65:');
    graph.write(earlyReflections.map((r) => r.time.round()).join('|'));
    graph.write(':');
    graph.write(earlyReflections.map((r) => r.gain.toStringAsFixed(3)).join('|'));
    graph.write(',');

    // 2.3 扩散尾网络 (指数衰减)
    final tailTaps = _generateDiffuseTail(
      rt60: rt60,
      density: 8,
      startTime: earlyReflections.last.time,
    );

    graph.write('aecho=0.82:0.62:');
    graph.write(tailTaps.map((t) => t.time.round()).join('|'));
    graph.write(':');
    graph.write(tailTaps.map((t) => (lateGain * t.gain).toStringAsFixed(3)).join('|'));
    graph.write(',');

    // 2.4 后置整形
    graph.write('lowshelf=f=180:g=${(-12 * lowAbsorption).toStringAsFixed(1)},');
    graph.write('highshelf=f=6000:g=${(-18 * highAbsorption).toStringAsFixed(1)},');

    // 2.5 立体声扩展 (模拟空间包围感)
    final stereoWidth = 0.35 + normalizedDistance * 0.45;
    graph.write('extrastereo=m=$stereoWidth:c=0');
    graph.write('[reverb];');

    // 3. 混合干湿比
    // 近席: 85% 干声 / 15% 湿声
    // 远席: 40% 干声 / 60% 湿声
    final dryMix = 0.85 - normalizedDistance * 0.45;
    final wetMix = 1.0 - dryMix;

    graph.write('[dry][reverb]amix=inputs=2:duration=first:');
    graph.write('weights=${dryMix.toStringAsFixed(3)} ${wetMix.toStringAsFixed(3)}:');
    graph.write('normalize=0');

    return graph.toString();
  }

  /// 计算反射路径时间 (毫秒)
  static double _calculateReflectionTime({
    required double directPath,
    required double reflectionHeight,
    required double targetHeight,
  }) {
    final heightDiff = (reflectionHeight - targetHeight).abs();
    final reflectionPath = math.sqrt(
      directPath * directPath + heightDiff * heightDiff,
    );
    return (reflectionPath / soundSpeed) * 1000; // 转换为毫秒
  }

  /// 计算侧墙反射时间
  static double _calculateLateralReflectionTime({
    required double distance,
    required double lateralOffset,
  }) {
    final totalPath = math.sqrt(
      distance * distance + lateralOffset * lateralOffset,
    );
    return (totalPath / soundSpeed) * 1000;
  }

  /// 计算早期反射增益曲线
  static double _computeEarlyGain(double normalizedDistance) {
    // 近席高清晰度，远席弱化直达声
    return 0.065 + normalizedDistance * 0.155;
  }

  /// 计算扩散尾增益曲线
  static double _computeLateGain(double normalizedDistance) {
    // 远席更强的空间感
    return 0.045 + normalizedDistance * 0.185;
  }

  /// 计算混响亮度（低通滤波器截止频率）
  static int _computeReverbBrightness(double normalizedDistance) {
    // 近席明亮，远席柔和
    return (9500 - normalizedDistance * 4200).round();
  }

  /// 生成扩散尾抽头（指数衰减）
  static List<({double time, double gain})> _generateDiffuseTail({
    required double rt60,
    required int density,
    required double startTime,
  }) {
    final taps = <({double time, double gain})>[];
    final decay = math.log(1000) / rt60; // -60dB 衰减率

    for (var i = 0; i < density; i++) {
      final t = startTime + (i + 1) * (rt60 * 1000 / density);
      final g = math.exp(-decay * (t - startTime) / 1000);
      taps.add((time: t, gain: g));
    }

    return taps;
  }

  /// 获取分区声学特征描述
  static String getSectionDescription(String sectionId) {
    final sectionNum = int.tryParse(sectionId) ?? 0;

    if (sectionNum >= 102 && sectionNum <= 109) {
      return '1层内场 - 近距离高清晰度区';
    } else if (sectionNum >= 212 && sectionNum <= 230) {
      return '2层看台 - 中距离平衡区';
    } else if (sectionNum >= 507 && sectionNum <= 533) {
      return '5层看台 - 远距离空间感区';
    }

    return '未知分区';
  }
}
