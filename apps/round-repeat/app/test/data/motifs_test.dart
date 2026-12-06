import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/data/motifs.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/strings.dart';

void main() {
  test('AC8: at least 30 motifs, all defined in code', () {
    expect(motifLibrary.length, greaterThanOrEqualTo(30));
  });

  test('every motif is 4–24 sts wide and within the band limits', () {
    for (final m in motifLibrary) {
      expect(m.width, inInclusiveRange(minMotifWidth, maxMotifWidth));
      expect(m.rows, inInclusiveRange(minBandRows, maxBandRows));
      expect(m.cells.length, m.width * m.rows);
      expect(m.cells.every((c) => c >= 0 && c <= 2), isTrue);
      expect(m.cells.any((c) => c != 0), isTrue, reason: m.id);
      expect(m.cells.any((c) => c == 0), isTrue, reason: m.id);
    }
  });

  test('ids and names are unique, and every name is in strings.dart', () {
    final ids = {for (final m in motifLibrary) m.id};
    expect(ids.length, motifLibrary.length);
    final names = {
      for (final m in motifLibrary) Strings.motifName(m.family.name, m.width),
    };
    expect(names.length, motifLibrary.length);
    for (final f in MotifFamily.values) {
      expect(Strings.motifFamilies.containsKey(f.name), isTrue);
    }
  });

  test('grouped by width for the filter chips', () {
    expect(motifWidths.first, 4);
    expect(motifWidths.last, 24);
    expect(motifWidths.length, greaterThanOrEqualTo(10));
  });

  test('every motif is listed in ASSETS.md', () {
    // Asserted against the repo file so new motifs cannot skip the table.
    final assets = File('../ASSETS.md').readAsStringSync();
    for (final m in motifLibrary) {
      expect(assets, contains('motif `${m.id}`'), reason: m.id);
    }
  });
}
