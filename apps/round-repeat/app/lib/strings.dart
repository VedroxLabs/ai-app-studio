/// All user-facing text for Round Repeat, in one place so ASO can localise it
/// later (spec AC8). A test checks this file for words the app must never
/// use (see test/strings_test.dart).
library;

import 'engine/gauge.dart';
import 'engine/solver.dart';

String _sts(int n) => n == 1 ? '1 st' : '$n sts';

String _num(double v) {
  final s = v.toStringAsFixed(1);
  return s.endsWith('.0') ? s.substring(0, s.length - 2) : s;
}

class Strings {
  // App-wide.
  static const String loadError =
      'Could not load your designs. Please restart the app.';
  static const String cancel = 'Cancel';
  static const String save = 'Save';
  static const String close = 'Close';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String rename = 'Rename';
  static const String duplicate = 'Duplicate';
  static const String undo = 'Undo';
  static const String apply = 'Apply';
  static const String nameLabel = 'Name';
  static const String nameEmpty = 'Enter a name.';
  static const String cm = 'cm';
  static const String inches = 'in';
  static String stitches(int n) => _sts(n);
  static String copyOf(String name) {
    final s = '$name copy';
    return s.length <= 40 ? s : s.substring(0, 40);
  }

  // Designs (home).
  static const String emptyTitle = 'Stack your first bands';
  static const String emptyBody =
      'Pick a motif from the library or start blank. Add more bands, then '
      'find a stitch count every band fits and check the start of the round.';
  static const String startFromLibrary = 'Start from library';
  static const String newDesign = 'New design';
  static const String designMenu = 'Design options';
  static const String renameDesign = 'Rename design';
  static const String deleteDesignTitle = 'Delete design?';
  static String deleteDesignBody(String name) =>
      '"$name" and its bands will be removed from this device.';
  static const String designLimit =
      '50 designs is the most you can keep. Delete one to add another.';
  static String designsHeader(int n) => 'Designs ($n of 50)';
  static String designName(int n) => 'Design $n';
  static String moreBands(int n) => '+ $n more';
  static String noCountYet(int bands) =>
      '${bands == 1 ? '1 band' : '$bands bands'} · no count chosen';
  static String cardCount(int count, int bands) =>
      '${_sts(count)} · ${bands == 1 ? '1 band' : '$bands bands'}';

  // Band stack.
  static const String paletteSection = 'Palette';
  static const String addColour = 'Add colour';
  static const String pickColour = 'Pick a colour';
  static const String removeColour = 'Remove this colour';
  static String colourLabel(int i) => i == 0 ? 'Background' : 'Colour ${i + 1}';
  static String bandsSection(int n) => 'Bands ($n of 8)';
  static String bandName(int n) => 'Band $n';
  static String bandSize(int width, int rows) =>
      '${_sts(width)} × ${rows == 1 ? '1 row' : '$rows rows'}';
  static String bandSizeFiller(int width, int rows) =>
      '${bandSize(width, rows)} · seam filler';
  static const String bandMenu = 'Band options';
  static const String renameBand = 'Rename band';
  static const String fillerOn = 'Use as seam filler';
  static const String fillerOff = 'Stop seam filler';
  static const String addBlank = 'Blank band';
  static const String addFromLibrary = 'From library';
  static const String bandLimit = '8 bands is the most per design.';
  static const String fitButton = 'Fit';
  static const String seamButton = 'Seam view';
  static String everyBandFits(int count) => 'Every band fits ${_sts(count)}';
  static String bandsBreak(int count, int n) =>
      '${_sts(count)}: ${n == 1 ? '1 band breaks' : '$n bands break'} → Fit';
  static String noFitNear(int target) => 'No fit near $target → Fit';
  static const String setTarget = 'Set a target → Fit';

  // Band editor.
  static const String modeDraw = 'Draw';
  static const String modeMove = 'Move';
  static const String toolPencil = 'Pencil';
  static const String toolFill = 'Fill';
  static const String toolMirror = 'Mirror left and right';
  static const String toolFlip = 'Flip top and bottom';
  static const String toolShiftLeft = 'Shift left';
  static const String toolShiftRight = 'Shift right';
  static const String toolAddColumn = 'Add column';
  static const String toolRemoveColumn = 'Remove column';
  static const String toolAddRow = 'Add row';
  static const String toolRemoveRow = 'Remove row';
  static const String bandSizeLimit =
      'Bands are 2 to 24 sts wide and 1 to 20 rows tall.';

