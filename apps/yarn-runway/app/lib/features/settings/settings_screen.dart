import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../runway/runway.dart';
import '../storage/app_store.dart';
import '../units/units.dart';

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
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.settingsTitle)),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) => ListView(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
              child: Text(Strings.unitsTitle, style: text.titleSmall),
            ),
            ListTile(
              leading: const Icon(Icons.scale_outlined),
              title: const Text(Strings.weightLabel),
              trailing: SegmentedButton<WeightUnit>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: WeightUnit.grams, label: Text('g')),
                  ButtonSegment(value: WeightUnit.ounces, label: Text('oz')),
                ],
                selected: {store.weightUnit},
                onSelectionChanged: (s) => store.setWeightUnit(s.first),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.straighten),
              title: const Text(Strings.lengthLabel),
              trailing: SegmentedButton<LengthUnit>(
                showSelectedIcon: false,
                segments: const [
                  ButtonSegment(value: LengthUnit.cm, label: Text('cm')),
                  ButtonSegment(value: LengthUnit.inches, label: Text('in')),
                ],
                selected: {store.lengthUnit},
                onSelectionChanged: (s) => store.setLengthUnit(s.first),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.content_cut),
              title: const Text(Strings.bindOffTitle),
              subtitle: const Text(Strings.bindOffHelp),
              trailing: DropdownButton<double>(
                key: const Key('bind-off-rows'),
                value: store.bindOffRows,
                items: [
                  for (final r in bindOffChoices)
                    DropdownMenuItem(
                      value: r,
                      child: Text(Strings.bindOffChoice(trimNumber(r, 1))),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) store.setBindOffRows(v);
                },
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
