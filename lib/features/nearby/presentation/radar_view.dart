import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/presentation/transit_visuals.dart';
import 'package:oevi/features/nearby/domain/nearby_stop.dart';
import 'package:oevi/features/stops/domain/stop.dart';

/// Radar „In der Nähe“: Wellen breiten sich um einen Pin aus, die
/// Haltestellen ploppen an ihrer echten Richtung und (skalierten) Entfernung
/// auf. Bei „Bewegung reduzieren“ steht alles still und ist sofort da.
///
/// Rein dekorativ für Screenreader: Die Liste darunter enthält dieselben
/// Haltestellen mit Entfernung.
class RadarView extends StatefulWidget {
  const new({
    required this.semanticsLabel,
    super.key,
    this.stops = const [],
    this.rangeMeters = 1000,
    this.scanning = false,
    this.onStopTap,
  });

  /// Kurzbeschreibung für Screenreader.
  final String semanticsLabel;

  final List<NearbyStop> stops;

  /// Entfernung am äusseren Ring, solange noch nichts gefunden ist. Mit
  /// Treffern passt sich der Massstab der weitesten Haltestelle an, damit
  /// sich die Punkte über das ganze Radar verteilen.
  final double rangeMeters;

  /// Sucht noch: schnellere Wellen, kein Ergebnis.
  final bool scanning;

  final ValueChanged<Stop>? onStopTap;

  /// Dauer bis alle Haltestellen aufgeploppt sind (höchstens).
  static const Duration popDuration = Duration(milliseconds: 1400);

  @override
  State<RadarView> createState() => _RadarViewState();
}

class _RadarViewState extends State<RadarView> with TickerProviderStateMixin {
  /// Abstand zur Mitte, damit kein Punkt unter dem Pin verschwindet.
  static const double _pinClearance = 44;

  late final AnimationController _waves = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2600),
  );
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: RadarView.popDuration,
  );
  bool _reduceMotion = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncAnimations(restartPop: false);
  }

  @override
  void didUpdateWidget(RadarView oldWidget) {
    super.didUpdateWidget(oldWidget);
    final changed =
        oldWidget.stops.length != widget.stops.length ||
        !_sameStops(oldWidget.stops, widget.stops);
    _syncAnimations(restartPop: changed);
  }

  void _syncAnimations({required bool restartPop}) {
    if (_reduceMotion) {
      _waves
        ..stop()
        ..value = 0.35;
      _pop.value = 1;
      return;
    }
    _waves.duration = Duration(milliseconds: widget.scanning ? 1600 : 2600);
    if (!_waves.isAnimating) _waves.repeat();
    if (restartPop || _pop.isDismissed) _pop.forward(from: 0);
  }

  static bool _sameStops(List<NearbyStop> a, List<NearbyStop> b) {
    for (var i = 0; i < a.length; i++) {
      if (a[i].stop.id != b[i].stop.id) return false;
    }
    return true;
  }

  @override
  void dispose() {
    _waves.dispose();
    _pop.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final farthest = widget.stops.fold<double>(
      0,
      (m, s) => math.max(m, s.distanceMeters),
    );
    final range = widget.stops.isEmpty
        ? widget.rangeMeters
        : math.max<double>(farthest * 1.12, 150);

    return Semantics(
      label: widget.semanticsLabel,
      liveRegion: true,
      container: true,
      child: AspectRatio(
        aspectRatio: 1.35,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final size = constraints.biggest;
            final center = size.center(Offset.zero);
            final radius = math.min(size.width, size.height) / 2 - 18;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: RepaintBoundary(
                    child: CustomPaint(
                      painter: RadarPainter(
                        waves: _waves,
                        ringColor: scheme.outlineVariant,
                        waveColor: scheme.primary,
                        fill: scheme.primaryContainer.withValues(alpha: 0.35),
                        animated: !_reduceMotion,
                      ),
                    ),
                  ),
                ),
                for (final (i, s) in widget.stops.indexed)
                  _dot(i, s, center, radius, range),
                Positioned(
                  left: center.dx - 22,
                  top: center.dy - 40,
                  child: const IgnorePointer(
                    child: ExcludeSemantics(child: _Pin()),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _dot(
    int index,
    NearbyStop s,
    Offset center,
    double radius,
    double range,
  ) {
    const dotSize = 28.0;
    // Nie unter dem Pin verstecken: mindestens etwas Abstand zur Mitte.
    final inner = math.min(radius, _pinClearance);
    final r =
        inner + (radius - inner) * (s.distanceMeters / range).clamp(0.0, 1.0);
    final angle = s.bearing * math.pi / 180;
    final pos = center + Offset(math.sin(angle) * r, -math.cos(angle) * r);
    final count = widget.stops.length;
    // Nahe Haltestellen zuerst, wie ein Radarstrahl, der nach aussen wandert.
    final start = count <= 1 ? 0.0 : 0.6 * index / (count - 1);
    final pop = CurvedAnimation(
      parent: _pop,
      curve: Interval(
        start,
        math.min(1, start + 0.4),
        curve: Curves.elasticOut,
      ),
    );
    final mode = s.stop.modes.firstOrNull ?? TransitMode.other;
    return Positioned(
      left: pos.dx - dotSize / 2,
      top: pos.dy - dotSize / 2,
      child: ExcludeSemantics(
        child: ScaleTransition(
          scale: pop,
          child: GestureDetector(
            onTap: widget.onStopTap == null
                ? null
                : () => widget.onStopTap!(s.stop),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: modeColor(mode).withValues(alpha: 0.35),
                    blurRadius: 8,
                    spreadRadius: 1,
                  ),
                ],
              ),
              child: TransitPictogram(mode, size: dotSize),
            ),
          ),
        ),
      ),
    );
  }
}

