import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/content.dart';
import '../../game/engine/modes.dart';
import '../../theme/ch_palette.dart';
import '../ads/rewarded_offer.dart';
import '../common/pixel_widgets.dart';
import '../play/play_screen.dart';

/// Screen 2: 30 spans in three sections (Pentatonic, Dorian, Mixolydian)
/// with stars, best combo and lock state, plus the Long Span. A locked
/// mode offers one opt-in Mode preview (rewarded) of its first span.
class BridgeMapScreen extends StatefulWidget {
  const BridgeMapScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<BridgeMapScreen> createState() => _BridgeMapScreenState();
}

class _BridgeMapScreenState extends State<BridgeMapScreen> {
  GameContext get ctx => widget.ctx;

  Future<void> _play(Widget screen) async {
    ctx.tick();
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  /// The first mode whose first span is still locked gets the preview.
  ScaleMode? get _previewMode {
    for (final m in ScaleMode.values) {
      if (!ctx.store.unlocked(Content.firstOf(m))) return m;
    }
    return null;
  }

  Future<void> _preview(ScaleMode m) async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.previewOfferTitle,
      body: Strings.previewOfferBody,
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    await _play(
      PlayScreen.span(ctx: ctx, id: Content.firstOf(m), preview: true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = ctx.store;
    final preview = _previewMode;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.mapTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            for (final m in ScaleMode.values) ...[
              Padding(
                padding: const EdgeInsets.only(top: 12, bottom: 8),
                child: Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    PixelText(m.label.toUpperCase(), scale: 2),
                    Text(
                      Strings.modeSection(m.label, m.bpm),
                      style: Theme.of(context).textTheme.bodySmall
                          ?.copyWith(color: ChPalette.greyLight),
                    ),
                    if (m == preview && m != ScaleMode.pentatonic)
                      TextButton.icon(
                        key: Key('preview-${m.code}'),
                        icon: const Icon(Icons.ondemand_video),
                        onPressed: () => _preview(m),
                        label: const Text(Strings.preview),
                      ),
                  ],
                ),
              ),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (var i = 0; i < Content.spansPerMode; i++)
                    _SpanTile(
                      id: Content.firstOf(m) + i,
                      stars: store.stars(Content.firstOf(m) + i),
                      combo: store.bestCombo(Content.firstOf(m) + i),
                      unlocked: store.unlocked(Content.firstOf(m) + i),
                      onTap: () => _play(
                        PlayScreen.span(ctx: ctx, id: Content.firstOf(m) + i),
                      ),
                    ),
                ],
              ),
            ],
            const SizedBox(height: 16),
            ListTile(
              key: const Key('map-long-span'),
              leading: Icon(
                store.longUnlocked ? Icons.all_inclusive : Icons.lock,
              ),
              title: const Text(Strings.longSpan),
              subtitle: Text(
                store.longUnlocked
                    ? '${store.longMetres ?? 0} m · best ${store.longBest ?? 0}'
                    : Strings.longSpanLocked,
              ),
              enabled: store.longUnlocked,
              onTap: store.longUnlocked
                  ? () => _play(PlayScreen.long(ctx: ctx))
                  : null,
            ),
            ContentBanner(
              ads: ctx.services.ads,
              session: ctx.services.session,
              hideInFirstSession: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _SpanTile extends StatelessWidget {
  const _SpanTile({
    required this.id,
    required this.stars,
    required this.combo,
    required this.unlocked,
    required this.onTap,
  });

  final int id;
  final int stars;
  final int? combo;
  final bool unlocked;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: unlocked
          ? 'Span $id, $stars stars'
          : 'Span $id, ${Strings.locked}',
      child: SizedBox(
        width: 96,
        height: 84,
        child: Material(
          color: unlocked ? ChPalette.navyMid : ChPalette.nightNavy,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(6),
            side: const BorderSide(color: ChPalette.fogBlue),
          ),
          child: InkWell(
            key: Key('span-$id'),
            onTap: unlocked ? onTap : null,
            child: ExcludeSemantics(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    '$id',
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: unlocked
                          ? ChPalette.lampWhite
                          : ChPalette.duskGrey,
                    ),
                  ),
                  const SizedBox(height: 2),
                  if (unlocked)
                    StarRow(stars, scale: 2)
                  else
                    const Icon(Icons.lock, size: 18, color: ChPalette.duskGrey),
                  if (unlocked && combo != null)
                    Text(
                      Strings.bestCombo(combo!),
                      style: Theme.of(context).textTheme.labelSmall
                          ?.copyWith(color: ChPalette.greyLight),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
