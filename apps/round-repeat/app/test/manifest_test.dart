// AC6: the app adds no uses-permission (share sheet only, no storage).
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('main manifest declares no uses-permission', () {
    final xml = File('android/app/src/main/AndroidManifest.xml')
        .readAsStringSync();
    expect(xml, isNot(contains('uses-permission')));
  });

  test('no storage or camera APIs in app code', () {
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      final src = f.readAsStringSync();
      expect(src, isNot(contains('MediaStore')), reason: f.path);
      expect(src, isNot(contains('getExternalStorage')), reason: f.path);
      expect(src, isNot(contains('image_picker')), reason: f.path);
      expect(src, isNot(contains('google_mobile_ads')), reason: f.path);
    }
  });
}
