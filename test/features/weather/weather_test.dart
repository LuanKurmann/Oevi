import 'dart:async';
import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/oevi_world/domain/weather.dart';
import 'package:oevi/features/stops/domain/geo_point.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/weather/application/weather_providers.dart';
import 'package:oevi/features/weather/data/open_meteo_weather_source.dart';
import 'package:oevi/features/weather/data/weather_repository.dart';
import 'package:oevi/features/weather/domain/weather_report.dart';
import 'package:oevi/features/weather/domain/weather_source.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_weather.dart';

String _fixture(String name) =>
    File('test/features/weather/fixtures/$name').readAsStringSync();

const _zurich = GeoPoint(47.38, 8.54);

void main() {
  group('WMO-Codes', () {
    test('jede Gruppe hat ihr Övi-Wetter', () {
      final expected = <int, WeatherCondition?>{
        0: WeatherCondition.clear,
        1: WeatherCondition.clear,
        2: WeatherCondition.cloudy,
        3: WeatherCondition.cloudy,
        45: WeatherCondition.fog,
        48: WeatherCondition.fog,
        51: WeatherCondition.rain,
        57: WeatherCondition.rain,
        61: WeatherCondition.rain,
        67: WeatherCondition.rain,
        80: WeatherCondition.rain,
        82: WeatherCondition.rain,
        71: WeatherCondition.snow,
        77: WeatherCondition.snow,
        85: WeatherCondition.snow,
        86: WeatherCondition.snow,
        95: WeatherCondition.thunderstorm,
        96: WeatherCondition.thunderstorm,
        99: WeatherCondition.thunderstorm,
        4: null,
        68: null,
        100: null,
        -1: null,
      };
      for (final MapEntry(key: code, value: condition) in expected.entries) {
        expect(conditionFromWmo(code), condition, reason: 'Code $code');
      }
    });
  });

  group('WeatherReport', () {
    final report = WeatherReport(
      condition: WeatherCondition.snow,
      position: _zurich,
      fetchedAt: DateTime.utc(2026, 12, 3, 10),
      temperature: -1.5,
    );

    test('JSON hin und zurück', () {
      expect(WeatherReport.fromJson(report.toJson()), report);
      final noTemp = WeatherReport(
        condition: WeatherCondition.fog,
        position: _zurich,
        fetchedAt: DateTime.utc(2026),
      );
      expect(WeatherReport.fromJson(noTemp.toJson()), noTemp);
      expect(noTemp.toJson().containsKey('temp'), isFalse);
      expect(report.hashCode, isNot(noTemp.hashCode));
      expect(report.toString(), 'WeatherReport(snow, -1.5 °C)');
    });

    test('unvollständig → FormatException', () {
      for (final json in <Map<String, Object?>>[
        {},
        {...report.toJson(), 'condition': 'hagel'},
        {...report.toJson(), 'lat': 'x'},
        {...report.toJson(), 'fetchedAt': 'gestern'},
      ]) {
        expect(() => WeatherReport.fromJson(json), throwsFormatException);
      }
    });

    test('gültig nur jung genug und am selben Ort', () {
      final now = DateTime.utc(2026, 12, 3, 10, 59);
      expect(report.isUsableFor(_zurich, now, weatherMaxAge), isTrue);
      expect(
        report.isUsableFor(
          _zurich,
          now.add(const Duration(minutes: 2)),
          weatherMaxAge,
        ),
        isFalse,
      );
      expect(
        report.isUsableFor(const GeoPoint(46.95, 7.44), now, weatherMaxAge),
        isFalse,
      );
    });
  });

  test('Ort: erste Lieblingshaltestelle mit Position, auf ≈ 1 km gerundet', () {
    const noPos = Stop(id: 'a', name: 'Ohne');
    const bern = Stop(
      id: 'b',
      name: 'Bern, Zytglogge',
      latitude: 46.947843,
      longitude: 7.447505,
    );
    expect(weatherPositionFor(const []), isNull);
    expect(weatherPositionFor([const Favorite(stop: noPos)]), isNull);
    expect(
      weatherPositionFor([
        const Favorite(stop: noPos),
        const Favorite(stop: bern),
      ]),
      const GeoPoint(46.95, 7.45),
    );
  });

  group('Open-Meteo', () {
    test('Antwort mit Wettercode und Temperatur', () {
      expect(
        parseOpenMeteo(_fixture('open_meteo_current.json')),
        const Result<CurrentWeather>.ok((
          condition: WeatherCondition.cloudy,
          temperature: 4.2,
        )),
      );
    });

    test('echte Fehlerantwort (Tageslimit) und kaputte Antworten', () {
      for (final body in [
        _fixture('open_meteo_limit_exceeded.json'),
        'kein json',
        '[]',
        '{"current": 3}',
        '{"current": {"weather_code": 42}}',
        '{"current": {"temperature_2m": 4}}',
      ]) {
        expect(
          parseOpenMeteo(body).failureOrNull,
          Failure.invalidData,
          reason: body,
        );
      }
      expect(parseOpenMeteo('{"current": {"weather_code": 0}}').valueOrNull, (
        condition: WeatherCondition.clear,
        temperature: null,
      ));
    });

    test(
      'sendet nur gerundete Koordinaten, sonst nichts Persönliches',
      () async {
        late http.Request sent;
        final source = OpenMeteoWeatherSource(
          MockClient((request) async {
            sent = request;
            return http.Response.bytes(
              _fixture('open_meteo_current.json').codeUnits,
              200,
            );
          }),
        );
        final result = await source.current(const GeoPoint(47.3781, 8.5402));
        expect(result.valueOrNull?.condition, WeatherCondition.cloudy);
        expect(sent.url.host, 'api.open-meteo.com');
        expect(sent.url.queryParameters, {
          'latitude': '47.38',
          'longitude': '8.54',
          'current': 'weather_code,temperature_2m',
        });
        expect(sent.headers['User-Agent'], 'Oevi-App');
      },
    );

    Future<Failure?> failureFor(MockClientHandler handler) async =>
        (await OpenMeteoWeatherSource(
          MockClient(handler),
          timeout: const Duration(milliseconds: 20),
        ).current(_zurich)).failureOrNull;

    test('HTTP- und Netzfehler', () async {
      expect(
        await failureFor(
          (_) async =>
              http.Response(_fixture('open_meteo_limit_exceeded.json'), 429),
        ),
        Failure.rateLimited,
      );
      expect(
        await failureFor((_) async => http.Response('', 503)),
        Failure.serviceUnavailable,
      );
      expect(
        await failureFor((_) async => http.Response('{"error":true}', 400)),
        Failure.invalidData,
      );
      expect(
        await failureFor((_) => throw http.ClientException('weg')),
        Failure.offline,
      );
      expect(
        await failureFor((_) => Completer<http.Response>().future),
        Failure.offline,
      );
    });
  });

  group('CachedWeatherRepository', () {
    late FakeWeatherSource source;
    late SharedPrefsWeatherCache cache;
    var now = DateTime.utc(2026, 12, 3, 10);

    setUp(() async {
      SharedPreferences.setMockInitialValues({});
      cache = SharedPrefsWeatherCache(await SharedPreferences.getInstance());
      source = FakeWeatherSource(weather: cloudy4);
      now = DateTime.utc(2026, 12, 3, 10);
    });

    CachedWeatherRepository repo() =>
        CachedWeatherRepository(source: source, cache: cache, clock: () => now);

    test('höchstens eine Abfrage pro Stunde und Ort', () async {
      final r = repo();
      final first = (await r.load(_zurich)).valueOrNull!;
      expect(first.condition, WeatherCondition.cloudy);
      expect(first.temperature, 4.2);
      expect(first.fetchedAt, now);
      now = now.add(const Duration(minutes: 59));
      expect((await r.load(_zurich)).valueOrNull, first);
      expect(source.requests, [_zurich]);

      now = now.add(const Duration(minutes: 2));
      await r.load(_zurich);
      expect(source.requests, hasLength(2));

      await r.load(const GeoPoint(46.95, 7.45));
      expect(source.requests, hasLength(3));
    });

    test('gleichzeitige Anfragen teilen sich eine Abfrage', () async {
      final r = repo();
      await Future.wait([r.load(_zurich), r.load(_zurich)]);
      expect(source.requests, hasLength(1));
    });

    test('ohne Netz: alter Bericht bis 6 Stunden, danach Fehler', () async {
      final r = repo();
      await r.load(_zurich);
      source.weather = null;
      now = now.add(const Duration(hours: 5));
      expect(
        (await r.load(_zurich)).valueOrNull?.condition,
        WeatherCondition.cloudy,
      );
      now = now.add(const Duration(hours: 2));
      expect((await r.load(_zurich)).failureOrNull, Failure.offline);
      expect(
        (await r.load(const GeoPoint(1, 1))).failureOrNull,
        Failure.offline,
      );
    });

    test('kaputter Speicher wird ignoriert', () async {
      SharedPreferences.setMockInitialValues({
        SharedPrefsWeatherCache.key: '{kaputt',
      });
      final broken = SharedPrefsWeatherCache(
        await SharedPreferences.getInstance(),
      );
      expect(broken.load(), isNull);
    });
  });

  test('Standardquelle ist Open-Meteo (ohne Abfrage beim Erstellen)', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(
      container.read(weatherSourceProvider),
      isA<OpenMeteoWeatherSource>(),
    );
  });
}
