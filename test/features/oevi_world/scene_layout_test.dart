import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/scene_layout.dart';

void main() {
  group('SceneEffects', () {
    SceneEffects fx(DayPhase p, Season s) =>
        SceneEffects.forScene(SceneState(phase: p, season: s));

    test('Winter: Schnee und Rauch, keine Vögel', () {
      final e = fx(DayPhase.day, Season.winter);
      expect((e.snow, e.smoke, e.birds, e.sun), (true, true, false, true));
    });

    test('Sommer: Sonne, Wolken, Vögel, kein Wetter', () {
      final e = fx(DayPhase.day, Season.summer);
      expect((e.sun, e.clouds, e.birds), (true, true, true));
      expect((e.snow, e.leaves, e.smoke), (false, false, false));
    });

    test('Herbst: Blätter und Rauch', () {
      final e = fx(DayPhase.dusk, Season.autumn);
      expect((e.leaves, e.smoke), (true, true));
    });

    test('Nacht: Mond und Sterne statt Sonne und Wolken', () {
      final e = fx(DayPhase.night, Season.spring);
      expect(
        (e.moon, e.stars, e.sun, e.clouds, e.birds),
        (true, true, false, false, false),
      );
      expect(e.smoke, isTrue);
    });
  });

  test('Sonne geht morgens links tief auf, abends rechts tief unter', () {
    expect(SceneLayout.sunFor(DayPhase.dawn).x, lessThan(195));
    expect(SceneLayout.sunFor(DayPhase.dusk).x, greaterThan(195));
    expect(
      SceneLayout.sunFor(DayPhase.dawn).y,
      greaterThan(SceneLayout.sunFor(DayPhase.day).y),
    );
  });

  test('Sterne liegen im Himmel und funkeln zwischen 0,35 und 1', () {
    expect(SceneLayout.stars, hasLength(60));
    for (final s in SceneLayout.stars) {
      expect(s.y, lessThan(125));
      for (var t = 0.0; t < 6; t += 0.37) {
        expect(s.opacityAt(t), inInclusiveRange(0.35, 1));
      }
    }
  });

  test('Wolken ziehen nach rechts und kommen links wieder', () {
    final c = SceneLayout.clouds.first;
    expect(c.xAt(1), greaterThan(c.xAt(0)));
    for (var t = 0.0; t < 400; t += 1.3) {
      expect(c.xAt(t), inInclusiveRange(-90, SceneLayout.width + 90));
    }
  });

  test('Schneeflocken fallen und bleiben in der Szene', () {
    expect(SceneLayout.snowflakes, hasLength(90));
    final f = SceneLayout.snowflakes.first;
    final a = f.positionAt(0);
    final b = f.positionAt(0.5);
    expect(b.y, greaterThan(a.y));
    for (final flake in SceneLayout.snowflakes) {
      for (var t = 0.0; t < 60; t += 2.9) {
        final p = flake.positionAt(t);
        expect(p.x, inInclusiveRange(-8, SceneLayout.width + 8));
        expect(p.y, inInclusiveRange(-8, SceneLayout.height + 8));
      }
    }
  });

  test('Blätter drehen sich', () {
    final leaf = SceneLayout.leaves.first;
    expect(leaf.angleAt(1), isNot(leaf.angleAt(0)));
    expect(SceneLayout.leaves, hasLength(14));
  });

  test('Rauch steigt aus den Kaminen auf und verblasst', () {
    final puffs = SceneLayout.smokeAt(1.234);
    expect(puffs, hasLength(SceneLayout.chimneys.length * 5));
    for (final p in puffs) {
      expect(p.opacity, inInclusiveRange(0, 0.55));
      expect(p.y, lessThanOrEqualTo(SceneLayout.chimneys.last.y));
    }
  });

  test('Glitzern auf dem See', () {
    final g = SceneLayout.glintAt(0, 0.8);
    expect(g.opacity, inInclusiveRange(0, 0.8));
    expect(g.dx.abs(), lessThanOrEqualTo(3));
  });

  test('Sternschnuppe kurz alle 9 s', () {
    expect(SceneLayout.shootingStarAt(2.45), closeTo(0.5, 1e-9));
    expect(SceneLayout.shootingStarAt(5), isNull);
    expect(SceneLayout.shootingStarAt(11.45), closeTo(0.5, 1e-9));
  });

  test('Vögel fliegen über den Himmel und flattern', () {
    final birds = SceneLayout.birdsAt(7);
    expect(birds, hasLength(2));
    expect(birds.first.x, greaterThan(SceneLayout.birdsAt(6).first.x));
    expect(SceneLayout.birdsAt(20), isEmpty);
    for (final b in birds) {
      expect(b.wing, inInclusiveRange(-1, 1));
    }
  });

  test('Sonnenpuls bleibt dezent', () {
    for (var t = 0.0; t < 8; t += 0.3) {
      expect(SceneLayout.sunPulse(t), inInclusiveRange(0.94, 1.06));
    }
  });
}
