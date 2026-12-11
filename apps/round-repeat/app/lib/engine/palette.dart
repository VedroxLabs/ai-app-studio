/// The fixed set of 16 swatches (spec: no free colour picker). ARGB values.
/// Names live in lib/strings.dart (Strings.swatchNames), same order.
library;

const List<int> swatchArgb = [
  0xFFF4EFE3, // cream
  0xFFFFFFFF, // white
  0xFF2B2B2B, // charcoal
  0xFF1F4A3A, // bottle green
  0xFF9DB59A, // sage
  0xFFE36F7A, // coral
  0xFFB5532E, // rust
  0xFFD9A62E, // mustard
  0xFF22335C, // navy
  0xFF7FB3D5, // sky
  0xFF6B3A5E, // plum
  0xFFE8B4BC, // rose
  0xFF9A9A9A, // grey
  0xFF2E7D7A, // teal
  0xFF6B4A33, // brown
  0xFFB7A6D6, // lilac
];

/// Cream background, bottle green, coral.
const List<int> defaultPalette = [0, 3, 5];
