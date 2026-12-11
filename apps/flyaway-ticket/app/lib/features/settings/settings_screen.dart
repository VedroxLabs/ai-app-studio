import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';

/// Screen 5: toggles, reset, the studio compliance tiles (privacy policy,
/// privacy options, licences), credits. No ads.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _toggle(Future<void> Function(bool) set, bool v) async {
    await set(v);
    if (mounted) setState(() {});
  }

  Future<void> _reset() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(Strings.resetConfirmTitle),
        content: const Text(Strings.resetConfirmBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text(Strings.cancel),
          ),
          FilledButton(
            key: const Key('confirm-reset'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.reset),
          ),
        ],
      ),
    );
    if (ok != true) return;
    await ctx.store.resetProgress();
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Strings.progressReset)));
    setState(() {});
  }

  void _credits() => showDialog<void>(
    context: context,
    builder: (c) => AlertDialog(
      key: const Key('credits'),
      title: const Text(Strings.credits),
      content: const SingleChildScrollView(child: Text(Strings.creditsBody)),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(c).pop(),
          child: const Text(Strings.close),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = ctx.store;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settings)),
      body: SafeArea(
        top: false,
        child: ListView(
          children: [
            SwitchListTile(
              key: const Key('set-music'),
              secondary: const Icon(Icons.music_note),
              title: const Text(Strings.music),
              value: s.music,
              onChanged: (v) {
                _toggle(s.setMusic, v);
                if (!v) ctx.audio.stopMusic();
              },
            ),
            SwitchListTile(
              key: const Key('set-sfx'),
              secondary: const Icon(Icons.volume_up),
              title: const Text(Strings.sfx),
              value: s.sfx,
              onChanged: (v) => _toggle(s.setSfx, v),
            ),
            SwitchListTile(
              key: const Key('set-haptics'),
              secondary: const Icon(Icons.vibration),
              title: const Text(Strings.haptics),
              value: s.haptics,
              onChanged: (v) => _toggle(s.setHaptics, v),
            ),
            SwitchListTile(
              key: const Key('set-particles'),
              secondary: const Icon(Icons.grain),
              title: const Text(Strings.reduceParticles),
              value: s.reduceParticles,
              onChanged: (v) => _toggle(s.setReduceParticles, v),
            ),
            ListTile(
              key: const Key('reset-progress'),
              leading: const Icon(Icons.restart_alt),
              title: const Text(Strings.resetProgress),
              onTap: _reset,
            ),
            const Divider(),
            StudioSettingsTiles(
              services: ctx.services,
              appName: AppConfig.appName,
            ),
            ListTile(
              key: const Key('credits-tile'),
              leading: const Icon(Icons.info_outline),
              title: const Text(Strings.credits),
              onTap: _credits,
            ),
          ],
        ),
      ),
    );
  }
}
