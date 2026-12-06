import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/engine/room.dart';
import '../../game/engine/tuning.dart';
import '../../theme/bs_palette.dart';
import '../ads/rewarded_offer.dart';
import '../play/play_screen.dart';

/// Screen 2: 30 shifts with stars, best score and lock state. Tapping an
/// open shift shows its briefing with Start and the opt-in Shift preview.
class ShiftSelectScreen extends StatefulWidget {
  const ShiftSelectScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<ShiftSelectScreen> createState() => _ShiftSelectScreenState();
}

class _ShiftSelectScreenState extends State<ShiftSelectScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _start(int id) async {
    ctx.tick();
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => PlayScreen.shift(ctx: ctx, id: id),
      ),
    );
    if (mounted) setState(() {});
  }

  Future<void> _brief(int id) async {
    ctx.tick();
    final room = ctx.content.shift(id);
    final choice = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        key: const Key('briefing'),
        title: Text(Strings.shiftTitle(id)),
        content: Text(
          '${Strings.gaugesAndLength(room.gauges.length, room.seconds.round())}\n'
          '${_bestLine(id)}',
        ),
        actions: [
          TextButton.icon(
            key: const Key('preview'),
            icon: const Icon(Icons.ondemand_video),
            onPressed: () => Navigator.of(c).pop('preview'),
            label: const Text(Strings.shiftPreview),
          ),
          FilledButton(
            key: const Key('start'),
            onPressed: () => Navigator.of(c).pop('start'),
            child: const Text(Strings.startShift),
          ),
        ],
      ),
    );
    if (!mounted) return;
    if (choice == 'start') return _start(id);
    if (choice == 'preview') return _preview(id, room);
  }

  String _bestLine(int id) {
    final b = ctx.store.best(id);
    if (b == null) return Strings.noBest;
    return '${Strings.bestScore(b)}  ${'★' * ctx.store.stars(id)}';
  }

  Future<void> _preview(int id, Room room) async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.previewOfferTitle,
      body: Strings.previewOfferBody(id),
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    // Shown once, never stored.
    final order = [...room.gauges]
      ..sort((a, b) => a.secondsToBurst.compareTo(b.secondsToBurst));
    final start = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        key: const Key('preview-sheet'),
        title: const Text(Strings.previewTitle),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (n, g) in order.indexed)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Text(
                    Strings.previewLine(
                      n + 1,
                      _where(g),
                      g.rate,
                      g.start.round(),
                    ),
                  ),
                ),
            ],
          ),
        ),
        actions: [
          FilledButton(
            key: const Key('start'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.startShift),
          ),
        ],
      ),
    );
    if (start == true && mounted) await _start(id);
  }

  static String _where(GaugeSpec g) {
    final v = g.y < Tuning.rows / 3
        ? 'Top'
        : g.y < Tuning.rows * 2 / 3
        ? 'Middle'
        : 'Bottom';
    final h = g.x < Tuning.cols / 3
        ? 'left'
        : g.x < Tuning.cols * 2 / 3
        ? 'centre'
        : 'right';
    return '$v $h';
  }

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.shifts)),
      body: SafeArea(
        top: false,
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              sliver: SliverGrid(
                // Tiles grow with the system text size (Android allows
                // up to 200 %), so their three lines never overflow.
                gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 112,
                  mainAxisExtent:
                      16 + MediaQuery.textScalerOf(context).scale(64),
                  crossAxisSpacing: 8,
                  mainAxisSpacing: 8,
                ),
                delegate: SliverChildBuilderDelegate(childCount: 30, (c, i) {
                  final id = i + 1;
                  final open = store.unlocked(id);
                  final stars = store.stars(id);
                  final best = store.best(id);
                  return Material(
                    color: open ? BsPalette.iron : BsPalette.soot,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(6),
                      side: BorderSide(
                        color: open ? BsPalette.copperDark : BsPalette.iron,
                      ),
                    ),
                    child: InkWell(
                      key: Key('shift-$id'),
                      onTap: open ? () => _brief(id) : null,
                      child: Semantics(
                        button: true,
                        enabled: open,
                        label: open
                            ? '${Strings.shiftTitle(id)}, $stars of 3 stars'
                            : '${Strings.shiftTitle(id)}, ${Strings.locked}',
                        excludeSemantics: true,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Text(
                                '$id',
                                style: Theme.of(c).textTheme.titleMedium,
                              ),
                              if (open)
                                Text(
                                  '${'★' * stars}${'☆' * (3 - stars)}',
                                  style: const TextStyle(
                                    color: BsPalette.sparkYellow,
                                  ),
                                )
                              else
                                const Icon(
                                  Icons.lock,
                                  size: 16,
                                  color: BsPalette.slateLight,
                                ),
                              if (best != null)
                                Text(
                                  '$best',
                                  style: Theme.of(c).textTheme.bodySmall,
                                ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                }),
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
