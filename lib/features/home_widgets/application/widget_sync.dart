import 'dart:async';
import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/home_widgets/data/platform_widget_bridge.dart';
import 'package:oevi/features/home_widgets/domain/widget_snapshot.dart';
import 'package:oevi/features/routines/application/routines_controller.dart';
import 'package:oevi/features/settings/application/settings_controller.dart';
import 'package:oevi/features/transit/application/transit_providers.dart';

/// Brücke zu den Homescreen-Widgets (in Tests austauschbar).
final widgetBridgeProvider = Provider<WidgetBridge>(
  (ref) => const PlatformWidgetBridge(),
);

/// Hält die Homescreen-Widgets aktuell – ohne eigene API-Abfragen: Der
/// Snapshot entsteht aus den Tafeln, die die App ohnehin geladen hat.
final widgetSyncProvider = NotifierProvider<WidgetSync, DateTime?>(
  WidgetSync.new,
);

/// Zustand: Zeitpunkt der letzten Übergabe.
class WidgetSync extends Notifier<DateTime?> {
  /// Höchstens so oft wird der Snapshot übergeben (ausser bei [flush]).
  static const Duration minInterval = Duration(minutes: 1);

  String? _lastContent;
  bool _dirty = false;

  @override
  DateTime? build() => null;

  /// Nach neuen Daten: übergibt, wenn die letzte Übergabe lange genug her
  /// ist, sonst beim nächsten Mal bzw. beim Verlassen der App.
  Future<void> schedule() async {
    final last = state;
    final now = ref.read(clockProvider)();
    if (last != null && now.difference(last) < minInterval) {
      _dirty = true;
      return;
    }
    await _publish();
  }

  /// Sofort übergeben (z. B. wenn die App in den Hintergrund geht oder sich
  /// die Favoriten ändern).
  Future<void> flush({bool force = false}) async {
    if (!force && !_dirty && state != null) return;
    await _publish();
  }

  Future<void> _publish() async {
    final now = ref.read(clockProvider)();
    final repository = ref.read(departureRepositoryProvider);
    final snapshot = buildWidgetSnapshot(
      favorites: ref.read(favoritesProvider),
      boardFor: repository.peek,
      now: now,
      routines: ref.read(routinesProvider),
      // Widget in der Sprache der App, auch wenn das System anders spricht.
      language: ref.read(contentLanguageProvider),
    );
    _dirty = false;
    state = now;
    // Unveränderte Inhalte nicht erneut zeichnen lassen.
    final content = jsonEncode({...snapshot, 'generatedAt': null});
    if (content == _lastContent) return;
    _lastContent = content;
    await ref.read(widgetBridgeProvider).publish(jsonEncode(snapshot));
  }
}
