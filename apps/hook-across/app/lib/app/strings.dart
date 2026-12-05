/// All user-facing strings in one place, so ASO/localisation can find them.
///
/// Pure Dart (no Flutter imports). Glossary notes and ambiguity notes are
/// content and live with the term table in assets/terms.json.
library;

import '../features/engine/engine.dart';

class Strings {
  // ---- General ----
  static const String settingsTitle = 'Settings';
  static const String glossaryTitle = 'Glossary';
  static const String loadError =
      'Your saved patterns could not be opened. Please restart the app.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String close = 'Close';
  static const String save = 'Save';

  static String dialect(Dialect d) => d.label;
  static String direction(Dialect from) =>
      '${from.label} → ${from.other.label}';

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

  // ---- Patterns (home) ----
  static const String patternsTitle = 'Your patterns';
  static const String pastePattern = 'Paste pattern';
  static const String emptyTitle = 'US or UK? Check before you hook.';
  static const String emptyBody =
      'Paste a pattern, or share its text from your browser or PDF reader. '
      'Hook Across works out which terms it uses, shows you why, and '
      'converts it, highlighting every term it changed.';
  static const String emptyStep1 = 'Paste or share the pattern text';
  static const String emptyStep2 = 'See the verdict and the terms behind it';
  static const String emptyStep3 = 'Convert and check each highlighted swap';
  static const String tryExample = 'Try an example';
  static const String deleteTitle = 'Delete this pattern?';
  static const String deleteBody =
      'The saved conversion is removed from this device.';
  static const String sharedTooLong =
      'The shared text is longer than 50,000 characters.';

  // ---- Detect ----
  static const String detectTitle = 'Detect';
  static const String fieldLabel = 'Pattern text';
  static const String fieldHint = 'Paste the pattern here';
  static const String pasteClipboard = 'Paste';
  static const String clearText = 'Clear';
  static String charCount(int n) => '${_thousands(n)} / 50,000 characters';
  static const String errTooLong = 'Max 50,000 characters, split the pattern';
  static const String emptyInput =
      'Paste a pattern to see which terms it uses.';
  static const String checking = 'Checking…';
  static const String writtenIn = 'Written in';
  static const String convert = 'Convert';
  static String convertTo(Dialect to) => 'Convert to ${to.label}';
  static const String chooseDialect =
      'Choose what it is written in. Hook Across will not guess.';

  static String verdictTitle(VerdictKind k) => switch (k) {
    VerdictKind.us => 'Looks US',
    VerdictKind.uk => 'Looks UK',
    VerdictKind.mostlyUs => 'Mostly US',
    VerdictKind.mostlyUk => 'Mostly UK',
    VerdictKind.mixed => 'Mixed',
    VerdictKind.cantTell => "Can't tell",
  };
  static String evidenceIntro(VerdictKind k) => switch (k) {
    VerdictKind.us || VerdictKind.uk => 'Found terms only one side uses:',
    VerdictKind.mostlyUs || VerdictKind.mostlyUk => 'Most terms point one way:',
    VerdictKind.mixed => 'Found terms from both sides:',
    VerdictKind.cantTell => 'No term that only one side uses.',
  };
  static String onlyShared(String hits) => hits.isEmpty
      ? 'No crochet terms found yet.'
      : 'Only shared terms found ($hits)';
  static String conflicts(String hits) => 'Conflicts: $hits';
  static String mixedSides(String us, String uk) => 'US: $us · UK: $uk';
  static String confirmTitle(Dialect d) => 'Treat it as ${d.label}?';
  static String confirmBody(VerdictKind k, Dialect d) =>
      'The text ${verdictTitle(k).toLowerCase()}. Convert it as ${d.label} '
      'anyway?';
  static String confirmYes(Dialect d) => 'Yes, it is ${d.label}';

  // ---- Result ----
  static const String resultTitle = 'Result';
  static String summary(int changed, int ambiguous) =>
      '$changed ${changed == 1 ? 'term' : 'terms'} changed, $ambiguous '
      'ambiguous';
  static const String showOriginal = 'Show original';
  static const String changesButton = 'Changes';
  static const String changesTitle = 'Changes';
  static const String noChanges =
      'Nothing to change: no term differs between the two systems.';
  static const String copy = 'Copy';
  static const String share = 'Share';
  static const String saved = 'Saved';
  static const String copied = 'Copied';
  static const String savedNote = 'Saved to Your patterns.';
  static const String rename = 'Rename';
  static const String titleLabel = 'Title';
  static const String saveTitle = 'Save pattern';
  static const String errTitleEmpty = 'Enter a title';
  static const String originalLabel = 'Original';
  static const String ruleLabel = 'Rule';
  static const String ambiguousLabel = 'Left as written';
  static String rule(Change c, Dialect from) => c.isAmbiguous
      ? (c.note ?? ambiguousLabel)
      : '${from.label} ${c.fromForm} → ${from.other.label} ${c.toForm}';
  static String changeRow(Change c) => c.isAmbiguous
      ? '${c.original} (unchanged)'
      : '${c.original} → ${c.replacement}';
  static const String limitTitle = 'Your list is full';
  static const String limitBody =
      'You can keep up to 100 patterns. Tap one to delete it and make room.';
  static const String unsavedTitle = 'Untitled pattern';

  // ---- Glossary ----
  static const String searchHint = 'Search terms';
  static const String glossaryEmpty = 'No term matches.';
  static String category(TermCategory c) => switch (c) {
    TermCategory.stitches => 'Stitches',
    TermCategory.hooks => 'Hooks',
    TermCategory.yarn => 'Yarn',
    TermCategory.other => 'Other',
  };
  static const String ukColumn = 'UK';
  static const String usColumn = 'US';

  // ---- Settings ----
  static const String credits = 'Credits';
  static const String creditsBody =
      'Hook Across is made by a small independent studio. The term tables, '
      'glossary notes and example pattern are our own work, based on public '
      'facts about US and UK crochet terms. Convert patterns you own, for '
      'your own use. Built with Flutter and open-source packages (see '
      'Open-source licences).\n\n'
      'Material Icons by Google, licensed under CC BY 4.0 '
      '(https://creativecommons.org/licenses/by/4.0/).';

  static String _thousands(int n) {
    final s = n.toString();
    final b = StringBuffer();
    for (var i = 0; i < s.length; i++) {
      if (i > 0 && (s.length - i) % 3 == 0) b.write(',');
      b.write(s[i]);
    }
    return b.toString();
  }
}
