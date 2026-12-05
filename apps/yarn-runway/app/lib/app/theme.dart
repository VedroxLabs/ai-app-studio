import 'package:material_ui/material_ui.dart';

import '../features/runway/runway.dart';

/// Yarn Runway palette (fixed by the orchestrator, recorded by asset-art in
/// ASSETS.md): soft sky blue, charcoal, sunflower yellow, and red only for
/// the "Short" verdict.
class AppTheme {
  static const Color sky = Color(0xFFA9D3EE);
  static const Color charcoal = Color(0xFF2E3338);
  static const Color sunflower = Color(0xFFF2C230);
  static const Color shortRed = Color(0xFFC8423B);

  // Tints and shades derived from the same four colours.
  static const Color skyMist = Color(0xFFEAF4FB);
  static const Color charcoalDeep = Color(0xFF1D2125);
  static const Color charcoalLift = Color(0xFF3A4147);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: sky,
      primary: charcoal,
      onPrimary: Colors.white,
      secondary: sunflower,
      onSecondary: charcoal,
      tertiary: sky,
      onTertiary: charcoal,
      error: shortRed,
      onError: Colors.white,
      surface: skyMist,
      onSurface: charcoal,
    );
    return _base(scheme, appBar: sky);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: sky,
      brightness: Brightness.dark,
      primary: sky,
      onPrimary: charcoal,
      secondary: sunflower,
      onSecondary: charcoal,
      tertiary: sky,
      onTertiary: charcoal,
      error: shortRed,
      onError: Colors.white,
      surface: charcoalDeep,
      onSurface: const Color(0xFFE8EEF2),
    );
    return _base(scheme, appBar: charcoal);
  }

  static ThemeData _base(ColorScheme scheme, {required Color appBar}) {
    final onAppBar = appBar == sky ? charcoal : sky;
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: AppBarTheme(
        backgroundColor: appBar,
        foregroundColor: onAppBar,
      ),
      cardTheme: CardThemeData(
        color: scheme.brightness == Brightness.light
            ? Colors.white
            : charcoalLift,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(18),
          side: BorderSide(color: sky.withValues(alpha: 0.7)),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: sunflower,
        foregroundColor: charcoal,
      ),
      sliderTheme: SliderThemeData(
        activeTrackColor: sunflower,
        thumbColor: sunflower,
        inactiveTrackColor: sky.withValues(alpha: 0.6),
      ),
      inputDecorationTheme: const InputDecorationTheme(
        border: OutlineInputBorder(),
        isDense: true,
      ),
    );
  }

  /// Background / foreground for a verdict. Red is used only for Short.
  static (Color, Color) verdictColors(Verdict v, Brightness b) {
    switch (v) {
      case Verdict.makesIt:
        return (sunflower, charcoal);
      case Verdict.tight:
        return (
          b == Brightness.light
              ? const Color(0xFFFBE7A6)
              : const Color(0xFF6B5A1E),
          b == Brightness.light ? charcoal : Colors.white,
        );
      case Verdict.short:
        return (shortRed, Colors.white);
    }
  }
}
