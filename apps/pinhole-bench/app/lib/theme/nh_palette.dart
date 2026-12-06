// Needle Hour theme tokens. Original work, studio (asset-art), 2026-12-05.
// Copy to apps/pinhole-bench/app/lib/theme/ after scripts/new_app.py.
import 'package:flutter/painting.dart';

abstract final class NhPalette {
  // Registered palette (studio/registry/concepts.csv)
  static const paleSky = Color(0xFFE3EEF7); // background / icon ground
  static const graphite = Color(
    0xFF2E3440,
  ); // primary, text (10.6:1 on paleSky)
  static const sunYellow = Color(
    0xFFF4C430,
  ); // accent: fills, countdown ring, badges. Text on it uses graphite (7.6:1)

  static const surface = Color(0xFFF6FAFD); // cards
  static const onPrimary = Color(0xFFFFFFFF); // text on graphite (12.5:1)
}
