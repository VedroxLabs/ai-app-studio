import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/cable_harp_game.dart';
import '../../game/engine/long_span.dart';
import '../../game/engine/melody.dart';
import '../../game/engine/scoring.dart';
import '../../game/engine/span.dart';
import '../../game/engine/tuning.dart';
import '../../theme/ch_palette.dart';
import '../ads/rewarded_offer.dart';
import '../common/pixel_widgets.dart';
import '../melody/melody_card.dart';

/// How a span (or Long Span run) ended; shown on the Melody card.
class SpanOutcome {
  const SpanOutcome({
    required this.span,
    required this.reached,
    required this.stars,
    required this.score,
    required this.newBest,
    required this.catches,
    required this.clean,
    required this.bestCombo,
    required this.falls,
    required this.melody,
    this.preview = false,
    this.metres = 0,
    this.seed = 0,
  });

  final Span span;
  final bool reached;
  final int stars;
  final int score;
  final bool newBest;
  final int catches;
  final int clean;
  final int bestCombo;
  final int falls;
  final Melody melody;

  /// Played through the Mode preview offer: nothing is recorded.
  final bool preview;
  final int metres;
  final int seed;
}

/// Screen 3: one span. No ad of any kind is built here. The whole field is
/// the touch area (hold = grab, release = let go); pause sits in the right
/// gutter, outside the field.
class PlayScreen extends StatefulWidget {
  const PlayScreen._({
    super.key,
    required this.ctx,
    required this.span,
    this.grower,
    this.preview = false,
  });

  factory PlayScreen.span({
    Key? key,
    required GameContext ctx,
    required int id,
    bool preview = false,
  }) => PlayScreen._(
    key: key,
    ctx: ctx,
    span: ctx.content.span(id),
    preview: preview,
  );

  factory PlayScreen.long({Key? key, required GameContext ctx, int? seed}) {
    final (span, grower) = ctx.content.longRules.create(
      seed ?? Random().nextInt(1 << 20),
    );
    return PlayScreen._(key: key, ctx: ctx, span: span, grower: grower);
  }

  final GameContext ctx;
  final Span span;
  final LongSpanGrower? grower;
  final bool preview;

  /// Right gutter for the pause button (dp).
  static const double gutter = 64;

