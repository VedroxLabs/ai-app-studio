import 'package:material_ui/material_ui.dart';

/// Round Repeat palette (recorded by asset-art in ASSETS.md):
/// sage mist background, bottle green primary, coral for breaks and accents.
class AppTheme {
  static const Color sage = Color(0xFFDCE6D9);
  static const Color bottleGreen = Color(0xFF1F4A3A);
  static const Color coral = Color(0xFFE36F7A);

  // Dark variants derived from the same three colours.
  static const Color darkBackground = Color(0xFF131C18);
  static const Color greenLight = Color(0xFF8CC4AC);
  static const Color coralLight = Color(0xFFF29CA4);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: bottleGreen,
      primary: bottleGreen,
      secondary: coral,
      tertiary: coral,
      surface: sage,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: bottleGreen,
      brightness: Brightness.dark,
      primary: greenLight,
      secondary: coralLight,
      tertiary: coralLight,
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
