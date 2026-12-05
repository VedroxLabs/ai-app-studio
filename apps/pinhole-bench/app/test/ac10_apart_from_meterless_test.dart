// AC 10: kept apart from meterless [B5].
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';

import 'support/harness.dart';

void main() {
  test('no score, guess, practice, game, train or contact-sheet UI', () {
    final words = RegExp(
      r'\b(score|scores|scoring|guess|guessing|practice|game|games|train|'
      r'training|contact[ -]?sheet|quiz|level|stars?)\b',
      caseSensitive: false,
    );
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final hits = words
          .allMatches(f.readAsStringSync())
          .map((m) => m.group(0))
          .toList();
      expect(hits, isEmpty, reason: f.path);
    }
  });

  test('light fallback rows are plain strings', () {
    for (final id in [
      'snow',
      'sun',
      'slightOvercast',
      'overcast',
      'heavyOvercast',
      'shade',
    ]) {
      expect(Strings.lightRow(id), isNot(id));
    }
  });

  testWidgets('the light fallback has no images or illustrations', (
    tester,
  ) async {
    clearAssets();
    resetData(cameras: [camera40()]);
    await boot(tester, await readyServices());
    await tester.tap(find.text('Box 40'));
    await tester.pumpAndSettle();
    await tapKey(tester, 'no-meter');
    final list = find.byKey(const Key('no-meter'));
    expect(
      find.descendant(of: list, matching: find.byType(Image)),
      findsNothing,
    );
    expect(
      find.descendant(
        of: list,
        matching: find.byWidgetPredicate(
          (w) => w is ListTile && (w.key?.toString() ?? '').contains('light-'),
        ),
      ),
      findsNWidgets(6),
    );
  });
}
