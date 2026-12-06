import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../theme/gr_palette.dart';
import '../register/presets.dart';
import '../vendors/vendor_form_screen.dart';

/// Screen 2: add vendors from the 12 preset tiles. First run ends with
/// "Done", which opens Aaj. Later it is reached from the Vendors list.
class AddVendorsScreen extends StatelessWidget {
  const AddVendorsScreen({super.key, this.firstRun = false});

  final bool firstRun;

  @override
  Widget build(BuildContext context) {
    final deps = AppScope.of(context);
    final reg = deps.register;
    final s = context.s;
    final hindi = context.isHindi;
    final vendors = reg.vendors;
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: !firstRun,
        title: Text(s.addVendorsTitle),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                      child: Text(s.addVendorsHint),
                    ),
                  ),
                  SliverPadding(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    sliver: SliverGrid(
                      gridDelegate:
                          const SliverGridDelegateWithMaxCrossAxisExtent(
                            maxCrossAxisExtent: 180,
                            mainAxisExtent: 120,
                            crossAxisSpacing: 8,
                            mainAxisSpacing: 8,
                          ),
                      delegate: SliverChildBuilderDelegate(
                        (context, i) =>
                            _PresetTile(preset: reg.presets[i], hindi: hindi),
                        childCount: reg.presets.length,
                      ),
                    ),
                  ),
                  if (vendors.isNotEmpty)
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 20, 16, 8),
                        child: Text(
                          s.addedVendors(vendors.length),
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ),
                  SliverList.list(
                    children: [
                      for (final v in vendors)
                        ListTile(
                          leading: const Icon(
                            Icons.check,
                            color: GrPalette.tickGreen,
                          ),
                          title: Text(v.name),
                        ),
                    ],
                  ),
                  const SliverToBoxAdapter(child: SizedBox(height: 16)),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: FilledButton(
                key: const Key('vendors-done'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                onPressed: vendors.isEmpty
                    ? null
                    : () {
                        if (firstRun) {
                          reg.updateSettings(
                            reg.settings.copyWith(setupDone: true),
                          );
                        } else {
                          Navigator.of(context).pop();
                        }
                      },
                child: Text(vendors.isEmpty ? s.addOneVendor : s.done),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({required this.preset, required this.hindi});

  final ServicePreset preset;
  final bool hindi;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: GrPalette.paper,
      shape: const RoundedRectangleBorder(
        side: BorderSide(color: GrPalette.ruleLine),
        borderRadius: BorderRadius.all(Radius.circular(12)),
      ),
      child: InkWell(
        key: Key('preset-${preset.key}'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) => VendorFormScreen(preset: preset),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.all(8),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                preset.glyph,
                width: 40,
                height: 40,
                color: GrPalette.inkBlue,
              ),
              const SizedBox(height: 6),
              Flexible(
                child: Text(
                  preset.name(hindi),
                  textAlign: TextAlign.center,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
