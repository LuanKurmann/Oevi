import 'package:material_ui/material_ui.dart';

/// Lässt [child] beim ersten Erscheinen leicht versetzt einschweben – so
/// gleiten Listen gestaffelt herein. Bei „Bewegung reduzieren“ erscheint
/// alles sofort.
class StaggeredEntrance extends StatefulWidget {
  const new({required this.index, required this.child, super.key});

  /// Position in der Liste; spätere Einträge starten etwas später.
  final int index;
  final Widget child;

  static const Duration step = Duration(milliseconds: 45);
  static const Duration duration = Duration(milliseconds: 320);

  @override
  State<StaggeredEntrance> createState() => _StaggeredEntranceState();
}

class _StaggeredEntranceState extends State<StaggeredEntrance>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: StaggeredEntrance.duration + StaggeredEntrance.step * _slot,
  );

  int get _slot => widget.index.clamp(0, 8);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else if (_controller.isDismissed) {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final total = _controller.duration!.inMilliseconds;
    final start = StaggeredEntrance.step.inMilliseconds * _slot / total;
    final curve = CurvedAnimation(
      parent: _controller,
      curve: Interval(start, 1, curve: Curves.easeOutCubic),
    );
    return FadeTransition(
      opacity: curve,
      child: SlideTransition(
        position: Tween(
          begin: const Offset(0, 0.25),
          end: Offset.zero,
        ).animate(curve),
        child: widget.child,
      ),
    );
  }
}
