import '../features/data/models.dart';

/// All user-facing strings in one place, so ASO/localisation can find them.
///
/// Wording rules (spec, HF-3, HF-4, HF-6, HF-8, U3): no health or safety
/// wording for the guard, no event-planner or recipe features, nothing about
/// getting codes, no counters or group wording.
class Strings {
  static const appName = 'Host Folio';

  // Navigation
  static const navDinners = 'Dinners';
  static const navGuests = 'Guests';
  static const navDishBook = 'Dish book';
  static const monogramTitle = 'Monogram & edition';
  static const settingsTitle = 'Settings';

  // Welcome
  static const welcomeTitle = 'Set your mark';
  static const welcomeIntro =
      'Your initials become the monogram on your menus, place cards and '
      'thank-you notes.';
  static const initialsLabel = 'Your initials';
  static const initialsHelper = '1 to 3 letters';
  static const crestStyleLabel = 'Crest style';
  static const privacyLine =
      'Everything stays on this phone. No account, no ads.';
  static const trySample = 'Try a sample table';
  static const startFresh = 'Start fresh';

  // Dinners
  static const upcoming = 'Upcoming';
  static const past = 'Past';
  static const newDinner = 'New dinner';
  static const noDinners =
      'No dinners yet. Plan your next one and Host Folio will remind you who '
      'had what at your table.';
  static const sampleBanner =
      'You are looking at a sample table with fictional guests.';
  static const removeSample = 'Remove sample';
  static const untitledDinner = 'Dinner';
  static String guestCount(int n) => n == 1 ? '1 guest' : '$n guests';
  static String noteBadge(int n) => n == 1 ? '1 note' : '$n notes';

  // Dinner
  static const dinnerTitle = 'Dinner';
  static const dateLabel = 'Date';
  static const occasionLabel = 'Occasion';
  static const occasionHint = 'e.g. Harvest lunch';
  static const guestsLabel = 'Guests';
  static const pickGuests = 'Choose guests';
  static const quickAddGuest = 'Add a new guest';
  static const guestNameLabel = 'Name or nickname';
  static const menuLabel = 'Menu';
  static const addDish = 'Add dish';
  static const renameCourse = 'Rename course';
  static const courseName = 'Course name';
  static const addCourse = 'Add course';
  static const removeDish = 'Remove from menu';
  static const keepAnyway = 'Keep anyway';
  static const tableButton = 'Table';
  static const cardsButton = 'Cards';
  static const deleteDinner = 'Delete dinner';
  static const deleteDinnerConfirm =
      'Delete this dinner? Its menu and seating are removed from this phone.';
  static const noGuestsYet = 'No guests chosen yet.';
  static String summaryNotes(int n) =>
      n == 1 ? '1 note for this menu' : '$n notes for this menu';
  static const summaryClear = 'No notes for this menu';
  static const courseStarter = 'Starter';
  static const courseMain = 'Main';
  static const courseSides = 'Sides';
  static const courseDessert = 'Dessert';
  static const courseCoffee = 'Coffee & tea';

  // Guard (HF-4 forms)
  static String guardServed(String name, String date) =>
      'From your notes: $name had this on $date';
  static String guardPlanned(String name, String date) =>
      'From your notes: also planned for $name on $date';
  static String guardAvoids(String name, String phrase) =>
      'Your note says: $name avoids $phrase';
  static String guardAvoidsPhrase(String name, String phrase) =>
      'Your note says: $name, $phrase';

  // Add dish
  static const dishNameLabel = 'Dish';
  static const dishNotesLabel = 'Your notes (optional)';
  static const dishNotesHint = 'e.g. make the day before';
  static const fromDishBook = 'From your dish book';
  static const noNotesForDish = 'Nothing in your notes about this dish.';
  static const addToMenu = 'Add to menu';

