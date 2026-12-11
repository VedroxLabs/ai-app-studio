// AC4 (engine part): format counting and stored equivalents.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/formats.dart';
import 'package:mix_ledger/features/engine/numbers.dart';

void main() {
  final defaults = FormatTable.defaultsFromJson(
    File('assets/formats.json').readAsStringSync(),
  );

  test('default table matches the spec', () {
    expect(
      {for (final f in defaults.formats) f.label: f.eqCenti},
      {
        '135-36': 100,
        '135-24': 67,
        '120': 100,
        '4×5 sheet': 25,
        '8×10 sheet': 100,
      },
    );
  });

  test('2 × 120 + 4 × 4×5 is 3.0 rolls; at 0.2 the same run is 2.8', () {
    final run = {'120': 2, '4x5': 4};
    expect(formatRolls(defaults.equivalents(run)), '3.0');
    final edited = defaults.withEquivalent('4x5', 20);
    expect(formatRolls(edited.equivalents(run)), '2.8');
  });

  test('a logged run keeps its equivalents after a table edit', () {
    final b = Batch(
      id: 1,
      type: BathType.developer,
      label: 'Dev',
      mixed: DateTime(2026, 12, 1),
    );
    b.runs.add(
      RunEntry(
        at: DateTime(2026, 12, 2),
        lines: const [
          RunLine(label: '120', eqCenti: 100, count: 2),
          RunLine(label: '4×5 sheet', eqCenti: 25, count: 4),
        ],
        equivCenti: defaults.equivalents({'120': 2, '4x5': 4}),
      ),
    );
    final round = Batch.tryFromJson(b.toJson())!;
    expect(formatRolls(round.usedCenti), '3.0');
  });

  test('numbers parse and format', () {
    expect(parseScaled('0.67', 2), 67);
    expect(parseScaled('0,2', 2), 20);
    expect(parseScaled('1.234', 2), isNull);
    expect(parseScaled('abc', 2), isNull);
    expect(parseMinSec('6:30'), 390);
    expect(parseMinSec('60:00'), 3600);
    expect(parseMinSec('6'), 360);
    expect(parseMinSec('6:75'), isNull);
    expect(formatScaled(1600, 2), '16');
    expect(formatScaled(750, 2), '7.5');
    expect(formatRolls(900), '9.0');
  });
}
