import 'package:material_ui/material_ui.dart';

import '../theme/nh_palette.dart';

/// Needle Hour theme from the registered palette (ASSETS.md): pale sky
/// background, graphite primary, sun yellow accent.
class AppTheme {
  static const Color darkBackground = Color(0xFF1B1F27);
  static const Color graphiteLight = Color(0xFFC9D3E3);

  static ThemeData light() {
    final scheme = ColorScheme.fromSeed(
      seedColor: NhPalette.graphite,
      primary: NhPalette.graphite,
      onPrimary: NhPalette.onPrimary,
      secondary: NhPalette.sunYellow,
      onSecondary: NhPalette.graphite,
      surface: NhPalette.paleSky,
      surfaceContainerLow: NhPalette.surface,
    );
    return _base(scheme);
  }

  static ThemeData dark() {
    final scheme = ColorScheme.fromSeed(
      seedColor: NhPalette.graphite,
      brightness: Brightness.dark,
      primary: graphiteLight,
      secondary: NhPalette.sunYellow,
      onSecondary: NhPalette.graphite,
      surface: darkBackground,
    );
    return _base(scheme);
  }

  static ThemeData _base(ColorScheme scheme) => ThemeData(
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    useMaterial3: true,
    // Tap targets stay at least 48 dp (AC 12).
    materialTapTargetSize: MaterialTapTargetSize.padded,
    visualDensity: VisualDensity.standard,
    inputDecorationTheme: const InputDecorationTheme(
      border: OutlineInputBorder(),
    ),
  );
}