  // Table
  static const tableTitle = 'Table';
  static const shapeRound = 'Round';
  static const shapeLong = 'Long';
  static const seatsLabel = 'Seats';
  static const mixItUp = 'Mix it up';
  static const mixItUpDone = 'Seated to mix up last time\'s neighbours.';
  static const unseated = 'Not seated yet';
  static const allSeated = 'Everyone has a seat.';
  static const clearSeats = 'Clear seats';
  static const emptySeat = 'Empty seat';
  static const dragHint = 'Drag a name onto a seat.';
  static String seatLabel(int n) => 'Seat $n';
  static String seatWith(int n, String name) => 'Seat $n, $name';
  static String satTogether(String date) => 'Sat together on $date';
  static String satTogetherPair(String a, String b, String date) =>
      '$a and $b: sat together on $date';
  static const noGuestsForTable = 'Choose guests for this dinner first.';

  // Cards
  static const cardsTitle = 'Cards';
  static const typeMenu = 'Menu';
  static const typePlace = 'Place cards';
  static const typeThanks = 'Thank-you';
  static const layoutLabel = 'Layout';
  static const paperLabel = 'Paper';
  static const previewFor = 'Preview for';
  static const thanksMessageLabel = 'Your message';
  static const thanksDefault = 'Thank you for joining us at our table.';
  static const thankYou = 'Thank you';
  static const withThanks = 'With thanks';
  static const showSealLabel = 'Show my seal';
  static const exportPdf = 'PDF';
  static const exportPng = 'PNG';
  static const shareFile = 'Share';
  static const saveToDevice = 'Save to device';
  static const preparing = 'Preparing your cards…';
  static const saved = 'Saved.';
  static const notSaved = 'Not saved.';
  static const noGuestsForCards =
      'Add guests to this dinner for place cards '
      'and thank-you notes.';
  static String layoutName(String id) => switch (id) {
    'menu-salon' => 'Salon',
    'menu-margin' => 'Margin',
    'place-tent' => 'Tent',
    'place-corner' => 'Corner',
    'thanks-note' => 'Note',
    'thanks-fold' => 'Fold',
    'founding-menu' => 'Founding menu',
    'founding-place' => 'Founding place card',
    _ => id,
  };
  static String paperName(String p) => switch (p) {
    'a4' => 'A4',
    'letter' => 'US Letter',
    'a5' => 'A5',
    _ => p,
  };

  // Guests
  static const guestsTitle = 'Guests';
  static const searchGuests = 'Search guests';
  static const noGuests =
      'No guests yet. Add the people you host, with what they like and what '
      'they avoid.';
  static const addGuest = 'Add guest';
  static const likesLabel = 'Likes';
  static const avoidsLabel = 'Avoids';
  static const avoidsHelper =
      'e.g. not fond of coriander, prefers tea after dinner';
  static const addAvoid = 'Add';
  static const notesLabel = 'Private notes';
  static const notesHelper = 'Only you see these. e.g. hosted us on 2 Nov';
  static const historyLabel = 'History';
  static const dinnersAttended = 'Dinners';
  static const dishesServed = 'Dishes served';
  static const lastNeighbours = 'Last neighbours';
  static const noHistory = 'No dinners yet.';
  static const deleteGuest = 'Delete guest';
  static String deleteGuestConfirm(String name) =>
      'Delete $name? Their notes and their place in past dinners are removed '
      'from this phone.';
  static String removeAvoid(String phrase) => 'Remove "$phrase"';

  // Dish book
  static const dishBookTitle = 'Dish book';
  static const noDishes =
      'Your dish book fills itself as you add dishes to menus.';
  static const whoHadIt = 'Who had it';
  static const notServedYet = 'Not on a menu yet.';
  static String servedOn(String date, String names) => '$date · $names';

  // Monogram & edition
  static const monogramSection = 'Monogram';
  static const editionSection = 'Edition';
  static const editionLine =
      'Host Folio is complete without a code. Codes add a decorative seal to '
      'your cards.';
  static const enterCode = 'Enter a code';
  static const codeFieldLabel = 'Paste your code';
  static const addCode = 'Add code';
  static const invalidCode = 'This code isn\'t valid for Host Folio.';
  static const codesInactive = 'Codes are not active in this build.';
  static const codeAdded = 'Your seal is on your cards now.';
  static const removeCodeLabel = 'Remove code';
  static const removeCodeConfirm =
      'Remove the code from this phone? Your seal leaves your cards.';
  static String passOnGuest(int n) => 'Pass on Guest code $n';
  static String guestCodeShareText(String code) =>
      'A Guest code for Host Folio. Paste it under Monogram & edition:\n$code';
  static const sealPreview = 'Your seal';
  static const exclusiveLayouts =
      'Two extra card layouts are on your Cards screen.';

