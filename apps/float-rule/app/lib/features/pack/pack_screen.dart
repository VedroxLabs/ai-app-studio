import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/logic/level_data.dart';
import '../../game/stitch_palette.dart';
import '../play/play_screen.dart';

/// Minimum clear space between a banner and any button (accidental-click
/// policy). A divider is drawn at its edge too.
const double bannerGap = 32;

/// Level grid for one pack. The only screen with a banner, and only after
/// level 3 is finished.
class PackScreen extends StatelessWidget {
  const PackScreen({super.key, required this.ctx, required this.pack});

  final GameContext ctx;
  final PackInfo pack;

  @override
  Widget build(BuildContext context) {
    final levels = ctx.catalog.levelsIn(pack);
    return Scaffold(
      appBar: AppBar(title: Text(pack.name)),
      body: ListenableBuilder(
        listenable: ctx.store,
        builder: (context, _) => GridView.builder(
          padding: const EdgeInsets.all(16),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 88,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.85,
          ),
          itemCount: levels.length,
          itemBuilder: (context, i) => _LevelTile(ctx: ctx, level: levels[i]),
        ),
      ),
      bottomNavigationBar: PackBanner(ctx: ctx),
    );
  }
}

class _LevelTile extends StatelessWidget {
  const _LevelTile({required this.ctx, required this.level});

  final GameContext ctx;
  final LevelData level;

  @override
  Widget build(BuildContext context) {
    final open = ctx.store.isLevelUnlocked(ctx.catalog, level);
    final stars = ctx.store.starsFor(level.id);
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      button: true,
      enabled: open,
      label: open
          ? Strings.level(level.id)
          : '${Strings.level(level.id)}, '
                '${Strings.locked}',
      excludeSemantics: true,
      child: Material(
        key: Key('level-${level.id}'),
        color: open ? scheme.surface : scheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: open
              ? () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => PlayScreen(ctx: ctx, level: level),
                  ),
                )
              : null,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                '${level.id}',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  color: open ? StitchPalette.indigo : scheme.outline,
                ),
              ),
              const SizedBox(height: 4),
              if (open)
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    for (var s = 1; s <= 3; s++)
                      Icon(
                        s <= stars ? Icons.star : Icons.star_border,
                        size: 16,
                        color: s <= stars ? StitchPalette.rust : scheme.outline,
                      ),
                  ],
                )
              else
                Icon(Icons.lock_outline, size: 18, color: scheme.outline),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bottom banner for the Pack screen: [bannerGap] plus a divider above the
/// ad, and the system nav-bar inset below it (edge-to-edge, targetSdk 36).
/// Shown only when ads are ready (consent) and level 3 is finished.
class PackBanner extends StatelessWidget {
  const PackBanner({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final ads = ctx.services.ads;
    return ListenableBuilder(
      listenable: Listenable.merge([ads.readiness, ctx.store]),
      builder: (context, _) {
        final allowed = ctx.store.adsAllowed;
        final show = allowed && ads.isReady;
        // The children never change, only their size: swapping the tree
        // around BannerSlot would recreate it and request another banner.
        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                key: const Key('banner-gap'),
                height: show ? bannerGap : 0,
              ),
              Divider(height: show ? 1 : 0, thickness: show ? 1 : 0),
              BannerSlot(
                ads: ads,
                enabled: allowed,
                session: ctx.services.session,
                inline: false,
              ),
            ],
          ),
        );
      },
    );
  }
}
