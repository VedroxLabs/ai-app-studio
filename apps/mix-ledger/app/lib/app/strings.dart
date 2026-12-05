import '../features/engine/batch.dart';
import '../features/engine/limits.dart';
import '../features/engine/numbers.dart';
import '../features/engine/rules.dart';
import '../features/engine/status.dart';
import 'app_config.dart';

/// All user-facing strings in one place, so ASO/localisation can find them.
class Strings {
  // General
  static const String loadError =
      'Could not open your batches. Please restart the app.';
  static const String cancel = 'Cancel';
  static const String close = 'Close';
  static const String save = 'Save';
  static const String delete = 'Delete';
  static const String edit = 'Edit';
  static const String more = 'More';

  // Batches (home)
  static const String batchesTitle = 'Batches';
  static const String activeSection = 'Active';
  static String dumpedSection(int n) => 'Dumped ($n)';
  static const String mixBatch = 'Mix a batch';
  static const String emptyTitle = 'Mix your first batch';
  static const String emptyBody =
      'Add each bath you mix. Log every developing session and the card '
      'tells you the next time and when the bath is done.';
  static const String batchLimit =
      'You have ${Limits.maxBatches} batches. Delete a dumped one to add more.';
  static const String calculatorTitle = 'Mix calculator';
  static const String settingsTitle = 'Settings';

  // Types and status
  static String type(BathType t) => switch (t) {
    BathType.developer => 'Developer',
    BathType.stop => 'Stop',
    BathType.fixer => 'Fixer',
    BathType.blix => 'Blix',
    BathType.other => 'Other',
  };
  static String status(BatchStatus s) => switch (s) {
    BatchStatus.fresh => 'Fresh',
    BatchStatus.inUse => 'In use',
    BatchStatus.nearLimit => 'Near limit',
    BatchStatus.dump => 'Dump',
  };

  // Batch card
  static String mixedOn(DateTime d) => 'Mixed ${date(d)}';
  static String ageDays(int days) => days == 1 ? '1 day' : '$days days';
  static String rollsOf(int usedCenti, int capacityCenti) =>
      '${formatRolls(usedCenti)} / ${formatScaled(capacityCenti, 2)} rolls';
  static String rolls(int usedCenti) => '${formatRolls(usedCenti)} rolls';

  /// Format-equivalent value in Settings: "1 roll", "0.5 rolls", "2 rolls".
  static String formatEquivalent(int eqCenti) =>
      eqCenti == 100 ? '1 roll' : '${formatScaled(eqCenti, 2)} rolls';
  static String nextShort(int sec) => 'Next ${formatSeconds(sec)}';
  static String replenishedTotal(int centiMl) =>
      'Replenished ${ml(centiMl)} ml';
  static String dumpedOn(DateTime d) => 'Dumped ${date(d)}';

  // Editor
  static const String newBatchTitle = 'New batch';
  static const String editBatchTitle = 'Edit batch';
  static const String typeLabel = 'Type';
  static const String labelLabel = 'Label';
  static const String labelHint = 'e.g. Dev A';
  static const String mixedLabel = 'Mixed on';
  static const String volumeLabel = 'Volume';
  static const String unitMl = 'ml';
  static const String unitRolls = 'rolls';
  static const String unitDays = 'days';
  static const String unitSeconds = 's';
  static const String unitPercent = '%';
  static const String oneShot = 'One-shot';
  static const String reusable = 'Reusable';
  static const String capacityLabel = 'Capacity (optional)';
  static const String shelfLabel = 'Shelf life (optional)';
  static const String baseTimeLabel = 'Base time';
  static const String baseTimeHint = 'm:ss';
  static const String ruleLabel = 'Reuse rule';
  static String ruleShape(RuleShape s) => switch (s) {
    RuleShape.percentPerRoll => '+x % per roll after roll n',
    RuleShape.secondsPerRoll => '+y s per roll after roll n',
    RuleShape.fixed => 'Fixed time until capacity',
    RuleShape.replenish => 'Replenish z ml per roll',
  };
  static const String xLabel = 'x (% per roll)';
  static const String yLabel = 'y (s per roll)';
  static const String nLabel = 'n (after roll)';
  static const String zLabel = 'z (ml per roll)';
  static const String tempLabel = 'Temperature note (optional)';
  static const String reminderLabel = 'Dump reminder';
  static const String reminderHelp =
      'One notification at 9:00 on the day the shelf life ends.';
  static const String reminderNeedsShelf = 'Set a shelf life first.';
  static const String reminderDenied =
      'Notifications are off for this app. Turn them on in system settings.';

  // Validation
  static const String required = 'Required';
  static const String chooseRule = 'Choose a reuse rule';
  static String tooLong(int max) => 'Max $max characters';
  static String rangeWhole(int min, int max) => 'Enter $min–$max';
  static String rangeDecimal(String min, String max) => 'Enter $min–$max';
  static String rangeTime(int min, int max) =>
      'Enter ${formatSeconds(min)}–${formatSeconds(max)} (m:ss)';
  static const String notANumber = 'Enter a number';

