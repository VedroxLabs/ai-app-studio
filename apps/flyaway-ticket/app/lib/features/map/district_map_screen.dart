import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/content.dart';
import '../../game/engine/chase.dart';
import '../../game/engine/daily.dart';
import '../../theme/ft_palette.dart';
import '../play/play_screen.dart';

/// Screen 2: 5 districts x 6 chases with stars, best time and lock state,
/// plus Daily Wind once chase 6 is caught.
class DistrictMapScreen extends StatefulWidget {
  const DistrictMapScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<DistrictMapScreen> createState() => _DistrictMapScreenState();
}

class _DistrictMapScreenState extends State<DistrictMapScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _start(Widget screen) async {
    ctx.tick();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  Widget _tile(BuildContext c, int id) {
    final store = ctx.store;
    final open = store.unlocked(id);
    final stars = store.stars(id);
    final best = store.bestTime(id);
    return Material(
      color: open ? FtPalette.violetMid : FtPalette.ink,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(6),
        side: BorderSide(color: open ? FtPalette.plum : FtPalette.violetMid),
      ),
      child: InkWell(
        key: Key('chase-$id'),
        onTap: open ? () => _start(PlayScreen.chase(ctx: ctx, id: id)) : null,
        child: Semantics(
          button: true,
          enabled: open,
          label: open
              ? '${Strings.chaseTitle(id)}, $stars of 3 stars'
              : '${Strings.chaseTitle(id)}, ${Strings.locked}',
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$id', style: Theme.of(c).textTheme.titleMedium),
                if (open)
                  Text(
                    '${'★' * stars}${'☆' * (3 - stars)}',
                    style: const TextStyle(color: FtPalette.ticketPink),
                  )
                else
                  const Icon(Icons.lock, size: 16, color: FtPalette.stoneGrey),
                if (best != null)
                  Text(
                    '${best.toStringAsFixed(1)} s',
                    style: Theme.of(c).textTheme.bodySmall,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    final today = DailyWind.forDate(ctx.clock());
    final tileExtent = 16 + MediaQuery.textScalerOf(context).scale(64);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.districtMap)),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            for (final d in District.values) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                sliver: SliverToBoxAdapter(
                  child: Text(
                    Strings.districtTitle(d),
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                    maxCrossAxisExtent: 112,
                    mainAxisExtent: tileExtent,
                    crossAxisSpacing: 8,
                    mainAxisSpacing: 8,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    childCount: Content.perDistrict,
                    (c, i) => _tile(c, d.index * Content.perDistrict + i + 1),
                  ),
                ),
              ),
            ],
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                child: ListTile(
                  key: const Key('map-daily'),
                  leading: Icon(
                    store.dailyUnlocked ? Icons.air : Icons.lock,
                    color: FtPalette.skyTeal,
                  ),
                  title: Text(Strings.dailyTitle(today.district)),
                  subtitle: Text(
                    store.dailyUnlocked
                        ? Strings.dailyBest(store.dailyBest(today.date))
                        : Strings.dailyLocked,
                  ),
                  enabled: store.dailyUnlocked,
                  onTap: store.dailyUnlocked
                      ? () => _start(PlayScreen.daily(ctx: ctx))
                      : null,
                ),
              ),
            ),
            SliverToBoxAdapter(
              child: Center(
                child: ContentBanner(
                  ads: ctx.services.ads,
                  session: ctx.services.session,
                  hideInFirstSession: true,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
