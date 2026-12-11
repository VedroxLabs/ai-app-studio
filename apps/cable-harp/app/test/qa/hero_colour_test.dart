// AC 1 [C1]: Halvard's sheet is oatmeal-dominant; green/lime hues stay
// under 15 % of opaque pixels and the most common colour is not green.
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';

bool isGreen(int r, int g, int b) {
  final mx = [r, g, b].reduce((a, c) => a > c ? a : c);
  final mn = [r, g, b].reduce((a, c) => a < c ? a : c);
  if (mx == 0 || (mx - mn) / mx < 0.25) return false; // grey-ish
  final d = (mx - mn).toDouble();
  double h;
  if (mx == r) {
    h = 60 * (((g - b) / d) % 6);
  } else if (mx == g) {
    h = 60 * ((b - r) / d + 2);
  } else {
    h = 60 * ((r - g) / d + 4);
  }
  if (h < 0) h += 360;
  return h >= 65 && h <= 170;
}

void main() {
  testWidgets('hero sheet colour rule', (tester) async {
    final counts = <int, int>{};
    var opaque = 0;
    var green = 0;
    await tester.runAsync(() async {
      final bytes = File('assets/images/halvard.png').readAsBytesSync();
      final codec = await ui.instantiateImageCodec(bytes);
      final img = (await codec.getNextFrame()).image;
      final data = (await img.toByteData(format: ui.ImageByteFormat.rawRgba))!;
      for (var i = 0; i < data.lengthInBytes; i += 4) {
        final a = data.getUint8(i + 3);
        if (a < 128) continue;
        final r = data.getUint8(i),
            g = data.getUint8(i + 1),
            b = data.getUint8(i + 2);
        opaque++;
        if (isGreen(r, g, b)) green++;
        final key = (r << 16) | (g << 8) | b;
        counts[key] = (counts[key] ?? 0) + 1;
      }
    });
    expect(opaque, greaterThan(1000));
    expect(green / opaque, lessThan(0.15), reason: '$green of $opaque green');
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    int r(int k) => (k >> 16) & 255;
    int g(int k) => (k >> 8) & 255;
    int b(int k) => k & 255;
    final top = sorted.first.key;
    expect(isGreen(r(top), g(top), b(top)), isFalse);
    // Skipping the ink outline, oatmeal #CDB98F is the dominant fill.
    final fill = sorted.firstWhere((e) => e.key != 0x07090F).key;
    expect(fill, 0xCDB98F);
    // Lime is present (harness straps) but only there in small amounts.
    expect(counts[0xA8D13B], isNotNull);
  });
}