/// Ringe, Fadenkreuz und sich ausbreitende Wellen.
class RadarPainter extends CustomPainter {
  new({
    required this.waves,
    required this.ringColor,
    required this.waveColor,
    required this.fill,
    required this.animated,
  }) : super(repaint: waves);

  final Animation<double> waves;
  final Color ringColor;
  final Color waveColor;
  final Color fill;
  final bool animated;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final radius = math.min(size.width, size.height) / 2 - 18;

    canvas.drawCircle(center, radius, Paint()..color = fill);

    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = ringColor;
    for (final f in const [1 / 3, 2 / 3, 1.0]) {
      canvas.drawCircle(center, radius * f, ring);
    }
    final cross = Paint()
      ..strokeWidth = 1
      ..color = ringColor.withValues(alpha: 0.6);
    canvas
      ..drawLine(center - Offset(radius, 0), center + Offset(radius, 0), cross)
      ..drawLine(center - Offset(0, radius), center + Offset(0, radius), cross);

    // Drei Wellen, gleichmässig versetzt. Ohne Bewegung: eine stille Welle.
    final phases = animated ? const [0.0, 1 / 3, 2 / 3] : const [0.0];
    for (final phase in phases) {
      final t = (waves.value + phase) % 1;
      final wave = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3 * (1 - t) + 1
        ..color = waveColor.withValues(alpha: 0.5 * (1 - t));
      canvas.drawCircle(center, radius * t, wave);
    }
  }

  @override
  bool shouldRepaint(RadarPainter oldDelegate) =>
      oldDelegate.ringColor != ringColor ||
      oldDelegate.waveColor != waveColor ||
      oldDelegate.fill != fill ||
      oldDelegate.animated != animated;
}

/// Stecknadel mit Schatten in der Mitte (dein Standort).
class _Pin extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 44,
      height: 48,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            bottom: 4,
            child: Container(
              width: 16,
              height: 6,
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(OeviRadius.pill),
              ),
            ),
          ),
          Icon(Icons.location_on_rounded, size: 44, color: scheme.primary),
          Positioned(
            top: 9,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: scheme.onPrimary,
                shape: BoxShape.circle,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
