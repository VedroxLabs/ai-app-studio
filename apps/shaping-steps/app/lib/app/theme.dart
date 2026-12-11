import 'package:material_ui/material_ui.dart';

/// Shaping Steps palette (recorded by asset-art in ASSETS.md):
/// oatmeal background, deep teal primary, terracotta accent.
class AppTheme {
  static const Color oatmeal = Color(0xFFF3ECE2);
  static const Color teal = Color(0xFF1F5C5B);
  static const Color terracotta = Color(0xFFC4673F);

  // Dark variants derived from the same three colours.
  static const Color darkBackground = Color(0xFF1C1A17);
  static const Color tealLight = Color(0xFF7FBDBA);
  static const Color terracottaLight = Color(0xFFE39570);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      primary: teal,
      secondary: terracotta,
      tertiary: terracotta,
      surface: oatmeal,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: teal,
      brightness: Brightness.dark,
      primary: tealLight,
      secondary: terracottaLight,
      tertiary: terracottaLight,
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
