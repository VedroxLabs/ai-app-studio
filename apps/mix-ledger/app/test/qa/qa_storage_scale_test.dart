// QA (attempt 1): the ledger at the spec maxima (200 batches x 500 runs) is
// written synchronously on the UI isolate after every save. This measures
// load and one save on the host and checks a round trip keeps everything.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/rules.dart';
import 'package:mix_ledger/features/storage/ledger_store.dart';

import '../support/harness.dart';

void main() {
  test('200 batches x 500 runs: round trip, size and timing', () async {
    resetStorage();
    final batches = [
      for (var id = 1; id <= 200; id++)
        Batch(
          id: id,
          type: BathType.developer,
          label: 'Batch $id'.padRight(40, 'x'),
          mixed: DateTime(2026, 1, 1),
          capacityCenti: 100000,
          baseSec: 390,
          rule: const ReuseRule.percent(xTenths: 20, n: 8),
          runs: [
            for (var r = 0; r < 500; r++)
              RunEntry(
                at: DateTime(2026, 2, 1, 10, r % 60),
                lines: const [
                  RunLine(label: '120', eqCenti: 100, count: 2),
                  RunLine(label: '4×5 sheet', eqCenti: 25, count: 4),
                ],
                equivCenti: 300,
                timeSec: 400,
              ),
          ],
        ),
    ];
    seedLedger(batches);
    final file = File('${ledgerDir.path}/${LedgerStore.fileName}');
    final bytes = file.lengthSync();

    final sw = Stopwatch()..start();
    final store = await LedgerStore.load();
    final loadMs = sw.elapsedMilliseconds;
    expect(store.batches.length, 200);
    expect(store.batches.last.runs.length, 500);

    sw
      ..reset()
      ..start();
    await store.update(store.batches.first);
    final saveMs = sw.elapsedMilliseconds;

    final again = await LedgerStore.load();
    expect(again.batches.length, 200);
    expect(again.byId(200)!.usedCenti, 500 * 300);
    // ignore: avoid_print
    print(
      'QA scale: file ${bytes ~/ 1024} KiB, load $loadMs ms, '
      'save $saveMs ms',
    );
    expect(loadMs, lessThan(5000));
    expect(saveMs, lessThan(5000));
  });
}
