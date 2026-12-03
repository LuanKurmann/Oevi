import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/scheduler.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';
import 'package:oevi/features/oevi_world/domain/scene_layout.dart';
import 'package:oevi/features/oevi_world/presentation/scene_painters.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';

/// Die lebendige Övi-Welt im Kopf der Startseite.
///
/// Ebenen von hinten nach vorn: Himmel (Sonne/Mond, Sterne, Wolken, Vögel),
/// Landschaft (SVG), See-Glitzer und Kaminrauch, Övi als fahrende Tram,
/// Wetter (Schnee, Blätter).
///
/// Alles läuft an einer gemeinsamen Uhr. Bei „Bewegung reduzieren“ steht
/// die Szene still (Standbild zum Zeitpunkt [staticTime]); nachts schläft
/// Övi am Halt, der Rest der Szene lebt weiter.
class AnimatedScene extends ConsumerStatefulWidget {
  const new({required this.scene, this.semanticLabel, super.key});

  final SceneState scene;
  final String? semanticLabel;

  /// Seitenverhältnis der Szene (390 × 220).
  static const double aspectRatio = 390 / 220;

  /// Zeitpunkt des Standbilds (Wolken, Schnee usw. stehen dann so).
  static const double staticTime = 3;

  /// Oberkante der Schiene in Szenen-Einheiten.
  static const double railTop = 198;

  @override
  ConsumerState<AnimatedScene> createState() => _AnimatedSceneState();
}

class _AnimatedSceneState extends ConsumerState<AnimatedScene>
    with SingleTickerProviderStateMixin {
  final ValueNotifier<double> _clock = ValueNotifier(AnimatedScene.staticTime);
  late final Ticker _ticker = createTicker(_onTick);

  /// Versatz der Tram-Uhr gegenüber der Szenen-Uhr: Övi startet am Halt
  /// und kann per Antippen früher abfahren.
  double _tramOffset = OeviDrive.standing - AnimatedScene.staticTime;

  bool _reduceMotion = false;

  void _onTick(Duration elapsed) {
    _clock.value =
        AnimatedScene.staticTime +
        elapsed.inMicroseconds / Duration.microsecondsPerSecond;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (_reduceMotion) {
      if (_ticker.isActive) _ticker.stop();
      _clock.value = AnimatedScene.staticTime;
      _tramOffset = OeviDrive.standing - AnimatedScene.staticTime;
    } else if (!_ticker.isActive) {
      _ticker.start();
    }
  }

  bool get _tramStill => _reduceMotion || widget.scene.phase == DayPhase.night;

  double get _tramTime =>
      _tramStill ? OeviDrive.standing : _clock.value + _tramOffset;

  void _onTramTap() {
    final t = _tramTime;
    if (_tramStill || !OeviDrive.isStanding(t)) return;
    unawaited(HapticFeedback.lightImpact());
    _tramOffset += OeviDrive.departTime - OeviDrive.phaseOf(t);
  }

  @override
  void dispose() {
    _ticker.dispose();
    _clock.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final scene = widget.scene;
    final accent = ref.watch(
      settingsControllerProvider.select((s) => s.accent),
    );
    final mood = scene.mascotMood;
    final headlight = SceneEffects.forScene(scene).headlight;
    final body = OeviIllustration(OeviAssets.mascotSide(mood, accent));
    final label = widget.semanticLabel;

    final content = LayoutBuilder(
      builder: (context, constraints) {
        final s = constraints.maxWidth / OeviDrive.sceneWidth;
        return Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: SkyPainter(clock: _clock, scene: scene),
            ),
            RepaintBoundary(
              child: OeviIllustration(
                OeviAssets.sceneLand(scene.assetName),
                fit: BoxFit.cover,
              ),
            ),
            CustomPaint(
              painter: LandEffectsPainter(clock: _clock, scene: scene),
            ),
            _Tram(
              clock: _clock,
              tramTime: () => _tramTime,
              scale: s,
              body: body,
              headlight: headlight,
              onTap: _onTramTap,
            ),
            IgnorePointer(
              child: CustomPaint(
                painter: WeatherPainter(clock: _clock, scene: scene),
              ),
            ),
          ],
        );
      },
    );

    if (label == null) return ExcludeSemantics(child: content);
    return Semantics(label: label, image: true, child: content);
  }
}

/// Övi als Tram: Räder rollen auf der Schiene, der Wagenkasten nickt und
/// hebt sich an Schienenstössen.
class _Tram extends StatelessWidget {
  const new({
    required this.clock,
    required this.tramTime,
    required this.scale,
    required this.body,
    required this.headlight,
    required this.onTap,
  });

  final ValueListenable<double> clock;
  final double Function() tramTime;
  final double scale;
  final Widget body;
  final bool headlight;
  final VoidCallback onTap;

  static const double _wheelBottom = 110 * OeviDrive.scale;
  static const Size _size = Size(OeviDrive.width, 112 * OeviDrive.scale);

  @override
  Widget build(BuildContext context) => ValueListenableBuilder<double>(
    valueListenable: clock,
    child: body,
    builder: (context, _, body) {
      final pose = OeviDrive.poseAt(tramTime());
      return Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned(
            left: pose.x * scale,
            top: (AnimatedScene.railTop - _wheelBottom) * scale,
            width: _size.width * scale,
            height: _size.height * scale,
            // Antippen ist eine verspielte Zugabe ohne Funktion, darum nicht
            // im Screenreader (die Szene hat ihre eigene Beschreibung).
            child: GestureDetector(
              key: const Key('driving-oevi'),
              behavior: HitTestBehavior.opaque,
              excludeFromSemantics: true,
              onTap: onTap,
              child: Stack(
                fit: StackFit.expand,
                clipBehavior: Clip.none,
                children: [
                  CustomPaint(painter: WheelsPainter(angle: pose.wheelAngle)),
                  Transform.translate(
                    offset: Offset(0, pose.bob * scale),
                    child: Transform.rotate(
                      angle: pose.pitch,
                      // Drehpunkt: Mitte zwischen den Drehgestellen auf
                      // Achshöhe.
                      alignment: const Alignment(0, 0.8),
                      child: Stack(
                        fit: StackFit.expand,
                        clipBehavior: Clip.none,
                        children: [
                          body!,
                          if (headlight)
                            const CustomPaint(painter: HeadlightPainter()),
                          if (pose.spark)
                            const CustomPaint(painter: SparkPainter()),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
    },
  );
}
