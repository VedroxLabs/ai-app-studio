// AC 3 (widget level): every frame, a signed tag, a grade word, a reason.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:meterless/game/engine/exposure.dart';

import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  testWidgets('every frame is on the sheet with tag, grade and reason', (
    tester,
  ) async {
    final ctx = await makeCtx();
    final roll = content.roll(7); // side and back light, 12 frames
    final s = finishedSession(
      roll,
      av: apertureIndex('f/11'),
      tv: shutterIndex('1/250'),
    );
    await pumpSheet(tester, ctx, s);
    expect(find.text('Contact sheet'), findsOneWidget);
    final results = s.results;
    expect(results.map((r) => r.grade).toSet().length, greaterThan(1));
    for (var i = 0; i < roll.frames; i++) {
      final tag = tester.widget<Text>(find.byKey(Key('tag-$i')));
      expect(tag.data, errorTag(results[i].errorThirds));
      final label = tester.getSemantics(find.byKey(Key('frame-$i'))).label;
      expect(label, contains(results[i].grade.label));
      expect(label, contains(errorTag(results[i].errorThirds)));
    }
    expect(find.text('${s.keepers} of 12 keepers'), findsOneWidget);

    // Tap a backlit frame → the reason names the light.
    final back = results.indexWhere(
      (r) => r.frame.archetype.directionStops == -2,
    );
    expect(back, isNonNegative);
    await tapAndWait(tester, find.byKey(Key('frame-$back')));
    expect(find.byKey(const Key('reason-sheet')), findsOneWidget);
    expect(find.text('backlit: open up 2 stops'), findsOneWidget);
    expect(find.textContaining('You set f/11 at 1/250'), findsOneWidget);
  });

  testWidgets('star result unlocks the next roll and a field note', (
    tester,
  ) async {
    final ctx = await makeCtx();
    final s = finishedSession(content.roll(1), perfect: true);
    await pumpSheet(tester, ctx, s);
    expect(find.text('★★★'), findsOneWidget);
    expect(find.text('Roll 2 unlocked'), findsOneWidget);
    expect(find.byKey(const Key('new-note')), findsOneWidget);
    expect(find.text('Film latitude'), findsOneWidget);
    expect(ctx.store.isNoteUnlocked('latitude'), isTrue);
    expect(ctx.store.isUnlocked(2), isTrue);
  });

  testWidgets('a roll under 50 % keepers does not unlock the next', (
    tester,
  ) async {
    final ctx = await makeCtx();
    final s = finishedSession(
      content.roll(1),
      av: apertureIndex('f/2'),
      tv: shutterIndex('1/60'),
    );
    await pumpSheet(tester, ctx, s);
    expect(s.stars, 0);
    expect(find.text('☆☆☆'), findsOneWidget);
    expect(find.byKey(const Key('next-roll')), findsNothing);
    expect(ctx.store.isUnlocked(2), isFalse);
    expect(ctx.store.isNoteUnlocked('latitude'), isFalse);
    expect(find.text('Miss'), findsNWidgets(4));
  });
}