  /// Logical pixels per field pixel: the largest whole number of physical
  /// pixels that fits beside the gutter, so the art stays crisp.
  static double fieldScale(Size available, double devicePixelRatio) {
    final w = max(0.0, available.width - 2 * gutter);
    final h = available.height;
    final px = min(
      w * devicePixelRatio / Tuning.fieldWidth,
      h * devicePixelRatio / Tuning.fieldHeight,
    ).floor();
    if (px >= 1) return px / devicePixelRatio;
    return min(w / Tuning.fieldWidth, h / Tuning.fieldHeight);
  }

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> with WidgetsBindingObserver {
  late final CableHarpGame game;
  bool _outOfLanyard = false;
  bool _pauseMenu = false;
  bool _leaving = false;
  int _pointers = 0;

  GameContext get ctx => widget.ctx;
  Span get span => widget.span;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = CableHarpGame(
      span: span,
      grower: widget.grower,
      beatOffset: ctx.store.beatOffsetMs / 1000,
      audio: ctx.audio,
      haptics: () => ctx.store.haptics,
      onFinished: _finish,
      onOutOfLanyard: _onOutOfLanyard,
    );
    ctx.audio.prepareMode(span.mode).catchError((Object _) {});
    ctx.services.analytics.logEvent('level_start', {
      'level': span.isLong ? 'long' : '${span.id}',
    });
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    ctx.services.ads.cancelRewarded();
    ctx.audio.stopMusic();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed && !game.sim.finished) _pause();
  }

  void _down() {
    if (game.halted) return;
    game.sim.press();
  }

  void _up() {
    if (game.halted) return;
    game.sim.releaseInput();
  }

  void _pause() {
    if (_pauseMenu || _outOfLanyard || _leaving) return;
    game.halted = true;
    game.sim.holding = false;
    _pointers = 0;
    ctx.audio.pauseMusic();
    setState(() => _pauseMenu = true);
  }

  void _resume() {
    ctx.tick();
    game.halted = false;
    ctx.audio.resumeMusic();
    setState(() => _pauseMenu = false);
  }

  void _onOutOfLanyard() {
    game.halted = true;
    ctx.audio.pauseMusic();
    if (!mounted) return;
    // One Safety Line per attempt; after that the span ends.
    if (game.sim.safetyUsed) {
      _finish();
    } else {
      setState(() => _outOfLanyard = true);
    }
  }

  Future<void> _safetyLine() async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.safetyOfferTitle,
      body: Strings.safetyOfferBody,
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    if (game.sim.continueWithSafetyLine()) {
      setState(() => _outOfLanyard = false);
      ctx.audio.resumeMusic();
      game.resumeAfterSafetyLine();
    }
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    game.halted = true;
    ctx.audio.stopMusic();
    final sim = game.sim;
    final reached = sim.reachedEnd;
    if (reached || span.isLong) ctx.adBreaks.spanCompleted();
    final score = spanScore(
      catches: sim.catches,
      clean: sim.clean,
      bestCombo: sim.bestCombo,
    );
    final melody = Melody(
      mode: span.mode,
      notes: List.of(sim.melody),
      name: Strings.melodyName(
        span.id,
        sim.melody.where((n) => !n.rest).length,
      ),
      spanId: span.id,
    );
    var stars = 0;
    var newBest = false;
    var total = score;
    if (span.isLong) {
      total = longSpanScore(metres: sim.metres, score: score);
      newBest = await ctx.store.recordLong(score: total, metres: sim.metres);
    } else {
      stars = starsFor(
        reached: reached,
        falls: sim.fallsTotal,
        clean: sim.clean,
        rated: sim.rated,
      );
      if (reached && !widget.preview) {
        newBest = await ctx.store.recordSpan(
          span.id,
          stars: stars,
          score: score,
          combo: sim.bestCombo,
        );
      }
    }
    if (melody.noteCount > 0) await ctx.store.setLastMelody(melody);
    ctx.services.analytics.logEvent('level_end', {
      'level': span.isLong ? 'long' : '${span.id}',
      'result': reached ? 'tower' : 'lanyard',
    });
    if (!mounted) return;
    final outcome = SpanOutcome(
      span: span,
      reached: reached,
      stars: stars,
      score: total,
      newBest: newBest,
      catches: sim.catches,
      clean: sim.clean,
      bestCombo: sim.bestCombo,
      falls: sim.fallsTotal,
      melody: melody,
      preview: widget.preview,
      metres: sim.metres,
      seed: widget.grower?.seed ?? 0,
    );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => MelodyCard(ctx: ctx, outcome: outcome),
      ),
    );
  }

  void _retry() {
    ctx.tick();
    _leaving = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => span.isLong
            ? PlayScreen.long(ctx: ctx)
            : PlayScreen.span(ctx: ctx, id: span.id, preview: widget.preview),
      ),
    );
  }

  void _quit() {
    ctx.tick();
    _leaving = true;
    Navigator.of(context).pop();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.enter) {
      if (e is KeyDownEvent) _down();
      if (e is KeyUpEvent) _up();
      return KeyEventResult.handled;
    }
    if (k == LogicalKeyboardKey.escape && e is KeyDownEvent) {
      _pause();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_pauseMenu) {
          _resume();
        } else {
          _pause();
        }
      },
      child: Scaffold(
        backgroundColor: ChPalette.letterbox,
        body: Focus(
          autofocus: true,
          onKeyEvent: _onKey,
          child: SafeArea(
            child: Stack(
              children: [
                LayoutBuilder(
                  builder: (c, box) {
                    final s = PlayScreen.fieldScale(
                      box.biggest,
                      MediaQuery.devicePixelRatioOf(c),
                    );
                    return Row(
                      children: [
                        const SizedBox(width: PlayScreen.gutter),
                        Expanded(
                          child: Center(
                            child: Listener(
                              key: const Key('play-field'),
                              behavior: HitTestBehavior.opaque,
                              onPointerDown: (_) {
                                _pointers++;
                                if (_pointers == 1) _down();
                              },
                              onPointerUp: (_) {
                                _pointers = max(0, _pointers - 1);
                                if (_pointers == 0) _up();
                              },
                              onPointerCancel: (_) {
                                _pointers = max(0, _pointers - 1);
                                if (_pointers == 0) _up();
                              },
                              child: SizedBox(
                                width: Tuning.fieldWidth * s,
                                height: Tuning.fieldHeight * s,
                                child: GameWidget(game: game),
                              ),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: PlayScreen.gutter,
                          child: Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: IconButton(
                                key: const Key('pause'),
                                tooltip: Strings.pause,
                                iconSize: 28,
                                constraints: const BoxConstraints(
                                  minWidth: 48,
                                  minHeight: 48,
                                ),
                                onPressed: _pause,
                                icon: const Icon(
                                  Icons.pause,
                                  color: ChPalette.cableSilver,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (_pauseMenu) _panel(_pausePanel()),
                if (_outOfLanyard) _panel(_lanyardPanel()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _panel(Widget child) => Positioned.fill(
    child: Stack(
      children: [
        const ModalBarrier(dismissible: false, color: Color(0xAA101A2E)),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Card(
                child: Padding(padding: const EdgeInsets.all(20), child: child),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _pausePanel() => Column(
    key: const Key('pause-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      const PixelText(Strings.paused, scale: 3),
      const SizedBox(height: 16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OutlinedButton(
            key: const Key('quit'),
            onPressed: _quit,
            child: const Text(Strings.quit),
          ),
          OutlinedButton(
            key: const Key('retry'),
            onPressed: _retry,
            child: const Text(Strings.retry),
          ),
          FilledButton(
            key: const Key('resume'),
            onPressed: _resume,
            child: const Text(Strings.resume),
          ),
        ],
      ),
    ],
  );

  Widget _lanyardPanel() => Column(
    key: const Key('lanyard-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      const PixelText(Strings.outOfLanyard, scale: 3),
      const SizedBox(height: 12),
      const Text(Strings.outOfLanyardBody, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OutlinedButton(
            key: const Key('end-span'),
            onPressed: () {
              setState(() => _outOfLanyard = false);
              _finish();
            },
            child: const Text(Strings.endSpan),
          ),
          FilledButton.icon(
            key: const Key('safety-line'),
            icon: const Icon(Icons.ondemand_video),
            onPressed: _safetyLine,
            label: const Text(Strings.safetyLine),
          ),
        ],
      ),
    ],
  );
}
