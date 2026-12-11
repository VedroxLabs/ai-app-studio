import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';

/// A band of [width] sts with one contrast stitch per row.
Band testBand(int width, {int rows = 3, String? name, bool filler = false}) =>
    Band(
      id: 'b$width-${name ?? ''}',
      name: name ?? '$width-st band',
      width: width,
      rows: rows,
      cells: [
        for (var y = 0; y < rows; y++)
          for (var x = 0; x < width; x++) x == y % width ? 1 : 0,
      ],
      filler: filler,
    );

Design testDesign(
  List<int> widths, {
  int target = 160,
  int? chosen,
  double sts = 22,
  double rows = 28,
  String name = 'Test design',
  int bandRows = 3,
}) => Design(
  id: 'd-${widths.join('-')}-$target',
  name: name,
  bands: [
    for (var i = 0; i < widths.length; i++)
      testBand(widths[i], rows: bandRows, name: 'Band ${i + 1}'),
  ],
  targetSts: target,
  chosenCount: chosen,
  stsPer10: sts,
  rowsPer10: rows,
);
