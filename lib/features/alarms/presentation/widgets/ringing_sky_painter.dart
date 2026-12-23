import 'dart:math' as math;

import 'package:fasomo/core/astronomy/lunar.dart';
import 'package:fasomo/core/presentation/moon_path.dart';
import 'package:fasomo/core/presentation/skyline_art.dart';
import 'package:fasomo/core/theme/sky_cycle.dart';
import 'package:flutter/widgets.dart';

/// The night behind a ringing alarm: stars, the moon in its real phase [at]
/// that time, and the app's skyline.
class RingingSkyPainter extends CustomPainter {
  const new({required this.at});

  final DateTime at;

  /// Where the sky meets the ground, as a share of the height.
  static const double _horizon = 0.72;
  static const int _starCount = 70;

  @override
  void paint(Canvas canvas, Size size) {
    final horizon = size.height * _horizon;
    const night = SkyCycle.night;
    final sky = Offset.zero & Size(size.width, horizon);
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = night.ground)
      ..drawRect(
        sky,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [night.top, night.middle, night.horizon],
          ).createShader(sky),
      );
    _paintStars(canvas, sky);
    _paintMoon(canvas, Offset(size.width / 2, size.height * 0.17));
    _paintSkyline(canvas, size, horizon);
  }

  void _paintStars(Canvas canvas, Rect sky) {
    // Seeded, so the sky doesn't flicker between repaints.
    final random = math.Random(7);
    final paint = Paint();
    for (var i = 0; i < _starCount; i++) {
      final position = Offset(
        random.nextDouble() * sky.width,
        random.nextDouble() * sky.height * 0.95,
      );
      final radius = 0.5 + random.nextDouble() * 0.9;
      final opacity = 0.25 + random.nextDouble() * 0.55;
      // Kept clear of the time and the text in the middle.
      final band = position.dy / sky.height;
      if (band > 0.38 && band < 0.85) continue;
      paint.color = SkyCycle.star.withValues(alpha: opacity);
      canvas.drawCircle(position, radius, paint);
    }
  }

  void _paintMoon(Canvas canvas, Offset center) {
    const radius = 38.0;
    final moon = moonIllumination(at);
    final dark = Paint()..color = SkyCycle.moon.withValues(alpha: 0.12);
    canvas
      ..save()
      ..translate(center.dx, center.dy)
      ..drawCircle(Offset.zero, radius * 1.7, dark)
      ..drawCircle(Offset.zero, radius, dark);
    // The lit side is on the right while the moon grows.
    if (!moon.isWaxing) canvas.rotate(math.pi);
    canvas
      ..drawPath(
        moonLitPath(radius: radius, fraction: moon.fraction),
        Paint()..color = SkyCycle.moon,
      )
      ..restore();
  }

  void _paintSkyline(Canvas canvas, Size size, double horizon) {
    final scale = size.width / SkylineArt.width;
    canvas
      ..save()
      ..translate(0, horizon - SkylineArt.horizon * scale)
      ..scale(scale)
      ..drawPath(SkylineArt.path, Paint()..color = SkyCycle.night.ground)
      ..restore();
  }

  @override
  bool shouldRepaint(RingingSkyPainter oldDelegate) => oldDelegate.at != at;
}
