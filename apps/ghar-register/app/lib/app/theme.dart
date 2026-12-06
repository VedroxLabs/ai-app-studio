import 'package:material_ui/material_ui.dart';

import '../theme/gr_palette.dart';

/// Ghar Register identity (ASSETS.md): notebook cream, ink blue, tick green
/// for ticks and "Settled" only. Noto Sans Devanagari is the fallback for
/// Hindi; Latin uses the system font. Body text ≥ 18 sp, tap targets ≥ 56 dp.
class AppTheme {
  static const String devanagari = 'NotoSansDevanagari';
  static const List<String> fallback = [devanagari];
  static const double minTap = 56;

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: GrPalette.inkBlue,
          surface: GrPalette.notebookCream,
        ).copyWith(
          primary: GrPalette.inkBlue,
          onPrimary: GrPalette.onInk,
          secondary: GrPalette.tickGreen,
          surface: GrPalette.notebookCream,
          onSurface: GrPalette.inkBlue,
          onSurfaceVariant: GrPalette.pencilGrey,
        );
    final base = ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      fontFamilyFallback: fallback,
      scaffoldBackgroundColor: GrPalette.notebookCream,
    );
    final text = base.textTheme
        .copyWith(
          bodyLarge: base.textTheme.bodyLarge?.copyWith(fontSize: 18),
          bodyMedium: base.textTheme.bodyMedium?.copyWith(fontSize: 18),
          bodySmall: base.textTheme.bodySmall?.copyWith(fontSize: 16),
          titleMedium: base.textTheme.titleMedium?.copyWith(
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
          labelLarge: base.textTheme.labelLarge?.copyWith(fontSize: 18),
        )
        .apply(
          bodyColor: GrPalette.inkBlue,
          displayColor: GrPalette.inkBlue,
          fontFamilyFallback: fallback,
        );
    const tapSize = Size(minTap, minTap);
    return base.copyWith(
      textTheme: text,
      appBarTheme: const AppBarTheme(
        backgroundColor: GrPalette.notebookCream,
        foregroundColor: GrPalette.inkBlue,
        centerTitle: false,
      ),
      cardTheme: const CardThemeData(
        color: GrPalette.paper,
        elevation: 0,
        margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        shape: RoundedRectangleBorder(
          side: BorderSide(color: GrPalette.ruleLine),
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(minimumSize: tapSize),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(minimumSize: tapSize),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: tapSize),
      ),
      iconButtonTheme: IconButtonThemeData(
        style: IconButton.styleFrom(minimumSize: tapSize),
      ),
      listTileTheme: const ListTileThemeData(minTileHeight: minTap),
      navigationBarTheme: const NavigationBarThemeData(
        backgroundColor: GrPalette.paper,
        indicatorColor: GrPalette.ruleLine,
      ),
      dividerTheme: const DividerThemeData(color: GrPalette.ruleLine),
    );
  }
}
