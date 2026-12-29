// Veldez Mobile's default launch animation: a clean V monogram draws itself over a
// soft ripple, then the Veldez wordmark rises in. This replaces dsh-go's whale
// launch; the painter lives in lib/ui/launch/veldez_painter.dart.
//
//   0–260       system launcher icon fades and scales away
//   80–820      two soft rings ripple out from the centre
//   200–980     the two strokes of the V draw on, left then right
//   850–1610    "Veldez" letters rise and fade in, one after another
//   1200–2200   a quiet glow settles around the mark
//   2200        end; the overlay fades back to the app

import 'package:flutter/animation.dart';

abstract final class VeldezMotion {
  static const total = Duration(milliseconds: 2200);

  static const iconOut = (0.0, 260.0);
  static const rings = (80.0, 820.0);
  static const leftStroke = (200.0, 700.0);
  static const rightStroke = (460.0, 980.0);
  static const wordStart = 850.0;
  static const wordGap = 75.0;
  static const wordRise = 360.0;
  static const glow = (1200.0, 2200.0);

  /// Wordmark size on the stage, in logical pixels.
  static const wordSize = 25.0;

  static const accentLight = Color(0xFF4B67B4);
  static const accentViolet = Color(0xFF8A5CFF);
  static const accentLightBright = Color(0xFF97B1F0);
  static const accentVioletBright = Color(0xFFC4B5FD);
}
