import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/content.dart';
import '../../game/engine/chase_sim.dart';
import '../../game/engine/daily.dart';
import '../../theme/ft_palette.dart';
import '../ads/rewarded_offer.dart';
import '../common/pixel_widgets.dart';
import '../play/play_screen.dart';
import 'ghost_replay.dart';

/// How a chase ended.
class ChaseOutcome {
  const ChaseOutcome({
    required this.sim,
    required this.caught,
    required this.seconds,
    required this.stars,
    required this.score,
    required this.riverLeftMetres,
    required this.newBest,
    this.daily,
    this.best,
    this.bestTime,
  });

  final ChaseSim sim;
  final DailyWind? daily;
  final bool caught;
  final double seconds;
  final int stars;
  final int score;
  final int riverLeftMetres;
  final bool newBest;
  final int? best;
  final double? bestTime;

  int get id => sim.chase.id;
  bool get isDaily => daily != null;
}

/// Screen 4: the Results card. Input is ignored for the first 600 ms. On
/// an escape the free gust-ghost replay plays; the Slow-mo ghost is an
/// opt-in rewarded extra. The banner sits below the buttons with 32 dp
/// clear space; an interstitial may follow on leaving (AdBreaks).
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.ctx, required this.outcome});

  static const Duration inputDelay = Duration(milliseconds: 600);

  final GameContext ctx;
  final ChaseOutcome outcome;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

enum _Exit { next, retry, menu }

class _ResultsScreenState extends State<ResultsScreen> {
  bool _ready = false;
  bool _leaving = false;
  bool _slow = false;
  int _replayRun = 0;
  Timer? _timer;

  GameContext get ctx => widget.ctx;
  ChaseOutcome get o => widget.outcome;

  @override
  void initState() {
    super.initState();
    _timer = Timer(ResultsScreen.inputDelay, () {
      if (mounted) setState(() => _ready = true);
    });
    if (o.caught) ctx.audio.play(Sfx.star);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _hasNext =>
      !o.isDaily && o.id < Content.chaseCount && ctx.store.unlocked(o.id + 1);

  Future<void> _leave(_Exit exit) async {
    if (!_ready || _leaving) return;
    _leaving = true;
    ctx.tick();
    await ctx.adBreaks.leavingResults();
    if (!mounted) return;
    final nav = Navigator.of(context);
    switch (exit) {
      case _Exit.menu:
        nav.pop();
      case _Exit.retry:
        nav.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => o.isDaily
                ? PlayScreen.daily(ctx: ctx)
                : PlayScreen.chase(ctx: ctx, id: o.id),
          ),
        );
      case _Exit.next:
        nav.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PlayScreen.chase(ctx: ctx, id: o.id + 1),
          ),
        );
    }
  }

  void _replay() {
    ctx.tick();
    setState(() {
      _slow = false;
      _replayRun++;
    });
  }

  Future<void> _slowGhost() async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.slowGhostOfferTitle,
      body: Strings.slowGhostOfferBody,
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    // Shown once, never stored.
    setState(() {
      _slow = true;
      _replayRun++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final String title;
    if (o.isDaily) {
      title = o.caught ? Strings.dailyCaught : Strings.dailyEscaped;
    } else {
      title = o.caught
          ? Strings.caughtTitle(o.id)
          : Strings.escapedResult(o.id);
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _leave(_Exit.menu);
      },
      child: Scaffold(
        body: SafeArea(
          child: IgnorePointer(
            key: const Key('results-input-gate'),
            ignoring: !_ready,
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24,
                  vertical: 16,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 640),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      PixelText(
                        title.toUpperCase(),
                        scale: 3,
                        color: o.caught
                            ? FtPalette.ticketPink
                            : FtPalette.skyTeal,
                      ),
                      const SizedBox(height: 12),
                      if (o.caught && !o.isDaily) ...[
                        StarRow(o.stars),
                        const SizedBox(height: 8),
                      ],
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 24,
                        runSpacing: 4,
                        children: [
                          if (o.caught) ...[
                            Text(
                              Strings.time(o.seconds),
                              style: text.titleMedium,
                            ),
                            Text(
                              Strings.riverLeft(o.riverLeftMetres),
                              style: text.titleMedium,
                            ),
                            if (!o.isDaily)
                              Text(
                                Strings.score(o.score),
                                style: text.titleMedium,
                              ),
                          ],
                          if (o.isDaily)
                            Text(
                              Strings.dailyBest(o.bestTime),
                              style: text.titleMedium,
                            )
                          else if (o.best != null)
                            Text(
                              Strings.best(o.best!),
                              style: text.titleMedium,
                            ),
                        ],
                      ),
                      if (o.newBest) ...[
                        const SizedBox(height: 4),
                        Text(
                          Strings.newBest,
                          style: text.titleSmall?.copyWith(
                            color: FtPalette.ticketPink,
                          ),
                        ),
                      ],
                      if (!o.caught) ...[
                        const SizedBox(height: 12),
                        Text(Strings.ghostTitle, style: text.titleSmall),
                        const SizedBox(height: 4),
                        GhostReplay(
                          key: ValueKey('ghost-$_replayRun'),
                          sim: o.sim,
                          slow: _slow,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          Strings.ghostMissed(o.sim.missedTells().length),
                          style: text.bodySmall,
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          alignment: WrapAlignment.center,
                          spacing: 12,
                          runSpacing: 12,
                          children: [
                            OutlinedButton.icon(
                              key: const Key('ghost-replay'),
                              icon: const Icon(Icons.replay),
                              onPressed: _replay,
                              label: const Text(Strings.replay),
                            ),
                            OutlinedButton.icon(
                              key: const Key('ghost-slow-offer'),
                              icon: const Icon(Icons.ondemand_video),
                              onPressed: _slowGhost,
                              label: const Text(Strings.slowGhost),
                            ),
                          ],
                        ),
                      ],
                      const SizedBox(height: 16),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 12,
                        runSpacing: 12,
                        children: [
                          OutlinedButton(
                            key: const Key('results-menu'),
                            onPressed: () => _leave(_Exit.menu),
                            child: const Text(Strings.menu),
                          ),
                          OutlinedButton(
                            key: const Key('results-retry'),
                            onPressed: () => _leave(_Exit.retry),
                            child: const Text(Strings.retry),
                          ),
                          if (_hasNext)
                            FilledButton(
                              key: const Key('results-next'),
                              onPressed: () => _leave(_Exit.next),
                              child: const Text(Strings.next),
                            ),
                        ],
                      ),
                      ContentBanner(
                        ads: ctx.services.ads,
                        session: ctx.services.session,
                        hideInFirstSession: true,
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
