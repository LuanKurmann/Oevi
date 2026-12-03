import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/scene_layout.dart';

/// Gemeinsame Basis: zeichnet in Szenen-Einheiten (390 × 220) und wird bei
/// jedem Takt der Szenen-Uhr neu gezeichnet.
abstract class _ScenePainter extends CustomPainter {
  new({required this.clock, required this.scene}) : super(repaint: clock);

  final ValueListenable<double> clock;
  final SceneState scene;

  bool get night => scene.phase == DayPhase.night;
  bool get winter => scene.season == Season.winter;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / SceneLayout.width);
    paintScene(canvas, clock.value);
    canvas.restore();
  }

  void paintScene(Canvas canvas, double t);

  @override
  bool shouldRepaint(covariant _ScenePainter oldDelegate) =>
      oldDelegate.scene != scene || oldDelegate.clock != clock;
}

/// Himmel: Verlauf je Tageszeit, Sonne oder Mond, Sterne, Sternschnuppe,
/// ziehende Wolken und Vögel.
class SkyPainter extends _ScenePainter {
  new({required super.clock, required super.scene})
    : effects = SceneEffects.forScene(scene);

  final SceneEffects effects;

  static (Color, Color) skyColors(SceneState scene) => switch (scene.phase) {
    DayPhase.night => (OeviPalette.nightSky, OeviPalette.nightSkyLow),
    DayPhase.dawn => (OeviPalette.dawnSkyTop, OeviPalette.dawnSkyBottom),
    DayPhase.dusk => (OeviPalette.duskSkyTop, OeviPalette.duskSkyBottom),
    DayPhase.day when scene.season == Season.winter => (
      const Color(0xFFCFE0EE),
      const Color(0xFFF1F6FA),
    ),
    DayPhase.day => (OeviPalette.sky, OeviPalette.skyLight),
  };

  @override
  void paintScene(Canvas canvas, double t) {
    final (top, bottom) = skyColors(scene);
    const rect = Rect.fromLTWH(0, 0, SceneLayout.width, SceneLayout.height);
    canvas.drawRect(
      rect,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [top, bottom],
        ).createShader(rect),
    );
    if (effects.stars) _stars(canvas, t);
    if (effects.moon) _moon(canvas, t);
    if (effects.sun) _sun(canvas, t);
    if (effects.clouds) _clouds(canvas, t);
    if (effects.birds) _birds(canvas, t);
  }

  void _stars(Canvas canvas, double t) {
    final paint = Paint();
    for (final s in SceneLayout.stars) {
      paint.color = OeviPalette.nightStar.withValues(alpha: s.opacityAt(t));
      canvas.drawCircle(Offset(s.x, s.y), s.radius, paint);
    }
    final p = SceneLayout.shootingStarAt(t);
    if (p != null) {
      const start = Offset(40, 22);
      const dir = Offset(0.94, 0.34);
      final head = start + dir * (150 * p);
      final tail = head - dir * 34;
      canvas.drawLine(
        tail,
        head,
        Paint()
          ..strokeWidth = 1.8
          ..strokeCap = StrokeCap.round
          ..shader = LinearGradient(
            colors: [
              OeviPalette.nightStar.withValues(alpha: 0),
              OeviPalette.nightStar.withValues(alpha: 0.9 * (1 - p)),
            ],
          ).createShader(Rect.fromPoints(tail, head)),
      );
    }
  }

  void _moon(Canvas canvas, double t) {
    const c = Offset(322, 52);
    canvas.drawCircle(
      c,
      30 * SceneLayout.sunPulse(t),
      Paint()..color = OeviPalette.nightStar.withValues(alpha: 0.12),
    );
    final crescent = Path.combine(
      PathOperation.difference,
      Path()..addOval(Rect.fromCircle(center: c, radius: 20)),
      Path()
        ..addOval(Rect.fromCircle(center: const Offset(334, 44), radius: 18)),
    );
    canvas.drawPath(crescent, Paint()..color = OeviPalette.nightStar);
  }

  void _sun(Canvas canvas, double t) {
    final p = SceneLayout.sunFor(scene.phase);
    final c = Offset(p.x, p.y);
    final low = scene.phase == DayPhase.dawn || scene.phase == DayPhase.dusk;
    final core = low ? const Color(0xFFFFB37A) : OeviPalette.sun;
    final glow = low ? const Color(0xFFFFD9B8) : OeviPalette.sunGlow;
    canvas.drawCircle(
      c,
      34 * SceneLayout.sunPulse(t),
      Paint()..color = glow.withValues(alpha: 0.7),
    );
    // Langsam drehende Strahlen.
    final rays = Paint()
      ..color = core.withValues(alpha: 0.55)
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    final turn = t * 2 * math.pi / 40;
    for (var i = 0; i < 10; i++) {
      final a = turn + i * math.pi / 5;
      final d = Offset(math.cos(a), math.sin(a));
      canvas.drawLine(c + d * 26, c + d * 31, rays);
    }
    canvas.drawCircle(c, 21, Paint()..color = core);
  }

  void _clouds(Canvas canvas, double t) {
    final tint = switch (scene.phase) {
      DayPhase.dawn || DayPhase.dusk => const Color(0xFFFFE8EE),
      _ when winter => const Color(0xFFF4F7FB),
      _ => OeviPalette.cloud,
    };
    for (final cloud in SceneLayout.clouds) {
      final s = cloud.scale;
      final x = cloud.xAt(t);
      final y = cloud.y;
      final paint = Paint()..color = tint.withValues(alpha: cloud.opacity);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, Cloud.baseWidth * s, 18 * s),
            Radius.circular(9 * s),
          ),
          paint,
        )
        ..drawCircle(Offset(x + 22 * s, y), 12 * s, paint)
        ..drawCircle(Offset(x + 40 * s, y - 2 * s), 9 * s, paint);
    }
  }

  void _birds(Canvas canvas, double t) {
    final paint = Paint()
      ..color = OeviPalette.ink.withValues(alpha: 0.65)
      ..strokeWidth = 1.3
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;
    for (final b in SceneLayout.birdsAt(t)) {
      final tip = -3.2 * b.wing;
      final path = Path()
        ..moveTo(b.x - 5, b.y + tip)
        ..quadraticBezierTo(b.x - 2.5, b.y - 1.5, b.x, b.y)
        ..quadraticBezierTo(b.x + 2.5, b.y - 1.5, b.x + 5, b.y + tip);
      canvas.drawPath(path, paint);
    }
  }
}

