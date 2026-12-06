import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/content.dart';
import '../../game/engine/room.dart';
import '../../game/engine/scoring.dart';
import '../../theme/bs_palette.dart';
import '../common/pixel_widgets.dart';
import '../play/play_screen.dart';

/// How a shift or Overtime run ended.
class ShiftOutcome {
  const ShiftOutcome({
    required this.room,
    required this.reachedWhistle,
    required this.peak,
    required this.bleeds,
    required this.seconds,
    required this.stars,
    required this.score,
    required this.newBest,
    required this.best,
  });

  final Room room;
  final bool reachedWhistle;
  final double peak;
  final int bleeds;
  final double seconds;
  final int stars;
  final int score;
  final bool newBest;
  final int? best;
}

/// Screen 4: the Results card. Input is ignored for the first 600 ms (no
/// accidental taps from the last button press). The banner sits in the
/// content below the buttons with 32 dp clear space; an interstitial may
/// follow on leaving (AdBreaks).
class ResultsScreen extends StatefulWidget {
  const ResultsScreen({super.key, required this.ctx, required this.outcome});

  static const Duration inputDelay = Duration(milliseconds: 600);

  final GameContext ctx;
  final ShiftOutcome outcome;

  @override
  State<ResultsScreen> createState() => _ResultsScreenState();
}

enum _Exit { next, retry, menu }

class _ResultsScreenState extends State<ResultsScreen> {
  bool _ready = false;
  bool _leaving = false;
  Timer? _timer;

  GameContext get ctx => widget.ctx;
  ShiftOutcome get o => widget.outcome;

  @override
  void initState() {
    super.initState();
    _timer = Timer(ResultsScreen.inputDelay, () {
      if (mounted) setState(() => _ready = true);
    });
    if (o.stars > 0) ctx.audio.play(Sfx.star);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool get _hasNext =>
      !o.room.isOvertime &&
      o.room.id < Content.shiftCount &&
      ctx.store.unlocked(o.room.id + 1);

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
            builder: (_) => o.room.isOvertime
                ? PlayScreen.overtime(ctx: ctx)
                : PlayScreen.shift(ctx: ctx, id: o.room.id),
          ),
        );
      case _Exit.next:
        nav.pushReplacement(
          MaterialPageRoute<void>(
            builder: (_) => PlayScreen.shift(ctx: ctx, id: o.room.id + 1),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final String title;
    if (o.room.isOvertime) {
      title = Strings.overtimeOver;
    } else if (o.reachedWhistle) {
      title = Strings.shiftComplete(o.room.id);
    } else {
      title = Strings.shiftFailed(o.room.id);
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
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    PixelText(
                      title.toUpperCase(),
                      scale: 3,
                      color: o.reachedWhistle || o.room.isOvertime
                          ? BsPalette.copperLight
                          : BsPalette.alarmRed,
                    ),
                    const SizedBox(height: 12),
                    if (!o.room.isOvertime) ...[
                      StarRow(o.stars, size: 40),
                      const SizedBox(height: 8),
                    ],
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 24,
                      runSpacing: 4,
                      children: [
                        Text(Strings.bleeds(o.bleeds), style: text.titleMedium),
                        if (o.room.isOvertime)
                          Text(
                            Strings.survived(o.seconds.floor()),
                            style: text.titleMedium,
                          )
                        else
                          Text(
                            Strings.peak(peakPercent(o.peak)),
                            style: text.titleMedium,
                          ),
                        Text(Strings.score(o.score), style: text.titleMedium),
                        if (o.best != null)
                          Text(Strings.best(o.best!), style: text.titleMedium),
                      ],
                    ),
                    if (o.newBest && o.score > 0) ...[
                      const SizedBox(height: 4),
                      Text(
                        Strings.newBest,
                        style: text.titleSmall?.copyWith(
                          color: BsPalette.sparkYellow,
                        ),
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
    );
  }
}
