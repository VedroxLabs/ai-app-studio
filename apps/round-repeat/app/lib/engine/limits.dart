/// Every limit from spec.md "Limits & performance". Pure Dart.
library;

const int minBands = 1;
const int maxBands = 8;
const int minBandWidth = 2;
const int maxBandWidth = 24;
const int minBandRows = 1;
const int maxBandRows = 20;
const int minPaletteColours = 2;
const int maxPaletteColours = 4;
const int minTarget = 24;
const int maxTarget = 600;
const double minCircumferenceCm = 10;
const double maxCircumferenceCm = 200;
const double minCircumferenceIn = 4;
const double maxCircumferenceIn = 80;
const double minStsPer10 = 5;
const double maxStsPer10 = 60;
const double minRowsPer10 = 5;
const double maxRowsPer10 = 80;
const int maxDesigns = 50;
const int maxUndo = 50;
const int maxNameLength = 40;

/// Library motif widths (spec: 4–24 sts).
const int minMotifWidth = 4;
const int maxMotifWidth = 24;

/// Seam view maximum: 600 sts × (8 bands × 20 rows).
const int maxSeamRows = maxBands * maxBandRows;

/// PNG export long side.
const int maxExportPx = 4096;

/// Whether [count] can be used as the design's stitch count (and drawn in the
/// Seam view).
bool isUsableCount(int count) => count >= minTarget && count <= maxTarget;
