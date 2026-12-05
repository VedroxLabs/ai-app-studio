// AC13: palette hexes in ASSETS.md and the theme; no safelight red.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/app/theme.dart';
import 'package:mix_ledger/theme/ml_palette.dart';

void main() {
  test('ASSETS.md records the registered palette and no safelight red', () {
    final assets = File('../ASSETS.md').readAsStringSync();
    for (final hex in ['#E6ECEF', '#1D4E5F', '#F2A93B', '#8C4A3E']) {
      expect(assets, contains(hex));
    }
    expect(assets, contains('No safelight red'));
  });

  test('the theme uses the palette', () {
    final t = AppTheme.light();
    expect(t.scaffoldBackgroundColor, const Color(0xFFE6ECEF));
    expect(t.colorScheme.primary, const Color(0xFF1D4E5F));
    expect(t.colorScheme.secondary, const Color(0xFFF2A93B));
    expect(MlStatusChip.dump.background, const Color(0xFF8C4A3E));
  });

  test('no saturated red anywhere in the theme or app code', () {
    bool safelightRed(Color c) {
      final hsv = HSVColor.fromColor(c);
      final redHue = hsv.hue <= 15 || hsv.hue >= 345;
      return redHue && hsv.saturation > 0.6 && hsv.value > 0.6;
    }

    final s = AppTheme.light().colorScheme;
    for (final c in [
      s.primary,
      s.secondary,
      s.error,
      s.surface,
      s.tertiary,
      for (final chip in MlStatusChip.values) ...[
        chip.background,
        chip.foreground,
      ],
    ]) {
      expect(safelightRed(c), isFalse, reason: '$c');
    }
    final hex = RegExp(r'0x[Ff][Ff]([0-9A-Fa-f]{6})');
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      expect(src, isNot(contains('Colors.red')), reason: f.path);
      for (final m in hex.allMatches(src)) {
        final c = Color(int.parse('FF${m.group(1)}', radix: 16));
        expect(safelightRed(c), isFalse, reason: '${m.group(0)} in ${f.path}');
      }
    }
  });
}
