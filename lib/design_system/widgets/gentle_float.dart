import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Lässt [child] sanft auf und ab schweben – wie Övi, der auf den Schienen
/// wippt.
///
/// Respektiert „Bewegung reduzieren“: Dann steht das Kind still.
class GentleFloat extends StatefulWidget {
  const new({
    required this.child,
    super.key,
    this.amplitude = 5,
    this.period = const Duration(milliseconds: 2600),
  });

  final Widget child;

  /// Maximale Auslenkung in logischen Pixeln.
  final double amplitude;

  /// Dauer eines Auf-und-Ab-Zyklus.
  final Duration period;

  @override
  State<GentleFloat> createState() => _GentleFloatState();
}

class _GentleFloatState extends State<GentleFloat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: widget.period,
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller
        ..stop()
        ..value = 0;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _controller,
    builder: (context, child) => Transform.translate(
      offset: Offset(
        0,
        -widget.amplitude * math.sin(_controller.value * 2 * math.pi).abs(),
      ),
      child: child,
    ),
    child: widget.child,
  );
}
