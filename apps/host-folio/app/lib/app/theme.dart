import 'package:material_ui/material_ui.dart';

import '../theme/hf_palette.dart';

/// Linen (light) and Candlelight (dark) themes from asset-art's tokens.
/// Serif display (Cormorant Garamond) with a clean sans (Inter), both bundled.
class AppTheme {
  static ThemeData light() => _build(
    const ColorScheme(
      brightness: Brightness.light,
      primary: HfColors.navy,
      onPrimary: HfColors.linen,
      secondary: HfColors.goldDeep,
      onSecondary: HfColors.linen,
      error: Color(0xFF8C2F2F),
      onError: HfColors.linen,
      surface: HfColors.linen,
      onSurface: HfColors.navy,
      onSurfaceVariant: HfColors.muted,
      surfaceContainerLowest: HfColors.porcelain,
      surfaceContainerLow: HfColors.porcelain,
      surfaceContainer: HfColors.porcelain,
      surfaceContainerHigh: HfColors.pressed,
      surfaceContainerHighest: HfColors.pressed,
      secondaryContainer: HfColors.pressed,
      onSecondaryContainer: HfColors.navy,
      primaryContainer: HfColors.pressed,
      onPrimaryContainer: HfColors.navy,
      tertiary: HfColors.goldDeep,
      onTertiary: HfColors.linen,
      outline: HfColors.muted,
      outlineVariant: HfColors.hairline,
    ),
  );

  static ThemeData dark() => _build(
    const ColorScheme(
      brightness: Brightness.dark,
      primary: HfColors.candleText,
      onPrimary: HfColors.night,
      secondary: HfColors.candleGold,
      onSecondary: HfColors.night,
      error: Color(0xFFE6A3A3),
      onError: HfColors.night,
      surface: HfColors.night,
      onSurface: HfColors.candleText,
      onSurfaceVariant: HfColors.candleMuted,
      surfaceContainerLowest: HfColors.night,
      surfaceContainerLow: HfColors.nightSurface,
      surfaceContainer: HfColors.nightSurface,
      surfaceContainerHigh: Color(0xFF252E50),
      surfaceContainerHighest: Color(0xFF252E50),
      secondaryContainer: Color(0xFF2C365C),
      onSecondaryContainer: HfColors.candleText,
      primaryContainer: Color(0xFF2C365C),
      onPrimaryContainer: HfColors.candleText,
      tertiary: HfColors.candleGold,
      onTertiary: HfColors.night,
      outline: HfColors.candleMuted,
      outlineVariant: Color(0xFF4A5275),
    ),
  );

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: HfFonts.sans,
      scaffoldBackgroundColor: scheme.surface,
    );
    TextStyle serif(
      TextStyle? s,
      double size, {
      FontWeight w = FontWeight.w600,
    }) => (s ?? const TextStyle()).copyWith(
      fontFamily: HfFonts.serif,
      fontWeight: w,
      fontSize: size,
      color: scheme.onSurface,
    );
    final t = base.textTheme;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(HfSpace.radius),
    );
    return base.copyWith(
      textTheme: t.copyWith(
        displaySmall: serif(t.displaySmall, 34),
        headlineMedium: serif(t.headlineMedium, 28),
        headlineSmall: serif(t.headlineSmall, 24),
        titleLarge: serif(t.titleLarge, 22),
        titleMedium: serif(t.titleMedium, 18, w: FontWeight.w600),
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        foregroundColor: scheme.onSurface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        titleTextStyle: serif(t.titleLarge, 24),
      ),
      cardTheme: CardThemeData(
        color: scheme.surfaceContainer,
        elevation: 0,
        shape: shape.copyWith(
          side: BorderSide(color: scheme.outlineVariant, width: 0.6),
        ),
        margin: const EdgeInsets.symmetric(vertical: HfSpace.xs),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          shape: shape,
          minimumSize: const Size(48, 48),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          shape: shape,
          minimumSize: const Size(48, 48),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(HfSpace.radius),
        ),
      ),
      dividerTheme: DividerThemeData(color: scheme.outlineVariant, space: 1),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
      snackBarTheme: const SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
