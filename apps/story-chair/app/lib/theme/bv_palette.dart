// Baithak Voice theme tokens. Original work, studio (asset-art), 2026-12-06.
// Copy to apps/story-chair/app/lib/theme/ after scripts/new_app.py.
// Contrast ratios are WCAG 2.x, computed by asset-art. Text pairs are >= 7:1 (AAA) unless noted.
import 'package:flutter/painting.dart';

abstract final class BvPalette {
  // Registered palette (studio/registry/concepts.csv)
  static const warmIvory = Color(0xFFFFF8EC); // background
  static const deepMaroon = Color(
    0xFF6B1E2E,
  ); // text + primary (10.75:1 on ivory)
  /// Record button fill. Label in deepMaroon, >= 24 sp bold: 5.65:1, which is AAA for large
  /// text (>= 4.5:1) but not for body text. Never put small text on marigold.
  static const marigold = Color(0xFFF2A900);

  // Supporting tones
  static const maroonDeep = Color(
    0xFF4E1520,
  ); // icon ground shade, pressed primary
  static const sand = Color(0xFFEFE3CC); // dividers, card footer label
  static const warmBrown = Color(
    0xFF5C4A3F,
  ); // secondary text (7.94:1 on ivory)
  static const onMaroon =
      warmIvory; // text on maroon bands and buttons (10.75:1)
  /// Recording banner: fill + "● Recording" text in warmIvory (8.79:1). Always colour + text.
  static const recording = Color(0xFF8A1C1C);
}

/// Story card share image, 1080 x 1350. Reference: apps/story-chair/art/design/story-card.png.
/// Maroon top band with an ivory arch (sitting-room doorway), marigold armchair, question
/// (Noto Sans Bold 62, centred, maroon), the other language below (44), a fixed decorative
/// marigold voice-bar strip, maroon footer with "— `<first name>` · `<date>`" and the app name.
/// Shares no element with Ghar Register (ruled page, dog-ear, stamp) or Host Folio cards.
abstract final class StoryCardSpec {
  static const width = 1080.0;
  static const height = 1350.0;
  static const topBand = 300.0;
  static const archInset = 90.0; // arch spans x 90..990, crown at y 120
  static const chairSize = 150.0; // centred, top at y 205
  static const questionTop = 470.0;
  static const questionSize = 62.0;
  static const questionLine = 86.0;
  static const sideMargin = 130.0;
  static const footer = 150.0;

  /// Decorative bar heights (0..1); a pattern, not a real recording.
  static const wave = [
    0.25,
    0.4,
    0.7,
    0.5,
    0.9,
    0.6,
    0.35,
    0.8,
    1.0,
    0.55,
    0.3,
    0.65,
    0.85,
    0.45,
    0.6, //
    0.95, 0.7, 0.4, 0.5, 0.75, 0.35, 0.6, 0.9, 0.5, 0.3, 0.45, 0.7, 0.4, 0.25,
  ];
}
