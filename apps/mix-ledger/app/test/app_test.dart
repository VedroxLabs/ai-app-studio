// AC1 (ledger is home) and every spec screen reachable.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/strings.dart';
import 'package:mix_ledger/features/batches/batches_screen.dart';
import 'package:mix_ledger/features/calculator/calculator_screen.dart';
import 'package:mix_ledger/features/clip_test/clip_test_screen.dart';
import 'package:mix_ledger/features/detail/batch_detail_screen.dart';
import 'package:mix_ledger/features/editor/batch_editor_screen.dart';
import 'package:mix_ledger/features/log_run/log_run_sheet.dart';
import 'package:mix_ledger/features/settings/settings_screen.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  testWidgets('cold start opens Batches with "Mix your first batch"', (
    tester,
  ) async {
    await boot(tester);
    expect(find.byType(BatchesScreen), findsOneWidget);
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(find.byKey(const Key('mix-batch')), findsOneWidget);
  });

  testWidgets('the calculator is reachable only from the overflow menu', (
    tester,
  ) async {
    await boot(tester);
    // Nothing in the home body or bottom bar mentions the calculator.
    expect(find.text(Strings.calculatorTitle), findsNothing);
    expect(find.byIcon(Icons.calculate_outlined), findsNothing);
    await openMenu(tester, 'calculator');
    expect(find.byType(CalculatorScreen), findsOneWidget);
    await back(tester);
    // Still true with batches on the home screen.
    await createBatch(tester, base: '6:30', rule: 'fixed');
    expect(find.text(Strings.calculatorTitle), findsNothing);
  });

  testWidgets('every screen in the spec is reachable', (tester) async {
    await boot(tester);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    expect(find.byType(BatchEditorScreen), findsNothing);
    await openBatch(tester, 1);
    expect(find.byType(BatchDetailScreen), findsOneWidget);
    await tapKey(tester, 'log-run');
    expect(find.byType(LogRunSheet), findsOneWidget);
    await closeSheet(tester);
    await tapKey(tester, 'clip-test');
    expect(find.byType(ClipTestScreen), findsOneWidget);
    await back(tester);
    await tapKey(tester, 'edit-batch');
    expect(find.byType(BatchEditorScreen), findsOneWidget);
    await back(tester);
    await back(tester);
    await openMenu(tester, 'calculator');
    expect(find.byType(CalculatorScreen), findsOneWidget);
    await back(tester);
    await openMenu(tester, 'settings');
    expect(find.byType(SettingsScreen), findsOneWidget);
  });

  testWidgets('settings has privacy policy, licences, credits', (tester) async {
    await boot(tester);
    await openMenu(tester, 'settings');
    await reveal(tester, find.text('Privacy policy'));
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    await tapFinder(tester, find.text(Strings.credits));
    expect(find.textContaining('Material Icons'), findsOneWidget);
  });

  testWidgets('a fixer card shows no next time; a developer card does', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(tester, type: 'fixer', label: 'Fix 1');
    expect(find.byKey(const Key('card-next')), findsNothing);
    await createBatch(tester, base: '6:30', rule: 'fixed');
    expect(find.text('Next 6:30'), findsOneWidget);
    expect(find.text('Fresh'), findsNWidgets(2));
  });

  testWidgets('dumped batches sit in a collapsed Dumped section', (
    tester,
  ) async {
    await boot(tester);
    await createBatch(tester, base: '6:30', rule: 'fixed');
    await openBatch(tester, 1);
    await tapKey(tester, 'mark-dumped');
    await tapKey(tester, 'confirm-ok');
    await back(tester);
    expect(find.byKey(const ValueKey('batch-1')), findsNothing);
    expect(find.text(Strings.dumpedSection(1)), findsOneWidget);
    await tapKey(tester, 'dumped-toggle');
    expect(find.byKey(const ValueKey('batch-1')), findsOneWidget);
    expect(find.text('Dump'), findsOneWidget);
  });
}
