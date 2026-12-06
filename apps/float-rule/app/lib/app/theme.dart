import 'package:material_ui/material_ui.dart';

import '../game/stitch_palette.dart';

/// Quiet Scandinavian colourwork: cream, deep indigo, rust accent.
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: StitchPalette.indigo,
        brightness: Brightness.light,
      ).copyWith(
        primary: StitchPalette.indigo,
        onPrimary: StitchPalette.cream,
        secondary: StitchPalette.rust,
        onSecondary: Colors.white,
        surface: const Color(0xFFFAF6EA),
      );
  return ThemeData(
    colorScheme: scheme,
    useMaterial3: true,
    scaffoldBackgroundColor: StitchPalette.pageColor,
    appBarTheme: const AppBarTheme(
      backgroundColor: StitchPalette.pageColor,
      foregroundColor: StitchPalette.indigo,
    ),
  );
}
