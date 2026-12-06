// Ghar Register theme tokens. Original work, studio (asset-art), 2026-12-06.
// Copy to apps/ghar-register/app/lib/theme/ after scripts/new_app.py.
// Contrast ratios are WCAG 2.x, computed by asset-art.
import 'package:flutter/painting.dart';

abstract final class GrPalette {
  // Registered palette (studio/registry/concepts.csv)
  static const notebookCream = Color(
    0xFFFAF3E0,
  ); // screen background, icon ground
  static const inkBlue = Color(
    0xFF1F3A93,
  ); // primary + body text (9.10:1 on cream)
  /// Accent for ticks, "Settled" and the "Paid ✓" stamp only. 3.83:1 on cream:
  /// fine for icons, ticks and large bold text, never for body text.
  static const tickGreen = Color(0xFF2E8B57);

  // Supporting tones
  static const tickGreenText = Color(
    0xFF1F7A4A,
  ); // if a small green label is unavoidable (4.81:1)
  static const paper = Color(
    0xFFFFFBEF,
  ); // Hisaab card page, list cards (ink 9.74:1)
  static const ruleLine = Color(0xFFC9CFE3); // ruled lines (decoration only)
  static const marginRule = Color(
    0xFF8E9BC8,
  ); // margin double rule (decoration only)
  static const pencilGrey = Color(
    0xFF6B6F7B,
  ); // secondary text (4.53:1 cream, 4.85:1 paper)
  static const dogEar = Color(0xFFE9E1C8); // folded corner on the card
  static const onInk = Color(0xFFFFFFFF); // text on inkBlue (10.07:1)
}

/// Hisaab card geometry (logical px at the 1080 x 1350 share size; scale linearly).
/// Reference render: apps/ghar-register/art/design/hisaab-card.png (not bundled).
abstract final class HisaabCardSpec {
  static const width = 1080.0;
  static const height = 1350.0;
  static const pageInset = 40.0; // cream border round the page
  static const pageBorder = 3.0; // inkBlue
  static const dogEar = 80.0; // folded top-right corner
  static const firstRuleY = 190.0;
  static const ruleStep = 64.0; // ruled lines, 2 px ruleLine
  static const marginRuleX =
      134.0; // double rule at x and x + 6, 2 px marginRule
  static const contentX = 170.0;
  static const gridTop = 330.0; // weekday header; cells start 44 px lower
  static const cellW = 118.0;
  static const cellH = 104.0;
  static const cellGap = 10.0;
  static const cellRadius = 10.0;
  // Stamp: rounded rectangle, double border, rotated -8 degrees. Never a circle or seal.
  static const stampW = 270.0;
  static const stampH = 106.0;
  static const stampTurnDegrees = -8.0;
}
