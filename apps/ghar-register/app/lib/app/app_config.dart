/// Per-app configuration. new_app.py fills in the name. Builders edit the rest.
class AppConfig {
  static const String appName = 'Ghar Register';

  /// Public URL of this app's privacy policy (see docs/tools-and-accounts.md #5).
  /// Until hosting exists this is a placeholder. compliance-gate blocks shipping
  /// while it still points at example.com.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );

  /// Studio rule and compliance GR-5: Ghar Register v1 has no interstitial.
  static const bool interstitials = false;
}
