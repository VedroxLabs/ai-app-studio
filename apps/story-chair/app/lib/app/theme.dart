import 'package:material_ui/material_ui.dart';

import '../theme/bv_palette.dart';

/// Senior-first theme (spec "Screens"): large type, AAA contrast from the
/// palette tokens, every button at least 64 dp tall. Light only: the ivory
/// and maroon pair is the contrast-checked combination.
class AppTheme {
  static const double questionSize = 32;
  static const double bodySize = 22;
  static const double buttonTextSize = 22;
  static const double minTarget = 64;
  static const double recordButtonSize = 168;
  static const double recordLabelSize = 26;

  static const List<String> fallback = ['NotoSansDevanagari'];

  static TextStyle text(double size, {bool bold = false, Color? color}) =>
      TextStyle(
        fontFamily: 'NotoSans',
        fontFamilyFallback: fallback,
        fontSize: size,
        height: 1.35,
        fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
        color: color ?? BvPalette.deepMaroon,
      );

  static ThemeData light() {
    const scheme = ColorScheme(
      brightness: Brightness.light,
      primary: BvPalette.deepMaroon,
      onPrimary: BvPalette.onMaroon,
      secondary: BvPalette.marigold,
      onSecondary: BvPalette.deepMaroon,
      error: BvPalette.recording,
      onError: BvPalette.warmIvory,
      surface: BvPalette.warmIvory,
      onSurface: BvPalette.deepMaroon,
      onSurfaceVariant: BvPalette.warmBrown,
      outline: BvPalette.warmBrown,
      outlineVariant: BvPalette.sand,
      surfaceContainerHighest: BvPalette.sand,
    );
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamily: 'NotoSans',
      fontFamilyFallback: fallback,
      scaffoldBackgroundColor: BvPalette.warmIvory,
    );
    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
    );
    const buttonPadding = EdgeInsets.symmetric(horizontal: 20, vertical: 14);
    return base.copyWith(
      textTheme: base.textTheme.copyWith(
        headlineMedium: text(questionSize, bold: true),
        titleLarge: text(26, bold: true),
        titleMedium: text(bodySize, bold: true),
        bodyLarge: text(bodySize),
        bodyMedium: text(bodySize),
        bodySmall: text(bodySize, color: BvPalette.warmBrown),
        labelLarge: text(buttonTextSize, bold: true),
      ),
      // Glyphs outside buttons take this colour (default would be black).
      iconTheme: const IconThemeData(color: BvPalette.deepMaroon),
      appBarTheme: AppBarTheme(
        backgroundColor: BvPalette.deepMaroon,
        foregroundColor: BvPalette.onMaroon,
        titleTextStyle: text(24, bold: true, color: BvPalette.onMaroon),
        toolbarHeight: 72,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: BvPalette.deepMaroon,
          foregroundColor: BvPalette.onMaroon,
          minimumSize: const Size(minTarget, minTarget),
          padding: buttonPadding,
          shape: buttonShape,
          textStyle: text(buttonTextSize, bold: true),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: BvPalette.deepMaroon,
          minimumSize: const Size(minTarget, minTarget),
          padding: buttonPadding,
          shape: buttonShape,
          side: const BorderSide(color: BvPalette.deepMaroon, width: 2),
          textStyle: text(buttonTextSize, bold: true),
        ),
      ),
      switchTheme: SwitchThemeData(
        trackOutlineColor: WidgetStateProperty.all(BvPalette.deepMaroon),
      ),
      listTileTheme: ListTileThemeData(
        minTileHeight: minTarget,
        titleTextStyle: text(bodySize),
        subtitleTextStyle: text(bodySize, color: BvPalette.warmBrown),
        iconColor: BvPalette.deepMaroon,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: BvPalette.warmIvory,
        titleTextStyle: text(26, bold: true),
        contentTextStyle: text(bodySize),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: BvPalette.deepMaroon,
        contentTextStyle: text(bodySize, color: BvPalette.onMaroon),
        closeIconColor: BvPalette.onMaroon,
      ),
      inputDecorationTheme: InputDecorationTheme(
        labelStyle: text(bodySize, color: BvPalette.warmBrown),
        helperStyle: text(bodySize, color: BvPalette.warmBrown),
        border: const OutlineInputBorder(),
        contentPadding: const EdgeInsets.all(18),
      ),
    );
  }
}
