import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/widgets/live_refresh.dart';

void main() {
  Widget host({
    required bool visible,
    required VoidCallback onRefresh,
    required ValueSetter<int> onBuild,
  }) {
    var builds = 0;
    return MaterialApp(
      home: TickerMode(
        enabled: visible,
        child: LiveRefresh(
          tick: const Duration(seconds: 1),
          refreshEvery: const Duration(seconds: 2),
          onRefresh: onRefresh,
          builder: (_) {
            onBuild(++builds);
            return const SizedBox();
          },
        ),
      ),
    );
  }

  testWidgets('tickt und aktualisiert nur, solange sichtbar', (tester) async {
    var refreshes = 0;
    var builds = 0;
    await tester.pumpWidget(
      host(
        visible: true,
        onRefresh: () => refreshes++,
        onBuild: (b) => builds = b,
      ),
    );
    await tester.pump(const Duration(seconds: 1));
    expect((refreshes, builds), (0, 2));
    await tester.pump(const Duration(seconds: 1));
    expect(refreshes, 1);

    await tester.pumpWidget(
      host(visible: false, onRefresh: () => refreshes++, onBuild: (_) {}),
    );
    await tester.pump(const Duration(seconds: 5));
    expect(refreshes, 1, reason: 'unsichtbar → keine Abfragen');
  });

  testWidgets('im Hintergrund pausiert, beim Zurückkehren sofort frisch', (
    tester,
  ) async {
    var refreshes = 0;
    await tester.pumpWidget(
      host(visible: true, onRefresh: () => refreshes++, onBuild: (_) {}),
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump(const Duration(seconds: 5));
    expect(refreshes, 0);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(refreshes, 1);
    await tester.pumpWidget(const SizedBox());
  });
}
