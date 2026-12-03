import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:oevi/features/favorites/application/favorites_controller.dart';
import 'package:oevi/features/favorites/domain/favorite.dart';
import 'package:oevi/l10n/generated/app_localizations.dart';

/// Kurze Bestätigung nach dem Speichern.
void showFavoriteAdded(BuildContext context, String name) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(content: Text(AppLocalizations.of(context).favoriteAdded(name))),
    );
}

/// Bestätigung nach dem Entfernen, mit „Rückgängig“.
void showFavoriteRemoved(
  BuildContext context,
  FavoritesController controller,
  (Favorite, int) removed,
) {
  final l10n = AppLocalizations.of(context);
  final (favorite, index) = removed;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(l10n.favoriteRemoved(favorite.title)),
        action: SnackBarAction(
          label: l10n.undo,
          onPressed: () => unawaited(controller.restore(favorite, index)),
        ),
      ),
    );
}
