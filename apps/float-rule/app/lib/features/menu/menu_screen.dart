import 'package:material_ui/material_ui.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/logic/level_data.dart';
import '../../game/stitch_palette.dart';
import '../common/knit_widgets.dart';
import '../pack/pack_screen.dart';
import '../play/play_screen.dart';
import '../settings/settings_screen.dart';

/// Home: Play/Continue and the packs. No ads on this screen.
class MenuScreen extends StatelessWidget {
  const MenuScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final bottomInset = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: Strings.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(ctx: ctx)),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: ctx.store,
        builder: (context, _) {
          final store = ctx.store;
          final next = store.continueLevel(ctx.catalog);
          final fresh = store.totalStars == 0;
          return ListView(
            padding: EdgeInsets.fromLTRB(16, 8, 16, 24 + bottomInset),
            children: [
              KnitBand(
                rows: const ['#..#..', '.#.#.#', '..###.', '.#.#.#', '#..#..'],
                palette: ctx.palette,
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                key: const Key('play'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(56),
                ),
                icon: const Icon(Icons.play_arrow),
                label: Text(fresh ? Strings.play : Strings.continueAt(next.id)),
                onPressed: () => _play(context, next),
              ),
              const SizedBox(height: 24),
              Text(
                Strings.packs,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              for (final pack in ctx.catalog.packs)
                _PackCard(ctx: ctx, pack: pack),
            ],
          );
        },
      ),
    );
  }

  void _play(BuildContext context, LevelData level) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen(ctx: ctx, level: level),
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  const _PackCard({required this.ctx, required this.pack});

  final GameContext ctx;
  final PackInfo pack;

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    final open = store.isPackUnlocked(pack);
    final total = ctx.catalog.levelsIn(pack).length;
    return Card(
      key: Key('pack-${pack.id}'),
      child: ListTile(
        leading: Icon(
          open ? Icons.grid_on : Icons.lock_outline,
          color: open ? StitchPalette.indigo : null,
        ),
        title: Text(pack.name),
        subtitle: Text(
          open
              ? Strings.packProgress(
                  store.completedInPack(ctx.catalog, pack),
                  total,
                  store.starsInPack(ctx.catalog, pack),
                  ctx.catalog.maxStarsIn(pack),
                )
              : Strings.packLocked(pack.unlockStars),
        ),
        trailing: open ? const Icon(Icons.chevron_right) : null,
        enabled: open,
        onTap: open
            ? () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PackScreen(ctx: ctx, pack: pack),
                ),
              )
            : null,
      ),
    );
  }
}
