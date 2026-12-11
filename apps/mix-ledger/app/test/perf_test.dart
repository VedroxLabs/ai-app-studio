// Limits & performance: 200 batches build lazily and scroll without errors.
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/features/batches/batch_card.dart';
import 'package:mix_ledger/features/engine/limits.dart';

import 'support/harness.dart';

void main() {
  setUp(() {
    resetStorage();
    rootBundle.clear();
  });

  testWidgets('200 batches: only visible cards are built; scrolls to end', (
    tester,
  ) async {
    seedLedger([
      for (var i = 1; i <= Limits.maxBatches; i++)
        devBatch(id: i, label: 'Batch $i', capacityCenti: 1600),
    ]);
    final sw = Stopwatch()..start();
    await boot(tester);
    expect(sw.elapsed, lessThan(const Duration(seconds: 3)));
    expect(find.byType(BatchCard).evaluate().length, lessThan(12));
    for (var i = 0; i < 60; i++) {
      await tester.fling(mainList(), const Offset(0, -2000), 3000);
      await tester.pumpAndSettle();
    }
    expect(find.text('Batch 1'), findsOneWidget); // oldest is last
    expect(tester.takeException(), isNull);
  });
}
