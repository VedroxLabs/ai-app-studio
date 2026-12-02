/// Every user-facing string, in one place.
class Strings {
  static const String play = 'Play';
  static String continueAt(int level) => 'Continue · Level $level';
  static String level(int id) => 'Level $id';
  static const String packs = 'Packs';
  static String packProgress(int done, int total, int stars, int maxStars) =>
      '$done/$total done · $stars/$maxStars stars';
  static String packLocked(int stars) => 'Collect $stars stars to open';
  static const String locked = 'Locked';
  static String floatBadge(int n) => 'max $n';
  static const String roundBadge = 'round';
  static const String undo = 'Undo';
  static const String hint = 'Hint';
  static const String restart = 'Restart';
  static const String rules = 'How to play';
  static const String gotIt = 'Got it';
  static const String next = 'Next';
  static const String levels = 'Levels';
  static const String noHints = 'No hints used';
  static const String noMistakes = 'No mistakes';
  static const String outOfHints = 'Out of hints';
  static const String hintAdOffer =
      'Watch an optional ad for another hint, or keep solving with logic. '
      'You can hold up to 5 hints.';
  static const String hintsLater =
      'Hints are used up. Keep solving with logic: count the gaps.';
  static const String watchAd = 'Watch ad';
  static const String loadingAd = 'Loading ad…';
  static const String cancel = 'Cancel';
  static const String noAdAvailable =
      'No ad available right now, try again later';
  static const String notNow = 'Not now';
  static const String loading = 'Casting on…';
  static const String loadFailed =
      'The patterns could not be opened. Please restart the app.';

  static const String settings = 'Settings';
  static const String sound = 'Sound';
  static const String soundHelp = 'A soft click when you place a stitch';
  static const String colourBlind = 'Colour-blind palette';
  static const String colourBlindHelp =
      'Black and cream, with a dot on every dark stitch';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Float Rule. Puzzles, motifs and stitch drawings are original to this '
      'game.\n\n'
      'Built with Flutter (BSD-3-Clause) and Flame (MIT).\n\n'
      'Material Icons font by Google, licensed under CC BY 4.0 '
      '(creativecommons.org/licenses/by/4.0).\n\n'
      'Full licence texts are under Open-source licences.';
  static const String close = 'Close';
}

/// Tutorial overlay text (spec "First 60 seconds" and one rule per level).
class Tutorial {
  const Tutorial({
    required this.title,
    required this.body,
    required this.demo,
    this.anchors = '',
    this.floatLimit = 99,
    this.round = false,
  });

  final String title;
  final String body;

  /// Demo row the overlay animates (`M`/`C`).
  final String demo;

  /// Which demo stitches are pinned (`x`), same length as [demo] or empty.
  final String anchors;
  final int floatLimit;
  final bool round;

  static const Map<String, Tutorial> byKey = {
    'count': Tutorial(
      title: 'Count the dark stitches',
      body:
          'The number at the end of a row says how many dark stitches it '
          'needs. Tap a stitch to cycle light, dark, empty.',
      demo: 'MCCMCM',
      anchors: 'x--x-x',
    ),
    'float': Tutorial(
      title: 'Max 3 in a row',
      body:
          'No colour may run longer than the limit on the badge. After three '
          'light stitches, the next one must be dark.',
      demo: 'MMMCMC',
      anchors: 'xxx---',
      floatLimit: 3,
    ),
    'anchor': Tutorial(
      title: 'Pinned stitches',
      body:
          'Stitches with a corner mark are fixed. Count around them and let '
          'the limit push the rest.',
      demo: 'CMMCCMC',
      anchors: '-x--x--',
      floatLimit: 3,
    ),
    'gap': Tutorial(
      title: 'Count the gaps',
      body:
          'A gap between fixed stitches can only hold so many dark stitches. '
          'Add up the gaps to see where the rest must go.',
      demo: 'CMMCMMCM',
      anchors: '-xx-xx-x',
      floatLimit: 3,
    ),
    'stars': Tutorial(
      title: 'Stars and hints',
      body:
          'Finish a chart for a star. Add one for no hints and one for no '
          'mistakes (a row left red). Stuck? A hint places one stitch.',
      demo: 'MCMCCMMC',
      floatLimit: 3,
    ),
    'tight': Tutorial(
      title: 'Max 2',
      body: 'Tighter floats: no colour may now run longer than two stitches.',
      demo: 'MMCMMCCM',
      anchors: 'xx-xx---',
      floatLimit: 2,
    ),
    'round': Tutorial(
      title: 'In the round',
      body:
          'These rows are knitted in a circle. The last stitch sits next to '
          'the first, so runs wrap around the edge.',
      demo: 'MCMMCCMM',
      anchors: '------xx',
      floatLimit: 3,
      round: true,
    ),
    'rules': Tutorial(
      title: 'How to play',
      body:
          'Each row needs the number of dark stitches shown at its end. No '
          'colour may run longer than the limit on the badge. Corner-marked '
          'stitches are fixed. In the round, rows wrap from the last stitch '
          'to the first. A row turns green when it is right.',
      demo: 'MCCMMC',
      floatLimit: 3,
    ),
  };
}
