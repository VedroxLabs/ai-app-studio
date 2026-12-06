import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_base/studio_base.dart';
import 'package:studio_base/testing.dart';

Future<List<LicenseEntry>> _materialIconsEntries() async {
  final entries = await LicenseRegistry.licenses.toList();
  return entries
      .where((e) => e.packages.contains(materialIconsLicensePackage))
      .toList();
}

String _text(LicenseEntry entry) =>
    entry.paragraphs.map((p) => p.text).join('\n');

void main() {
  // Runs first, in a fresh isolate: proves ads-free apps that only call
  // StudioBaseBootstrap.run() (no registerStudioLicenses() in main) are
  // covered.
  test(
    'StudioBaseBootstrap.run registers the Material Icons licence',
    () async {
      expect(await _materialIconsEntries(), isEmpty);
      await StudioBaseBootstrap(fakeStudioBaseServices()).run();
      final entries = await _materialIconsEntries();
      expect(entries, hasLength(1));
      final text = _text(entries.single);
      expect(text, contains('Material Icons font'));
      expect(text, contains('by Google'));
      expect(text, contains('Attribution 4.0 International'));
      expect(text, contains('creativecommons.org'));
    },
  );

  test('registerStudioLicenses is idempotent', () async {
    registerStudioLicenses();
    registerStudioLicenses();
    expect(await _materialIconsEntries(), hasLength(1));
  });

  test('bundled text is the exact SDK MaterialIcons_LICENSE.txt', () {
    final root = Platform.environment['FLUTTER_ROOT'];
    final file = File(
      '$root/bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt',
    );
    if (root == null || !file.existsSync()) {
      markTestSkipped('Flutter SDK licence file not found');
      return;
    }
    expect(materialIconsLicenseText, file.readAsStringSync());
  });
}
