import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../game/level.dart';
import '../play/play_screen.dart';
import '../settings/settings_screen.dart';

class MenuScreen extends StatefulWidget {
  const MenuScreen({super.key, required this.services});

  final StudioServices services;

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {
  late final Future<List<Level>> _levels;

  @override
  void initState() {
    super.initState();
    _levels = Level.loadAll(DefaultAssetBundle.of(context));
  }

  Future<void> _play(Level level) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen(level: level, services: widget.services),
      ),
    );
    // Between levels is the only place interstitials may appear.
    await widget.services.ads.maybeShowInterstitial(
      isFirstSession: widget.services.session.isFirstSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: 'Settings',
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(services: widget.services),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<Level>>(
        future: _levels,
        builder: (context, snapshot) {
          final levels = snapshot.data;
          if (levels == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            children: [
              for (final level in levels)
                ListTile(
                  leading: const Icon(Icons.play_arrow),
                  title: Text(level.name),
                  onTap: () => _play(level),
                ),
            ],
          );
        },
      ),
    );
  }
}
