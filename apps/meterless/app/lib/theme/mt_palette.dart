// Meterless UI tokens. Original work, studio (asset-art), 2026-12-05.
// Copy to apps/meterless/app/lib/theme/ after scripts/new_app.py.
import 'package:flutter/painting.dart';

abstract final class MtPalette {
  // Registered palette (studio/registry/concepts.csv)
  static const warmGrey = Color(0xFFECEAE6); // background / icon ground
  static const ink = Color(0xFF151515); // primary, text (15.2:1 on warmGrey)
  static const signalRed = Color(
    0xFFD7263D,
  ); // accent: shutter button and Miss fills only. White text on it 4.96:1

  /// Red used for *text* (Miss tags) on warmGrey: 5.68:1. signalRed itself is 4.13:1, too low for small text.
  static const signalRedText = Color(0xFFB01E31);
  static const keeper = Color(0xFF151515); // Keeper / Perfect tags are ink; grades always carry text, never colour alone
  static const contactSheetBase = Color(
    0xFF1E1D1B,
  ); // contact-sheet paper rebate (dark), frame numbers in warmGrey
}
