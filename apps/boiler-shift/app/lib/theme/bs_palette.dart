// Boiler Shift 16-colour palette. Original work, studio (asset-art), 2026-12-06.
// Copy to apps/boiler-shift/app/lib/theme/ after scripts/new_app.py.
// Every sprite in assets/images uses only these colours.
import 'dart:ui' show Color;

abstract final class BsPalette {
  static const soot = Color(0xFF16161D); // soot
  static const iron = Color(0xFF2B2B36); // iron
  static const slate = Color(0xFF4D4F57); // slate (coat)
  static const slateLight = Color(0xFF6E7383); // slate light
  static const ash = Color(0xFFA7A9B0); // ash (hair, steel)
  static const steamWhite = Color(0xFFE8E4DA); // steam white
  static const copperDark = Color(0xFF7A3B1A); // copper dark
  static const copper = Color(0xFFC26A2E); // copper
  static const copperLight = Color(0xFFE39A5B); // copper light
  static const skin = Color(0xFFD9A07A); // skin
  static const skinShade = Color(0xFFA86A4C); // skin shade
  static const safetyOrange = Color(0xFFF07A1A); // safety orange (gauntlets)
  static const gaugeTeal = Color(0xFF3FA7A0); // gauge teal (gauge faces only)
  static const tealDark = Color(0xFF23615D); // teal dark (gauge faces only)
  static const alarmRed = Color(
    0xFFC9302C,
  ); // alarm red (gauge red zone, needle tip only)
  static const sparkYellow = Color(
    0xFFF2D45C,
  ); // spark yellow (sparks, lamps, stars)

  /// Letterbox and UI ground.
  static const letterbox = soot;

  /// CRT scanline overlay: soot at 15 % (Settings toggle, on by default).
  static const scanline = Color(0x2616161D);
}
