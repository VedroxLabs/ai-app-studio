import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.services});

  final StudioBaseServices services;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListView(
        children: [
          // App-specific settings go above the compliance tiles.
          StudioBaseSettingsTiles(
            services: services,
            appName: AppConfig.appName,
          ),
        ],
      ),
    );
  }
}
