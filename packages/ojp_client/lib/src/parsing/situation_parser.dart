import 'package:ojp_client/src/models/situation.dart';
import 'package:ojp_client/src/xml/xml_helpers.dart';
import 'package:xml/xml.dart';

/// Liest alle `PtSituation` unterhalb von [root]. Doppelte Meldungen (gleiche
/// `SituationNumber`) werden zusammengeführt, die höchste Version gilt.
List<Situation> parseSituations(XmlElement root, {String language = 'de'}) {
  final byId = <String, Situation>{};
  for (final el in root.descendantsNamed('PtSituation')) {
    final s = _parseSituation(el, language);
    if (s == null) continue;
    final known = byId[s.id];
    if (known == null || (s.version ?? 0) >= (known.version ?? 0)) {
      byId[s.id] = s;
    }
  }
  return byId.values.toList(growable: false);
}

Situation? _parseSituation(XmlElement el, String language) {
  final id = el.childText('SituationNumber');
  if (id == null) return null;
  final action = _textAction(el);
  String? text(String name) => action == null
      ? null
      : _localizedSiriText(action.descendantsNamed(name), language);

  final lines = <String>[];
  final stops = <String>[];
  for (final affects in el.descendantsNamed('Affects')) {
    for (final n in affects.descendantsNamed('PublishedLineName')) {
      final t = n.innerText.trim();
      if (t.isNotEmpty && !lines.contains(t)) lines.add(t);
    }
    for (final n in affects.descendantsNamed('PlaceName')) {
      final t = n.innerText.trim();
      if (t.isNotEmpty && !stops.contains(t)) stops.add(t);
    }
  }

  return Situation(
    id: id,
    version: int.tryParse(el.childText('Version') ?? ''),
    cause: el.childText('AlertCause'),
    severity: el.childText('Severity'),
    priority: int.tryParse(el.childText('Priority') ?? ''),
    planned: el.childText('Planned')?.toLowerCase() == 'true',
    validity: [for (final p in el.childrenNamed('ValidityPeriod')) ?_period(p)],
    publication: _period(el.child('PublicationWindow')),
    summary: text('SummaryText'),
    reason: text('ReasonText'),
    description: text('DescriptionText'),
    consequence: text('ConsequenceText'),
    recommendation: text('RecommendationText'),
    duration: text('DurationText'),
    affectedLines: lines,
    affectedStops: stops,
  );
}

/// Bevorzugt die Information für die allgemeine Sicht (`general`), sonst
/// die erste mit Text.
XmlElement? _textAction(XmlElement situation) {
  final actions = situation
      .descendantsNamed('PassengerInformationAction')
      .where((a) => a.descendantsNamed('SummaryText').isNotEmpty)
      .toList();
  return actions
          .where(
            (a) => a
                .childrenNamed('Perspective')
                .any((p) => p.innerText.trim() == 'general'),
          )
          .firstOrNull ??
      actions.firstOrNull;
}

/// Text in [language] (Gross-/Kleinschreibung egal), sonst der erste.
/// Mehrere Texte derselben Sprache werden mit Zeilenumbruch verbunden.
String? _localizedSiriText(Iterable<XmlElement> texts, String language) {
  final all = texts.where((t) => t.innerText.trim().isNotEmpty).toList();
  if (all.isEmpty) return null;
  String? lang(XmlElement e) => e.attributes
      .where((a) => a.name.local == 'lang')
      .firstOrNull
      ?.value
      .toLowerCase();
  final preferred = all.where((t) => lang(t) == language.toLowerCase());
  final chosen = preferred.isNotEmpty
      ? preferred
      : all.where((t) => lang(t) == lang(all.first));
  return chosen.map((t) => t.innerText.trim()).toSet().join('\n');
}

SituationPeriod? _period(XmlElement? el) {
  final start = parseOjpTime(el?.childText('StartTime'));
  if (start == null) return null;
  return SituationPeriod(start, parseOjpTime(el?.childText('EndTime')));
}
