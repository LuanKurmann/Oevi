import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/router.dart';
import 'package:oevi/features/departures/presentation/departure_board_screen.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/features/stops/domain/stop.dart';

import '../../helpers/pump_app.dart';

void main() {
  testWidgets('Deep Link aus dem Widget öffnet die Tafel mit Namen', (
    tester,
  ) async {
    final hb = demoStop('Zürich HB');
    final container = await pumpOeviApp(
      tester,
      prefs: favoritePrefs([Favorite(stop: hb, label: 'Büro')]),
    );
    // So kommt der Pfad von Android (bereits dekodiert, ohne Query).
    container.read(routerProvider).go('/heute/haltestelle/${hb.id}');
    await settle(tester);
    final board = tester.widget<DepartureBoardScreen>(
      find.byType(DepartureBoardScreen),
    );
    expect(board.stop, hb);
    expect(find.text('Zürich HB'), findsWidgets);
  });

  testWidgets('unbekannte Haltestelle: Name aus der Adresse, sonst Kennung', (
    tester,
  ) async {
    final container = await pumpOeviApp(tester);
    container
        .read(routerProvider)
        .go('/heute/haltestelle/ch%3A1%3Asloid%3A7000?name=Bern');
    await settle(tester);
    expect(
      tester
          .widget<DepartureBoardScreen>(find.byType(DepartureBoardScreen))
          .stop,
      const Stop(id: 'ch:1:sloid:7000', name: 'Bern'),
    );
    container.read(routerProvider).go('/suchen/haltestelle/x1');
    await settle(tester);
    expect(
      tester
          .widget<DepartureBoardScreen>(find.byType(DepartureBoardScreen))
          .stop
          .name,
      'x1',
    );
    expect(find.byType(Scaffold), findsWidgets);
  });
}
