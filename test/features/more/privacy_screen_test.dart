import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/app/routes.dart';
import 'package:oevi/core/links/legal_links.dart';
import 'package:oevi/features/more/presentation/privacy_screen.dart';

import '../../helpers/pump_app.dart';

void main() {
  test('Links zeigen auf den Övi-Server in der passenden Sprache', () {
    expect(
      LegalInfo.privacy('fr').toString(),
      'https://oevi.kurmann.dev/datenschutz?lang=fr',
    );
    expect(
      LegalInfo.imprint('rm').toString(),
      'https://oevi.kurmann.dev/impressum?lang=de',
    );
    expect(LegalInfo.mail().toString(), 'mailto:luan@kurmann.dev');
  });

  Future<void> openPrivacy(WidgetTester tester) async {
    GoRouter.of(tester.element(find.byType(Scaffold).first)).go(Routes.privacy);
    await settle(tester);
    expect(find.byType(PrivacyScreen), findsOneWidget);
  }

  testWidgets('Verantwortlicher sichtbar, Links öffnen den Browser', (
    tester,
  ) async {
    final opened = <Uri>[];
    await pumpOeviApp(
      tester,
      size: const Size(390, 2000),
      openLink: (uri) async {
        opened.add(uri);
        return true;
      },
    );
    await openPrivacy(tester);
    expect(find.textContaining('Luan Kurmann, Schweiz'), findsOneWidget);

    await tester.tap(find.text('Vollständige Datenschutzerklärung'));
    await tester.tap(find.text('Impressum'));
    await tester.tap(find.text('E-Mail schreiben'));
    await settle(tester);
    expect(opened.map((u) => u.toString()), [
      'https://oevi.kurmann.dev/datenschutz?lang=de',
      'https://oevi.kurmann.dev/impressum?lang=de',
      'mailto:luan@kurmann.dev',
    ]);
    expect(find.byType(SnackBar), findsNothing);
  });

  testWidgets('ohne Browser erscheint ein Hinweis mit der Adresse', (
    tester,
  ) async {
    await pumpOeviApp(
      tester,
      size: const Size(390, 2000),
      locale: const Locale('en'),
      openLink: (_) => throw StateError('kein Browser'),
    );
    await openPrivacy(tester);
    expect(find.textContaining('Luan Kurmann, Switzerland'), findsOneWidget);
    await tester.tap(find.text('Legal notice'));
    await settle(tester);
    expect(
      find.text(
        'Could not open the link: https://oevi.kurmann.dev/impressum?lang=en',
      ),
      findsOneWidget,
    );
  });

  testWidgets('Fehlschlag ohne Ausnahme zeigt ebenfalls den Hinweis', (
    tester,
  ) async {
    await pumpOeviApp(
      tester,
      size: const Size(390, 2000),
      openLink: (_) async => false,
    );
    await openPrivacy(tester);
    await tester.tap(find.text('E-Mail schreiben'));
    await settle(tester);
    expect(
      find.text('Link konnte nicht geöffnet werden: luan@kurmann.dev'),
      findsOneWidget,
    );
  });

  test('Standard-Öffner ist hinterlegt', () {
    final container = ProviderContainer();
    addTearDown(container.dispose);
    expect(container.read(linkOpenerProvider), isA<LinkOpener>());
  });
}
