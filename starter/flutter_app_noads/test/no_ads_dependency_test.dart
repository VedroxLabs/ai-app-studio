import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

/// Ads-free apps must keep ads, consent and network SDKs out of the resolved
/// dependency graph: they merge INTERNET / ACCESS_NETWORK_STATE / AD_ID and
/// ad components into the manifest (host-folio compliance-prebuild HF-1/HF-2).
/// Adding studio_core (instead of studio_base) fails this test.
const forbidden = [
  'studio_core',
  'google_mobile_ads',
  'user_messaging_platform',
  'webview_flutter',
  'webview_flutter_android',
  'firebase_core',
  'firebase_analytics',
  'firebase_crashlytics',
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
        reason: '$name must not be in an ads-free app',
      );
    }
  });
}
