import 'package:material_ui/material_ui.dart';

import '../features/engine/status.dart';
import '../theme/ml_palette.dart';

/// Mix Ledger's identity (ASSETS.md, spec [B5]): pale steel ground, deep
/// teal primary, amber accent for Near limit, a muted red-brown only for
/// Dump. No safelight red anywhere; the error colour is the red-brown too.
class AppTheme {
  static const Color dumpRedBrown = Color(0xFF8C4A3E);

  static ThemeData light() {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: MlPalette.deepTeal,
          surface: MlPalette.surface,
        ).copyWith(
          primary: MlPalette.deepTeal,
          onPrimary: MlPalette.onPrimary,
          secondary: MlPalette.amber,
          onSecondary: const Color(0xFF3B2A08),
          surface: MlPalette.surface,
          onSurface: MlPalette.ink,
          error: dumpRedBrown,
          onError: Colors.white,
        );
    return ThemeData(
      colorScheme: scheme,
      useMaterial3: true,
      scaffoldBackgroundColor: MlPalette.paleSteel,
      appBarTheme: const AppBarTheme(
        backgroundColor: MlPalette.paleSteel,
        foregroundColor: MlPalette.ink,
      ),
      cardTheme: const CardThemeData(color: MlPalette.surface),
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
  }

  static MlStatusChip chipFor(BatchStatus s) => switch (s) {
    BatchStatus.fresh => MlStatusChip.fresh,
    BatchStatus.inUse => MlStatusChip.inUse,
    BatchStatus.nearLimit => MlStatusChip.nearLimit,
    BatchStatus.dump => MlStatusChip.dump,
  };
}