  // Settings
  static const themeLabel = 'Theme';
  static const themeSystem = 'Follow system';
  static const themeLight = 'Linen';
  static const themeDark = 'Candlelight';
  static const paperDefaultLabel = 'Paper size for cards';
  static const backupSection = 'Backup';
  static const makeBackup = 'Encrypted backup';
  static const makeBackupSub = 'Save a passphrase-protected file';
  static const restoreBackup = 'Restore from backup';
  static const restoreBackupSub = 'Replaces everything on this phone';
  static const passphraseLabel = 'Passphrase';
  static const passphraseAgain = 'Passphrase again';
  static const passphraseShort = 'Use at least 8 characters.';
  static const passphraseMismatch = 'The passphrases do not match.';
  static const lostPassphraseWarning =
      'Write this passphrase down. Host Folio does not store it. If you '
      'lose it, the backup cannot be opened by anyone, including us.';
  static const encrypting = 'Encrypting your backup…';
  static const decrypting = 'Opening your backup…';
  static const wrongPassphrase =
      'That passphrase does not open this backup. Nothing was changed.';
  static const notABackup =
      'This file is not a Host Folio backup. Nothing was changed.';
  static const restoreConfirm =
      'Restore this backup? Everything on this phone is replaced by it.';
  static const couldNotOpen = 'Couldn\'t open that file. Nothing was changed.';
  static const restored = 'Backup restored.';
  static const backupSaved = 'Backup saved.';
  static const backupFileName = 'host-folio-backup.hfbackup';
  static const deleteAll = 'Delete all data';
  static const deleteAllSub = 'Guests, dinners, dishes, monogram and code';
  static const deleteAllConfirm =
      'Delete everything Host Folio keeps on this phone? This cannot be '
      'undone.';
  static const deletedAll = 'All data deleted.';
  static const creditsLabel = 'Credits';
  static const credits =
      'Cormorant Garamond by Christian Thalmann (The Cormorant Project '
      'Authors) and Inter by Rasmus Andersson (The Inter Project Authors), '
      'both under the SIL Open Font License 1.1. Material Icons by Google '
      '(CC BY 4.0). Crests, seals and card layouts are original to Host '
      'Folio.';
  static const privacySection = 'Privacy';

  // Common
  static const cancel = 'Cancel';
  static const delete = 'Delete';
  static const save = 'Save';
  static const done = 'Done';
  static const ok = 'OK';
  static const restore = 'Restore';
  static const add = 'Add';
  static const edit = 'Edit';
  static const close = 'Close';
  static const continueLabel = 'Continue';

  // Dates
  static const months = [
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
  static const monthsLong = [
    'January',
    'February',
    'March',
    'April',
    'May',
    'June',
    'July',
    'August',
    'September',
    'October',
    'November',
    'December',
  ];

  /// "12 Oct 2026"
  static String dateLong(Day d) => '${d.day} ${months[d.month - 1]} ${d.year}';

  /// "12 Oct"
  static String dateShort(Day d) => '${d.day} ${months[d.month - 1]}';

  /// "12 October 2026" (cards)
  static String dateCard(Day d) =>
      '${d.day} ${monthsLong[d.month - 1]} ${d.year}';

  /// "XII · X · MMXXVI" (thanks-fold layout)
  static String dateRoman(Day d) =>
      '${roman(d.day)} · ${roman(d.month)} · ${roman(d.year)}';

  static String roman(int n) {
    const values = [1000, 900, 500, 400, 100, 90, 50, 40, 10, 9, 5, 4, 1];
    const symbols = [
      'M',
      'CM',
      'D',
      'CD',
      'C',
      'XC',
      'L',
      'XL',
      'X',
      'IX',
      'V',
      'IV',
      'I',
    ];
    final b = StringBuffer();
    var rest = n;
    for (var i = 0; i < values.length; i++) {
      while (rest >= values[i]) {
        b.write(symbols[i]);
        rest -= values[i];
      }
    }
    return b.toString();
  }
}
