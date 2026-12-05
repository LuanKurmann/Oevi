import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Herausgeber von Övi (Impressum, Kontakt für Datenschutzfragen).
abstract final class LegalInfo {
  static const publisher = 'Luan Kurmann';
  static const email = 'luan@kurmann.dev';

  /// Vollständige Texte liegen auf dem Övi-Server.
  static const site = 'https://oevi.kurmann.dev';

  static const _languages = {'de', 'fr', 'it', 'en'};

  static Uri page(String path, String languageCode) => Uri.parse('$site/$path')
      .replace(
        queryParameters: {
          'lang': _languages.contains(languageCode) ? languageCode : 'de',
        },
      );

  static Uri privacy(String languageCode) => page('datenschutz', languageCode);
  static Uri imprint(String languageCode) => page('impressum', languageCode);
  static Uri mail() => Uri(scheme: 'mailto', path: email);
}

/// Öffnet einen Link ausserhalb der App; `false`, wenn das nicht ging.
typedef LinkOpener = Future<bool> Function(Uri uri);

/// In Tests austauschbar, damit nie ein Browser startet.
final linkOpenerProvider = Provider<LinkOpener>(
  (ref) =>
      (uri) => launchUrl(uri, mode: LaunchMode.externalApplication),
);
