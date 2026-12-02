/// Per-game configuration. new_app.py fills in the name.
class AppConfig {
  static const String appName = 'Studio Game';

  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );
}
