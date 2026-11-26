import 'package:flutter/material.dart';

import 'tt_app_typography.dart';
import 'tt_mv_lyric_palette.dart';

Map<String, String> ttConcertPalette(Color? artworkSeed, {Color? customTint}) {
  const background = Colors.black;
  String hex(Color color) =>
      '#${(color.toARGB32() & 0xffffff).toRadixString(16).padLeft(6, '0')}';
  if (customTint != null) {
    Color readable(Color color, double contrast) {
      final floor = .05 * (contrast - 1);
      if (color.computeLuminance() >= floor) return color;
      final hsl = HSLColor.fromColor(color);
      var low = hsl.lightness, high = 1.0;
      for (var step = 0; step < 10; step++) {
        final mid = (low + high) / 2;
        if (hsl.withLightness(mid).toColor().computeLuminance() < floor) {
          low = mid;
        } else {
          high = mid;
        }
      }
      return hsl.withLightness(high).toColor();
    }

    final ink = readable(customTint, 4.5);
    return {
      'accent': hex(customTint),
      'ink': hex(ink),
      'sub': hex(readable(Color.lerp(background, ink, .74)!, 3)),
      'base': hex(background),
      'font': TTAppTypography.cssFontFamily,
    };
  }
  final palette = TTMvLyricPalette.cardFromSeed(
    artworkSeed,
    background: background,
  );
  return {
    'ink': hex(palette.activeText),
    'sub': hex(palette.translationActive),
    'base': hex(background),
    'font': TTAppTypography.cssFontFamily,
  };
}
