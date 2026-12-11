import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../bootstrap.dart';

/// Compliance tiles every ad-supported app's Settings screen must include:
/// privacy policy, privacy options (when UMP requires it), and open-source
/// licences. Ads-free apps use [StudioBaseSettingsTiles] from `studio_base`.
class StudioSettingsTiles extends StatelessWidget {
  const StudioSettingsTiles({
    super.key,
    required this.services,
    required this.appName,
    this.appVersion,
    this.labels = StudioSettingsLabels.english,
  });

  final StudioServices services;
  final String appName;
  final String? appVersion;

  /// Tile text. Defaults to [StudioSettingsLabels.english]. Pass
  /// [StudioSettingsLabels.hindi] or the app's own strings to localise.
  final StudioSettingsLabels labels;

  @override
  Widget build(BuildContext context) {
    return StudioBaseSettingsTiles(
      services: services,
      appName: appName,
      appVersion: appVersion,
      labels: labels,
      isPrivacyOptionsRequired: services.consent.isPrivacyOptionsRequired,
      // Applies the new choice to ads right away (consent withdrawal stops
      // ads for the rest of the session).
      onPrivacyOptions: StudioBootstrap(services).showPrivacyOptions,
    );
  }
}
