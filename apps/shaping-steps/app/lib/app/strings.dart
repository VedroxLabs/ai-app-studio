/// All user-facing strings in one place, so ASO/localisation can find them.
///
/// Pure Dart (no Flutter imports) so the plan wording in
/// `lib/features/plan/` can use it in unit tests.
class Strings {
  // ---- General ----
  static const String homeTitle = 'Plans';
  static const String settingsTitle = 'Settings';
  static const String loadError =
      'Could not load your plans. Please try again.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String ok = 'OK';

  // ---- Home ----
  static const String newPlan = 'New plan';
  static const String emptyTitle = 'No plans yet';
  static const String emptyBody =
      'Turn a shaping instruction into a row-by-row plan you can follow on '
      'the needles or hook.';
  static const String emptyExample =
      'Example: decrease from 60 to 48 stitches, at each end, over 40 rows.';
  static const String tryExample = 'Try this example';
  static const String planDone = 'Done';
  static const String deletePlanTitle = 'Delete this plan?';
  static const String deletePlanBody =
      'The plan and its progress are removed from this device.';
  static String progress(String unitLabel, int current, int total) =>
      '$unitLabel $current of $total';

  // ---- New plan ----
  static const String newPlanTitle = 'New plan';
  static const String modeInRow = 'Across a row';
  static const String modeOverRows = 'Over rows';
  static const String modeButtonholes = 'Buttonholes';
  static const String craftKnit = 'Knit';
  static const String craftCrochet = 'Crochet';
  static const String fabricFlat = 'Flat';
  static const String fabricRound = 'In the round';
  static const String fieldName = 'Plan name (optional)';
  static const String fieldStart = 'Stitches now';
  static const String fieldTarget = 'Stitches wanted';
  static const String fieldRows = 'Over how many rows';
  static const String fieldRounds = 'Over how many rounds';
  static const String fieldPerRow = 'Stitches per shaping row';
  static const String fieldBand = 'Stitches on the band';
  static const String fieldHoles = 'Number of buttonholes';
  static const String fieldHoleSts = 'Stitches per buttonhole';
  static const String shapeAt = 'Shape at';
  static const String placeEachEnd = 'Each end';
  static const String placeEvenly = 'Evenly';
  static const String placeOneEdge = 'One edge';
  static const String calculate = 'Make plan';
  static const String fieldRequired = 'Enter a whole number';

  // ---- Errors (calculators) ----
  static const String errStartTooSmall = 'Stitches now must be at least 1.';
  static const String errTargetTooSmall = 'Stitches wanted must be at least 1.';
  static const String errNoChange =
      'Stitches now and stitches wanted are the same, so there is nothing to '
      'shape.';
  static String errTooManyInRow(int changes, int max) =>
      '$changes changes will not fit in one row. This row can take at most '
      '$max. Spread them over several rows instead.';
  static const String errRowsTooSmall = 'Rows must be at least 1.';
  static String errTooFewRows(int change, int needed, int rows) =>
      'Not possible: $change stitches needs $needed shaping rows, but there '
      'are only $rows rows. Use more rows, or change more stitches per '
      'shaping row.';
  static String errNotDivisible(int change, int perRow) =>
      'A change of $change stitches cannot be split into shaping rows of '
      '$perRow stitches. Choose a target that differs by a multiple of '
      '$perRow, or shape at one edge.';
  static const String errPerRowTooSmall =
      'Stitches per shaping row must be at least 1.';
  static const String errHolesTooFew = 'Add at least 1 buttonhole.';
  static const String errHoleSizeInvalid =
      'Each buttonhole needs at least 1 stitch.';
  static String errBandTooNarrow(int min) =>
      'The band is too narrow. These buttonholes need at least $min '
      'stitches.';
  static String errStitchesOverLimit(int max) =>
      'That is more stitches than this app plans for. Use at most $max '
      'stitches.';
  static String errRowsOverLimit(int max) =>
      'That is more rows than this app plans for. Use at most $max rows.';
  static String errHolesOverLimit(int max) => 'Use at most $max buttonholes.';
  static String errHoleSizeOverLimit(int max) =>
      'Each buttonhole can use at most $max stitches.';
  static const String errInternal =
      'Something went wrong with this plan. Please check the numbers.';

  // ---- Plan result ----
  static const String resultTitle = 'Your plan';
  static const String summaryHeading = 'Summary';
  static const String checkHeading = 'Stitch check';
  static const String stepsHeading = 'Row by row';
  static const String startWorking = 'Start working';
  static const String continueWorking = 'Continue working';
  static const String savePlan = 'Save plan';
  static const String saved = 'Plan saved';
  static String checkStitches(int start, int end) =>
      'Starts with $start sts, ends with $end sts. Count matches.';
  static String checkRows(int shapingRows, int lastRow, int rows) =>
      '$shapingRows shaping rows, the last on row $lastRow of $rows.';
  static String checkButtonholes(int holes, int holeSts, int plain, int band) =>
      '$holes × $holeSts buttonhole sts + $plain plain sts = $band sts. '
      'Count matches.';
  static String defaultNameInRow(int start, int target) =>
      '$start → $target sts in one row';
  static String defaultNameOverRows(
    int start,
    int target,
    int rows,
    String unit,
  ) => '$start → $target sts over $rows ${unit.toLowerCase()}s';
  static String defaultNameButtonholes(int holes, int band) =>
      '$holes buttonholes on $band sts';

