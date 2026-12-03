import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/oevi_world/application/scene_provider.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';

void main() {
  group('resolveScene – Tageszeit', () {
    for (final MapEntry(key: hour, value: phase) in {
      0: DayPhase.night,
      4: DayPhase.night,
      5: DayPhase.dawn,
      7: DayPhase.dawn,
      8: DayPhase.day,
      17: DayPhase.day,
      18: DayPhase.dusk,
      21: DayPhase.dusk,
      22: DayPhase.night,
      23: DayPhase.night,
    }.entries) {
      test('$hour Uhr → ${phase.name}', () {
        expect(resolveScene(DateTime(2026, 7, 1, hour, 59)).phase, phase);
      });
    }
  });

  group('resolveScene – Jahreszeit', () {
    for (final MapEntry(key: month, value: season) in {
      1: Season.winter,
      2: Season.winter,
      3: Season.spring,
      5: Season.spring,
      6: Season.summer,
      8: Season.summer,
      9: Season.autumn,
      11: Season.autumn,
      12: Season.winter,
    }.entries) {
      test('Monat $month → ${season.name}', () {
        expect(resolveScene(DateTime(2026, month, 15, 12)).season, season);
      });
    }
  });

  group('SceneState', () {
    test('nachts schläft Övi und die Nachtszene wird gezeigt', () {
      const s = SceneState(phase: DayPhase.night, season: Season.winter);
      expect(s.mascotSleeping, isTrue);
      expect(s.assetName, 'night');
    });

    test('Winter am Tag → Winterszene, sonst Sommerszene', () {
      const winter = SceneState(phase: DayPhase.day, season: Season.winter);
      const autumn = SceneState(phase: DayPhase.dusk, season: Season.autumn);
      expect(winter.assetName, 'day_winter');
      expect(winter.mascotSleeping, isFalse);
      expect(autumn.assetName, 'day_summer');
    });

    test('Gleichheit, hashCode, toString', () {
      const a = SceneState(phase: DayPhase.day, season: Season.summer);
      const b = SceneState(phase: DayPhase.day, season: Season.summer);
      expect(a, b);
      expect(a.hashCode, b.hashCode);
      expect(a.toString(), 'SceneState(day, summer, clear)');
      expect(a, isNot(a.withWeather(WeatherCondition.rain)));
    });

    test('Wetter bestimmt Stimmung und Szene', () {
      const day = SceneState(phase: DayPhase.day, season: Season.summer);
      expect(day.mascotMood, 'happy');
      expect(day.withWeather(WeatherCondition.rain).mascotMood, 'worried');
      expect(
        day.withWeather(WeatherCondition.thunderstorm).mascotMood,
        'worried',
      );
      expect(day.withWeather(WeatherCondition.fog).mascotMood, 'happy');
      expect(day.withWeather(WeatherCondition.snow).assetName, 'day_winter');
      const night = SceneState(phase: DayPhase.night, season: Season.summer);
      expect(night.withWeather(WeatherCondition.rain).mascotMood, 'sleeping');
      expect(night.withWeather(WeatherCondition.snow).assetName, 'night');
    });

    test('Wetter-Standard je Jahreszeit', () {
      expect(
        WeatherCondition.seasonalDefault(Season.winter),
        WeatherCondition.snow,
      );
      expect(
        WeatherCondition.seasonalDefault(Season.summer),
        WeatherCondition.clear,
      );
      expect(
        resolveScene(DateTime(2026, 1, 10, 12)).weather,
        WeatherCondition.snow,
      );
      expect(
        [
          for (final w in WeatherCondition.values)
            if (w.isGloomy) w,
        ],
        [WeatherCondition.rain, WeatherCondition.thunderstorm],
      );
    });
  });

  test('sceneProvider nutzt die Uhr', () {
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 1, 10, 23)),
        weatherPositionProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    expect(
      container.read(sceneProvider),
      const SceneState(
        phase: DayPhase.night,
        season: Season.winter,
        weather: WeatherCondition.snow,
      ),
    );
  });

  test('Wetter-Vorschau überschreibt das Wetter, null = automatisch', () {
    final container = ProviderContainer(
      overrides: [
        clockProvider.overrideWithValue(() => DateTime(2026, 7, 10, 12)),
        weatherPositionProvider.overrideWithValue(null),
      ],
    );
    addTearDown(container.dispose);
    expect(container.read(sceneProvider).weather, WeatherCondition.clear);
    container
        .read(weatherPreviewProvider.notifier)
        .select(WeatherCondition.rain);
    expect(container.read(sceneProvider).weather, WeatherCondition.rain);
    container.read(weatherPreviewProvider.notifier).select(null);
    expect(container.read(sceneProvider).weather, WeatherCondition.clear);
  });
}
