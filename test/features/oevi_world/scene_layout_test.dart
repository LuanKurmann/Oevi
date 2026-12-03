import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/scene_layout.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';

void main() {
  group('SceneEffects', () {
    SceneEffects fx(
      DayPhase p,
      Season s, [
      WeatherCondition w = WeatherCondition.clear,
    ]) => SceneEffects.forScene(SceneState(phase: p, season: s, weather: w));

    test('Winter mit Schnee: Schnee und Rauch, keine Vögel', () {
      final e = fx(DayPhase.day, Season.winter, WeatherCondition.snow);
      expect((e.snow, e.smoke, e.birds), (true, true, false));
      expect(e.sun, inExclusiveRange(0, 1));
    });

    test('Sommer, klar: volle Sonne, lockere Wolken, Vögel', () {
      final e = fx(DayPhase.day, Season.summer);
      expect((e.sun, e.cloudCover, e.birds), (1.0, CloudCover.light, true));
      expect((e.snow, e.leaves, e.smoke, e.fog), (false, false, false, false));
      expect((e.rain, e.skyDim, e.headlight), (0.0, 0.0, false));
    });

    test('Herbst: Blätter und Rauch', () {
      final e = fx(DayPhase.dusk, Season.autumn);
      expect((e.leaves, e.smoke), (true, true));
    });

    test('Nacht, klar: Mond und Sterne, keine Sonne und Wolken', () {
      final e = fx(DayPhase.night, Season.spring);
      expect(
        (e.moon, e.stars, e.sun, e.cloudCover, e.birds),
        (1.0, 1.0, 0.0, CloudCover.none, false),
      );
      expect(e.smoke, isTrue);
    });

    test('Bewölkt: mehr Wolken, Sonne gedämpft, Sterne nachts schwach', () {
      final day = fx(DayPhase.day, Season.summer, WeatherCondition.cloudy);
      expect(day.cloudCover, CloudCover.broken);
      expect(day.sun, lessThan(1));
      expect(day.birds, isTrue);
      final night = fx(DayPhase.night, Season.summer, WeatherCondition.cloudy);
      expect(night.stars, lessThan(0.5));
    });

    test('Regen: Wolkendecke, Regen, Licht an, keine Vögel/Sonne', () {
      final e = fx(DayPhase.day, Season.summer, WeatherCondition.rain);
      expect(e.cloudCover, CloudCover.overcast);
      expect((e.rain, e.sun, e.birds, e.lightning), (0.7, 0.0, false, false));
      expect(e.headlight, isTrue);
      expect(e.skyDim, greaterThan(0));
    });

    test('Gewitter: starker Regen, Blitze, dunkler als Regen', () {
      final storm = fx(
        DayPhase.day,
        Season.summer,
        WeatherCondition.thunderstorm,
      );
      final rain = fx(DayPhase.day, Season.summer, WeatherCondition.rain);
      expect((storm.rain, storm.lightning), (1.0, true));
      expect(storm.skyDim, greaterThan(rain.skyDim));
      expect(storm.cloudShade, greaterThan(rain.cloudShade));
    });

    test('Nebel: Nebel, Rauch und Licht, keine Blätter', () {
      final e = fx(DayPhase.day, Season.autumn, WeatherCondition.fog);
      expect(
        (e.fog, e.smoke, e.headlight, e.leaves),
        (true, true, true, false),
      );
    });
  });

  group('Wetter-Layout', () {
    test('Wolken je Bewölkungsgrad', () {
      expect(SceneLayout.cloudsFor(CloudCover.none), isEmpty);
      expect(SceneLayout.cloudsFor(CloudCover.light), SceneLayout.clouds);
      expect(
        SceneLayout.cloudsFor(CloudCover.broken).length,
        SceneLayout.clouds.length + SceneLayout.extraClouds.length,
      );
      expect(
        SceneLayout.cloudsFor(CloudCover.overcast),
        hasLength(greaterThan(SceneLayout.clouds.length)),
      );
    });

    test(
      'Regentropfen fallen schräg nach rechts unten und bleiben im Bild',
      () {
        expect(SceneLayout.raindrops, hasLength(140));
        final d = SceneLayout.raindrops.first;
        final a = d.positionAt(0);
        final b = d.positionAt(0.05);
        expect(b.y, greaterThan(a.y));
        expect(b.x, greaterThan(a.x));
        final dir = SceneLayout.rainDirection;
        expect(dir.x * dir.x + dir.y * dir.y, closeTo(1, 0.01));
        for (var t = 0.0; t < 5; t += 0.21) {
          final p = d.positionAt(t);
          expect(p.y, inInclusiveRange(-40, SceneLayout.height + 40));
        }
      },
    );

    test('Nebelbänder ziehen und bleiben in der Landschaft', () {
      final a = SceneLayout.fogAt(0);
      final b = SceneLayout.fogAt(2);
      expect(a, hasLength(4));
      expect(a.first.x, isNot(b.first.x));
      for (var t = 0.0; t < 200; t += 3.7) {
        for (final band in SceneLayout.fogAt(t)) {
          expect(band.y, inInclusiveRange(100, 190));
          expect(band.x + band.width, greaterThan(-band.width));
          expect(band.x, lessThan(SceneLayout.width + band.width));
        }
      }
    });

    test('Spritzer liegen auf dem See, wachsen und verblassen', () {
      final s = SceneLayout.splashesAt(1.234);
      expect(s, hasLength(14));
      for (final sp in s) {
        expect(sp.y, inInclusiveRange(180, 189));
        expect(sp.x, inInclusiveRange(8, SceneLayout.width - 8));
        expect(sp.opacity, inInclusiveRange(0, 0.6));
      }
      final young = SceneLayout.splashesAt(0, count: 1).single;
      final old = SceneLayout.splashesAt(0.8, count: 1).single;
      expect(old.radius, greaterThan(young.radius));
      expect(old.opacity, lessThan(young.opacity));
    });

    test('Blitz: doppeltes Aufleuchten, sonst dunkel, Ort wechselt', () {
      expect(SceneLayout.lightningAt(0).flash, 0);
      final first = SceneLayout.lightningAt(1.52);
      expect(first.flash, 1);
      expect(first.bolt, hasLength(7));
      expect(SceneLayout.lightningAt(1.62).flash, 0.25);
      expect(SceneLayout.lightningAt(1.62).bolt, isNull);
      expect(SceneLayout.lightningAt(1.7).flash, 0.85);
      expect(SceneLayout.lightningAt(2).flash, inExclusiveRange(0.02, 0.85));
      expect(SceneLayout.lightningAt(4).flash, 0);
      final next = SceneLayout.lightningAt(8.52);
      expect(next.bolt!.first.x, isNot(first.bolt!.first.x));
      for (final p in first.bolt!) {
        expect(p.y, lessThan(125));
      }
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
