import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';

/// Settings. No ads on this screen.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.ctx});

  final GameContext ctx;

  Future<void> _reset(BuildContext context) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(Strings.resetTitle),
        content: const Text(Strings.resetBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            key: const Key('reset-confirm'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.resetConfirm),
          ),
        ],
      ),
    );
    if (ok == true) await ctx.store.reset();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settings)),
      body: ListenableBuilder(
        listenable: ctx.store,
        builder: (context, _) => ListView(
          padding: EdgeInsets.only(bottom: 16 + bottom),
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
              key: const Key('haptics'),
              secondary: const Icon(Icons.vibration),
              title: const Text(Strings.haptics),
              subtitle: const Text(Strings.hapticsHelp),
              value: ctx.store.haptics,
              onChanged: ctx.store.setHaptics,
            ),
            ListTile(
              key: const Key('reset'),
              leading: const Icon(Icons.restart_alt),
              title: const Text(Strings.reset),
              subtitle: const Text(Strings.resetHelp),
              onTap: () => _reset(context),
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
                builder: (c) => AlertDialog(
                  title: const Text(Strings.credits),
                  content: const SingleChildScrollView(
                    child: Text(Strings.creditsBody),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.of(c).pop(),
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
