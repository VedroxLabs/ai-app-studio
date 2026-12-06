/// Every player-facing string. The copy test scans lib/ for the banned
/// words of precheck condition 5, so keep all UI text here.
abstract final class Strings {
  static const String appName = 'Boiler Shift';
  static const String tagline = 'Bleed the gauges before the whistle';
  static const String clockIn = 'Clock in';
  static const String shifts = 'Shifts';
  static const String overtime = 'Overtime';
  static const String overtimeLocked = 'Overtime opens after shift 10';
  static const String settings = 'Settings';
  static const String loading = 'Firing up the boilers…';
  static const String loadFailed =
      'The rooms could not be loaded. Please restart the app.';

  static String shiftTitle(int id) => 'Shift $id';
  static String shiftLabel(int id) => 'SHIFT ${id.toString().padLeft(2, '0')}';
  static const String overtimeLabel = 'OVERTIME';
  static const String locked = 'Locked';
  static String bestScore(int score) => 'Best $score';
  static const String noBest = 'No score yet';
  static String gaugesAndLength(int gauges, int seconds) =>
      '$gauges gauges · $seconds s';
  static const String startShift = 'Start shift';
  static const String shiftPreview = 'Shift preview';
  static const String previewTitle = 'Gauge order';
  static String previewLine(int n, String where, double rate, int start) =>
      '$n. $where gauge: ${rate.toStringAsFixed(1)} % a second, '
      'starts at $start %';

  // Play.
  static const String pause = 'Pause';
  static const String paused = 'Paused';
  static const String resume = 'Resume';
  static const String retry = 'Retry';
  static const String quitShift = 'Leave shift';
  static const String left = 'Left';
  static const String right = 'Right';
  static const String up = 'Climb up';
  static const String down = 'Climb down';
  static const String jump = 'Jump';
  static const String crank = 'Crank';
  static const String gaugeBurst = 'Gauge burst!';
  static const String burstBody =
      'The needle hit the red. The shift is over unless a spare gauge '
      'goes in.';
  static const String spareGauge = 'Spare gauge';
  static const String clockOut = 'Clock out';

  // Rewarded offers (shown before any ad loads).
  static const String spareOfferTitle = 'Spare gauge';
  static const String spareOfferBody =
      'Watch a short ad to continue this shift with that gauge back at 50 %. '
      'Once per attempt.';
  static const String previewOfferTitle = 'Shift preview';
  static String previewOfferBody(int id) =>
      'Watch a short ad to see the gauge order and rates for shift $id '
      'before you start.';
  static const String watchAd = 'Watch ad';
  static const String notNow = 'Not now';
  static const String loadingAd = 'Loading ad…';
  static const String cancel = 'Cancel';
  static const String noAdNow = 'No ad right now';

  // Results.
  static String shiftComplete(int id) => 'Shift $id complete';
  static String shiftFailed(int id) => 'Shift $id: gauge burst';
  static const String overtimeOver = 'Overtime over';
  static String bleeds(int n) => 'Bleeds: $n';
  static String peak(int p) => 'Peak pressure: $p %';
  static String survived(int s) => 'Survived: $s s';
  static String score(int s) => 'Score: $s';
  static String best(int s) => 'Best: $s';
  static const String newBest = 'New best!';
  static String starsOf(int n) => '$n of 3 stars';
  static const String next = 'Next';
  static const String menu = 'Menu';

  // Settings.
  static const String music = 'Music';
  static const String sfx = 'Sound effects';
  static const String scanlines = 'CRT scanlines';
  static const String haptics = 'Vibration';
  static const String resetProgress = 'Reset progress';
  static const String resetConfirmTitle = 'Reset progress?';
  static const String resetConfirmBody =
      'This clears every star and best score on this device.';
  static const String reset = 'Reset';
  static const String progressReset = 'Progress reset';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Boiler Shift. You play Ebba Fenwick, night engineer.\n\n'
      'Sprites, tiles, the Shift 5x7 pixel font, music, sound effects and '
      'all 31 rooms are original studio work made for this game.';
  static const String close = 'Close';
}
