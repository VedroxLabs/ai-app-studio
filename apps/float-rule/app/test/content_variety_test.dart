import 'package:float_rule/game/logic/verifier.dart';
import 'package:float_rule/game/stitch_palette.dart';
import 'package:flutter_test/flutter_test.dart';

import '../tool/gen_levels.dart' as gen;
import '../tool/motifs.dart';
import 'helpers.dart';

void main() {
  test(
    'no two motif tiles are the same up to shift, mirror or colour swap',
    () {
      expect(gen.duplicateTiles(), isEmpty);
    },
  );

  test('tile names are unique', () {
    final names = tiles.map((t) => t.name).toList();
    expect(names.toSet().length, names.length);
  });

  test('sharedRows sees through shift and colour swap', () {
    const a = ['MCMMCM', 'CCMMCC', 'MMCMMC'];
    // b = a shifted by 2 and colour-swapped, one row changed.
    const b = ['MCMMMC', 'CCMMMM', 'MCCMCC'];
    expect(sharedRows(a, b), 2);
    expect(tooSimilar(a, b), isTrue);
    // A vertical offset counts too.
    expect(sharedRows(['MMCCMC', ...a], a), 3);
    // A horizontal mirror counts too.
    expect(sharedRows(a, [for (final r in a) r.split('').reversed.join()]), 3);
    expect(sharedRows(['MMCMCC'], ['CCMCMM']), 1);
    // Different widths never match.
    expect(sharedRows(a, ['MCMMCMM']), 0);
  });

  test('no shipped level shares more than half its rows with another', () {
    final catalog = loadCatalogFromDisk();
    final levels = catalog.levels;
    final pairs = <String>[];
    for (var i = 0; i < levels.length; i++) {
      for (var j = 0; j < i; j++) {
        if (tooSimilar(levels[i].solution, levels[j].solution)) {
          pairs.add('L${levels[i].id}~L${levels[j].id}');
        }
      }
    }
    expect(pairs, isEmpty);
  });

  test('colour-blind clue numbers are black, standard ones indigo', () {
    expect(StitchPalette.colourBlind.clueText, StitchPalette.black);
    expect(StitchPalette.standard.clueText, StitchPalette.indigo);
  });
}
