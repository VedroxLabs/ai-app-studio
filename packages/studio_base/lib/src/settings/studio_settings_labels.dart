/// Text for the shared compliance tiles ([StudioBaseSettingsTiles] and
/// `StudioSettingsTiles`). Apps that pass nothing get [english], which is the
/// text every app showed before labels existed.
///
/// Use a preset ([english], [hindi], or [forLanguageCode]) or build your own
/// from the app's strings file. Only the tile text changes. The licence page
/// itself is localised by Flutter's `MaterialLocalizations`, so an app that
/// wants it in Hindi also needs `flutter_localizations` in its `MaterialApp`.
class StudioSettingsLabels {
  const StudioSettingsLabels({
    required this.privacyPolicy,
    required this.privacyOptions,
    required this.privacyOptionsSubtitle,
    required this.licences,
  });

  /// English (default, unchanged from before).
  static const StudioSettingsLabels english = StudioSettingsLabels(
    privacyPolicy: 'Privacy policy',
    privacyOptions: 'Privacy options',
    privacyOptionsSubtitle: 'Change your ad consent choices',
    licences: 'Open-source licences',
  );

  /// Hindi (Devanagari).
  static const StudioSettingsLabels hindi = StudioSettingsLabels(
    privacyPolicy: 'गोपनीयता नीति',
    privacyOptions: 'गोपनीयता विकल्प',
    privacyOptionsSubtitle: 'विज्ञापन के लिए अपनी सहमति बदलें',
    licences: 'ओपन-सोर्स लाइसेंस',
  );

  /// Preset for a language code such as `Localizations.localeOf(context)
  /// .languageCode`. Unknown codes fall back to [english].
  static StudioSettingsLabels forLanguageCode(String languageCode) =>
      switch (languageCode.toLowerCase()) {
        'hi' => hindi,
        _ => english,
      };

  final String privacyPolicy;
  final String privacyOptions;
  final String privacyOptionsSubtitle;
  final String licences;
}
