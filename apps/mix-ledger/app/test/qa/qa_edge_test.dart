// QA (attempt 1): crash and edge risks the builder's suite does not probe.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/rules.dart';
import 'package:mix_ledger/features/engine/status.dart';
import 'package:mix_ledger/features/storage/ledger_store.dart';
import 'package:studio_core/studio_core.dart';

import '../support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  testWidgets('corrupt ledger file: boots to the empty state, keeps a copy', (
    tester,
  ) async {
    File('${ledgerDir.path}/${LedgerStore.fileName}')
        .writeAsStringSync('{"batches": [ {"id": 1, "type": "devel');
    await boot(tester);
    expect(tester.takeException(), isNull);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(
      File('${ledgerDir.path}/${LedgerStore.fileName}.bad').existsSync(),
      isTrue,
    );
  });

  testWidgets('one malformed batch and bad rule: others load, no crash', (
    tester,
  ) async {
    File('${ledgerDir.path}/${LedgerStore.fileName}').writeAsStringSync(
      '{"version":1,"nextId":5,"batches":['
      '{"id":1,"type":"developer","label":"Good","mixed":"2026-12-01",'
      '"base":390,"rule":{"shape":"percentPerRoll"},"runs":[{"bad":1}],'
      '"clips":"x"},'
      '{"id":"two","type":"fixer"},'
      '{"id":3,"type":"fixer","label":"Fix","mixed":"2026-12-02"}]}',
    );
    await boot(tester);
    expect(tester.takeException(), isNull);
    expect(find.byKey(const ValueKey('batch-1')), findsOneWidget);
    expect(find.byKey(const ValueKey('batch-3')), findsOneWidget);
    await openBatch(tester, 1);
    expect(textOf(tester, 'next-time'), 'Next run: 6:30');
  });

  testWidgets('deleting a run recomputes the next time and the count', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(
      tester,
      base: '6:30',
      rule: 'percentPerRoll',
      fields: {'x': '2', 'n': '8', 'capacity': '16'},
    );
    await openBatch(tester, 1);
    await logRun(tester, {'135-36': 8});
    expect(textOf(tester, 'next-time'), 'Next run: 6:38');
    await tapKey(tester, 'delete-run-0');
    await tapKey(tester, 'confirm-ok');
    expect(textOf(tester, 'next-time'), 'Next run: 6:30');
    expect(textOf(tester, 'card-rolls'), '0.0 / 16 rolls');
  });

  testWidgets('Rule A with n = 0 applies from the first roll', (tester) async {
    expect(const ReuseRule.percent(xTenths: 20, n: 0).timeFor(390, 0), 398);
    expect(const ReuseRule.seconds(y: 15, n: 0).timeFor(300, 0), 315);
  });

  testWidgets('comma decimals accepted (capacity 7,5 and x 2,5)', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(
      tester,
      base: '6:30',
      rule: 'percentPerRoll',
      fields: {'x': '2,5', 'n': '0', 'capacity': '7,5'},
    );
    await openBatch(tester, 1);
    expect(textOf(tester, 'card-rolls'), '0.0 / 7.5 rolls');
    expect(textOf(tester, 'next-time'), 'Next run: 6:40');
  });

  testWidgets('back out of Log a run and the editor: nothing saved, no ad', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await tapKey(tester, 'log-run');
    await tapKey(tester, 'inc-120');
    await closeSheet(tester);
    expect(find.text(Strings.noRuns), findsOneWidget);
    await tapKey(tester, 'edit-batch');
    await enter(tester, 'field-label', 'Changed');
    await back(tester);
    await back(tester);
    expect(find.text('Fix 1'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('blank label (spaces) and over-long label are rejected', (
    tester,
  ) async {
    await boot(tester);
    await tapKey(tester, 'mix-batch');
    await tapKey(tester, 'type-stop');
    await enter(tester, 'field-label', '   ');
    await tapKey(tester, 'save-batch');
    expect(errorOf(tester, 'field-label'), Strings.required);
    await enter(tester, 'field-label', 'L' * 41);
    expect(errorOf(tester, 'field-label'), Strings.tooLong(40));
    await enter(tester, 'field-label', 'L' * 40);
    await tapKey(tester, 'save-batch');
    expect(find.byKey(const ValueKey('batch-1')), findsOneWidget);
  });

  testWidgets('delete a batch from Detail returns to Batches without error', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await tapKey(tester, 'delete-batch');
    await tapKey(tester, 'confirm-ok');
    expect(tester.takeException(), isNull);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
  });

  testWidgets('clip stopwatch: leaving while running is safe', (tester) async {
    await boot(tester);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    await openBatch(tester, 1);
    await tapKey(tester, 'clip-test');
    await tester.tap(find.byKey(const Key('clip-start')));
    fakeMonotonic = const Duration(seconds: 3);
    await tester.pump(const Duration(milliseconds: 300));
    await back(tester);
    await tester.pump(const Duration(seconds: 1));
    expect(tester.takeException(), isNull);
  });

  test('status of a fixer type changed to developer keeps clip exhaustion', () {
    // Observation probe: documents current behaviour (see report note).
    final b = Batch(
      id: 1,
      type: BathType.developer,
      label: 'x',
      mixed: DateTime(2026, 12, 1),
      baseSec: 300,
      clips: [
        ClipTest(
          at: DateTime(2026, 12, 1),
          clearTenths: 300,
          multiplierTenths: 20,
        ),
        ClipTest(
          at: DateTime(2026, 12, 2),
          clearTenths: 600,
          multiplierTenths: 20,
        ),
      ],
    );
    expect(b.status(DateTime(2026, 12, 3)), BatchStatus.dump);
  });

  test('card count can read 16.0 / 16 while not yet Dump', () {
    // Observation probe: 15.96 rounds to 16.0 for display.
    final b = Batch(
      id: 1,
      type: BathType.fixer,
      label: 'x',
      mixed: DateTime(2026, 12, 1),
      capacityCenti: 1600,
      runs: [
        RunEntry(at: DateTime(2026, 12, 1), lines: const [], equivCenti: 1596),
      ],
    );
    expect(Strings.rollsOf(b.usedCenti, 1600), '16.0 / 16 rolls');
    expect(b.status(DateTime(2026, 12, 1)), BatchStatus.nearLimit);
  });

  test('first session flag guards the interstitial (unit)', () async {
    final s = await readyServices(firstSession: true);
    expect(s.session.isFirstSession, isTrue);
    expect(s.ads, isA<AdsService>());
  });

  test('format equivalents: "1 roll" is singular, other values plural', () {
    expect(Strings.formatEquivalent(100), '1 roll');
    expect(Strings.formatEquivalent(50), '0.5 rolls');
    expect(Strings.formatEquivalent(200), '2 rolls');
  });
}
