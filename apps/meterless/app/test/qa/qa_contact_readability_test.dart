// QA: contact-sheet readability. A frame that develops to (almost) white or
// black must still say what happened in text: signed tag, grade word and
// the reason sheet, also through semantics.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/game/engine/exposure.dart';
import 'package:meterless/game/engine/roll_session.dart';
import 'package:meterless/game/render/scene_colors.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  testWidgets('Slide 100 at +2: tile says "+2" and "Miss", reason explains', (
    tester,
  ) async {
    final ctx = await makeCtx();
    final roll = content.roll(16); // Slide 100, thirds.
    final s = RollSession(roll, content.framesFor(roll));
    while (!s.done) {
      final target = s.current.targetThirds(s.film);
      // Two stops over: set EV = target − 6 thirds.
      s.setDials(apertureIndex('f/8'), target - 6 - apertureIndex('f/8'));
      s.shoot();
    }
    expect(s.results.every((r) => r.errorThirds == 6), isTrue);
    await pumpSheet(tester, ctx, s);
    expect(find.text('+2'), findsNWidgets(roll.frames));
    expect(find.text('Miss'), findsNWidgets(roll.frames));
    expect(
      find.bySemanticsLabel(RegExp(r'^Frame 1, \+2, Miss')),
      findsOneWidget,
    );
    await tapRewarded(tester, find.byKey(const Key('frame-0')));
    expect(find.textContaining('2 stops over'), findsOneWidget);
    expect(
      find.textContaining('Slide 100 holds ½ under / ½ over'),
      findsOneWidget,
    );
  });

  test('Slide 100 at +2 keeps at least one unclipped layer per scene', () {
    for (final a in content.scenes.values) {
      final c = developedColors(a, 6, Film.slide100);
      expect(c.count(ToneState.normal), greaterThan(0), reason: a.id);
    }
  });
}
