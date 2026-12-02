import 'package:material_ui/material_ui.dart';

/// Each app gets its own visual identity from asset-art. Change the seed
/// colour and typography here, and record the palette in ASSETS.md so the
/// Uniqueness Auditor can compare it.
class AppTheme {
  static const Color seed = Color(0xFF3B6E8F);

  static ThemeData light() => ThemeData(
    colorScheme: ColorScheme.fromSeed(seedColor: seed),
    useMaterial3: true,
  );

  static ThemeData dark() => ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: seed,
      brightness: Brightness.dark,
    ),
    useMaterial3: true,
  );
}
