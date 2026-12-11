import 'package:material_ui/material_ui.dart';

import '../theme/bs_palette.dart';

/// Dark soot-and-copper theme. Settings and legal screens use the system
/// font; headings use the Shift 5x7 pixel font (PixelText).
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: BsPalette.copper,
        brightness: Brightness.dark,
      ).copyWith(
        primary: BsPalette.copper,
        onPrimary: BsPalette.soot,
        secondary: BsPalette.copperLight,
        surface: BsPalette.iron,
        onSurface: BsPalette.steamWhite,
        error: BsPalette.alarmRed,
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: BsPalette.soot,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: BsPalette.soot,
      foregroundColor: BsPalette.steamWhite,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(96, 48),
        foregroundColor: BsPalette.steamWhite,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
  );
}
