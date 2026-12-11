import 'package:material_ui/material_ui.dart';

import '../theme/mt_palette.dart';

/// Warm grey, ink, signal red (registered palette, ASSETS.md). Light only.
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: MtPalette.ink,
        brightness: Brightness.light,
      ).copyWith(
        primary: MtPalette.ink,
        onPrimary: MtPalette.warmGrey,
        surface: MtPalette.warmGrey,
        onSurface: MtPalette.ink,
        error: MtPalette.signalRedText,
      );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: MtPalette.warmGrey,
    appBarTheme: const AppBarTheme(
      backgroundColor: MtPalette.warmGrey,
      foregroundColor: MtPalette.ink,
      elevation: 0,
    ),
    materialTapTargetSize: MaterialTapTargetSize.padded,
  );
}
