import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/domain/affected_disruption.dart';
import 'package:oevi/features/disruptions/domain/disruption.dart';
import 'package:oevi/features/disruptions/domain/resolved_disruptions.dart';
import 'package:oevi/features/disruptions/presentation/resolved_card.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/features/transit/data/shared_prefs_stores.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/pump_app.dart';

final _now = DateTime.utc(2026, 12, 4, 8);
const _bern = Favorite(
  stop: Stop(id: 'bern', name: 'Bern'),
);

const _running = Disruption(id: 'run', title: 'Tram 9 fährt nicht');
final _planned = Disruption(
  id: 'plan',
  title: 'Bauarbeiten am Wochenende',
  validity: [(start: DateTime.utc(2026, 12, 6), end: null)],
);

AffectedDisruption _affected(Disruption d) =>
    AffectedDisruption(disruption: d, favorites: const [_bern]);

ResolvedDisruption _entry(Disruption d, DateTime at, [List<String>? ids]) =>
    ResolvedDisruption(
      disruption: d,
      resolvedAt: at,
      favoriteIds: ids ?? ['bern'],
    );

void main() {
  group('rememberDisruptions', () {
    const empty = (
      seen: <ResolvedDisruption>[],
      resolved: <ResolvedDisruption>[],
    );

    test('laufend gesehen, dann weg → behoben', () {
      var m = rememberDisruptions(
        empty,
        [_affected(_running), _affected(_planned)],
        {'bern'},
        _now,
      );
      // Nur laufende werden gemerkt.
      expect(m.seen.map((s) => s.disruption.id), ['run']);
      expect(m.resolved, isEmpty);

      m = rememberDisruptions(m, const [], {
        'bern',
      }, _now.add(const Duration(minutes: 5)));
      expect(m.resolved.single.disruption.id, 'run');
      expect(
        m.resolved.single.resolvedAt,
        _now.add(const Duration(minutes: 5)),
      );
      expect(m.seen, isEmpty);

      // Bleibt 12 Stunden, danach weg.
      m = rememberDisruptions(m, const [], {
        'bern',
      }, _now.add(const Duration(hours: 6)));
      expect(m.resolved, hasLength(1));
      m = rememberDisruptions(m, const [], {
        'bern',
      }, _now.add(const Duration(hours: 13)));
      expect(m.resolved, isEmpty);
    });

    test('taucht sie wieder auf, ist sie nicht mehr behoben', () {
      final m = rememberDisruptions(
        (seen: const [], resolved: [_entry(_running, _now)]),
        [_affected(_running)],
        {'bern'},
        _now,
      );
      expect(m.resolved, isEmpty);
      expect(m.seen.single.disruption.id, 'run');
    });

    test('Favorit entfernt → nicht behoben, nur übrige Favoriten bleiben', () {
      final seen = (
        seen: [
          _entry(_running, _now, ['bern', 'thun']),
        ],
        resolved: <ResolvedDisruption>[],
      );
      expect(
        rememberDisruptions(seen, const [], {'zug'}, _now).resolved,
        isEmpty,
      );
      expect(
        rememberDisruptions(seen, const [], {
          'thun',
        }, _now).resolved.single.favoriteIds,
        ['thun'],
      );
    });

    test('kein Doppel, wenn sie schon als behoben gilt', () {
      final m = rememberDisruptions(
        (seen: [_entry(_running, _now)], resolved: [_entry(_running, _now)]),
        const [],
        {'bern'},
        _now,
      );
      expect(m.resolved, hasLength(1));
    });
  });

  test('ResolvedDisruption: JSON und Fehler', () {
    final r = _entry(_running, _now);
    expect(ResolvedDisruption.fromJson(r.toJson()), r);
    expect(ResolvedDisruption.fromJson(r.toJson()).favoriteIds, ['bern']);
    expect(r.hashCode, ResolvedDisruption.fromJson(r.toJson()).hashCode);
    expect(() => ResolvedDisruption.fromJson(const {}), throwsFormatException);
    expect(
      ResolvedDisruption.fromJson({...r.toJson(), 'favorites': 3}).favoriteIds,
      isEmpty,
    );
  });

  group('Speicher und Notifier', () {
    Future<ProviderContainer> make(Map<String, Object> prefs) async {
      SharedPreferences.setMockInitialValues({
        ...favoritePrefs([_bern]),
        ...prefs,
      });
      final c = ProviderContainer(
        overrides: [
          sharedPreferencesProvider.overrideWithValue(
            await SharedPreferences.getInstance(),
          ),
          clockProvider.overrideWithValue(() => _now),
        ],
      );
      addTearDown(c.dispose);
      return c;
    }

    test('kaputter oder leerer Speicher', () async {
      for (final raw in ['{kaputt', '{"seen": 1}']) {
        final c = await make({SharedPrefsDisruptionMemoryStore.key: raw});
        expect(c.read(resolvedDisruptionsProvider), isEmpty);
      }
    });

    test('beobachten nur bei vollständigem Stand, ausblenden', () async {
      final c = await make({
        SharedPrefsDisruptionMemoryStore.key: jsonEncode({
          'seen': [_entry(_running, _now).toJson()],
          'resolved': [
            _entry(_planned, _now.subtract(const Duration(hours: 13))).toJson(),
          ],
        }),
      });
      // Abgelaufene Behobene werden beim Start ausgeblendet.
      expect(c.read(resolvedDisruptionsProvider), isEmpty);
      final notifier = c.read(resolvedDisruptionsProvider.notifier);

      await notifier.observe((items: const [], complete: false));
      expect(c.read(resolvedDisruptionsProvider), isEmpty);

      await notifier.observe((items: const [], complete: true));
      expect(c.read(resolvedDisruptionsProvider).single.disruption.id, 'run');

      await notifier.dismiss('run');
      expect(c.read(resolvedDisruptionsProvider), isEmpty);
      // Gespeichert.
      final stored = SharedPrefsDisruptionMemoryStore(
        c.read(sharedPreferencesProvider),
      ).load();
      expect(stored.resolved, isEmpty);
    });
  });

  group('In der App', () {
    Map<String, Object> remembered() => {
      ...favoritePrefs([Favorite(stop: demoStop('Bern'), label: 'Zuhause')]),
      SharedPrefsDisruptionMemoryStore.key: jsonEncode({
        'seen': [
          _entry(_running, fixedNow.toUtc(), [demoStop('Bern').id]).toJson(),
        ],
        'resolved': const <Object>[],
      }),
    };

    testWidgets('verschwundene Störung erscheint als „Behoben“', (
      tester,
    ) async {
      await pumpOeviApp(tester, prefs: remembered());
      await tester.tap(find.text('Störungen').last);
      await settle(tester);
      expect(find.byType(ResolvedCard), findsOneWidget);
      expect(find.text('Behoben'), findsOneWidget);
      expect(find.text('Tram 9 fährt nicht'), findsOneWidget);
      expect(find.text('Betraf Zuhause'), findsOneWidget);
      // Darunter: alles im Lot.
      expect(find.text('Alles im Lot'), findsOneWidget);

      await tester.tap(find.byTooltip('Ausblenden'));
      await settle(tester);
      expect(find.byType(ResolvedCard), findsNothing);
      expect(find.text('Alles im Lot'), findsOneWidget);
    });

    testWidgets('Haken ploppt mit Animation auf', (tester) async {
      await pumpOeviApp(tester, prefs: remembered());
      tester.platformDispatcher.clearAccessibilityFeaturesTestValue();
      await tester.tap(find.text('Störungen').last);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      final scale = tester.widget<ScaleTransition>(
        find
            .descendant(
              of: find.byType(ResolvedCard),
              matching: find.byType(ScaleTransition),
            )
            .first,
      );
      expect(scale.scale.value, lessThan(0.5));
      await tester.pump(ResolvedCard.duration);
      expect(scale.scale.value, closeTo(1, 0.01));
    });

    for (final dark in [false, true]) {
      testWidgets('erfüllt die Richtlinien${dark ? ' (dunkel)' : ''}', (
        tester,
      ) async {
        final handle = tester.ensureSemantics();
        await pumpOeviApp(
          tester,
          prefs: {...remembered(), if (dark) 'settings.themeMode': 'dark'},
        );
        await tester.tap(find.text('Störungen').last);
        await settle(tester);
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        expect(
          find.bySemanticsLabel(RegExp('^Behoben. Tram 9 fährt nicht')),
          findsOneWidget,
        );
        handle.dispose();
      });
    }
  });
}
