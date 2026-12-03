import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:oevi/design_system/tokens/tokens.g.dart';
import 'package:oevi/features/departures/domain/departure_filter.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/presentation/favorite_messages.dart';
import 'package:oevi/features/stops/domain/stop.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Stern zum Speichern einer Haltestelle als Favorit. Beim Speichern füllt
/// er sich, hüpft und versprüht kleine Funken.
class FavoriteToggle extends ConsumerStatefulWidget {
  const new({required this.stop, super.key, this.filter});

  final Stop stop;

  /// Wird beim Speichern mitgegeben (z. B. nur Tram 9).
  final DepartureFilter? filter;

  @override
  ConsumerState<FavoriteToggle> createState() => _FavoriteToggleState();
}

class _FavoriteToggleState extends ConsumerState<FavoriteToggle>
    with SingleTickerProviderStateMixin {
  late final AnimationController _pop = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 650),
  );

  @override
  void dispose() {
    _pop.dispose();
    super.dispose();
  }

  Future<void> _toggle(bool isFavorite) async {
    final controller = ref.read(favoritesProvider.notifier);
    if (isFavorite) {
      unawaited(HapticFeedback.selectionClick());
      final removed = await controller.remove(widget.stop.id);
      if (removed != null && mounted) {
        showFavoriteRemoved(context, controller, removed);
      }
      return;
    }
    unawaited(HapticFeedback.lightImpact());
    if (!MediaQuery.disableAnimationsOf(context)) {
      _pop.forward(from: 0);
    }
    await controller.add(
      widget.stop,
      filter: widget.filter ?? DepartureFilter.none,
    );
    if (mounted) showFavoriteAdded(context, widget.stop.name);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isFavorite = ref.watch(isFavoriteProvider(widget.stop.id));
    final color = isFavorite
        ? OeviPalette.sun
        : Theme.of(context).colorScheme.onSurfaceVariant;

    return IconButton(
      tooltip: isFavorite ? l10n.favoriteRemove : l10n.favoriteAdd,
      isSelected: isFavorite,
      onPressed: () => _toggle(isFavorite),
      icon: AnimatedBuilder(
        animation: _pop,
        builder: (context, child) {
          final t = _pop.value;
          // Hüpfen: kurz gross, dann federnd zurück.
          final scale = 1 + 0.45 * math.sin(math.pi * t) * (1 - t);
          return CustomPaint(
            painter: _SparkBurstPainter(progress: t),
            child: Transform.scale(scale: scale, child: child),
          );
        },
        child: Icon(
          isFavorite ? Icons.star_rounded : Icons.star_outline_rounded,
          color: color,
          size: 28,
          shadows: isFavorite
              ? const [Shadow(color: Color(0x55B07A00), blurRadius: 2)]
              : null,
        ),
      ),
    );
  }
}

/// Funken, die beim Speichern vom Stern wegfliegen.
class _SparkBurstPainter extends CustomPainter {
  const new({required this.progress});
  final double progress;

  static const List<Color> _colors = [
    OeviPalette.sun,
    OeviPalette.apricot,
    OeviPalette.rose,
    OeviPalette.lake,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (progress <= 0 || progress >= 1) return;
    final center = size.center(Offset.zero);
    final distance = 8 + 18 * Curves.easeOutCubic.transform(progress);
    final opacity = 1 - Curves.easeIn.transform(progress);
    final paint = Paint();
    for (var i = 0; i < 8; i++) {
      final angle = i * math.pi / 4 + 0.3;
      paint.color = _colors[i % _colors.length].withValues(alpha: opacity);
      canvas.drawCircle(
        center + Offset(math.cos(angle), math.sin(angle)) * distance,
        2.6 * (1 - progress * 0.5),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(_SparkBurstPainter oldDelegate) =>
      oldDelegate.progress != progress;
}
