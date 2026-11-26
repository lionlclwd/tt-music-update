import 'dart:math' as math;
import 'tt_concert_seat_field.dart';

class TTConcertAcoustics {
  const TTConcertAcoustics._(
    this.distance,
    this.pan,
    this.height,
    this.side, [
    this.field,
  ]);
  final int distance, height;
  final double pan, side;
  final TTConcertSeatField? field;

  static TTConcertAcoustics? fromPose(Object? pose) {
    if (pose is List && pose.length == 5) {
      final field = TTConcertSeatField.decode(pose);
      return field == null
          ? null
          : TTConcertAcoustics._(
              field.range.round(),
              0,
              field.height.round(),
              0,
              field,
            );
    }
    if (pose is! List ||
        pose.length != 4 ||
        pose.any((value) => value is! num || !value.isFinite)) {
      return null;
    }
    final distance = pose[0] as num,
        pan = pose[1] as num,
        height = pose[2] as num,
        side = pose[3] as num;
    if (distance < 0 ||
        distance > 220 ||
        pan.abs() > 1 ||
        height < 0 ||
        height > 48 ||
        side.abs() > 1) {
      return null;
    }
    return TTConcertAcoustics._(
      (distance / 3).round() * 3,
      (pan * 10).round() / 10,
      (height / 3).round() * 3,
      (side * 10).round() / 10,
    );
  }

  String get graph {
    if (field case final field?) return field.graph;
    final far = (distance / 152).clamp(0.0, 1.0);
    final aperture = (.96 - far * .22);
    final balance = (pan * .82 + side * .25).clamp(-1.0, 1.0);
    final left = aperture * (1 - math.max(0.0, balance) * .40);
    final right = aperture * (1 + math.min(0.0, balance) * .40);
    final cutoff = (17200 - far * 9500 - height * 14).round();
    final first = (24 + far * 70 + height * .35).round();
    final second = (74 + far * 129 + height * .75).round();
    final tail = (137 + far * 194 + height * .6).round();
    String number(double value) => value.toStringAsFixed(3);
    return 'aformat=channel_layouts=stereo,pan=stereo|c0=${number(left)}*c0|c1=${number(right)}*c1,'
        'lowpass=f=$cutoff,aecho=0.90:0.88:$first|$second|$tail:'
        '${number(.055 + far * .14)}|${number(.033 + far * .095)}|${number(.019 + far * .052)}';
  }

  static const label = '@tt_concert';
  static String filter(String graph) => '$label:lavfi=[$graph]';
  static bool matches(String chain, String graph) =>
      chain.contains('$label:') && chain.contains(graph);

  String get mpv => filter(graph);
}
