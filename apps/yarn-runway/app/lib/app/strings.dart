/// All user-facing strings in one place, so ASO/localisation can find them.
///
/// Pure Dart (no Flutter imports).
library;

import '../features/runway/runway.dart';

class Strings {
  // ---- General ----
  static const String settingsTitle = 'Settings';
  static const String loadError =
      'Your saved checks could not be opened. Please restart the app.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String close = 'Close';
  static const String optional = 'optional';

  /// "row"/"rows" or "round"/"rounds".
  static String unitWord(bool rounds, int n) {
    final base = rounds ? 'round' : 'row';
    return n == 1 || n == -1 ? base : '${base}s';
  }

  // ---- Projects (home) ----
  static const String projectsTitle = 'Your runways';
  static const String newCheck = 'New check';
  static const String buyEstimate = 'Buy estimate';
  static const String emptyTitle = 'Will this ball make it?';
  static const String emptyBody =
      'Weigh the ball, work one row, weigh it again: those two kitchen-scale '
      'readings tell you how many rows your yarn still covers.';
  static const String howTitle = 'How a check works';
  static const String how1 = 'Weigh the ball: 50 g';
  static const String how2 = 'Work one row';
  static const String how3 = 'Weigh again: 47.6 g, so a row uses 2.4 g';
  static const String howResult =
      '18 rows to go → Tight: just enough, with the bind-off.';
  static const String tryExample = 'Walk through this example';
  static const String defaultProjectName = 'My project';
  static const String deleteTitle = 'Delete this check?';
  static const String deleteBody = 'Its readings are removed from this device.';
  static String cardSummary(bool rounds, int left, int needed) =>
      '~$left ${unitWord(rounds, left)} of yarn · $needed to go';
  static String weighedTimes(int n) =>
      n <= 1 ? 'Weighed once' : 'Weighed $n times';
  static const String cardInvalid = 'Readings need fixing';

  // ---- Verdict words (chips and headline) ----
  static const String makesIt = 'Makes it';
  static const String tight = 'Tight';
  static const String short = 'Short';

  // ---- Runway check ----
  static const String checkTitle = 'Runway check';
  static const String fieldName = 'Project name';
  static const String modeOneBall = 'One ball';
  static const String modeStripes = 'Stripes';
  static const String kindRows = 'Rows';
  static const String kindRounds = 'Rounds';
  static const String step1Title = 'Weigh the ball';
  static String step1Help(String unit) =>
      'Put the ball on the scale before you start the next row. ($unit)';
  static const String fieldBefore = 'Weight now';
  static String step2Title(bool rounds) =>
      rounds ? 'Work one round' : 'Work one row';
  static const String step2Help =
      'Work it as usual. If one row barely moves the scale, work a few and '
      'say how many.';
  static String fieldSampleRows(bool rounds) =>
      rounds ? 'Rounds worked' : 'Rows worked';
  static const String step3Title = 'Weigh again';
  static const String step3Help = 'Same scale, same ball.';
  static const String fieldAfter = 'Weight after';
  static const String stripesHelp =
      'Add each colour in the order you will work it, starting with the next '
      'stripe. Weigh its ball, work one full stripe, weigh again.';
  static String colourName(int i) => 'Colour ${String.fromCharCode(65 + i)}';
  static const String fieldColourName = 'Colour name';
  static String fieldStripeRows(bool rounds) =>
      rounds ? 'Rounds per stripe' : 'Rows per stripe';
  static const String fieldStripeBefore = 'Before the stripe';
  static const String fieldStripeAfter = 'After the stripe';
  static const String addColour = 'Add colour';
  static const String removeColour = 'Remove colour';
  static const String finishTitle = 'Finish line';
  static String fieldRowsNeeded(bool rounds) =>
      rounds ? 'Rounds still to work' : 'Rows still to work';
  static const String rowsNeededHelp = 'Before the bind-off.';
  static String fieldRowsDone(bool rounds) => rounds
      ? 'Rounds already worked ($optional)'
      : 'Rows already worked ($optional)';
  static const String rowsDoneHelp = 'Lets us name the row to bind off on.';
  static String shapingSwitch(bool rounds) =>
      rounds ? 'Rounds change length' : 'Rows change length';
  static const String shapingHelp =
      'Increases or decreases make each row use more or less yarn.';
  static String fieldStitches(bool rounds) =>
      rounds ? 'Stitches in that round' : 'Stitches in that row';
  static const String fieldChange = 'Stitches added (+) or removed (−)';
  static String fieldEvery(bool rounds) =>
      rounds ? 'Every how many rounds' : 'Every how many rows';
  static const String marginTitle = 'Play it safe';
  static String marginValue(int percent) => percent == 0
      ? 'No margin: trust the scale'
      : 'Assume each row uses $percent % more';
  static const String seeVerdict = 'See verdict';

  // ---- Input errors ----
  static const String errRequired = 'Enter a number';
  static const String errPositive = 'Must be more than 0';
  static const String errNotNegative = 'Cannot be negative';
  static const String errAfterNotLess =
      'Must be less than the first weight. Did you work the row?';
  static const String errWhole = 'Enter a whole number, 1 or more';
  static const String errRowsNeeded = 'Enter a whole number, 0 or more';
  static const String errRowsTooMany = 'That is more rows than we can check';
  static const String errChange = 'Enter a whole number, e.g. +2 or -1';
  static const String errShapingRunsOut =
      'The decreases use up every stitch before the finish line.';
  static const String fixErrors = 'Check the highlighted fields.';

