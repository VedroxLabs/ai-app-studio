import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Packages that must never enter studio_base's resolved graph: they merge
/// INTERNET / ACCESS_NETWORK_STATE / AD_ID or ad components into the app
/// manifest (host-folio compliance-prebuild HF-1, HF-2).
const forbidden = [
  'google_mobile_ads',
  'user_messaging_platform',
  'webview_flutter',
  'webview_flutter_android',
  'firebase_core',
  'firebase_analytics',
];

void main() {
  test('pubspec.lock has no ads, consent or network SDK', () {
    final lock = File('pubspec.lock');
    expect(lock.existsSync(), isTrue, reason: 'run flutter pub get first');
    final text = lock.readAsStringSync();
    for (final name in forbidden) {
      expect(
        RegExp('^  $name:', multiLine: true).hasMatch(text),
        isFalse,
        reason: '$name must not be a dependency of studio_base',
      );
    }
  });
}
