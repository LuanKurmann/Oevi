import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/departures/domain/departure.dart';
import 'package:oevi/features/departures/domain/departure_board.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/home_widgets/application/widget_sync.dart';
import 'package:oevi/features/home_widgets/data/platform_widget_bridge.dart';
import 'package:oevi/features/home_widgets/domain/widget_snapshot.dart';
import 'package:oevi/features/routines/domain/routine.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

final _now = DateTime.utc(2026, 12, 4, 6, 40);

Departure _dep(
  String id,
  String line,
  TransitMode mode,
  int inMinutes, {
  int delay = 0,
  bool cancelled = false,
  String? quay,
  String? newQuay,
  List<String> disruptions = const [],
}) {
  final planned = _now.add(Duration(minutes: inMinutes));
  return Departure(
    id: id,
    line: line,
    mode: mode,
    destination: _destinations[line] ?? 'Ziel $line',
    plannedTime: planned,
    estimatedTime: cancelled ? null : planned.add(Duration(minutes: delay)),
    cancelled: cancelled,
    plannedQuay: quay,
    estimatedQuay: newQuay,
    disruptionIds: disruptions,
  );
}

const _destinations = {
  '6': 'Fischermätteli',
  '7': 'Bümpliz',
  '12': 'Zentrum Paul Klee',
  'IC 1': 'St. Gallen',
  'S3': 'Wetzikon',
};

const _bern = Favorite(
  stop: Stop(id: 'bern', name: 'Bern, Zytglogge'),
  label: 'Zuhause',
  emoji: '🏠',
);
const _hb = Favorite(
  stop: Stop(id: 'hb', name: 'Zürich HB'),
  filter: DepartureFilter(modes: {TransitMode.sbahn}),
);
const _empty = Favorite(
  stop: Stop(id: 'leer', name: 'Ohne Tafel'),
);

/// Mo–Fr 07:30–08:15 (Ortszeit) ab Zürich HB, nur S-Bahn.
const _arbeit = Routine(
  id: 'arbeit',
  stop: Stop(id: 'hb', name: 'Zürich HB'),
  name: 'Zur Arbeit',
  emoji: '💼',
  startMinute: 7 * 60 + 30,
  endMinute: 8 * 60 + 15,
  filter: DepartureFilter(modes: {TransitMode.sbahn}),
);

DepartureBoard? _boards(String id) => switch (id) {
  'bern' => DepartureBoard(
    stopId: 'bern',
    fetchedAt: _now.subtract(const Duration(minutes: 1)),
    departures: [
      _dep('gone', '6', TransitMode.tram, -5),
      _dep(
        'a',
        '7',
        TransitMode.tram,
        3,
        delay: 2,
        quay: 'A',
        disruptions: ['fest'],
      ),
      _dep('b', '12', TransitMode.bus, 6, cancelled: true, quay: 'C'),
    ],
    disruptions: const [
      Disruption(id: 'fest', title: 'Umzug in der Altstadt', severe: true),
    ],
  ),
  'hb' => DepartureBoard(
    stopId: 'hb',
    fetchedAt: _now,
    departures: [
      _dep('c', 'IC 1', TransitMode.train, 4, quay: '33'),
      _dep('d', 'S3', TransitMode.sbahn, 5, quay: '41/42', newQuay: '44'),
    ],
  ),
  _ => null,
};

/// Einfacher Prüfer für das Schema (type, required, properties,
/// additionalProperties, items, maxItems, const, enum).
List<String> validate(Object? value, Map<String, Object?> schema, String path) {
  final errors = <String>[];
  final type = schema['type'];
  final ok = switch (type) {
    'object' => value is Map,
    'array' => value is List,
    'string' => value is String,
    'integer' => value is int,
    'boolean' => value is bool,
    _ => true,
  };
  if (!ok) return ['$path: erwartet $type, ist ${value.runtimeType}'];
  final allowed = schema['enum'] as List?;
  if (allowed != null && !allowed.contains(value)) {
    errors.add('$path: nicht erlaubt: $value');
  }
  if (schema.containsKey('const') && schema['const'] != value) {
    errors.add('$path: erwartet ${schema['const']}');
  }
  if (value is Map) {
    final props = (schema['properties'] as Map?)?.cast<String, Object?>() ?? {};
    for (final r in (schema['required'] as List?) ?? const []) {
      if (!value.containsKey(r)) errors.add('$path.$r fehlt');
    }
    for (final MapEntry(:key, value: v) in value.entries) {
      final sub = props[key];
      if (sub == null) {
        if (schema['additionalProperties'] == false) {
          errors.add('$path.$key ist nicht erlaubt');
        }
      } else {
        errors.addAll(validate(v, (sub as Map).cast(), '$path.$key'));
      }
    }
  }
  if (value is List) {
    final max = schema['maxItems'] as int?;
    if (max != null && value.length > max) errors.add('$path: zu viele');
    final items = (schema['items'] as Map?)?.cast<String, Object?>();
    if (items != null) {
      for (final (i, v) in value.indexed) {
        errors.addAll(validate(v, items, '$path[$i]'));
      }
    }
  }
  return errors;
}

