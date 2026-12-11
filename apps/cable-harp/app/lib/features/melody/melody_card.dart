import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/audio/melody_player.dart';
import '../../game/content.dart';
import '../../game/engine/span.dart';
import '../../theme/ch_palette.dart';
import '../common/pixel_widgets.dart';
import '../play/play_screen.dart';

/// Screen 4: the payoff. The run's melody as a 16-bar pixel score, replay,
/// Keep (max 20), Share WAV, stars, Next / Retry / Menu. Input is ignored
/// for the first 600 ms. No ad is shown on this card; the only interstitial
/// placement is on leaving it (AdBreaks).
class MelodyCard extends StatefulWidget {
  const MelodyCard({super.key, required this.ctx, required this.outcome});

  final GameContext ctx;
  final SpanOutcome outcome;

  static const Duration inputDelay = Duration(milliseconds: 600);

  @override
  State<MelodyCard> createState() => _MelodyCardState();
}

class _MelodyCardState extends State<MelodyCard> {
  late final MelodyPlayer _player = MelodyPlayer(ctx.audio);
  bool _armed = false;
  bool _kept = false;
  bool _shared = false;
  bool _leaving = false;
  Timer? _arm;

  GameContext get ctx => widget.ctx;
  SpanOutcome get o => widget.outcome;

  @override
  void initState() {
    super.initState();
    _arm = Timer(MelodyCard.inputDelay, () {
      if (mounted) setState(() => _armed = true);
    });
    if (o.reached && o.stars > 0) ctx.audio.play(Sfx.star);
    // The card plays the run's melody back once.
    if (o.melody.noteCount > 0) _player.play(o.melody, delay: 0.4);
  }

  @override
  void dispose() {
    _arm?.cancel();
    _player.dispose();
    super.dispose();
  }

  Future<void> _keep() async {
    if (_kept) return;
    if (ctx.store.melodiesFull) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.melodiesFull)));
      return;
    }
    final ok = await ctx.store.keepMelody(o.melody);
    if (!mounted || !ok) return;
    ctx.audio.play(Sfx.keep);
    setState(() => _kept = true);
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text(Strings.keptToast)));
  }

  Future<void> _share() async {
    _shared = true;
    ctx.audio.play(Sfx.share);
    final ok = await ctx.sharer.share(o.melody);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.shareFailed)));
    }
  }

  void _replay() {
    ctx.tick();
    _player.play(o.melody);
  }

  /// Leaves the card: the interstitial (if any is due) shows first.
  Future<void> _leave(Widget? next) async {
    if (_leaving) return;
    _leaving = true;
    _player.stop();
    ctx.tick();
    await ctx.adBreaks.leavingMelodyCard(sharedOnCard: _shared);
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (next == null) {
      nav.pop();
    } else {
      await nav.pushReplacement(MaterialPageRoute<void>(builder: (_) => next));
    }
  }

  int? get _nextSpan {
    final id = o.span.id;
    if (o.span.isLong || o.preview || !o.reached) return null;
    if (id >= Content.spanCount) return null;
    return id + 1;
  }

  String get _title {
    if (o.span.isLong) return Strings.longSpanEnded;
    if (!o.reached) return Strings.spanEnded;
    return Strings.spanComplete(o.span.id);
  }

  @override
  Widget build(BuildContext context) {
    final next = _nextSpan;
    final theme = Theme.of(context);
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop && _armed) _leave(null);
      },
      child: Scaffold(
        body: SafeArea(
          child: AbsorbPointer(
            absorbing: !_armed,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 12,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PixelText(
                        _title,
                        key: const Key('card-title'),
                        scale: 3,
                        color: ChPalette.lampWhite,
                      ),
                      const SizedBox(height: 6),
                      if (o.span.isLong)
                        Text(
                          '${Strings.metresLine(o.metres)} · '
                          '${Strings.scoreLine(o.score)}',
                          key: const Key('score'),
                        )
                      else ...[
                        if (o.reached)
                          StarRow(o.stars, key: const Key('stars')),
                        if (o.reached)
                          Text(
                            o.span.end == SpanEnd.anchorage
                                ? Strings.anchorageReached
                                : Strings.towerReached,
                            style: theme.textTheme.bodySmall,
                          ),
                        Text(
                          Strings.scoreLine(o.score),
                          key: const Key('score'),
                        ),
                      ],
                      if (o.newBest)
                        Text(
                          Strings.newBest,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: ChPalette.harnessLime,
                          ),
                        ),
                      Text(
                        Strings.statsLine(
                          o.catches,
                          o.clean,
                          o.bestCombo,
                          o.falls,
                        ),
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: ChPalette.greyLight,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 8),
                      ValueListenableBuilder<int>(
                        valueListenable: _player.current,
                        builder: (_, i, _) => MelodyScore(
                          key: const Key('melody-score'),
                          melody: o.melody,
                          highlight: i,
                          height: 72,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          OutlinedButton.icon(
                            key: const Key('replay'),
                            icon: const Icon(Icons.replay),
                            onPressed: o.melody.noteCount == 0 ? null : _replay,
                            label: const Text(Strings.replay),
                          ),
                          FilledButton.icon(
                            key: const Key('keep'),
                            icon: Icon(
                              _kept ? Icons.check : Icons.bookmark_add,
                            ),
                            onPressed: _kept || o.melody.noteCount == 0
                                ? null
                                : _keep,
                            label: Text(_kept ? Strings.kept : Strings.keep),
                          ),
                          OutlinedButton.icon(
                            key: const Key('share'),
                            icon: const Icon(Icons.share),
                            onPressed: o.melody.noteCount == 0 ? null : _share,
                            label: const Text(Strings.shareWav),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          OutlinedButton(
                            key: const Key('card-menu'),
                            onPressed: () => _leave(null),
                            child: const Text(Strings.menu),
                          ),
                          OutlinedButton(
                            key: const Key('card-retry'),
                            onPressed: () => _leave(
                              o.span.isLong
                                  ? PlayScreen.long(ctx: ctx)
                                  : PlayScreen.span(
                                      ctx: ctx,
                                      id: o.span.id,
                                      preview: o.preview,
                                    ),
                            ),
                            child: const Text(Strings.retry),
                          ),
                          if (next != null)
                            FilledButton(
                              key: const Key('card-next'),
                              onPressed: () =>
                                  _leave(PlayScreen.span(ctx: ctx, id: next)),
                              child: const Text(Strings.next),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