  // Fit.
  static const String fitTitle = 'Fit';
  static const String targetSection = 'Target';
  static const String modeStitches = 'Stitches';
  static const String modeCircumference = 'Circumference';
  static const String targetLabel = 'Target stitches';
  static String circumferenceLabel(String unit) => 'Circumference ($unit)';
  static String computedTarget(int t) => 'Target: ${_sts(t)}';
  static String computedTargetError(int t) =>
      'Target would be ${_sts(t)}. Use 24 to 600 sts.';
  static const String gaugeSection = 'Gauge';
  static const String stsPer10Label = 'Stitches per 10 cm';
  static const String rowsPer10Label = 'Rows per 10 cm';
  static const String rowsPer10Help = 'Sets the cell shape in the Seam view.';
  static const String resultsSection = 'Counts every band fits';
  static String repeatEvery(int l, List<int> widths) => widths.isEmpty
      ? 'Every band is a seam filler, so any count works.'
      : 'Repeat: every ${_sts(l)} (${widths.join(', ')})';
  static String practical(int percent) =>
      '${percent >= 0 ? '+' : '−'}${percent.abs()} % from target · practical';
  static String notPractical(int percent) =>
      '${percent >= 0 ? '+' : '−'}${percent.abs()} % from target · '
      'not practical';
  static const String countOutOfRange =
      'The Seam view draws 24 to 600 sts. Pick another count.';
  static const String useThisCount = 'Use this count';
  static const String fixesSection = 'One-stitch fixes';
  static String fixesHelp(int target) =>
      'No count within 10 % of $target. Change one band:';
  static String fixLabel(Fix f) => switch (f.kind) {
    FixKind.widen =>
      'Widen ${f.width}→${f.width + 1}: '
          '${f.counts.join(' or ')} sts',
    FixKind.seamFiller =>
      'Seam filler on ${f.width}-st band: '
          '${f.counts.first} sts, ${f.leftover} left over',
  };
  static String fixDetail(Fix f, String band) => switch (f.kind) {
    FixKind.widen =>
      '$band gets a background column. New repeat: every ${_sts(f.newLcm)}.',
    FixKind.seamFiller =>
      '$band repeats ${f.repeats} times; ${_sts(f.leftover)} of background '
          'sit just before the start of round.',
  };
  static const String fixApplied = 'Fix applied.';
  static const String fixInputs = 'Fix the values above to see counts.';
  static String? inputError(InputError? e, double min, double max) =>
      switch (e) {
        null => null,
        InputError.missing => 'Enter a number.',
        InputError.notNumber => 'Enter a number like ${_num(min)}.',
        InputError.tooLow ||
        InputError.tooHigh => 'Use ${_num(min)} to ${_num(max)}.',
      };

  // Seam view.
  static const String seamTitle = 'Seam view';
  static String seamSummary(int count, double sts, double rows) =>
      '${_sts(count)} at ${_num(sts)} sts and ${_num(rows)} rows per 10 cm. '
      'Pinch to zoom, drag to pan.';
  static const String seamNoCount = 'Choose a count in Fit to see the round.';
  static const String startMarker =
      'Start of round: the coral line on the left edge.';
  static const String seamAllFit = 'Every band repeats evenly.';
  static String leftOver(String band, int n) => '$band: ${_sts(n)} left over';
  static String fillerNote(String band, int n) =>
      '$band: seam filler, ${_sts(n)} of background before the start';
  static const String exportTooltip = 'Export PNG';
  static const String exportTitle = 'Export PNG';
  static const String exportFull = 'Full round';
  static const String exportFullHelp = 'The whole round at true gauge.';
  static const String exportRepeats = 'One repeat per band';
  static const String exportRepeatsHelp = 'Each band once, as a chart.';
  static const String exportFailed = 'Could not export the image.';
  static String fileFull(String design, int count) =>
      '${_file(design)}-round-$count.png';
  static String fileRepeats(String design) => '${_file(design)}-repeats.png';
  static String _file(String s) {
    final f = s.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-');
    final t = f.replaceAll(RegExp(r'^-+|-+$'), '');
    return t.isEmpty ? 'round-repeat' : t;
  }

  // Library.
  static const String libraryTitle = 'Library';
  static const String libraryHelp =
      'Simple original motifs. Tap one to use it as a band.';
  static const String allWidths = 'All';
  static String widthChip(int w) => '$w sts';
  static const Map<String, String> motifFamilies = {
    'dots': 'Dots',
    'crosses': 'Cross',
    'checks': 'Checks',
    'zigzag': 'Zigzag',
    'steps': 'Steps',
    'diamond': 'Diamond',
    'solidDiamond': 'Solid diamond',
    'peaks': 'Peaks',
  };
  static String motifName(String family, int width) =>
      '${motifFamilies[family] ?? family} $width';

  // Swatches (same order as engine/palette.dart).
  static const List<String> swatchNames = [
    'Cream',
    'White',
    'Charcoal',
    'Bottle green',
    'Sage',
    'Coral',
    'Rust',
    'Mustard',
    'Navy',
    'Sky',
    'Plum',
    'Rose',
    'Grey',
    'Teal',
    'Brown',
    'Lilac',
  ];

  // Settings.
  static const String settingsTitle = 'Settings';
  static const String unitsTitle = 'Circumference units';
  static const String unitsHelp = 'Gauge is always per 10 cm.';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Round Repeat is made by a small independent studio. The solver and '
      'the library motifs are our own. Built with Flutter and open-source '
      'packages (see Open-source licences).\n\n'
      'Material Icons by Google, licensed under CC BY 4.0 '
      '(https://creativecommons.org/licenses/by/4.0/).';
}

/// Unit label for [unit].
String unitLabel(LengthUnit unit) =>
    unit == LengthUnit.cm ? Strings.cm : Strings.inches;
