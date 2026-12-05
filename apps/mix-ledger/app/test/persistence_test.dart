// AC10: persistence and every limit/range as an inline error.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/limits.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  testWidgets('batches, runs and clip tests survive a restart', (tester) async {
    await boot(tester);
    await createBatch(
      tester,
      base: '6:30',
      rule: 'percentPerRoll',
      fields: {'x': '2', 'n': '8', 'capacity': '16', 'shelf': '60'},
    );
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await logRun(tester, {'135-36': 8});
    await back(tester);
    await openBatch(tester, 2);
    await tapKey(tester, 'clip-test');
    await enter(tester, 'clip-typed', '30');
    await tapKey(tester, 'save-clip');
    await back(tester);
    await back(tester);

    await restart(tester);
    expect(find.text('Dev A'), findsOneWidget);
    expect(find.text('Fix 1'), findsOneWidget);
    expect(find.text('8.0 / 16 rolls'), findsOneWidget);
    await openBatch(tester, 1);
    expect(textOf(tester, 'next-time'), 'Next run: 6:38');
    await back(tester);
    await openBatch(tester, 2);
    await tapKey(tester, 'clip-test');
    expect(find.textContaining('30.0 s · fresh'), findsOneWidget);
  });

  testWidgets('delete works and persists', (tester) async {
    await boot(tester);
    await createBatch(tester, base: '6:30', rule: 'fixed');
    await openBatch(tester, 1);
    await logRun(tester, {'120': 1});
    await tapKey(tester, 'delete-run-0');
    await tapKey(tester, 'confirm-ok');
    expect(find.text(Strings.noRuns), findsOneWidget);
    await tester.tap(find.byKey(const Key('delete-batch')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('confirm-ok')));
    await tester.pumpAndSettle();
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    await restart(tester);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('editor: every range and limit gives an inline error', (
    tester,
  ) async {
    await boot(tester);
    await tapKey(tester, 'mix-batch');
    await tapKey(tester, 'save-batch');
    await reveal(tester, find.byKey(const Key('field-label')));
    expect(errorOf(tester, 'field-label'), Strings.required);
    await reveal(tester, find.byKey(const Key('field-base')));
    expect(errorOf(tester, 'field-base'), Strings.required);
    await reveal(tester, find.byKey(const Key('rule-error')));
    expect(find.text(Strings.chooseRule), findsOneWidget);

    Future<void> expectError(String key, String value, String? error) async {
      await enter(tester, key, value);
      expect(errorOf(tester, key), error, reason: '$key = $value');
    }

    await expectError('field-label', 'x' * 41, Strings.tooLong(40));
    await expectError('field-label', 'x' * 40, null);
    await expectError('field-base', '0:09', Strings.rangeTime(10, 3600));
    await expectError('field-base', '60:01', Strings.rangeTime(10, 3600));
    await expectError('field-base', '0:10', null);
    await expectError('field-base', '60:00', null);
    await expectError('field-volume', '0', Strings.rangeWhole(1, 20000));
    await expectError(
      'field-capacity',
      '0.05',
      Strings.rangeDecimal('0.1', '1000'),
    );
    await expectError('field-shelf', '0', Strings.rangeWhole(1, 3650));
    await expectError('field-temp', 'x' * 201, Strings.tooLong(200));

    await tapKey(tester, 'rule-percentPerRoll');
    await expectError('field-x', '50.1', Strings.rangeDecimal('0', '50'));
    await expectError('field-x', '50', null);
    await expectError('field-n', '101', Strings.rangeWhole(0, 100));
    await expectError('field-n', '0', null);
    await tapKey(tester, 'rule-secondsPerRoll');
    await expectError('field-y', '601', Strings.rangeWhole(0, 600));
    await expectError('field-y', '600', null);
    await tapKey(tester, 'rule-replenish');
    await expectError('field-z', '0', Strings.rangeWhole(1, 500));
    await expectError('field-z', '501', Strings.rangeWhole(1, 500));
    await expectError('field-z', '500', null);
  });

  testWidgets('format equivalents must be 0.05–5', (tester) async {
    await boot(tester);
    await openMenu(tester, 'settings');
    await tapKey(tester, 'format-120');
    await tester.enterText(find.byKey(const Key('format-eq')), '5.01');
    await tester.tap(find.byKey(const Key('format-save')));
    await tester.pumpAndSettle();
    expect(find.text(Strings.rangeDecimal('0.05', '5')), findsOneWidget);
    await tester.enterText(find.byKey(const Key('format-eq')), '0.04');
    await tester.pumpAndSettle();
    expect(find.text(Strings.rangeDecimal('0.05', '5')), findsOneWidget);
  });

  testWidgets('custom formats can be added, used and removed', (tester) async {
    await boot(tester);
    await openMenu(tester, 'settings');
    await tapKey(tester, 'add-format');
    await tester.enterText(find.byKey(const Key('format-name')), '6×9 half');
    await tester.enterText(find.byKey(const Key('format-eq')), '0.5');
    await tester.tap(find.byKey(const Key('format-save')));
    await tester.pumpAndSettle();
    expect(find.text('6×9 half'), findsOneWidget);
    await back(tester);
    await createBatch(tester, base: '6:30', rule: 'fixed');
    await openBatch(tester, 1);
    await tapKey(tester, 'log-run');
    expect(find.text('6×9 half'), findsOneWidget);
  });

  testWidgets('200 batches: Mix a batch is disabled with an inline error', (
    tester,
  ) async {
    seedLedger([
      for (var i = 1; i <= Limits.maxBatches; i++)
        devBatch(id: i, label: 'B$i'),
    ]);
    await boot(tester);
    expect(find.byKey(const Key('batch-limit')), findsOneWidget);
    final button = tester.widget<ButtonStyleButton>(
      find.byKey(const Key('mix-batch')),
    );
    expect(button.enabled, isFalse);
  });

  testWidgets('500 runs: Log a run is disabled with an inline error', (
    tester,
  ) async {
    final b = devBatch();
    for (var i = 0; i < Limits.maxRunsPerBatch; i++) {
      b.runs.add(
        RunEntry(at: DateTime(2026, 12, 2), lines: const [], equivCenti: 1),
      );
    }
    seedLedger([b]);
    await boot(tester);
    await openBatch(tester, 1);
    expect(find.byKey(const Key('run-limit')), findsOneWidget);
    expect(
      tester
          .widget<ButtonStyleButton>(find.byKey(const Key('log-run')))
          .enabled,
      isFalse,
    );
  });

  testWidgets('run note ≤ 200 and clip time 0.1–600 s give inline errors', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await tapKey(tester, 'log-run');
    await tapKey(tester, 'inc-120');
    await enter(tester, 'run-note', 'x' * 201);
    expect(errorOf(tester, 'run-note'), Strings.tooLong(200));
    await closeSheet(tester);
    await tapKey(tester, 'clip-test');
    await enter(tester, 'clip-typed', '600.1');
    expect(errorOf(tester, 'clip-typed'), Strings.rangeDecimal('0.1', '600'));
    await enter(tester, 'clip-typed', '0');
    expect(errorOf(tester, 'clip-typed'), Strings.rangeDecimal('0.1', '600'));
  });

  testWidgets('calculator ranges give inline errors', (tester) async {
    await boot(tester);
    await openMenu(tester, 'calculator');
    await enter(tester, 'calc-n', 'abc');
    expect(errorOf(tester, 'calc-n'), isNotNull);
    await enter(tester, 'calc-volume', '0');
    expect(errorOf(tester, 'calc-volume'), isNotNull);
  });
}
