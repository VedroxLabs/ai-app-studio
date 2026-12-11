import 'package:material_ui/material_ui.dart';

import '../theme/ch_palette.dart';

/// Night-navy theme with cable-silver text and lime accents. Headings use
/// the Harp 5x7 pixel font (PixelText); body text and Settings use the
/// system font.
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: ChPalette.harnessLime,
        brightness: Brightness.dark,
      ).copyWith(
        primary: ChPalette.harnessLime,
        onPrimary: ChPalette.nightNavy,
        secondary: ChPalette.lampWhite,
        surface: ChPalette.navyMid,
        onSurface: ChPalette.cableSilver,
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: ChPalette.nightNavy,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: ChPalette.nightNavy,
      foregroundColor: ChPalette.lampWhite,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(96, 48),
        foregroundColor: ChPalette.lampWhite,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
  );
}
