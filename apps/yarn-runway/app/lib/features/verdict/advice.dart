import '../../app/strings.dart';
import '../projects/project.dart';
import '../runway/runway.dart';
import '../units/units.dart';

/// The advice lines under a verdict. Pure Dart.
List<String> adviceLines(
  Project project,
  RunwayResult r,
  WeightUnit unit, {
  double bindOffRows = defaultBindOffRows,
}) {
  final rounds = project.kind == RowKind.round;
  String w(double grams) => formatWeight(grams, unit);
  final lines = <String>[];
  switch (r.verdict) {
    case Verdict.makesIt:
      lines.add(Strings.makesItAdvice);
    case Verdict.tight:
      lines.add(Strings.tightAdvice(rounds));
    case Verdict.short:
      final done = project.rowsDone;
      if (r.rowsLeft <= 0) {
        lines.add(Strings.noRoomForBindOff);
      } else if (done != null) {
        lines.add(Strings.bindOffBy(done + r.rowsLeft + 1));
      } else {
        lines.add(Strings.bindOffAfter(rounds, r.rowsLeft));
      }
      if (project.isStriped) {
        for (var c = 0; c < r.colours.length; c++) {
          final s = r.colours[c].shortfall;
          if (s > 0) {
            lines.add(Strings.needMoreOf(w(s), project.colours[c].name));
          }
        }
      } else if (r.shortfall > 0) {
        lines.add(Strings.needMore(w(r.shortfall)));
      }
  }
  final limiting = r.limitingColour;
  if (project.isStriped && limiting != null && r.verdict != Verdict.makesIt) {
    lines.add(Strings.runsOutFirst(project.colours[limiting].name));
  }
  lines.add(Strings.bindOffUses(w(r.bindOffGrams), trimNumber(bindOffRows, 1)));
  return lines;
}
