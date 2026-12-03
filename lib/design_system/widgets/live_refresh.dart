import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Baut [builder] regelmässig neu (Countdowns laufen weiter) und ruft alle
/// [refreshEvery] [onRefresh] auf – aber nur, solange der Inhalt sichtbar
/// ist (aktiver Tab) und die App im Vordergrund läuft.
class LiveRefresh extends StatefulWidget {
  const new({
    required this.builder,
    super.key,
    this.onRefresh,
    this.tick = const Duration(seconds: 15),
    this.refreshEvery = const Duration(seconds: 30),
  });

  final WidgetBuilder builder;
  final VoidCallback? onRefresh;
  final Duration tick;
  final Duration refreshEvery;

  @override
  State<LiveRefresh> createState() => _LiveRefreshState();
}

class _LiveRefreshState extends State<LiveRefresh> with WidgetsBindingObserver {
  Timer? _timer;
  Duration _sinceRefresh = Duration.zero;
  bool _resumed = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _timer = Timer.periodic(widget.tick, (_) => _onTick());
  }

  bool get _visible =>
      mounted && _resumed && TickerMode.valuesOf(context).enabled;

  void _onTick() {
    if (!_visible) return;
    _sinceRefresh += widget.tick;
    if (_sinceRefresh >= widget.refreshEvery) {
      _sinceRefresh = Duration.zero;
      widget.onRefresh?.call();
    }
    setState(() {});
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final wasResumed = _resumed;
    _resumed = state == AppLifecycleState.resumed;
    // Zurück im Vordergrund: gleich frische Daten holen.
    if (_resumed && !wasResumed && mounted) {
      _sinceRefresh = Duration.zero;
      widget.onRefresh?.call();
      setState(() {});
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => widget.builder(context);
}
