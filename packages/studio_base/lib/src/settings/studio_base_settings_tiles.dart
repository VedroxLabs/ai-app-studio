import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../base_services.dart';
import 'studio_settings_labels.dart';

/// Compliance tiles every app's Settings screen must include: privacy
/// policy, privacy options (only when [isPrivacyOptionsRequired] is given and
/// returns true), and open-source licences.
///
/// Ads-free apps use this directly. Ad-supported apps use
/// `StudioSettingsTiles` from `studio_core`, which wires the privacy options
/// tile to UMP.
class StudioBaseSettingsTiles extends StatefulWidget {
  const StudioBaseSettingsTiles({
    super.key,
    required this.services,
    required this.appName,
    this.appVersion,
    this.isPrivacyOptionsRequired,
    this.onPrivacyOptions,
    this.labels = StudioSettingsLabels.english,
  });

  final StudioBaseServices services;
  final String appName;
  final String? appVersion;

  /// Whether a "Privacy options" tile must be shown. Null: never shown.
  final Future<bool> Function()? isPrivacyOptionsRequired;

  /// Called when the "Privacy options" tile is tapped.
  final Future<void> Function()? onPrivacyOptions;

  /// Tile text. Defaults to [StudioSettingsLabels.english]. Pass
  /// [StudioSettingsLabels.hindi] or the app's own strings to localise.
  final StudioSettingsLabels labels;

  @override
  State<StudioBaseSettingsTiles> createState() =>
      _StudioBaseSettingsTilesState();
}

class _StudioBaseSettingsTilesState extends State<StudioBaseSettingsTiles> {
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    widget.isPrivacyOptionsRequired?.call().then((required) {
      if (mounted) setState(() => _privacyOptionsRequired = required);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        ListTile(
          leading: const Icon(Icons.privacy_tip_outlined),
          title: Text(widget.labels.privacyPolicy),
          // Opens the system browser. No permission and no network code in
          // the app itself.
          onTap: () => launchUrl(
            Uri.parse(widget.services.privacyPolicyUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
        if (_privacyOptionsRequired && widget.onPrivacyOptions != null)
          ListTile(
            leading: const Icon(Icons.tune),
            title: Text(widget.labels.privacyOptions),
            subtitle: Text(widget.labels.privacyOptionsSubtitle),
            onTap: widget.onPrivacyOptions,
          ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: Text(widget.labels.licences),
          onTap: () => showLicensePage(
            context: context,
            applicationName: widget.appName,
            applicationVersion: widget.appVersion,
          ),
        ),
      ],
    );
  }
}
