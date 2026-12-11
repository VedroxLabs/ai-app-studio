import 'package:material_ui/material_ui.dart';

import '../theme/ft_palette.dart';

/// Dusk theme: violet ground, ticket-pink accent, lamp-cream text. Settings
/// and legal screens use the system font; headings use the Ticket 5x7
/// pixel font (PixelText).
ThemeData buildTheme() {
  final scheme =
      ColorScheme.fromSeed(
        seedColor: FtPalette.ticketPink,
        brightness: Brightness.dark,
      ).copyWith(
        primary: FtPalette.ticketPink,
        onPrimary: FtPalette.ink,
        secondary: FtPalette.skyTeal,
        onSecondary: FtPalette.ink,
        surface: FtPalette.violetMid,
        onSurface: FtPalette.lampCream,
      );
  return ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: FtPalette.duskViolet,
    useMaterial3: true,
    appBarTheme: const AppBarTheme(
      backgroundColor: FtPalette.duskViolet,
      foregroundColor: FtPalette.lampCream,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(minimumSize: const Size(120, 48)),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        minimumSize: const Size(96, 48),
        foregroundColor: FtPalette.lampCream,
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
    ),
  );
}
