import 'package:ojp_client/src/models/ojp_exception.dart';
import 'package:xml/xml.dart';

/// Namespace von OJP.
const String ojpNamespace = 'http://www.vdv.de/ojp';

/// Namespace von SIRI.
const String siriNamespace = 'http://www.siri.org.uk/siri';

/// Parst [body] und wirft bei ungültigem XML eine [OjpParseException].
XmlDocument parseOjpDocument(String body) {
  try {
    final doc = XmlDocument.parse(body);
    if (doc.rootElement.localName != 'OJP') {
      throw OjpParseException(
        'Unerwartetes Wurzelelement <${doc.rootElement.localName}>',
      );
    }
    return doc;
  } on XmlException catch (e) {
    throw OjpParseException('Ungültiges XML: ${e.message}');
  }
}

/// Namespace-unabhängige Hilfen (OJP mischt `ojp:`- und `siri:`-Präfixe und
/// die Präfixe sind nicht garantiert).
extension OjpXmlElement on XmlElement {
  /// Direkte Kindelemente mit lokalem Namen [name].
  Iterable<XmlElement> childrenNamed(String name) =>
      childElements.where((e) => e.localName == name);

  /// Erstes direktes Kindelement mit lokalem Namen [name].
  XmlElement? child(String name) => childrenNamed(name).firstOrNull;

  /// Erstes direktes Kind aus [names] (in dieser Reihenfolge gesucht).
  XmlElement? firstChildOf(List<String> names) {
    for (final n in names) {
      final c = child(n);
      if (c != null) return c;
    }
    return null;
  }

  /// Alle Nachfahren mit lokalem Namen [name].
  Iterable<XmlElement> descendantsNamed(String name) =>
      descendantElements.where((e) => e.localName == name);

  /// SIRI-Untermodus eines `<Mode>`-Elements (z. B. `RailSubmode`).
  String? get submodeText {
    for (final c in childElements) {
      if (c.localName.endsWith('Submode')) {
        final t = _clean(c.innerText);
        if (t != null) return t;
      }
    }
    return null;
  }

  /// Getrimmter Text des direkten Kindes [name], leer → `null`.
  String? childText(String name) => _clean(child(name)?.innerText);

  /// Text eines mehrsprachigen Kindes (`<Name><Text>…</Text></Name>`).
  ///
  /// Bevorzugt [language], sonst den ersten vorhandenen Text.
  String? localizedText(List<String> names, {String language = 'de'}) {
    final container = firstChildOf(names);
    if (container == null) return null;
    final texts = container.childrenNamed('Text').toList();
    if (texts.isEmpty) return _clean(container.innerText);
    final lang = language.toLowerCase();
    // Manche Meldungen kommen mit `xml:lang="DE"` (gross geschrieben).
    final preferred = texts.where((t) => _langOf(t)?.toLowerCase() == lang);
    return _clean((preferred.firstOrNull ?? texts.first).innerText);
  }
}

/// Wert von `xml:lang` (unabhängig vom Präfix).
String? _langOf(XmlElement e) =>
    e.attributes.where((a) => a.name.local == 'lang').firstOrNull?.value;

String? _clean(String? s) {
  final t = s?.trim();
  return (t == null || t.isEmpty) ? null : t;
}

/// Parst einen ISO-8601-Zeitstempel nach UTC, ungültig → `null`.
DateTime? parseOjpTime(String? value) {
  if (value == null) return null;
  return DateTime.tryParse(value.trim())?.toUtc();
}

/// Ergebnis der Fehlerprüfung einer OJP-Delivery.
enum DeliveryStatus {
  /// Alles in Ordnung.
  ok,

  /// Gültige Antwort ohne Treffer.
  noResults,
}

/// Prüft `siri:ErrorCondition` in [delivery].
///
/// „Keine Treffer“-Meldungen gelten nicht als Fehler, alle anderen Fehler
/// werfen eine [OjpServiceException].
DeliveryStatus checkDelivery(XmlElement delivery) {
  final error = delivery.descendantsNamed('ErrorCondition').firstOrNull;
  if (error == null) return DeliveryStatus.ok;
  final text = [
    for (final e in error.descendantElements)
      if (e.childElements.isEmpty) e.innerText.trim(),
  ].where((t) => t.isNotEmpty).join(' ');
  final message = text.isEmpty ? 'Unbekannter OJP-Fehler' : text;
  if (_noResultsPattern.hasMatch(message)) return DeliveryStatus.noResults;
  throw OjpServiceException(message);
}

final RegExp _noResultsPattern = RegExp(
  'NO_?RESULTS|NO_?EVENTS?(_?FOUND)?|NOEVENT|LOCATIONUNKNOWN',
  caseSensitive: false,
);
