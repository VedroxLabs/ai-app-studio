/// All user-facing strings in one place, so ASO/localisation can find them.
///
/// Pure Dart (no Flutter imports).
library;

import '../features/engine/optics.dart';
import '../features/engine/reciprocity.dart';
import '../features/engine/time_format.dart';

class Strings {
  // ---- General ----
  static const String settingsTitle = 'Settings';
  static const String loadError =
      'Your saved data could not be opened. Please restart the app.';
  static const String cancel = 'Cancel';
  static const String delete = 'Delete';
  static const String close = 'Close';
  static const String save = 'Save';
  static const String edit = 'Edit';
  static const String mm = 'mm';

  static String range(Object lo, Object hi, [String unit = '']) =>
      'Enter $lo–$hi${unit.isEmpty ? '' : ' $unit'}';
  static const String required = 'Required';

  // ---- Cameras (home) ----
  static const String camerasHeading = 'Your cameras';
  static const String designCamera = 'Design a camera';
  static const String filmsTitle = 'Films';
  static const String solarTitle = 'Solargraphy';
  static const String emptyCamerasTitle = 'Start from the hole';
  static const String emptyCamerasBody =
      'Design a pinhole for your focal length and format, or enter the hole '
      'you already made. Saved cameras open the exposure screen.';
  static const String camerasFull =
      'You can keep up to 30 cameras. Delete one to make room.';
  static const String deleteCameraTitle = 'Delete this camera?';
  static const String deleteCameraBody =
      'The camera is removed from this device. Frames already in the '
      'countdown stay.';
  static String cameraLine(String format, double focal) =>
      '${formatNumber(focal, 1)} mm · $format';
  static String holeLine(double d, double n) =>
      'Ø ${formatNumber(d)} mm · f/${n.round()}';
  static const String coverageOk = 'Good coverage';
  static const String coverageVignetting = 'Vignetting';
  static const String coverageCut = 'Cuts corners';

  // ---- Designer ----
  static const String designerTitle = 'Designer';
  static const String editCameraTitle = 'Edit camera';
  static const String modeDesign = 'Design';
  static const String modeMeasured = 'Measured hole';
  static const String focalLabel = 'Focal length (hole to film)';
  static const String formatLabel = 'Format';
  static const String widthLabel = 'Width';
  static const String heightLabel = 'Height';
  static const String constantLabel = 'Constant';
  static String constantName(ConstantKind k) => switch (k) {
    ConstantKind.rayleigh => 'Rayleigh 1.9',
    ConstantKind.petzval => 'Petzval 1.56',
    ConstantKind.custom => 'Custom',
  };
  static const String customConstantLabel = 'Custom constant';
  static const String measuredLabel = 'Measured hole Ø';
  static const String thicknessLabel = 'Material thickness';
  static const String outputsHeading = 'Result';
  static const String optimalLabel = 'Optimal Ø';
  static const String fNumberLabel = 'f-number';
  static const String angleLabel = 'Angle of view (diagonal)';
  static const String falloffLabel = 'Corner falloff';
  static const String drillLabel = 'Nearest drill';
  static const String vsOptimalLabel = 'Measured vs optimal';
  static String mmValue(double v) => '${formatNumber(v)} mm';
  static String fValue(double n) => 'f/${n.round()}';
  static String degrees(double v) => '${v.toStringAsFixed(1)}°';
  static String stops(double v) =>
      '${v.toStringAsFixed(1)} ${v.toStringAsFixed(1) == '1.0' ? 'stop' : 'stops'}';
  static String vsOptimal(double pct) {
    final r = pct.round();
    return '${r >= 0 ? '+' : '−'}${r.abs()} % vs optimal';
  }

  static String warning(CoverageWarning w) => switch (w) {
    CoverageWarning.strongVignetting => 'Strong vignetting',
    CoverageWarning.cutsCorners => 'Hole edge cuts the corners',
  };
  static const String noWarning = 'No coverage warning';
  static const String fixInputs = 'Fix the fields above to see the result.';
  static const String saveCamera = 'Save as camera';
  static const String cameraName = 'Camera name';
  static const String cameraNameHint = 'e.g. Tin can 50';
  static const String saveCameraTitle = 'Save camera';