/// Über der Landschaft: Glitzern auf dem See und Rauch aus den Kaminen.
class LandEffectsPainter extends _ScenePainter {
  new({required super.clock, required super.scene})
    : effects = SceneEffects.forScene(scene);

  final SceneEffects effects;

  @override
  void paintScene(Canvas canvas, double t) {
    final glint = Paint()
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final glintColor = night ? OeviPalette.nightStar : Colors.white;
    for (final (i, g) in SceneLayout.lakeGlints.indexed) {
      final s = SceneLayout.glintAt(i, t);
      glint.color = glintColor.withValues(alpha: s.opacity * (night ? 0.7 : 1));
      final x = g.x + s.dx;
      canvas.drawLine(Offset(x, g.y), Offset(x + 18, g.y), glint);
    }
    if (effects.smoke) {
      final smokeColor = night
          ? const Color(0xFFB4BBDA)
          : const Color(0xFFFFFFFF);
      final paint = Paint();
      for (final puff in SceneLayout.smokeAt(t)) {
        paint.color = smokeColor.withValues(alpha: puff.opacity);
        canvas.drawCircle(Offset(puff.x, puff.y), puff.radius, paint);
      }
    }
  }
}

/// Vorderstes Wetter: fallender Schnee oder Herbstblätter.
class WeatherPainter extends _ScenePainter {
  new({required super.clock, required super.scene})
    : effects = SceneEffects.forScene(scene);

  final SceneEffects effects;

  static const List<Color> _leafColors = [
    OeviPalette.apricot,
    OeviPalette.roof,
    OeviPalette.sun,
    OeviPalette.roofAlt,
  ];

  @override
  void paintScene(Canvas canvas, double t) {
    if (effects.snow) {
      final paint = Paint()
        ..color = (night ? const Color(0xFFE6EAFF) : Colors.white).withValues(
          alpha: 0.95,
        );
      for (final f in SceneLayout.snowflakes) {
        final p = f.positionAt(t);
        canvas.drawCircle(Offset(p.x, p.y), f.size, paint);
      }
    }
    if (effects.leaves) {
      final paint = Paint();
      for (final (i, leaf) in SceneLayout.leaves.indexed) {
        final p = leaf.positionAt(t);
        paint.color = _leafColors[i % _leafColors.length];
        canvas
          ..save()
          ..translate(p.x, p.y)
          ..rotate(leaf.angleAt(t))
          ..drawOval(
            Rect.fromCenter(
              center: Offset.zero,
              width: leaf.size * 2,
              height: leaf.size,
            ),
            paint,
          )
          ..restore();
      }
    }
  }
}

/// Räder von Övi, gezeichnet in den Koordinaten des Seitenansicht-SVGs
/// (240 × 112): vier Räder mit Speichen, die sich um [angle] drehen.
class WheelsPainter extends CustomPainter {
  const new({required this.angle});

  final double angle;

  static const List<double> centers = [52, 80, 160, 188];
  static const double cy = 101;
  static const double radius = 9;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 240);
    final tire = Paint()..color = OeviPalette.ink;
    final hub = Paint()..color = const Color(0xFF8E97B8);
    final spoke = Paint()
      ..color = const Color(0xFF8E97B8)
      ..strokeWidth = 1.6
      ..strokeCap = StrokeCap.round;
    for (final x in centers) {
      final c = Offset(x, cy);
      canvas.drawCircle(c, radius, tire);
      for (var i = 0; i < 3; i++) {
        final a = angle + i * 2 * math.pi / 3;
        canvas.drawLine(c, c + Offset(math.cos(a), math.sin(a)) * 6.2, spoke);
      }
      canvas.drawCircle(c, 2.6, hub);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(WheelsPainter oldDelegate) => oldDelegate.angle != angle;
}

/// Funke am Stromabnehmer (SVG-Koordinaten wie [WheelsPainter]).
class SparkPainter extends CustomPainter {
  const new();

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..scale(size.width / 240);
    const c = Offset(112, 5);
    canvas.drawCircle(
      c,
      7,
      Paint()..color = const Color(0xFFBFE8FF).withValues(alpha: 0.55),
    );
    final star = Paint()
      ..color = Colors.white
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 4; i++) {
      final a = i * math.pi / 4;
      final d = Offset(math.cos(a), math.sin(a)) * 5;
      canvas.drawLine(c - d, c + d, star);
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(SparkPainter oldDelegate) => false;
}
