import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';

/// Settings: studio tiles (privacy policy, privacy options, licences) and
/// credits. No ads on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final StudioServices services;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        children: [
          StudioSettingsTiles(services: services, appName: AppConfig.appName),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text(Strings.credits),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text(Strings.credits),
                content: const SingleChildScrollView(
                  child: Text(Strings.creditsBody),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(Strings.close),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