  // ---- Verdict ----
  static const String verdictTitle = 'Verdict';
  static String headline(Verdict v, int spare, bool rounds) {
    switch (v) {
      case Verdict.makesIt:
        return 'Makes it with ~$spare ${unitWord(rounds, spare)} spare';
      case Verdict.tight:
        return spare == 0
            ? 'Tight: no ${unitWord(rounds, 2)} spare'
            : 'Tight: ~1 ${unitWord(rounds, 1)} spare';
      case Verdict.short:
        return 'Short by ~${-spare} ${unitWord(rounds, -spare)}';
    }
  }

  static String rowsLeftLabel(bool rounds) =>
      rounds ? 'Rounds of yarn left' : 'Rows of yarn left';
  static String rowsNeededLabel(bool rounds) =>
      rounds ? 'Rounds to go' : 'Rows to go';
  static String atLeast(int n) => '$n+';
  static String perRowCost(bool rounds, String weight) =>
      '~$weight per ${unitWord(rounds, 1)}';
  static String perRowCostShaped(bool rounds, String now, String end) =>
      '~$now per ${unitWord(rounds, 1)} now, ~$end by the last one';
  static String bindOffUses(String weight, String rows) =>
      'The bind-off uses ~$weight ($rows rows\' worth), already set aside.';
  static String bindOffBy(int row) => 'Start the bind-off by row $row.';
  static String bindOffAfter(bool rounds, int n) =>
      'Start the bind-off after ~$n more ${unitWord(rounds, n)}.';
  static const String noRoomForBindOff =
      'Not enough left for the bind-off: join new yarn now.';
  static String needMore(String weight) =>
      'Or find ~$weight more yarn to finish as planned.';
  static String needMoreOf(String weight, String colour) =>
      'Or find ~$weight more of $colour to finish as planned.';
  static String tightAdvice(bool rounds) =>
      'Weigh again about 5 ${unitWord(rounds, 5)} before the end.';
  static const String makesItAdvice = 'Keep going. Re-weigh if in doubt.';
  static String runsOutFirst(String colour) => '$colour runs out first.';
  static const String coloursTitle = 'Per colour';
  static String colourLine(String left, String needed) =>
      '$left left · needs ~$needed';
  static const String reweighNow = 'Re-weigh now';
  static const String reweighLater = 'Re-weigh later';
  static const String savedNote =
      'Saved. Weigh again a few rows from now to update the runway.';
  static String marginOnVerdict(int percent) => 'Safety margin: $percent %';
  static const String invalidSaved =
      'These readings no longer add up. Start a new check.';
  static const String runwayStart = 'now';
  static const String runwayFinish = 'finish';

  // ---- Re-weigh ----
  static const String reweighTitle = 'Re-weigh';
  static const String reweighHelp =
      'Weigh what is left and say how far there is to go. The yarn per row '
      'stays as measured.';
  static String fieldWeighsNow(String colour) =>
      colour.isEmpty ? 'Ball weighs now' : '$colour weighs now';
  static const String fieldStitchesNow = 'Stitches on the needle now';
  static const String update = 'Update';

  // ---- Buy estimate ----
  static const String buyTitle = 'Buy estimate';
  static const String buyIntro =
      'Weigh your swatch to estimate how much yarn a whole project needs.';
  static const String swatchTitle = 'Swatch';
  static const String fieldWidth = 'Width';
  static const String fieldHeight = 'Height';
  static const String fieldSwatchWeight = 'Swatch weight';
  static const String piecesTitle = 'Pieces';
  static String pieceName(int i) => 'Piece ${i + 1}';
  static const String fieldCount = 'How many';
  static const String addPiece = 'Add piece';
  static const String removePiece = 'Remove piece';
  static const String ballTitle = 'Ball size';
  static const String fieldBallSize = 'One ball weighs';
  static String extraValue(int percent) =>
      'Extra for seams and surprises: $percent %';
  static const String buyResultTitle = 'You need about';
  static String balls(int n, String size) =>
      '$n ${n == 1 ? 'ball' : 'balls'} of $size';
  static String alsoGrams(String grams) => '($grams)';
  static const String buyIncomplete =
      'Fill in the swatch, at least one piece and a ball size.';

  // ---- Settings ----
  static const String unitsTitle = 'Units';
  static const String weightLabel = 'Weight';
  static const String lengthLabel = 'Length';
  static const String bindOffTitle = 'Bind-off allowance';
  static const String bindOffHelp = 'Yarn set aside for binding off.';
  static String bindOffChoice(String rows) => '$rows rows';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Yarn Runway is made by a small independent studio. The runway and '
      'estimate maths are our own. Built with Flutter and open-source '
      'packages (see Open-source licences).\n\n'
      'Material Icons by Google, licensed under CC BY 4.0 '
      '(https://creativecommons.org/licenses/by/4.0/).';
}
