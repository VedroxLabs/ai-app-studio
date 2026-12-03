import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../engine/gauge.dart';
import '../../strings.dart';
import '../storage/app_store.dart';

/// Settings. No ads on this screen.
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
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          padding: EdgeInsets.only(
            bottom: MediaQuery.paddingOf(context).bottom,
          ),
          children: [
            const ListTile(
              leading: Icon(Icons.straighten),
              title: Text(Strings.unitsTitle),
              subtitle: Text(Strings.unitsHelp),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(72, 0, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: SegmentedButton<LengthUnit>(
                  key: const Key('units'),
                  showSelectedIcon: false,
                  segments: const [
                    ButtonSegment(
                      value: LengthUnit.cm,
                      label: Text(Strings.cm),
                    ),
                    ButtonSegment(
                      value: LengthUnit.inches,
                      label: Text(Strings.inches),
                    ),
                  ],
                  selected: {store.unit},
                  onSelectionChanged: (s) => store.setUnit(s.first),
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
