import 'package:material_ui/material_ui.dart';

/// Schrift für Emojis. Auf Geräten liefert das System die Emojis; in Tests
/// wird unter diesem Namen Noto Color Emoji geladen.
const emojiFontFamily = 'NotoColorEmoji';

/// Textstil für ein einzelnes Emoji.
TextStyle emojiStyle(double size) =>
    TextStyle(fontSize: size, fontFamilyFallback: const [emojiFontFamily]);
