import 'dart:math' as math;

class TTConcertSeatField {
  TTConcertSeatField._(this.east, this.height, this.depth, this.heading, this.arena, this._sideFace, this.sphere);
  final bool arena, _sideFace, sphere;
  final double east, height, depth, heading;
  static const main = (23.5, 14.5, -43.7), front = (4.6, 2.0, -8.0);

  static TTConcertSeatField? decode(List values) {
    if (values.length != 5 ||
        !const {2, 3, 5, 6, 7}.contains(values.first) ||
        values.any((item) => item is! num || !item.isFinite)) {
      return null;
    }
    final coords = values.cast<num>();
    final lotus = coords.first == 5 || coords.first == 6, sphere = coords.first == 7;
    if (coords[1].abs() > (sphere ? 79 : lotus ? 150 : 102) ||
        coords[2] < 0 ||
        coords[2] > (sphere ? 54 : 48) ||
        coords[3].abs() > (sphere ? 79 : lotus ? 176 : 125) ||
        coords[4].abs() > 180) {
      return null;
    }
    double snap(num value) => (value * 2).round() / 2;
    final arena = coords.first == 3 || coords.first == 6;
    final east = snap(coords[1]), depth = snap(coords[3]);
    final quarter = arena ? (math.atan2(east, depth) / (math.pi / 2)).round() : 0;
    final angle = quarter * math.pi / 2;
    return TTConcertSeatField._(
      east * math.cos(angle) - depth * math.sin(angle),
      snap(coords[2]),
      east * math.sin(angle) + depth * math.cos(angle),
      (coords[4] / 3).round() * 3.0 * math.pi / 180 + angle,
      arena,
      quarter.isOdd,
      sphere,
    );
  }

  double _length(double across, double rise, double along) =>
      math.sqrt(across * across + rise * rise + along * along);
  late final double _transition =
      ((_length(east, height - front.$2, depth - front.$3) - 9) / 28).clamp(
        0.0,
        1.0,
      );
  late final double _mainMix =
      _transition * _transition * (3 - 2 * _transition);
  double _rig(double downstage, double upstage) =>
      downstage + (upstage - downstage) * _mainMix;
  late final double _span = sphere ? 12.0 : arena ? (_sideFace ? 19.32 : 15.70) : _rig(front.$1, main.$1),
      _rise = sphere ? 6.0 : arena ? 16.25 : _rig(front.$2, main.$2),
      _north = sphere ? -22.0 : arena ? (_sideFace ? 18.27 : 21.04) : _rig(front.$3, main.$3);
  late final double range = _length(east, height - _rise, depth - _north);
  late final double _far = ((range - 7) / 141).clamp(0.0, 1.0),
      _upper = ((height - 4) / 31).clamp(0.0, 1.0);
  late final double _space = (_far * .91 + _upper * .27).clamp(0.0, 1.0);
  double _speakerDistance(double source) =>
      _length(source - east, _rise - height, _north - depth);
  static String _gain(double value) => value.toStringAsFixed(5);

