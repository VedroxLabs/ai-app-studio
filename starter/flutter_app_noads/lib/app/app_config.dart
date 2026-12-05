/// Per-app configuration. new_app.py fills in the name. Builders edit the rest.
class AppConfig {
  static const String appName = 'Studio App';

  /// Public URL of this app's privacy policy (see docs/tools-and-accounts.md #5).
  /// Required even for an app that collects nothing. Until hosting exists this
  /// is a placeholder. compliance-gate blocks shipping while it still points
  /// at example.com. Opened in the system browser, so the app itself needs no
  /// INTERNET permission.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );
}