void main() {
  final schema = jsonDecode(
    File('docs/widget_snapshot.schema.json').readAsStringSync(),
  ) as Map<String, Object?>;

  Map<String, Object?> example() => buildWidgetSnapshot(
    favorites: const [_bern, _hb, _empty],
    boardFor: _boards,
    now: _now,
    routines: const [_arbeit],
    language: 'de',
  );

  test('Snapshot: Inhalt, Filter, abgefahrene weg, Störung', () {
    final s = example();
    expect(s['v'], 1);
    expect(s['lang'], 'de');
    final favs = (s['favorites']! as List).cast<Map<String, Object?>>();
    expect(favs.map((f) => f['title']), [
      'Zuhause',
      'Zürich HB',
      'Ohne Tafel',
      'Zur Arbeit',
    ]);
    // Routine: eigene Kennung, Zeitfenster und ihr Filter.
    final arbeit = favs[3];
    expect(arbeit['id'], 'routine:arbeit');
    expect(arbeit['stopId'], 'hb');
    expect(arbeit['emoji'], '💼');
    expect(arbeit['window'], {
      'days': [1, 2, 3, 4, 5],
      'start': 450,
      'end': 495,
      'delay': 3,
    });
    expect(
      (arbeit['departures']! as List).cast<Map<String, Object?>>().map(
        (d) => d['line'],
      ),
      ['S3'],
    );
    expect(favs[0].containsKey('window'), isFalse);
    final bern = favs[0];
    expect(bern['emoji'], '🏠');
    expect(bern['stale'], isFalse);
    expect(bern['disruption'], {
      'title': 'Umzug in der Altstadt',
      'severe': true,
    });
    final deps = (bern['departures']! as List).cast<Map<String, Object?>>();
    expect(deps.map((d) => d['line']), ['7', '12']);
    expect(deps[0]['delay'], 2);
    expect(deps[0]['disruption'], isTrue);
    expect(deps[0]['color'], '#0E7C86');
    expect(deps[1]['cancelled'], isTrue);
    // Filter „nur S-Bahn“.
    final hb = (favs[1]['departures']! as List).cast<Map<String, Object?>>();
    expect(hb.single['line'], 'S3');
    expect(hb.single['quayChanged'], isTrue);
    // Ohne Tafel: leer und als veraltet markiert.
    expect(favs[2]['departures'], isEmpty);
    expect(favs[2]['stale'], isTrue);
    expect(favs[2].containsKey('updatedAt'), isFalse);
  });

  test('erfüllt das JSON-Schema (Vertrag mit Kotlin und Swift)', () {
    expect(validate(example(), schema, r'$'), isEmpty);
    // Der Prüfer erkennt Fehler.
    expect(validate({'v': 2, 'x': 1}, schema, r'$'), hasLength(4));
    expect(validate('x', schema, r'$'), hasLength(1));
    expect(validate({...example(), 'lang': 'rm'}, schema, r'$'), hasLength(1));
    final paused = buildWidgetSnapshot(
      favorites: const [],
      boardFor: _boards,
      now: _now,
      routines: [_arbeit.copyWith(pausedOn: '2026-12-04')],
    );
    expect(validate(paused, schema, r'$'), isEmpty);
    expect(
      ((paused['favorites']! as List).single as Map)['window'],
      containsPair('pausedOn', '2026-12-04'),
    );
    // Ohne Sprache gilt die Systemsprache.
    final noLang = buildWidgetSnapshot(
      favorites: const [_bern],
      boardFor: _boards,
      now: _now,
    );
    expect(noLang.containsKey('lang'), isFalse);
    expect(validate(noLang, schema, r'$'), isEmpty);
  });

  test('Beispiel-Datei für die nativen Tests ist aktuell', () {
    final file = File('android/app/src/test/resources/widget_snapshot.json');
    final expected = const JsonEncoder.withIndent('  ').convert(example());
    if (Platform.environment['UPDATE_WIDGET_SNAPSHOT'] == '1') {
      file
        ..createSync(recursive: true)
        ..writeAsStringSync('$expected\n');
    }
    expect(file.readAsStringSync(), '$expected\n');
  });

  test('Linienfarben aus den Tokens', () {
    for (final m in TransitMode.values) {
      expect(widgetModeColor(m), matches(RegExp(r'^#[0-9A-F]{6}$')));
    }
    expect(widgetModeColor(TransitMode.other), '#6B7A8F');
  });

  test('höchstens 8 Favoriten', () {
    final many = [
      for (var i = 0; i < 12; i++)
        Favorite(
          stop: Stop(id: '$i', name: 'S$i'),
        ),
    ];
    final s = buildWidgetSnapshot(
      favorites: many,
      boardFor: (_) => null,
      now: _now,
    );
    expect(s['favorites'], hasLength(widgetMaxFavorites));
  });

  group('Brücke', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];

    tearDown(() {
      calls.clear();
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PlatformWidgetBridge.channel, null);
    });

    test('übergibt den Snapshot, schluckt Plattformfehler', () async {
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(PlatformWidgetBridge.channel, (c) async {
            calls.add(c);
            if (c.arguments == 'kaputt') throw PlatformException(code: 'x');
            return null;
          });
      const bridge = PlatformWidgetBridge();
      await bridge.publish('{"v":1}');
      expect(calls.single.method, 'update');
      expect(calls.single.arguments, '{"v":1}');
      await bridge.publish('kaputt');
    });

    test('ohne Plattform still', () async {
      await const PlatformWidgetBridge().publish('{}');
    });
  });

  group('Drosselung', () {
    late _Bridge bridge;
    late DateTime now;
    late ProviderContainer c;

    setUp(() async {
      SharedPreferences.setMockInitialValues(favoritePrefs([_bern]));
      final prefs = await SharedPreferences.getInstance();
      bridge = _Bridge();
      now = _now;
      c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(prefs),
          clockProvider.overrideWithValue(() => now),
          widgetBridgeProvider.overrideWithValue(bridge),
          contentLanguageProvider.overrideWithValue('fr'),
        ],
      );
      addTearDown(c.dispose);
    });

    test('höchstens einmal pro Minute, gleiche Inhalte nur einmal', () async {
      final sync = c.read(widgetSyncProvider.notifier);
      await sync.schedule();
      expect(bridge.published, hasLength(1));
      now = now.add(const Duration(seconds: 20));
      await sync.schedule();
      expect(bridge.published, hasLength(1));
      // Beim Verlassen der App wird nachgeholt – Inhalt gleich → nichts.
      await sync.flush();
      expect(bridge.published, hasLength(1));
      // Ohne neue Daten bleibt flush still.
      await sync.flush();
      expect(c.read(widgetSyncProvider), now);
      // Erzwingen (z. B. nach Änderung der Favoriten) übergibt sofort –
      // aber gleiche Inhalte nicht doppelt.
      now = now.add(const Duration(minutes: 2));
      await sync.flush(force: true);
      expect(bridge.published, hasLength(1));
      final snapshot =
          jsonDecode(bridge.published.single) as Map<String, Object?>;
      expect(snapshot['v'], 1);
      // Sprache der App, nicht die des Systems.
      expect(snapshot['lang'], 'fr');
    });

    test('flush vor der ersten Übergabe übergibt sofort', () async {
      await c.read(widgetSyncProvider.notifier).flush();
      expect(bridge.published, hasLength(1));
    });

    test('Standard-Brücke ist der Plattformkanal', () {
      final plain = ProviderContainer();
      addTearDown(plain.dispose);
      expect(plain.read(widgetBridgeProvider), isA<PlatformWidgetBridge>());
    });
  });
}

class _Bridge implements WidgetBridge {
  final List<String> published = [];

  @override
  Future<void> publish(String snapshotJson) async =>
      published.add(snapshotJson);
}
