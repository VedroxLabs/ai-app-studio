import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../plan/plan_models.dart';
import '../storage/app_store.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({
    super.key,
    required this.services,
    required this.store,
  });

  final StudioServices services;
  final AppStore store;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        children: [
          // App-specific settings go above the compliance tiles.
          ListenableBuilder(
            listenable: store,
            builder: (context, _) => ListTile(
              leading: const Icon(Icons.translate),
              title: const Text(Strings.terminology),
              subtitle: const Text(Strings.terminologyHelp),
              isThreeLine: true,
              trailing: SegmentedButton<Terminology>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(
                    value: Terminology.us,
                    label: Text(Strings.terminologyUs),
                  ),
                  ButtonSegment(
                    value: Terminology.uk,
                    label: Text(Strings.terminologyUk),
                  ),
                ],
                selected: {store.terminology},
                onSelectionChanged: (s) => store.setTerminology(s.first),
              ),
            ),
          ),
          const Divider(),
          StudioSettingsTiles(services: services, appName: AppConfig.appName),
          ListTile(
            leading: const Icon(Icons.favorite_outline),
            title: const Text(Strings.credits),
            onTap: () => showDialog<void>(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text(Strings.credits),
                content: const Text(Strings.creditsBody),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text(Strings.ok),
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
