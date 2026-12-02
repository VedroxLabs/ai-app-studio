import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import '../bootstrap.dart';

/// Compliance tiles every app's Settings screen must include: privacy
/// policy, privacy options (when UMP requires it), and open-source licences.
class StudioSettingsTiles extends StatefulWidget {
  const StudioSettingsTiles({
    super.key,
    required this.services,
    required this.appName,
    this.appVersion,
  });

  final StudioServices services;
  final String appName;
  final String? appVersion;

  @override
  State<StudioSettingsTiles> createState() => _StudioSettingsTilesState();
}

class _StudioSettingsTilesState extends State<StudioSettingsTiles> {
  bool _privacyOptionsRequired = false;

  @override
  void initState() {
    super.initState();
    widget.services.consent.isPrivacyOptionsRequired().then((required) {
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
          title: const Text('Privacy policy'),
          onTap: () => launchUrl(
            Uri.parse(widget.services.privacyPolicyUrl),
            mode: LaunchMode.externalApplication,
          ),
        ),
        if (_privacyOptionsRequired)
          ListTile(
            leading: const Icon(Icons.tune),
            title: const Text('Privacy options'),
            subtitle: const Text('Change your ad consent choices'),
            // Applies the new choice to ads right away (consent withdrawal
            // stops ads for the rest of the session).
            onTap: StudioBootstrap(widget.services).showPrivacyOptions,
          ),
        ListTile(
          leading: const Icon(Icons.description_outlined),
          title: const Text('Open-source licences'),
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