  // ---- Work mode ----
  static const String workTitle = 'Work mode';
  static const String tapToAdvance = 'Tap anywhere for the next one';
  static const String undo = 'Undo';
  static const String keepScreenOn = 'Keep screen on';
  static const String noMoreShaping = 'No more shaping rows after this.';
  static String nextShaping(String unit, int row, int inRows) => inRows == 0
      ? 'This is a shaping ${unit.toLowerCase()}.'
      : 'Next shaping: ${unit.toLowerCase()} $row (in $inRows)';
  static String nextStep(String instruction) => 'Next: $instruction';
  static const String lastStep = 'This is the last step.';
  static String stitchesAfter(int sts) => '$sts sts after this';
  static const String completeTitle = 'Plan complete!';
  static const String completeBody = 'Nicely done. Every row is worked.';
  static const String backToPlans = 'Back to plans';

  // ---- Settings ----
  static const String terminology = 'Terminology';
  static const String terminologyUs = 'US';
  static const String terminologyUk = 'UK';
  static const String terminologyHelp =
      'US: single crochet (sc), bind off. UK: double crochet (dc), cast off.';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Shaping Steps. Shaping maths, wording and artwork are original work by '
      'the Shaping Steps team. Icons: Material Icons by Google, licensed '
      'under CC BY 4.0 (creativecommons.org/licenses/by/4.0). Open-source '
      'software is listed under Open-source licences.';

  // ---- Pattern wording ----
  static const String unitRow = 'Row';
  static const String unitRound = 'Round';
  static const String unitStep = 'Step';
  static const String workEven = 'Work even (no shaping)';

  /// Crochet base stitch: US single crochet = UK double crochet.
  static String crochetStitch({required bool uk}) => uk ? 'dc' : 'sc';

  static String knitPlain(int n) => 'K$n';
  static String crochetPlain(String st, int n) => '$st $n';
  static const String knitInc = 'M1';
  static const String knitDec = 'k2tog';
  static String crochetInc(String st) => '2 $st in next st';
  static String crochetDec(String st) => '${st}2tog';

  static String repeat(String body, int times) =>
      '*$body; rep from * $times times';

  static String knitButtonhole(int w, {required bool uk}) =>
      uk ? 'cast off $w' : 'BO $w';
  static String crochetButtonhole(int w, {required bool uk}) =>
      uk ? 'ch $w, miss $w' : 'ch $w, sk $w';
  static String knitButtonholeReturn(int w, {required bool uk}) => uk
      ? 'Next row: work across, casting on $w sts over each gap.'
      : 'Next row: work across, CO $w sts over each gap.';
  static String crochetButtonholeReturn(int w, String st) =>
      'Next row: work across, $w $st in each ch-$w space.';
  static String buttonholeLabel(int n, int total) =>
      '(buttonhole $n of $total)';

  static String knitShapeEachEnd({required bool inc, required bool round}) =>
      round
      ? '${inc ? 'Inc' : 'Dec'} 1 each side of marker'
      : '${inc ? 'Inc' : 'Dec'} 1 at each end';
  static String knitShapeOneEdge({required bool inc}) =>
      '${inc ? 'Inc' : 'Dec'} 1 at shaping edge';
  static String crochetShapeEachEnd(
    String st, {
    required bool inc,
    required bool round,
  }) => round
      ? (inc
            ? '2 $st in st each side of marker'
            : '${st}2tog each side of marker')
      : (inc ? '2 $st in first and last st' : '${st}2tog at each end');
  static String crochetShapeOneEdge(String st, {required bool inc}) =>
      inc ? '2 $st in edge st' : '${st}2tog at shaping edge';
  static String shapeEvenly(int n, String spread, {required bool inc}) =>
      '${inc ? 'Inc' : 'Dec'} $n evenly: $spread';
  static String shapeEvenlyShort(int n, {required bool inc}) =>
      '${inc ? 'Inc' : 'Dec'} $n evenly';

  static String every(int n, String unit) {
    final u = unit.toLowerCase();
    if (n == 1) return 'every $u';
    return 'every ${ordinal(n)} $u';
  }

  static String runTimes(String every, int times) => '$every ×$times';
  static String summaryOverRows(String shaping, List<String> runs) =>
      '$shaping ${runs.join(', then ')}';

  static String ordinal(int n) {
    final mod100 = n % 100;
    if (mod100 >= 11 && mod100 <= 13) return '${n}th';
    return switch (n % 10) {
      1 => '${n}st',
      2 => '${n}nd',
      3 => '${n}rd',
      _ => '${n}th',
    };
  }
}
