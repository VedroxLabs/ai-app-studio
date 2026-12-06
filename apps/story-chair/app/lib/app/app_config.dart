/// Per-app configuration for Baithak Voice (`story-chair`).
class AppConfig {
  /// Title and launcher label [U1]. "Story" never appears in the title.
  static const String appName = 'Baithak Voice';

  /// Public URL of this app's privacy policy (see docs/tools-and-accounts.md #5).
  /// Until hosting exists this is a placeholder. compliance-gate blocks shipping
  /// while it still points at example.com.
  static const String privacyPolicyUrl = String.fromEnvironment(
    'PRIVACY_POLICY_URL',
    defaultValue: 'https://example.com/privacy',
  );

  /// Hard cap per clip [SC-3].
  static const Duration maxClip = Duration(minutes: 15);

  /// A countdown appears only in the final stretch of the cap [SC-3].
  static const Duration countdownFrom = Duration(seconds: 60);

  /// Recording format: AAC-LC in .m4a, mono, about 64 kbps.
  static const int bitRate = 64000;
  static const int sampleRate = 44100;

  /// Minimum question quota per language [U4].
  static const int minQuestionsPerLanguage = 300;
}