  // ---- Exposure ----
  static const String exposureTitle = 'Exposure';
  static const String filmLabel = 'Film';
  static const String noFilm = 'No film (no correction)';
  static const String meterHeading = 'Meter reading';
  static const String meterHint =
      'Set your meter to the film ISO and type what it reads.';
  static const String meterAperture = 'Meter aperture';
  static const String meterTime = 'Meter time (s)';
  static const String meterTimeHint = 'e.g. 1/25 or 2';
  static const String pickTime = 'Pick a time';
  static const String meterTimeRange =
      'Enter a time from 1/4000 to 60 s, e.g. 1/25 or 2';
  static const String noMeter = 'No meter? pick light';
  static const String isoLabel = 'Film ISO';
  static String lightRow(String id) => switch (id) {
    'snow' => 'Bright sun on sand or snow',
    'sun' => 'Bright sun, distinct shadows',
    'slightOvercast' => 'Slight overcast, soft shadows',
    'overcast' => 'Overcast, no shadows',
    'heavyOvercast' => 'Heavy overcast',
    'shade' => 'Open shade or sunset',
    _ => id,
  };
  static String lightRowValue(double aperture) =>
      'f/${formatNumber(aperture, 1)} at 1/ISO';
  static const String resultHeading = 'Exposure';
  static const String pinholeTime = 'Pinhole time';
  static const String correctedTime = 'Corrected time';
  static const String extrapolated = 'extrapolated';
  static const String tooLong =
      'Too long to time: over 30 days. Check the film table or meter reading.';
  static const String tooLongShort = 'too long';
  static const String extrapolatedNote =
      'Beyond the last point of your table: extended from its last segment.';
  static String cameraSummary(String name, double n) =>
      '$name · f/${n.round()}';
  static const String addToCountdown = 'Add to countdown';
  static const String openCountdown = 'Countdown';
  static const String added = 'Added to the countdown';
  static const String queueFull =
      'The countdown holds up to 36 frames. Remove one to add more.';
  static String exposureValue(double s) => formatExposure(s);

  // ---- Countdown ----
  static const String countdownTitle = 'Countdown';
  static const String emptyQueue =
      'No frames yet. Add one from a camera\'s exposure screen.';
  static const String start = 'Start';
  static const String stop = 'Stop';
  static const String again = 'Again';
  static const String remove = 'Remove';
  static const String note = 'Note';
  static const String noteHint = 'e.g. frame 4, overcast';
  static const String addNote = 'Add note';
  static String frameTitle(int n) => 'Frame $n';
  static String frameLine(String camera, String film, double s) =>
      [camera, if (film.isNotEmpty) film, formatExposure(s)].join(' · ');
  static String endedAgo(Duration d) => 'ended ${formatClock(d.inSeconds)} ago';
  static const String ready = 'Ready';
  static const String running = 'Running';
  static const String closeShutter = 'Time is up: close the shutter.';

  // ---- Films ----
  static const String emptyFilms =
      'No films yet. Add your film with its ISO and, if you like, the '
      'reciprocity values from its datasheet.';
  static const String addFilm = 'Add film';
  static const String filmsFull =
      'You can keep up to 50 films. Delete one to make room.';
  static const String newFilmTitle = 'New film';
  static const String editFilmTitle = 'Edit film';
  static const String filmName = 'Film name';
  static const String modelLabel = 'Reciprocity';
  static String model(ReciprocityKind k) => switch (k) {
    ReciprocityKind.none => 'None',
    ReciprocityKind.power => 'Power law',
    ReciprocityKind.table => 'Table',
  };
  static String modelLine(Reciprocity r) => switch (r.kind) {
    ReciprocityKind.none => 'No correction',
    ReciprocityKind.power => 'Power law, p ${formatNumber(r.exponent)}',
    ReciprocityKind.table => 'Table, ${r.points.length} points',
  };
  static String filmLine(int iso, Reciprocity r) =>
      'ISO $iso · ${modelLine(r)}';
  static const String exponentLabel = 'Exponent p';
  static const String powerHelp =
      'Corrected = metered ^ p, for times over 1 s.';
  static const String tableHelp =
      'Type 3 to 5 points from your datasheet. Both columns must rise.';
  static const String meteredColumn = 'Metered (s)';
  static const String correctedColumn = 'Corrected (s)';
  static const String addPoint = 'Add point';
  static const String removePoint = 'Remove point';
  static String tableError(TableError e) => switch (e) {
    TableError.count => 'Use 3 to 5 points',
    TableError.notPositive => 'Every value must be above 0',
    TableError.outOfRange => 'Use values from 1/4000 s to 1000000 s',
    TableError.notRising => 'Values must rise in both columns',
  };
  static const String curveLabel = 'Curve (log-log)';
  static const String deleteFilmTitle = 'Delete this film?';
  static const String deleteFilmBody = 'The film is removed from this device.';

