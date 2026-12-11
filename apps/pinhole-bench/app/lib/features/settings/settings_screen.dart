import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';

/// Settings: studio tiles (privacy policy, privacy options, licences),
/// credits and "About the formulas". No ads on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final StudioServices services;

  void _show(BuildContext context, String title, String body) =>
      showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: SingleChildScrollView(child: Text(body)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text(Strings.close),
            ),
          ],
        ),
      );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        children: [
          StudioSettingsTiles(services: services, appName: AppConfig.appName),
          ListTile(
            leading: const Icon(Icons.functions),
            title: const Text(Strings.formulasTitle),
            onTap: () =>
                _show(context, Strings.formulasTitle, Strings.formulasBody),
          ),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text(Strings.credits),
            onTap: () => _show(context, Strings.credits, Strings.creditsBody),
          ),
        ],
      ),
    );
  }
}