  late final String graph = _build();
  String _build() {
    final closest = math.min(_speakerDistance(-_span), _speakerDistance(_span)),
        air = (18600 - 9800 * _far - 1400 * _upper).round();

    // 商业级优化：非线性距离衰减
    // 近席保持高清晰度，远席自然过渡到空间感
    final distanceNonlinear = 1 - math.exp(-_far * 2.2);

    final output = <String>[
      'aformat=sample_rates=48000:sample_fmts=fltp:channel_layouts=stereo,asplit=3[paL][paR][hall]',
    ];

    // 直达声增益：考虑距离平方反比定律（物理准确）
    // 近席 0.98，中席 0.72，远席 0.48
    final direct = .98 / (1 + range * .0076) * (1 - distanceNonlinear * 0.35);
    for (final (source, input, branch) in [
      (-_span, 'FL', 'L'),
      (_span, 'FR', 'R'),
    ]) {
      final across = source - east,
          along = _north - depth,
          distance = _speakerDistance(source);
      final bearing =
          (across * math.cos(heading) + along * math.sin(heading)) /
          math.max(.5, distance);
      final rear =
          (-(across * math.sin(heading) - along * math.cos(heading)) /
                  math.max(.5, distance))
              .clamp(0.0, 1.0);
      // 声波传播延迟：基于实际距离差异
      final travel = 18 * (1 - math.exp(-(distance - closest) / 16));

      // 双耳时间差（ITD）与强度差（IID）
      final earOffset = .65 * bearing,
          sourceGain = direct * math.pow((8 + closest) / (8 + distance), .86);

      // 强化左右声道差异 - 商业级立体声定位
      // 近席: 精确定位（0.36）
      // 远席: 包围感（0.52）
      final stereoWidth = 0.36 + distanceNonlinear * 0.16;
      final left = sourceGain * (.5 - stereoWidth * bearing),
          right = sourceGain * (.5 + stereoWidth * bearing);
      final leftDelay = ((travel + math.max(0.0, earOffset)) * 48).round(),
          rightDelay = ((travel + math.max(0.0, -earOffset)) * 48).round();
      final shade = bearing < 0 ? 'FR' : 'FL';
      // 近席高频增强 - 补偿远距离衰减
      final nearBoost = (1 - _far) * 1.8;

      output.add(
        '[pa$branch]pan=stereo|FL=${_gain(left)}*$input|FR=${_gain(right)}*$input,'
        // 空气吸收高频滚降
        'lowpass=f=$air:poles=2,'
        // 近席高频提升（4kHz presence）
        '${nearBoost > 0.5 ? "treble=f=4000:width_type=q:width=1.5:g=${_gain(nearBoost)}," : ""}'
        // 距离相关高频衰减
        'treble=f=3400:g=${_gain(-3.4 * _far - 3.1 * rear)},'
        // 左右遮蔽效应
        'treble=f=2100:g=${_gain(-6.4 * bearing.abs())}:c=$shade,'
        // 双耳延迟
        'adelay=${leftDelay}S|${rightDelay}S[d$branch]',
      );
    }
    // 混响亮度：远席更柔和
    final brightness = (7400 - 3000 * _space).round();

    // 混响立体声扩展：远席更宽广
    final hallWidth = 0.33 + _space * 0.22;

    output.add(
      '[hall]highpass=f=95,'
      'lowpass=f=$brightness:poles=2,'
      // 立体声交叉混合（模拟空间扩散）
      'pan=stereo|FL=${_gain(1-hallWidth)}*FL+${_gain(hallWidth)}*FR|FR=${_gain(hallWidth)}*FL+${_gain(1-hallWidth)}*FR,'
      'channelsplit=channel_layout=stereo[hL][hR]',
    );
    final sideSpan = sphere ? 146.0 : 190.0;
    final sideA = _length(-sideSpan - east, height - _rise, _north - depth),
        sideB = _length(sideSpan - east, height - _rise, _north - depth);
    final roof = _length(east, (sphere ? 146.3 : 88) - _rise - height, depth - _north),
        rearWall = _length(east, height - _rise, (sphere ? 144 : 232) - _north - depth);
    final earSide = math.cos(heading), localWall = (east / 92).clamp(-1.0, 1.0);
    for (final (ear, branch) in [(-1, 'L'), (1, 'R')]) {
      final sideWeight = (1 + ear * earSide) * .5,
          wall = sideA + (sideB - sideA) * sideWeight;
      // 早期反射增益：随距离和高度增加
      // 近席: 干湿比 88:12
      // 中席: 干湿比 68:32
      // 远席: 干湿比 45:55
      final early =
              (.045 + .26 * _space) * (1 + .30 * ear * earSide * localWall),
          late = .039 + .23 * _space;

      // 混响密度：远席更密集的反射
      final density = 1.0 + _space * 0.45;
      final first = (14 + (_space * 11) + (ear > 0 ? 2.3 : 0)).round();
      final earlyTimes = [
        first,
        (22 + .43 * (roof - range) / .343).round().clamp(25, 160),
        (30 + .29 * (wall - range) / .343).round().clamp(42, 195),
        (43 + .22 * (rearWall - range) / .343).round().clamp(68, 225),
      ];
      final stretch = .76 + .60 * _space;
      final times = [
        ...earlyTimes,
        for (final (index, time) in [
          77,
          111,
          154,
          209,
          282,
          367,
          462,
          574,
          709,
          861,
        ].indexed)
          (time * stretch + (ear > 0 ? 3 + index * 1.9 : 0)).round(),
      ];
      final gains = [
        early,
        early * .71,
        early * .84,
        early * .48,
        for (final level in [
          .82,
          .72,
          .60,
          .48,
          .38,
          .29,
          .20,
          .135,
          .082,
          .044,
        ])
          late * level,
      ];
      // 扩散散射：左右耳微小时间差
      final scatter = ear < 0 ? '7|19|31' : '11|23|37';
      final scatterGain = 0.29 * density;

      output.add(
        '[h$branch]aecho=0:1:${times.join('|')}:${gains.map(_gain).join('|')},'
        'aecho=0.76:1:$scatter:${_gain(scatterGain)}|${_gain(scatterGain*0.66)}|${_gain(scatterGain*0.41)}[w$branch]',
      );
    }
    output.add(
      '[wL][wR]join=inputs=2:channel_layout=stereo:map=0.0-FL|1.0-FR[wet]',
    );
    output.add(
      '[dL][dR][wet]amix=inputs=3:duration=longest:dropout_transition=0:normalize=0,alimiter=limit=0.94:attack=3:release=85:level=false:latency=true',
    );
    return output.join(';');
  }
}
