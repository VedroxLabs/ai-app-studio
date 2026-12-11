import 'package:flutter/foundation.dart';

import '../features/edition/edition_code.dart';

/// Per-app configuration.
class AppConfig {
  static const String appName = 'Host Folio';
  static const String appVersion = '1.0.0';

  /// Public URL of this app's privacy policy (see docs/tools-and-accounts.md #5).
  /// Required even for an app that collects nothing. Until hosting exists this
  /// is a placeholder. compliance-gate blocks shipping while it still points
  /// at example.com. Opened in the system browser, so the app itself needs no
  /// INTERNET permission.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );

  /// Ed25519 public key for edition codes (public keys are not secret).
  /// Real key: Founder item F-19. Release app bundles fail to build without a
  /// real key (android/app/build.gradle.kts, tool/edition_test_keys.txt).
  static const String editionPublicKeyDefine = String.fromEnvironment(
    'EDITION_PUBLIC_KEY',
  );

  /// The key codes are verified against, or null when codes are not active
  /// in this build. Test keys never activate in a release build.
  static EditionPublicKey? editionKey({
    String define = editionPublicKeyDefine,
    bool releaseMode = kReleaseMode,
    Set<String> testFingerprints = testKeyFingerprints,
  }) {
    final key = EditionPublicKey.parse(define);
    if (key == null) return null;
    if (releaseMode &&
        (key.isTest || testFingerprints.contains(key.fingerprint))) {
      return null;
    }
    return key;
  }

  /// Fingerprints of listed test keys, mirrored from
  /// tool/edition_test_keys.txt (a test keeps the two in sync). A release
  /// build never activates these, whatever their prefix says.
  static const Set<String> testKeyFingerprints = {};
}
