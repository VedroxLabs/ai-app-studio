import 'dart:ui';

/// Colours for the chart. Fixed palette from the spec / ASSETS.md:
/// cream main #F4EEDC, deep indigo contrast #2B2D6E, rust accent #B5532E.
/// The colour-blind alternate is cream + black with a dot marker on every
/// contrast stitch, so the two colours never rely on hue alone.
class StitchPalette {
  const StitchPalette({
    required this.page,
    required this.empty,
    required this.emptyBorder,
    required this.main,
    required this.mainBorder,
    required this.mainShade,
    required this.contrast,
    required this.contrastBorder,
    required this.contrastShade,
    required this.marker,
    required this.markContrast,
    required this.clueText,
  });

  static const Color cream = Color(0xFFF4EEDC);
  static const Color indigo = Color(0xFF2B2D6E);
  static const Color rust = Color(0xFFB5532E);
  static const Color black = Color(0xFF000000);

  /// Row is valid (with a tick marker as well, for colour-blind players).
  static const Color valid = Color(0xFF3F7D4E);

  /// Row breaks a rule (with a cross marker as well).
  static const Color broken = rust;

  /// Neutral clue chip.
  static const Color chip = Color(0xFFDCD8E8);
  static const Color pageColor = Color(0xFFE9E3D1);

  static const StitchPalette standard = StitchPalette(
    page: pageColor,
    empty: Color(0xFFD3CAB2),
    emptyBorder: Color(0xFFBDB39A),
    main: cream,
    mainBorder: Color(0xFFB9AE92),
    mainShade: Color(0xFFE3D9BE),
    contrast: indigo,
    contrastBorder: Color(0xFF1C1D4A),
    contrastShade: Color(0xFF404389),
    marker: cream,
    markContrast: false,
    clueText: indigo,
  );

  static const StitchPalette colourBlind = StitchPalette(
    page: pageColor,
    empty: Color(0xFFD3CAB2),
    emptyBorder: Color(0xFFBDB39A),
    main: cream,
    mainBorder: Color(0xFF8C826A),
    mainShade: Color(0xFFE3D9BE),
    contrast: black,
    contrastBorder: black,
    contrastShade: Color(0xFF3A3A3A),
    marker: cream,
    markContrast: true,
    clueText: black,
  );

  final Color page;
  final Color empty;
  final Color emptyBorder;
  final Color main;
  final Color mainBorder;
  final Color mainShade;
  final Color contrast;
  final Color contrastBorder;
  final Color contrastShade;

  /// Dot drawn on contrast stitches when [markContrast] is on.
  final Color marker;
  final bool markContrast;

  /// Clue numbers on rows that are not finished yet.
  final Color clueText;
}
