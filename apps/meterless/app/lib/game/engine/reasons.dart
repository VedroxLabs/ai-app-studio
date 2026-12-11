/// Contact-sheet reasons: why a frame came out as it did.
library;

import 'exposure.dart';
import 'roll_session.dart';
import 'scenes.dart';

String lightName(Archetype a) {
  if (a.surface == SurfaceKind.snow) return 'Snow in full sun';
  if (a.surface == SurfaceKind.sand) return 'Sand in full sun';
  return switch (a.light) {
    LightKind.clear => 'Clear sun',
    LightKind.hazy => 'Hazy sun',
    LightKind.brightOvercast => 'Bright overcast',
    LightKind.heavyOvercast => 'Heavy overcast',
    LightKind.openShade => 'Open shade',
    LightKind.goldenHour => 'Golden hour',
    LightKind.dusk => 'Dusk',
    LightKind.litWindow => 'Room by a window',
    LightKind.nightStreet => 'Night street',
  };
}

String _stops(int thirds) {
  final t = stopsText(thirds);
  return thirds <= 3 ? '$t stop' : '$t stops';
}

/// Short reason, e.g. "backlit: open up 2 stops".
String shortReason(Archetype a, int hiddenThirds) {
  final d = a.directionStops;
  if (d == -2) return 'backlit: open up 2 stops';
  if (d == -1) return 'side light: open up 1 stop';
  if (hiddenThirds > 0) return 'pale surfaces: ⅓ stop brighter';
  if (hiddenThirds < 0) return 'thin veil: ⅓ stop darker';
  if (a.ev100 == 16) return 'bright ground: 1 stop brighter than sun';
  return '${lightName(a).toLowerCase()}: EV ${a.ev100}';
}

/// Full explanation shown when a frame is tapped.
List<String> reasonLines(FrameResult r, Film film) {
  final a = r.frame.archetype;
  final lines = <String>['${lightName(a)}: EV ${a.ev100} at ISO 100.'];
  final d = a.directionStops;
  if (d == -1) lines.add('Side light: open up 1 stop.');
  if (d == -2) lines.add('Backlit: open up 2 stops.');
  if (r.frame.hiddenThirds > 0) {
    lines.add('Pale surfaces bounced extra light: ⅓ stop brighter.');
  } else if (r.frame.hiddenThirds < 0) {
    lines.add('A thin veil over the light: ⅓ stop darker.');
  }
  if (film.isoThirds > 0) {
    lines.add(
      'ISO ${film.iso} film: ${_stops(film.isoThirds)} less light needed.',
    );
  }
  final e = r.errorThirds;
  final verdict = switch (r.grade) {
    Grade.perfect => 'Perfect.',
    Grade.keeper => 'Keeper: ${film.label} holds ${film.blurbShort}.',
    Grade.miss => 'Miss: ${film.label} holds ${film.blurbShort}.',
  };
  if (e == 0) {
    lines.add(
      'You set ${apertureLabel(r.av)} at ${shutterLabel(r.tv)}: '
      'right on. $verdict',
    );
  } else {
    final dir = e > 0 ? 'over' : 'under';
    lines.add(
      'You set ${apertureLabel(r.av)} at ${shutterLabel(r.tv)}: '
      '${_stops(e.abs())} $dir. $verdict',
    );
  }
  if (r.reshot) lines.add('Re-shot.');
  return lines;
}

extension on Film {
  String get blurbShort => switch (this) {
    Film.slide100 => '½ under / ½ over',
    Film.colourNeg400 => '1 under / 2 over',
    Film.bw400 => '1 under / 1½ over',
    Film.fastBw1600 => '1 under / 1 over',
  };
}
