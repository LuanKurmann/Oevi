import 'package:material_ui/material_ui.dart';
import 'package:oevi/core/failure.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Farbe eines Verkehrsmittels (Linien-Badge, Piktogramm).
Color modeColor(TransitMode mode) => switch (mode) {
  TransitMode.train => OeviModeColors.train,
  TransitMode.sbahn => OeviModeColors.sbahn,
  TransitMode.tram => OeviModeColors.tram,
  TransitMode.bus => OeviModeColors.bus,
  TransitMode.ship => OeviModeColors.ship,
  TransitMode.cablecar => OeviModeColors.cablecar,
  TransitMode.funicular => OeviModeColors.funicular,
  TransitMode.cogwheel => OeviModeColors.cogwheel,
  TransitMode.metro => OeviModeColors.metro,
  TransitMode.other => OeviPalette.rail,
};

/// Name eines Verkehrsmittels.
String modeLabel(AppLocalizations l10n, TransitMode mode) => switch (mode) {
  TransitMode.train => l10n.modeTrain,
  TransitMode.sbahn => l10n.modeSbahn,
  TransitMode.tram => l10n.modeTram,
  TransitMode.bus => l10n.modeBus,
  TransitMode.ship => l10n.modeShip,
  TransitMode.cablecar => l10n.modeCablecar,
  TransitMode.funicular => l10n.modeFunicular,
  TransitMode.cogwheel => l10n.modeCogwheel,
  TransitMode.metro => l10n.modeMetro,
  TransitMode.other => l10n.modeOther,
};

/// Bahn-artige Verkehrsmittel haben Gleise, die übrigen Kanten.
bool hasPlatforms(TransitMode mode) =>
    mode == TransitMode.train ||
    mode == TransitMode.sbahn ||
    mode == TransitMode.cogwheel;

/// Rundes Verkehrsmittel-Piktogramm (dekorativ).
class TransitPictogram extends StatelessWidget {
  const new(this.mode, {super.key, this.size = 32});

  final TransitMode mode;
  final double size;

  @override
  Widget build(BuildContext context) {
    if (mode == TransitMode.other) {
      return ExcludeSemantics(
        child: Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: modeColor(mode),
            borderRadius: BorderRadius.circular(size * 0.28),
          ),
          child: Icon(
            Icons.directions_transit_rounded,
            color: Colors.white,
            size: size * 0.6,
          ),
        ),
      );
    }
    return OeviIllustration(
      OeviAssets.pictogram(mode.name),
      width: size,
      height: size,
    );
  }
}

/// Linienbezeichnung als farbiges Schild („IC 1“, „9“).
class LineBadge extends StatelessWidget {
  const new({required this.line, required this.mode, super.key});

  final String line;
  final TransitMode mode;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: Container(
      constraints: const BoxConstraints(minWidth: 46),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: modeColor(mode),
        borderRadius: BorderRadius.circular(OeviRadius.sm),
      ),
      child: Text(
        line,
        textAlign: TextAlign.center,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.labelLarge
            ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
      ),
    ),
  );
}

/// Titel und Text zu einem Fehler.
(String, String) failureTexts(AppLocalizations l10n, Failure failure) =>
    switch (failure) {
      Failure.offline => (l10n.failureOfflineTitle, l10n.failureOfflineMessage),
      Failure.rateLimited => (
        l10n.failureRateLimitedTitle,
        l10n.failureRateLimitedMessage,
      ),
      Failure.unauthorized => (
        l10n.failureUnauthorizedTitle,
        l10n.failureUnauthorizedMessage,
      ),
      Failure.serviceUnavailable => (
        l10n.failureServiceTitle,
        l10n.failureServiceMessage,
      ),
      Failure.invalidData => (
        l10n.failureInvalidTitle,
        l10n.failureInvalidMessage,
      ),
      Failure.unknown => (l10n.failureUnknownTitle, l10n.failureUnknownMessage),
    };

/// Illustration zu einem Fehler.
String failureIllustration(Failure failure) => switch (failure) {
  Failure.offline => OeviAssets.offline,
  Failure.rateLimited ||
  Failure.serviceUnavailable => OeviAssets.mascot('worried'),
  _ => OeviAssets.mascot('sad'),
};

/// Uhrzeit im 24-Stunden-Format („14:05“).
String formatClock(BuildContext context, DateTime time) =>
    MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay.fromDateTime(time.toLocal()),
      alwaysUse24HourFormat: true,
    );
