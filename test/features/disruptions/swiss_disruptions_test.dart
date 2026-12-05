import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/core/result.dart';
import 'package:oevi/features/disruptions/application/disruption_providers.dart';
import 'package:oevi/features/disruptions/data/server_disruption_feed.dart';
import 'package:oevi/features/disruptions/domain/disruption_feed.dart';
import 'package:oevi/features/disruptions/presentation/disruption_card.dart';
import 'package:oevi/features/disruptions/presentation/disruption_sheet.dart';
import 'package:oevi/features/disruptions/presentation/swiss_disruptions_screen.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';
import 'package:oevi/features/transit/data/demo_transit_gateway.dart';

import '../../helpers/pump_app.dart';

class SwissFeed implements DisruptionFeed {
  new(this.answer);
  Result<NetworkDisruptions> Function() answer;
  int calls = 0;

  @override
  Future<Result<NetworkDisruptions>> fetch({
    required String language,
    Set<String> stops = const {},
  }) async {
    calls++;
    return answer();
  }
}

Result<NetworkDisruptions> realSwiss() => parseServerDisruptions(
  File('test/fixtures/real_server_disruptions_de.json').readAsStringSync(),
);

Future<void> pumpSwiss(WidgetTester tester, SwissFeed feed) => pumpOeviApp(
  tester,
  size: const Size(390, 1400),
  now: DateTime.utc(2026, 12, 5, 19, 10),
  overrides: [
    disruptionFeedProvider.overrideWithValue(feed),
    transitGatewayProvider.overrideWithValue(
      DemoTransitGateway(clock: () => fixedNow, latency: Duration.zero),
    ),
  ],
);

void main() {
  testWidgets('Eintrag, Liste, Filter, Detail', (tester) async {
    final feed = SwissFeed(realSwiss);
    await pumpSwiss(tester, feed);
    await tester.tap(find.text('Störungen'));
    await settle(tester);
    expect(find.text('Ganze Schweiz'), findsOneWidget);
    expect(find.text('16 Meldungen'), findsOneWidget);

    await tester.tap(find.text('Ganze Schweiz'));
    await settle(tester);
    expect(find.byType(SwissDisruptionsScreen), findsOneWidget);
    expect(find.byType(DisruptionCard), findsWidgets);

    await tester.enterText(find.byType(TextField), 'm2');
    await settle(tester);
    expect(find.byType(DisruptionCard), findsOneWidget);
    await tester.tap(find.byType(DisruptionCard));
    await settle(tester);
    expect(find.byType(DisruptionDetail), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await settle(tester);

    await tester.enterText(find.byType(TextField), 'Gibtsnicht');
    await settle(tester);
    expect(find.text('Keine passende Meldung'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await settle(tester);
    final before = feed.calls;
    await tester.fling(
      find.byType(DisruptionCard).first,
      const Offset(0, 600),
      1000,
    );
    await settle(tester);
    expect(feed.calls, greaterThan(before));
  });

  testWidgets('Dienst nicht verfügbar, erneut versuchen', (tester) async {
    final feed = SwissFeed(() => const Result.err(Failure.offline));
    await pumpSwiss(tester, feed);
    await tester.tap(find.text('Störungen'));
    await settle(tester);
    expect(find.text('Ganze Schweiz'), findsOneWidget);
    await tester.tap(find.text('Ganze Schweiz'));
    await settle(tester);
    expect(find.text('Störungsdienst gerade nicht verfügbar'), findsOneWidget);
    feed.answer = realSwiss;
    await tester.tap(find.text('Nochmals versuchen'));
    await settle(tester);
    expect(find.byType(DisruptionCard), findsWidgets);
  });

  testWidgets('ohne Server kein Eintrag', (tester) async {
    await pumpOeviApp(tester);
    await tester.tap(find.text('Störungen'));
    await settle(tester);
    expect(find.text('Ganze Schweiz'), findsNothing);
  });
}
