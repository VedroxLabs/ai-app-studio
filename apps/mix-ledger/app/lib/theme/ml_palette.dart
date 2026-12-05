// Soup Count theme tokens. Original work, studio (asset-art), 2026-12-05.
// Copy to apps/mix-ledger/app/lib/theme/ after scripts/new_app.py.
// Contrast ratios (WCAG 2.x) are for chip text on chip background; all >= 4.5:1.
// No safelight red anywhere: Dump uses a muted red-brown, never a saturated red.
import 'package:flutter/painting.dart';

abstract final class MlPalette {
  // Registered palette (studio/registry/concepts.csv)
  static const paleSteel = Color(0xFFE6ECEF); // background / icon ground
  static const deepTeal = Color(0xFF1D4E5F); // primary (7.63:1 on paleSteel)
  static const amber = Color(
    0xFFF2A93B,
  ); // accent (Near limit). Fill only, never text on paleSteel (1.67:1)

  // Supporting neutrals
  static const surface = Color(0xFFF7F9FA); // cards
  static const ink = Color(0xFF1B2328); // body text (13.4:1 on paleSteel)
  static const onPrimary = Color(0xFFFFFFFF); // text on deepTeal (9.1:1)
}

/// Batch status chip colours: background, text. The chip always shows the label text too.
enum MlStatusChip {
  fresh(Color(0xFFD4EAE3), Color(0xFF1D4E5F)), // 7.23:1
  inUse(Color(0xFFD3E1E8), Color(0xFF1D4E5F)), // 6.81:1
  nearLimit(Color(0xFFF2A93B), Color(0xFF3B2A08)), // 6.91:1
  dump(Color(0xFF8C4A3E), Color(0xFFFFFFFF)); // 6.64:1, muted red-brown

  const MlStatusChip(this.background, this.foreground);
  final Color background;
  final Color foreground;
}
