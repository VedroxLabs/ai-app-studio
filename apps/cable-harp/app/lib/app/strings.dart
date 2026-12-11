/// All user-facing copy (English only in v1). Music first: swinging makes
/// the melody.
abstract final class Strings {
  static const String tagline =
      'Swing cable to cable. Every catch plays a note.';
  static const String loading = 'Tuning the cables…';
  static const String loadFailed =
      'The game could not load its spans. Please restart the app.';

  // Title
  static const String play = 'Play';
  static const String bridgeMap = 'Bridge map';
  static const String melodies = 'Melodies';
  static const String longSpan = 'Long Span';
  static const String longSpanLocked = 'Long Span opens after span 10';
  static const String settings = 'Settings';
  static String spanTitle(int id) => 'Span $id';

  // Map
  static const String mapTitle = 'Bridge map';
  static const String locked = 'Locked';
  static String bestCombo(int c) => 'Best combo $c';
  static String modeSection(String mode, int bpm) => '$mode · $bpm BPM';
  static const String preview = 'Preview span';
  static const String previewOfferTitle = 'Mode preview';
  static const String previewOfferBody =
      'Watch a short ad to play the first span of this mode once. '
      'It does not unlock the mode; you open it by playing.';

  // Play
  static const String pause = 'Pause';
  static const String paused = 'PAUSED';
  static const String resume = 'Resume';
  static const String retry = 'Retry';
  static const String quit = 'Quit to menu';
  static const String outOfLanyard = 'OUT OF LANYARD';
  static const String outOfLanyardBody =
      'Third fall. The span ends here unless you clip on a Safety Line.';
  static const String endSpan = 'End span';
  static const String safetyLine = 'Safety Line';
  static const String safetyOfferTitle = 'Safety Line';
  static const String safetyOfferBody =
      'Watch a short ad to continue this span once from your last cable. '
      'Nothing is stored.';
  static const String spanLabel = 'SPAN';
  static const String previewLabel = 'PREVIEW';

  // Rewarded flow
  static const String watchAd = 'Watch ad';
  static const String notNow = 'Not now';
  static const String loadingAd = 'Loading ad…';
  static const String noAdNow = 'No ad right now. Nothing is lost.';
  static const String cancel = 'Cancel';

  // Melody card
  static String spanComplete(int id) => 'SPAN $id COMPLETE';
  static const String towerReached = 'Tower reached';
  static const String anchorageReached = 'Anchorage reached';
  static const String spanEnded = 'SPAN ENDED';
  static const String longSpanEnded = 'LONG SPAN';
  static const String replay = 'Replay';
  static const String keep = 'Keep';
  static const String kept = 'Kept';
  static const String shareWav = 'Share WAV';
  static const String next = 'Next';
  static const String menu = 'Menu';
  static const String melodiesFull =
      '20 melodies kept. Delete one in Melodies to keep this.';
  static const String keptToast = 'Melody kept.';
  static const String newBest = 'New best!';
  static String scoreLine(int score) => 'Score $score';
  static String statsLine(int catches, int clean, int combo, int falls) =>
      'Catches $catches · Clean $clean · Best combo $combo · Falls $falls';
  static String metresLine(int m) => '$m m';
  static String melodyName(int span, int notes) =>
      span == 0 ? 'Long Span · $notes notes' : 'Span $span · $notes notes';
  static const String shareSubject = 'A melody from Cable Harp';
  static const String shareFailed = 'Could not open the share sheet.';

  // Melodies
  static const String melodiesTitle = 'Melodies';
  static const String noMelodies =
      'No melodies kept yet. Finish a span and tap Keep.';
  static String melodiesCount(int n) => '$n of 20 kept';
  static const String rename = 'Rename';
  static const String delete = 'Delete';
  static const String save = 'Save';
  static const String deleteConfirm = 'Delete this melody?';

  // Settings
  static const String music = 'Music';
  static const String sfx = 'Sound effects';
  static const String haptics = 'Haptics';
  static const String beatOffset = 'Beat offset';
  static String beatOffsetValue(int ms) => '${ms > 0 ? '+' : ''}$ms ms';
  static const String calibrate = 'Tap along to calibrate';
  static const String calibrateBody =
      'Tap the button on each tick you hear. Eight ticks.';
  static const String tap = 'Tap';
  static String calibrated(int ms) =>
      'Beat offset set to ${ms > 0 ? '+' : ''}$ms ms.';
  static const String calibrateFailed = 'Not enough taps. Try again.';
  static const String resetProgress = 'Reset progress';
  static const String resetConfirmTitle = 'Reset progress?';
  static const String resetConfirmBody =
      'Stars, bests and Long Span records are cleared. Kept melodies and '
      'settings stay.';
  static const String reset = 'Reset';
  static const String progressReset = 'Progress reset.';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Cable Harp by the studio.\n\n'
      'Pixel art, the Harp 5x7 font, music loops and every note are original '
      'studio work, generated from the studio’s own note data. No samples.\n\n'
      'Icons: Material Icons by Google (CC BY 4.0), plus original studio '
      'drawings.\n\n'
      'Built with Flutter and Flame. Open-source licences are listed under '
      'Licences.';
  static const String close = 'Close';
}
