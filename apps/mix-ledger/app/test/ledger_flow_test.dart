// ACs 3–6 through the UI: next time on Detail, format counting with a
// table edit, status and capacity warning, clip tests and the stopwatch.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/strings.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  group('AC3 on Detail', () {
    testWidgets('Rule A: 6:30 → 6:38 after 8 rolls → 7:01 after 11', (
      tester,
    ) async {
      await boot(tester);
      await createBatch(
        tester,
        base: '6:30',
        rule: 'percentPerRoll',
        fields: {'x': '2', 'n': '8'},
      );
      await openBatch(tester, 1);
      expect(textOf(tester, 'next-time'), 'Next run: 6:30');
      expect(textOf(tester, 'rule-text'), '+2 % per roll after roll 8, linear');
      await logRun(tester, {'135-36': 8});
      expect(textOf(tester, 'next-time'), 'Next run: 6:38');
      await logRun(tester, {'4x5': 2}); // u = 8.5
      expect(textOf(tester, 'next-time'), 'Next run: 6:38');
      await logRun(tester, {'4x5': 2, '120': 2}); // u = 11
      expect(textOf(tester, 'next-time'), 'Next run: 7:01');
      // The log keeps the time each run used.
      expect(find.textContaining('8.0 rolls · 6:30'), findsOneWidget);
      expect(find.textContaining('0.5 rolls · 6:38'), findsOneWidget);
    });

    testWidgets('Rule B: 5:00, +15 s after roll 4, u = 6 → 5:45', (
      tester,
    ) async {
      await boot(tester);
      await createBatch(
        tester,
        base: '5:00',
        rule: 'secondsPerRoll',
        fields: {'y': '15', 'n': '4'},
      );
      await openBatch(tester, 1);
      await logRun(tester, {'120': 6});
      expect(textOf(tester, 'next-time'), 'Next run: 5:45');
    });

    testWidgets('Rule C stays at base', (tester) async {
      await boot(tester);
      await createBatch(tester, base: '6:30', rule: 'fixed');
      await openBatch(tester, 1);
      await logRun(tester, {'120': 12});
      expect(textOf(tester, 'next-time'), 'Next run: 6:30');
    });

    testWidgets('Rule D: z = 10, a run of 3 rolls → "replenish 30 ml"', (
      tester,
    ) async {
      await boot(tester);
      await createBatch(
        tester,
        base: '6:30',
        rule: 'replenish',
        fields: {'z': '10'},
      );
      await openBatch(tester, 1);
      await logRun(tester, {'120': 2, '4x5': 4});
      expect(find.textContaining('replenish 30 ml'), findsOneWidget);
      expect(find.text(Strings.replenishedTotal(3000)), findsOneWidget);
    });
  });

  testWidgets('AC4: 2 × 120 + 4 × 4×5 logs 3.0; at 0.2 the next is 2.8 and '
      'the first stays 3.0', (tester) async {
    await boot(tester);
    await createBatch(tester, base: '6:30', rule: 'fixed');
    await openBatch(tester, 1);
    await tapKey(tester, 'log-run');
    for (final k in ['120', '120', '4x5', '4x5', '4x5', '4x5']) {
      await tapKey(tester, 'inc-$k');
    }
    expect(textOf(tester, 'run-total'), '= 3.0 rolls');
    await tapKey(tester, 'save-run');
    await back(tester);

    await openMenu(tester, 'settings');
    await tapKey(tester, 'format-4x5');
    await tester.enterText(find.byKey(const Key('format-eq')), '0.2');
    await tester.tap(find.byKey(const Key('format-save')));
    await tester.pumpAndSettle();
    expect(find.text('0.2 rolls'), findsOneWidget);
    await back(tester);

    await openBatch(tester, 1);
    await logRun(tester, {'120': 2, '4x5': 4});
    expect(find.textContaining('3.0 rolls ·'), findsOneWidget);
    expect(find.textContaining('2.8 rolls ·'), findsOneWidget);
    expect(find.text('5.8 rolls'), findsOneWidget);
  });

  group('AC5 status', () {
    testWidgets('capacity 16: 12 In use, 13 Near limit, 16 Dump; warning '
        'before a run passes 16', (tester) async {
      await boot(tester);
      await createBatch(
        tester,
        base: '6:30',
        rule: 'fixed',
        fields: {'capacity': '16'},
      );
      await openBatch(tester, 1);
      await logRun(tester, {'135-36': 12});
      expect(find.text('In use'), findsOneWidget);
      expect(find.text('12.0 / 16 rolls'), findsOneWidget);
      await logRun(tester, {'135-36': 1});
      expect(find.text('Near limit'), findsOneWidget);

      await tapKey(tester, 'log-run');
      for (var i = 0; i < 3; i++) {
        await tapKey(tester, 'inc-135-36');
      }
      expect(find.byKey(const Key('capacity-warning')), findsNothing);
      await tapKey(tester, 'inc-135-36'); // 17 / 16
      expect(
        textOf(tester, 'capacity-warning'),
        'Takes the batch to 17.0 / 16 rolls, past its capacity.',
      );
      await tapKey(tester, 'dec-135-36'); // exactly 16
      expect(find.byKey(const Key('capacity-warning')), findsNothing);
      await tapKey(tester, 'save-run');
      expect(find.text('Dump'), findsOneWidget);
    });

    testWidgets('shelf life 60 d: age 48 Near limit, 60 Dump', (tester) async {
      seedLedger([
        devBatch(
          id: 1,
          label: 'Age 48',
          shelfDays: 60,
          mixed: DateTime(2026, 10, 18),
        ),
        devBatch(
          id: 2,
          label: 'Age 60',
          shelfDays: 60,
          mixed: DateTime(2026, 10, 6),
        ),
        devBatch(
          id: 3,
          label: 'Age 47',
          shelfDays: 60,
          mixed: DateTime(2026, 10, 19),
        ),
      ]);
      await boot(tester);
      Finder chipOf(int id) => find.descendant(
        of: find.byKey(ValueKey('batch-$id')),
        matching: find.byKey(const Key('status-chip')),
      );
      String status(int id) =>
          (tester.widget<Container>(chipOf(id)).child! as Text).data!;
      expect(status(1), 'Near limit');
      expect(status(2), 'Dump');
      expect(status(3), 'Fresh');
      expect(find.textContaining('48 days'), findsOneWidget);
    });
  });

  group('AC6 clip test', () {
    testWidgets('30 s → Fix for 1:00, 3× → 1:30; 55 s → 1.8× fresh; 60 s → '
        'Exhausted and Dump', (tester) async {
      await boot(tester);
      await createBatch(tester, type: 'fixer', label: 'Fix 1');
      await openBatch(tester, 1);
      await tapKey(tester, 'clip-test');

      await enter(tester, 'clip-typed', '30');
      expect(textOf(tester, 'clip-result'), 'Fix for 1:00');
      await tapKey(tester, 'mult-30');
      expect(textOf(tester, 'clip-result'), 'Fix for 1:30');
      await tapKey(tester, 'mult-20');
      await tapKey(tester, 'save-clip');

      await enter(tester, 'clip-typed', '55');
      expect(textOf(tester, 'clip-ratio'), '1.8× fresh');
      await tapKey(tester, 'save-clip');
      expect(find.byKey(const Key('exhausted-chip')), findsNothing);

      await enter(tester, 'clip-typed', '60');
      expect(textOf(tester, 'clip-ratio'), '2.0× fresh · Exhausted');
      await tapKey(tester, 'save-clip');
      expect(find.byKey(const Key('exhausted-chip')), findsOneWidget);
      await back(tester);
      expect(find.text('Dump'), findsOneWidget);
    });

    testWidgets('stopwatch reads the clock to ±0.1 s over 120 s and saves '
        'that value', (tester) async {
      await boot(tester);
      await createBatch(tester, type: 'blix', label: 'Blix 1');
      await openBatch(tester, 1);
      await tapKey(tester, 'clip-test');
      await tapKey(tester, 'clip-start');
      expect(find.text(Strings.stop), findsOneWidget);
      for (var ms = 0; ms < 120000; ms += 250) {
        fakeMonotonic = Duration(milliseconds: ms + 37);
        await tester.pump(const Duration(milliseconds: 100));
        final shown = double.parse(
          textOf(tester, 'clip-display').replaceAll(' s', ''),
        );
        expect(
          (shown - fakeMonotonic.inMicroseconds / 1e6).abs(),
          lessThanOrEqualTo(0.1),
        );
      }
      fakeMonotonic = const Duration(seconds: 120);
      await tapKey(tester, 'clip-start'); // Stop
      expect(textOf(tester, 'clip-display'), '120.0 s');
      expect(textOf(tester, 'clip-result'), 'Fix for 4:00');
      await tapKey(tester, 'save-clip');
      expect(find.textContaining('120.0 s · fresh'), findsOneWidget);
      await tapKey(tester, 'clip-clear');
      expect(textOf(tester, 'clip-display'), '0.0 s');
    });

    testWidgets('clip test is offered for fixer and blix only', (tester) async {
      await boot(tester);
      await createBatch(tester, base: '6:30', rule: 'fixed');
      await openBatch(tester, 1);
      expect(find.byKey(const Key('clip-test')), findsNothing);
    });
  });

  testWidgets('one-shot developer: base time, Dump after its run', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(tester, base: '9:00', oneShot: true);
    await openBatch(tester, 1);
    expect(textOf(tester, 'next-time'), 'Next run: 9:00');
    expect(textOf(tester, 'rule-text'), Strings.oneShotRule);
    await logRun(tester, {'120': 1});
    expect(find.text('Dump'), findsOneWidget);
  });
}
