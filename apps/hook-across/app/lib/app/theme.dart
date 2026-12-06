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

  /// Darker shades for underlines and text on tints (contrast on lilac).
  static const Color mintDeep = Color(0xFF2E7D5B);
  static const Color amberDeep = Color(0xFF8A5A00);

  /// Diff styles on the Result screen: tint *and* underline, so the change
  /// never relies on colour alone.
  static TextStyle changedStyle(Brightness b) => TextStyle(
    backgroundColor: (b == Brightness.dark ? mintLight : mint).withAlpha(0x59),
    decoration: TextDecoration.underline,
    decorationColor: b == Brightness.dark ? mintLight : mintDeep,
    decorationThickness: 2,
  );

  static TextStyle ambiguousStyle(Brightness b) => TextStyle(
    backgroundColor: (b == Brightness.dark ? amberLight : amber).withAlpha(
      0x59,
    ),
    decoration: TextDecoration.underline,
    decorationStyle: TextDecorationStyle.dotted,
    decorationColor: b == Brightness.dark ? amberLight : amberDeep,
    decorationThickness: 2,
  );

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