  // ---- Solargraphy ----
  static const String sunLine = 'Never look at the sun through any device.';
  static const String emptySolar =
      'Log your long exposures: when a can went up, where, and when it '
      'should come down.';
  static const String addCard = 'Add card';
  static const String solarFull =
      'You can keep up to 50 cards. Delete one to make room.';
  static const String newCardTitle = 'New card';
  static const String editCardTitle = 'Edit card';
  static const String cardLabel = 'Label';
  static const String cardLabelHint = 'e.g. Can 3, north fence';
  static const String startDate = 'Start date';
  static const String endDate = 'Planned end date';
  static const String noEndDate = 'Not set';
  static const String placeLabel = 'Place';
  static const String placeHint = 'Typed only, e.g. garden fence';
  static const String reminderLabel = 'Remind me at 09:00 on the end date';
  static const String reminderNeedsEnd = 'Set a planned end date first';
  static const String reminderDenied =
      'Notifications are off for Needle Hour. Allow them in system settings '
      'to get this reminder.';
  static const String reminderPast = 'The end date has passed';
  static const String endBeforeStart = 'The end date is before the start';
  static const String clearDate = 'Clear';
  static const String deleteCardTitle = 'Delete this card?';
  static const String deleteCardBody = 'The card is removed from this device.';
  static String reminderTitle(String label) => 'Time to take down $label';
  static const String reminderBody =
      'Today is the planned end of this solargraphy exposure.';
  static String cardDates(String start, String? end) =>
      end == null ? 'From $start' : '$start → $end';
  static const String reminderOn = 'Reminder on';

  static const List<String> _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];
  static String date(DateTime d) =>
      '${d.day} ${_months[d.month - 1]} ${d.year}';

  // ---- Settings ----
  static const String formulasTitle = 'About the formulas';
  static const String formulasBody =
      'All values use light of 550 nm (λ = 0.00055 mm).\n\n'
      'Optimal hole: d = c × √(f × λ), with c = 1.9 (Rayleigh), 1.56 '
      '(Petzval) or your own value from 1.0 to 2.5.\n'
      'f-number: N = f / d. Shown rounded; the exact value is used for '
      'exposure.\n'
      'Angle of view: 2 × atan(half diagonal / f).\n'
      'Corner falloff: −log2(cos⁴θ), θ = atan(half diagonal / f). Over 2 stops '
      'is marked as strong vignetting.\n'
      'The hole edge cuts the corners when tan θ ≥ d / material thickness.\n'
      'Meter transfer: t = t(meter) × (N / N(meter))².\n'
      'Power law: corrected = t^p for t over 1 s.\n'
      'Table: straight lines between your points on a log-log scale. Below '
      'the first point no correction is applied; beyond the last point the '
      'last segment is extended and the result is marked "extrapolated".\n\n'
      'Results are a starting point. Bracket important frames.';
  static const String credits = 'Credits';
  static const String creditsBody =
      'Needle Hour is made by a small independent studio. The formulas are '
      'public optics; the format and drill size lists are our own '
      'compilation. No film data is bundled: you type in your own. Built '
      'with Flutter and open-source packages (see Open-source licences).\n\n'
      'Material Icons by Google, licensed under CC BY 4.0 '
      '(https://creativecommons.org/licenses/by/4.0/).';
}
