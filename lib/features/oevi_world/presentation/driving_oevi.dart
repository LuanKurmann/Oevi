import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/assets.dart';
import 'package:oevi/design_system/widgets/oevi_illustration.dart';
import 'package:oevi/features/oevi_world/domain/drive_path.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';

/// Övi als Tram, die über die Gleise der Kopfszene fährt.
///
/// Muss die ganze Szene (390 × 220) ausfüllen. Steht still, wenn Övi schläft
/// oder „Bewegung reduzieren“ aktiv ist. Antippen am Halt: Övi fährt ab.
class DrivingOevi extends ConsumerStatefulWidget {
  const new({required this.sleeping, super.key});

  final bool sleeping;

  /// Oberkante der Schiene in Szenen-Einheiten.
  static const double railTop = 198;

  /// Grösse von Övi in Szenen-Einheiten (SVG 240 × 112, Faktor 0,46).
  static const Size size = Size(OeviDrive.width, 112 * 0.46);

  /// Radunterkante im SVG (y = 110 von 112).
  static const double _wheelBottom = 110 * 0.46;

  @override
  ConsumerState<DrivingOevi> createState() => _DrivingOeviState();
}

class _DrivingOeviState extends ConsumerState<DrivingOevi>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: OeviDrive.cycle,
    value: OeviDrive.standing,
  );

  bool get _still => widget.sleeping || MediaQuery.disableAnimationsOf(context);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _sync();
  }

  @override
  void didUpdateWidget(DrivingOevi oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.sleeping != widget.sleeping) _sync();
  }

  void _sync() {
    if (_still) {
      _controller
        ..stop()
        ..value = OeviDrive.standing;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  void _onTap() {
    if (_still || !OeviDrive.isStanding(_controller.value)) return;
    unawaited(HapticFeedback.lightImpact());
    _controller.value = OeviDrive.departStart;
    _controller.repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final accent = ref.watch(
      settingsControllerProvider.select((s) => s.accent),
    );
    final mood = widget.sleeping ? 'sleeping' : 'happy';
    final tram = OeviIllustration(OeviAssets.mascotSide(mood, accent));

    return LayoutBuilder(
      builder: (context, constraints) {
        final scale = constraints.maxWidth / OeviDrive.sceneWidth;
        return AnimatedBuilder(
          animation: _controller,
          child: tram,
          builder: (context, child) {
            final pose = OeviDrive.poseAt(_controller.value);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: pose.x * scale,
                  top:
                      (DrivingOevi.railTop -
                          DrivingOevi._wheelBottom +
                          pose.bob) *
                      scale,
                  width: DrivingOevi.size.width * scale,
                  height: DrivingOevi.size.height * scale,
                  // Antippen ist eine verspielte Zugabe ohne Funktion, darum
                  // nicht im Screenreader (die Szene hat ihre Beschreibung).
                  child: GestureDetector(
                    key: const Key('driving-oevi'),
                    excludeFromSemantics: true,
                    behavior: HitTestBehavior.opaque,
                    onTap: _onTap,
                    child: child,
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }
}
