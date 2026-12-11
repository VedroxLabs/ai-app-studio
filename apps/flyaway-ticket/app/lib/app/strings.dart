import '../game/engine/chase.dart';
import '../game/engine/chase_sim.dart';
import '../theme/ft_ticket_text.dart';

/// Every player-facing string. The copy tests scan lib/ and assets/ for
/// the precheck's banned words, so keep all UI text here.
abstract final class Strings {
  static const String appName = 'Flyaway Ticket';
  static const String tagline =
      'Your concert ticket just blew away. Read the wind and catch it '
      'before the river.';

  /// The ticket line, from asset-art's single source (never typed here).
  static const String ticketLine = kTicketLine;

  static const String chase = 'Chase';
  static const String districtMap = 'District map';
  static const String dailyWind = 'Daily Wind';
  static const String dailyLocked = 'Daily Wind opens after chase 6';
  static const String settings = 'Settings';
  static const String loading = 'Looking for the ticket…';
  static const String loadFailed =
      'The streets could not be loaded. Please restart the app.';

  static String chaseTitle(int id) => 'Chase $id';
  static String chaseLabel(int id) => 'CHASE ${id.toString().padLeft(2, '0')}';
  static const String dailyLabel = 'DAILY WIND';
  static String districtTitle(District d) => d.title;
  static const String locked = 'Locked';
  static String bestTime(double s) => 'Best ${s.toStringAsFixed(1)} s';
  static const String noBest = 'Not caught yet';
  static String dailyTitle(District d) => 'Daily Wind · ${d.title}';
  static String dailyBest(double? s) => s == null
      ? 'No catch today yet'
      : 'Today\'s best: ${s.toStringAsFixed(1)} s';
  static const String startChase = 'Start chase';

  // Play.
  static const String pause = 'Pause';
  static const String paused = 'Paused';
  static const String resume = 'Resume';
  static const String retry = 'Retry';
  static const String leaveChase = 'Leave chase';
  static const String easeOff = 'Ease off';
  static const String sprint = 'Sprint';
  static const String up = 'Jump or vault up';
  static const String down = 'Drop a lane';
  static const String lunge = 'Lunge';
  static const String skip = 'Skip';
  static const String escapedTitle = 'Into the river!';
  static const String escapedBody =
      'The ticket reached the water. The chase is over unless you take a '
      'second wind.';
  static const String secondWind = 'Second Wind';
  static const String letItGo = 'Let it go';

  // Hints (chase 1, drawn in the pixel font: upper case).
  static const String hintSprint = 'HOLD ▶ TO SPRINT';
  static const String hintLaundry = 'SNAPPING LAUNDRY = GUST COMING';
  static const String hintVault = '▲ AT THE CRATES TO VAULT UP';
  static const String hintLunge = 'LUNGE!';

  static String? hint(Hint? h) => switch (h) {
    Hint.sprint => hintSprint,
    Hint.laundry => hintLaundry,
    Hint.vault => hintVault,
    Hint.lunge => hintLunge,
    null => null,
  };

  // Rewarded offers (shown before any ad loads).
  static const String secondWindOfferTitle = 'Second Wind';
  static const String secondWindOfferBody =
      'Watch a short ad to go back 3 seconds before the ticket hit the '
      'river and try again. Once per attempt.';
  static const String slowGhostOfferTitle = 'Slow-mo ghost';
  static const String slowGhostOfferBody =
      'Watch a short ad to see the gust-ghost replay at half speed with '
      'every tell labelled. The normal replay stays free.';
  static const String watchAd = 'Watch ad';
  static const String notNow = 'Not now';
  static const String loadingAd = 'Loading ad…';
  static const String cancel = 'Cancel';
  static const String noAdNow = 'No ad right now';

  // Results.
  static String caughtTitle(int id) => 'Chase $id: caught!';
  static String escapedResult(int id) => 'Chase $id: it got away';
  static const String dailyCaught = 'Daily Wind: caught!';
  static const String dailyEscaped = 'Daily Wind: it got away';
  static String time(double s) => 'Time: ${s.toStringAsFixed(1)} s';
  static String riverLeft(int m) => 'River left: $m m';
  static String score(int s) => 'Score: $s';
  static String best(int s) => 'Best: $s';
  static const String newBest = 'New best!';
  static const String ghostTitle = 'Gust ghost';
  static String ghostMissed(int n) => n == 0
      ? 'You saw every tell. Watch where the ticket dipped.'
      : n == 1
      ? '1 tell played out of sight. It is marked.'
      : '$n tells played out of sight. They are marked.';
  static const String replay = 'Replay';
  static const String slowGhost = 'Slow-mo ghost';
  static const String next = 'Next';
  static const String menu = 'Menu';

  // Tell labels (slow-mo ghost).
  static String tellLabel(TellKind k) => switch (k) {
    TellKind.laundry => 'LAUNDRY',
    TellKind.smoke => 'SMOKE',
    TellKind.awning => 'AWNING',
    TellKind.leaves => 'LEAVES',
  };

  // Settings.
  static const String music = 'Music';
  static const String sfx = 'Sound effects';
  static const String haptics = 'Vibration';
  static const String reduceParticles = 'Reduce particles';
  static const String resetProgress = 'Reset progress';
  static const String resetConfirmTitle = 'Reset progress?';
  static const String resetConfirmBody =
      'This clears every star, best time and Daily Wind best on this device.';
  static const String reset = 'Reset';
  static const String progressReset = 'Progress reset';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Flyaway Ticket. You play Tove Rundle, record-shop clerk, chasing a '
      'ticket to a show by the fictional act on its stub.\n\n'
      'Sprites, tiles, the Ticket 5x7 pixel font, music, sound effects and '
      'all 30 chases are original studio work made for this game.\n\n'
      'Icons: Material Icons by Google (CC BY 4.0).';
  static const String close = 'Close';
}
