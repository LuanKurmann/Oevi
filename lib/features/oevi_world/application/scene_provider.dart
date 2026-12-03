import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:oevi/core/providers.dart';
import 'package:oevi/features/oevi_world/domain/scene.dart';

/// Aktuelle Szene der Övi-Welt (aus der lokalen Uhrzeit).
final sceneProvider = Provider<SceneState>(
  (ref) => resolveScene(ref.watch(clockProvider)().toLocal()),
);
