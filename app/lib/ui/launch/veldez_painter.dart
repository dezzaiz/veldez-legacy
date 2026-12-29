// Paints Veldez Mobile's launch animation (timeline in lib/launch/veldez_motion.dart).
// The system's launcher picture is handed over at t=0, so the first frame draws the
// same icon; it then dissolves into the V monogram and the Veldez wordmark.

import 'dart:ui' as ui;

import 'package:flutter/material.dart';

import '../../launch/custom_launch.dart';
import '../../launch/veldez_motion.dart';
import '../../state/app_info.dart';
import '../theme/theme.dart';

/// What the Veldez launch keeps between frames: the icon handed over by the system,
/// the colours for the system's light/dark mode, and the wordmark's letters laid out
/// once. [dispose] when the launch screen goes.
class VeldezScene {
  VeldezScene({required this.dark, this.icon, TextStyle? text}) : _style = (text ?? const TextStyle()).merge(
    AppType.wordmark(
      size: VeldezMotion.wordSize,
      color: dark ? LaunchColors.paper : LaunchColors.ink,
    ),
  ) {
    _letters = [for (final ch in AppInfo.name.split('')) _letter(ch, _style)..layout()];
    _wordWidth = _letters.fold<double>(0, (sum, letter) => sum + letter.width);
  }

  final bool dark;

  /// The launcher icon as the system's launch window drew it, or null when it drew none.
  final ui.Image? icon;

  final TextStyle _style;
  late final List<TextPainter> _letters;
  late final double _wordWidth;

  static TextPainter _letter(String ch, TextStyle style) => TextPainter(
    text: TextSpan(text: ch, style: style),
    textDirection: TextDirection.ltr,
    textScaler: TextScaler.noScaling,
  );

  void dispose() {
    for (final letter in _letters) {
      letter.dispose();
    }
  }
}

/// The launch at [progress] (0 → 1 over [VeldezMotion.total]), centred on [cover].
class VeldezPainter extends CustomPainter {
  VeldezPainter({required this.scene, required this.cover, required this.progress}) : super(repaint: progress);

  final VeldezScene scene;
  final Rect cover;
  final Animation<double> progress;

  Color get _accentA => scene.dark ? VeldezMotion.accentLightBright : VeldezMotion.accentLight;
  Color get _accentB => scene.dark ? VeldezMotion.accentVioletBright : VeldezMotion.accentViolet;
  Color get _ink => scene.dark ? LaunchColors.paper : LaunchColors.ink;

  @override
  void paint(Canvas canvas, Size size) {
    final t = VeldezMotion.total.inMilliseconds * progress.value;
    final centre = cover.center;
    final iconAlpha = 1 - _span(t, VeldezMotion.iconOut.$1, VeldezMotion.iconOut.$2);
    final icon = scene.icon;
    if (icon != null && iconAlpha > 0) {
      final scale = 1 + 0.12 * _span(t, 0, 420);
      final rect = Rect.fromCenter(center: centre, width: cover.width * scale, height: cover.height * scale);
      canvas.drawImageRect(
        icon,
        Rect.fromLTWH(0, 0, icon.width.toDouble(), icon.height.toDouble()),
        rect,
        Paint()
          ..color = Color.fromRGBO(255, 255, 255, iconAlpha)
          ..filterQuality = FilterQuality.medium,
      );
    }

    _glow(canvas, centre, t);
    _rings(canvas, centre, t);

    final vHeight = cover.height * 0.58;
    final vWidth = cover.width * 0.62;
    final vCentre = Offset(centre.dx, centre.dy - cover.height * 0.08);
    // A tiny settle after the V is complete.
    final settle = 1 - 0.04 * (1 - _easeOut(_span(t, 200, 980)));
    final leftTop = vCentre + Offset(-vWidth * 0.5 * settle, -vHeight * 0.5 * settle);
    final rightTop = vCentre + Offset(vWidth * 0.5 * settle, -vHeight * 0.5 * settle);
    final bottom = vCentre + Offset(0, vHeight * 0.5 * settle);
    final strokeWidth = vWidth * 0.17;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = ui.Gradient.linear(leftTop, rightTop, [_accentA, _accentB]);
    final left = _easeOut(_span(t, VeldezMotion.leftStroke.$1, VeldezMotion.leftStroke.$2));
    final right = _easeOut(_span(t, VeldezMotion.rightStroke.$1, VeldezMotion.rightStroke.$2));
    if (left > 0) {
      canvas.drawLine(leftTop, Offset.lerp(leftTop, bottom, left)!, stroke);
    }
    if (right > 0) {
      canvas.drawLine(rightTop, Offset.lerp(rightTop, bottom, right)!, stroke);
    }

    _wordmark(canvas, centre, vHeight, t);
  }

  void _glow(Canvas canvas, Offset centre, double t) {
    final alpha = _easeOut(_span(t, VeldezMotion.glow.$1, VeldezMotion.glow.$2)) * 0.16;
    if (alpha <= 0) return;
    final radius = cover.width * 1.25;
    final paint = Paint()
      ..shader = ui.Gradient.radial(
        centre,
        radius,
        [_accentB.withValues(alpha: alpha), _accentA.withValues(alpha: alpha * 0.35), _accentA.withValues(alpha: 0)],
        [0, 0.45, 1],
      );
    canvas.drawCircle(centre, radius, paint);
  }

  void _rings(Canvas canvas, Offset centre, double t) {
    final p = _span(t, VeldezMotion.rings.$1, VeldezMotion.rings.$2);
    if (p <= 0 || p >= 1) return;
    final fade = _easeOut(p) * (1 - p);
    for (var i = 0; i < 2; i++) {
      final local = _span(t, VeldezMotion.rings.$1 + i * 170, VeldezMotion.rings.$2 + i * 170);
      if (local <= 0 || local >= 1) continue;
      final radius = cover.width * (0.18 + 0.38 * _easeOut(local) + i * 0.06);
      canvas.drawCircle(
        centre,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..color = _accentB.withValues(alpha: 0.42 * fade),
      );
    }
  }

  void _wordmark(Canvas canvas, Offset centre, double vHeight, double t) {
    final baseY = centre.dy - cover.height * 0.08 + vHeight * 0.5 + 27;
    final left = centre.dx - scene._wordWidth / 2;
    var x = left;
    for (var i = 0; i < scene._letters.length; i++) {
      final letter = scene._letters[i];
      final start = VeldezMotion.wordStart + i * VeldezMotion.wordGap;
      final p = _easeOut(_span(t, start, start + VeldezMotion.wordRise));
      if (p > 0) {
        // TextPainter paints its own colour; opacity is applied with a transparent layer.
        canvas.saveLayer(
          Rect.fromLTWH(x - 2, baseY - 4, letter.width + 4, letter.height + 12),
          Paint()..color = Colors.white.withValues(alpha: p),
        );
        letter.paint(canvas, Offset(x, baseY + 9 * (1 - p)));
        canvas.restore();
      }
      x += letter.width;
    }
  }

  static double _span(double t, double a, double b) => ((t - a) / (b - a)).clamp(0.0, 1.0).toDouble();
  static double _easeOut(double x) => Curves.easeOutCubic.transform(x);

  @override
  bool shouldRepaint(VeldezPainter old) => old.scene != scene || old.cover != cover || old.progress != progress;
}
