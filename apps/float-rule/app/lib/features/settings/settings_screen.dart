import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';

/// Settings. No ads on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settings)),
      body: ListenableBuilder(
        listenable: ctx.store,
        builder: (context, _) => ListView(
          padding: EdgeInsets.only(bottom: 16 + bottomInset),
          children: [
            SwitchListTile(
              key: const Key('sound'),
              secondary: const Icon(Icons.volume_up_outlined),
              title: const Text(Strings.sound),
              subtitle: const Text(Strings.soundHelp),
              value: ctx.store.sound,
              onChanged: ctx.store.setSound,
            ),
            SwitchListTile(
              key: const Key('colour-blind'),
              secondary: const Icon(Icons.contrast),
              title: const Text(Strings.colourBlind),
              subtitle: const Text(Strings.colourBlindHelp),
              value: ctx.store.colourBlind,
              onChanged: ctx.store.setColourBlind,
            ),
            const Divider(),
            StudioSettingsTiles(
              services: ctx.services,
              appName: AppConfig.appName,
            ),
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
      ),
    );
  }
}
