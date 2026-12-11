/// Per-app configuration.
class AppConfig {
  /// The app name lives only here (and in the Android label), so a rename
  /// after the legal screen is cheap.
  static const String appName = 'Soup Count';

  /// Public URL of this app's privacy policy (see docs/tools-and-accounts.md #5).
  /// Until hosting exists this is a placeholder. compliance-gate blocks shipping
  /// while it still points at example.com.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );

  /// Local hour of the optional dump reminder (spec: 09:00, inexact).
  static const int reminderHour = 9;

  /// Dump reminders need `POST_NOTIFICATIONS` and `RECEIVE_BOOT_COMPLETED`.
  /// The builder rules allow no permission beyond `INTERNET` and
  /// `ACCESS_NETWORK_STATE` without a compliance pre-approval file, and none
  /// exists yet (see handoffs/04-flutter-builder-to-compliance-gate.md).
  /// Until it does, production runs without a reminder scheduler and the
  /// editor hides the reminder switch. The reminder logic itself is built and
  /// tested against a fake scheduler.
  static const bool dumpRemindersEnabled = false;
}