  // Detail
  static String nextRun(int sec) => 'Next run: ${formatSeconds(sec)}';
  static String rollNumber(int r) => 'Roll $r of this batch';
  static String ruleSpelled(ReuseRule r) => switch (r.shape) {
    RuleShape.percentPerRoll =>
      '+${formatScaled(r.xTenths!, 1)} % per roll after roll ${r.n}, linear',
    RuleShape.secondsPerRoll => '+${r.y} s per roll after roll ${r.n}',
    RuleShape.fixed => 'Fixed time until capacity',
    RuleShape.replenish => 'Fixed time, replenish ${r.z} ml per roll',
  };
  static const String oneShotRule = 'One-shot: used once';
  static const String logRun = 'Log a run';
  static const String clipTest = 'Clip test';
  static const String markDumped = 'Mark dumped';
  static const String runLogTitle = 'Run log';
  static const String noRuns = 'No runs logged yet.';
  static const String disposalLine =
      "Follow your chemistry's own instructions and local disposal rules.";
  static const String deleteBatchTitle = 'Delete this batch?';
  static const String deleteBatchBody =
      'Its runs and clip tests are deleted too.';
  static const String dumpTitle = 'Mark as dumped?';
  static const String dumpBody = 'The batch moves to the Dumped section.';
  static const String deleteRunTitle = 'Delete this run?';
  static const String deleteRun = 'Delete run';
  static const String runLimit =
      'This batch has ${Limits.maxRunsPerBatch} runs, the most it can hold.';
  static String runRow(RunEntry r) {
    final parts = [for (final l in r.lines) '${l.count} × ${l.label}']
        .join(', ');
    return parts;
  }

  static String runFacts(RunEntry r) => [
    rolls(r.equivCenti),
    if (r.timeSec != null) formatSeconds(r.timeSec!),
    if (r.replenishCentiMl > 0) replenish(r.replenishCentiMl),
  ].join(' · ');
  static String replenish(int centiMl) => 'replenish ${ml(centiMl)} ml';

  // Log a run
  static const String runTotalPrefix = '= ';
  static String runTotal(int centi) => '= ${rolls(centi)}';
  static String runUses(int sec) => 'This run: ${formatSeconds(sec)}';
  static String capacityWarning(int afterCenti, int capacityCenti) =>
      'Takes the batch to ${formatRolls(afterCenti)} / '
      '${formatScaled(capacityCenti, 2)} rolls, past its capacity.';
  static const String noteLabel = 'Note (optional)';
  static String increase(String format) => 'One more $format';
  static String decrease(String format) => 'One less $format';

  // Clip test
  static const String clipTitle = 'Clip test';
  static const String start = 'Start';
  static const String stop = 'Stop';
  static const String clear = 'Clear';
  static const String typedSeconds = 'Or type the clearing time';
  static const String multiplierLabel = 'Fixing time';
  static String multiplier(int tenths) => '${formatScaled(tenths, 1)}×';
  static String fixFor(int sec) => 'Fix for ${formatSeconds(sec)}';
  static String timesFresh(String ratio) => '$ratio× fresh';
  static const String freshMark = 'fresh';
  static const String exhausted = 'Exhausted';
  static const String clipHistory = 'History';
  static const String noClips =
      'The first test is the fresh clearing time of this batch.';
  static const String saveClip = 'Save clip test';
  static String seconds(int tenths) => '${formatTenths(tenths)} s';
  static const String clipLimit =
      'This batch has ${Limits.maxClipTestsPerBatch} clip tests, the most it '
      'can hold.';

  // Calculator
  static const String dilutionLabel = 'Dilution';
  static const String dilutionPrefix = '1 + ';
  static const String tankLabel = 'Tank volume';
  static const String stockLabel = 'Stock';
  static const String waterLabel = 'Water';
  static const String calculatorHelp =
      'Dilution 1 + n means 1 part stock to n parts water.';

  // Settings
  static const String formatsTitle = 'Format equivalents';
  static const String formatsHelp =
      'How many rolls one piece counts as. Changes apply to new runs only.';
  static const String addFormat = 'Add a format';
  static const String formatNameLabel = 'Format name';
  static const String equivalentLabel = 'Rolls each';
  static const String resetFormats = 'Reset to defaults';
  static const String defaultMultiplierLabel = 'Default clip multiplier';
  static String formatLimit(int n) => 'Up to $n custom formats';
  static const String credits = 'Credits';
  static const String creditsBody =
      '${AppConfig.appName} is made by a small independent studio. The '
      'format table and rule shapes are our own work; every rule number '
      'comes from you. Built with Flutter and open-source packages (see '
      'Open-source licences).\n\n'
      'Material Icons by Google, licensed under CC BY 4.0 '
      '(https://creativecommons.org/licenses/by/4.0/).';

  // Reminder notification
  static String reminderBody(String label) =>
      '$label has reached the end of its shelf life.';

  // Dates
  static const List<String> _months = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  static String ml(int centiMl) => formatScaled(divRound(centiMl, 10), 1);
}
