import 'package:material_ui/material_ui.dart';

/// Hook Across palette (recorded by asset-art in ASSETS.md):
/// pale lilac background, deep plum primary, mint for changed terms.
/// Amber is UI-only (ambiguous terms) and does not appear in the icon.
class AppTheme {
  static const Color lilac = Color(0xFFEEE8F4);
  static const Color plum = Color(0xFF4A2545);
  static const Color mint = Color(0xFF6FC2A0);

  /// Tint for ambiguous terms (spec "Visual direction"). UI-only.
  static const Color amber = Color(0xFFE0A33A);

  // Dark variants derived from the same colours.
  static const Color darkBackground = Color(0xFF1D1520);
  static const Color plumLight = Color(0xFFD9B8D3);
  static const Color mintLight = Color(0xFF8FD6B8);
  static const Color amberLight = Color(0xFFF0C070);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: plum,
      primary: plum,
      secondary: mint,
      tertiary: amber,
      surface: lilac,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: plum,
      brightness: Brightness.dark,
      primary: plumLight,
      secondary: mintLight,
      tertiary: amberLight,
      surface: darkBackground,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) => ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    useMaterial3: true,
    floatingActionButtonTheme: FloatingActionButtonThemeData(
      backgroundColor: scheme.secondary,
      foregroundColor: scheme.onSecondary,
    ),
  );
}
