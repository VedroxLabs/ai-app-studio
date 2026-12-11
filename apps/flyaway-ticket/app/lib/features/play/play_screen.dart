import 'dart:async';
import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/engine/chase.dart';
import '../../game/engine/chase_sim.dart';
import '../../game/engine/daily.dart';
import '../../game/engine/tuning.dart';
import '../../game/flyaway_game.dart';
import '../../theme/ft_palette.dart';
import '../ads/rewarded_offer.dart';
import '../common/pixel_widgets.dart';
import '../results/results_screen.dart';
import 'controls_pad.dart';

/// Screen 3: one chase (or today's Daily Wind). No ad of any kind is built
/// here: the field sits between two control gutters, letterboxed in dusk
/// violet.
class PlayScreen extends StatefulWidget {
  const PlayScreen._({
    super.key,
    required this.ctx,
    required this.chase,
    this.daily,
  });

  factory PlayScreen.chase({
    Key? key,
    required GameContext ctx,
    required int id,
  }) => PlayScreen._(key: key, ctx: ctx, chase: ctx.content.chase(id));

  factory PlayScreen.daily({Key? key, required GameContext ctx}) {
    final today = ctx.clock();
    return PlayScreen._(
      key: key,
      ctx: ctx,
      chase: ctx.content.daily(today),
      daily: DailyWind.forDate(today),
    );
  }

  final GameContext ctx;
  final Chase chase;

  /// Set for a Daily Wind run.
  final DailyWind? daily;

  bool get isDaily => daily != null;

  static const double leftGutter = ControlsPad.gutter;
  static const double rightGutter = ControlsPad.gutter;

  /// Logical pixels per field pixel: the largest whole number of *physical*
  /// pixels that fits between the gutters, so the art stays crisp.
  static double fieldScale(Size available, double devicePixelRatio) {
    final w = max(0.0, available.width - leftGutter - rightGutter);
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
  late final FlyawayGame game;
  bool _escapePanel = false;
  bool _pauseMenu = false;
  bool _leaving = false;
  Timer? _introTimer;

  GameContext get ctx => widget.ctx;
  Chase get chase => widget.chase;
  ChaseSim get sim => game.sim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = FlyawayGame(
      chase: chase,
      label: widget.isDaily ? Strings.dailyLabel : Strings.chaseLabel(chase.id),
      hintText: Strings.hint,
      audio: ctx.audio,
      haptics: () => ctx.store.haptics,
      reduceParticles: ctx.store.reduceParticles,
      onEnd: _onEnd,
    );
    ctx.services.analytics.logEvent('level_start', {
      'level': widget.isDaily ? 'daily' : '${chase.id}',
    });
    ctx.audio.startMusic();
    // Hide Skip once the opening flip is over.
    _introTimer = Timer(
      Duration(milliseconds: (Tuning.introSeconds * 1000).round() + 100),
      () {
        if (mounted) setState(() {});
      },
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _introTimer?.cancel();
    ctx.services.ads.cancelRewarded();
    ctx.audio.stopMusic();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Background: halt the chase and pause the music.
    if (state != AppLifecycleState.resumed && !sim.finished) _pause();
    if (state != AppLifecycleState.resumed) ctx.audio.pauseMusic();
  }

  void _pause() {
    if (_pauseMenu || _escapePanel || _leaving) return;
    game.halted = true;
    sim.controls.clear();
    ctx.audio.pauseMusic();
    setState(() => _pauseMenu = true);
  }

  void _resume() {
    ctx.tick();
    game.halted = false;
    ctx.audio.resumeMusic();
    setState(() => _pauseMenu = false);
  }

  void _skip() {
    sim.skipIntro();
    setState(() {});
  }

  void _onEnd(ChaseSim s) {
    game.halted = true;
    sim.controls.clear();
    if (!mounted) return;
    if (s.caught) {
      _finish();
      return;
    }
    ctx.audio.pauseMusic();
    ctx.audio.play(Sfx.escape);
    // Second Wind is offered once per attempt; after that the run ends.
    if (s.canSecondWind) {
      setState(() => _escapePanel = true);
    } else {
      _finish();
    }
  }

  Future<void> _secondWind() async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.secondWindOfferTitle,
      body: Strings.secondWindOfferBody,
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    if (sim.secondWind()) {
      setState(() => _escapePanel = false);
      ctx.audio.resumeMusic();
      game.resumeAfterSecondWind();
    }
  }

  void _letItGo() {
    if (!_escapePanel) return;
    setState(() => _escapePanel = false);
    _finish();
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    ctx.audio.stopMusic();
    ctx.adBreaks.chaseCompleted();
    final caught = sim.caught;
    final seconds = sim.endTime;
    final stars = sim.stars;
    final score = sim.score;
    var newBest = false;
    int? best;
    double? bestTime;
    final daily = widget.daily;
    if (daily != null) {
      if (caught) newBest = await ctx.store.recordDaily(daily.date, seconds);
      bestTime = ctx.store.dailyBest(daily.date);
    } else {
      if (caught) {
        newBest = await ctx.store.recordCatch(
          chase.id,
          stars: stars,
          score: score,
          seconds: seconds,
        );
      }
      best = ctx.store.bestScore(chase.id);
      bestTime = ctx.store.bestTime(chase.id);
    }
    ctx.services.analytics.logEvent('level_end', {
      'level': widget.isDaily ? 'daily' : '${chase.id}',
      'result': caught ? 'caught' : 'escaped',
    });
    if (!mounted) return;
    final outcome = ChaseOutcome(
      sim: sim,
      daily: daily,
      caught: caught,
      seconds: seconds,
      stars: daily == null ? stars : 0,
      score: score,
      riverLeftMetres: sim.riverLeftMetres.round(),
      newBest: newBest,
      best: best,
      bestTime: bestTime,
    );
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => ResultsScreen(ctx: ctx, outcome: outcome),
      ),
    );
  }

  void _retry() {
    ctx.tick();
    _leaving = true;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => widget.isDaily
            ? PlayScreen.daily(ctx: ctx)
            : PlayScreen.chase(ctx: ctx, id: chase.id),
      ),
    );
  }

  void _quit() {
    ctx.tick();
    _leaving = true;
    Navigator.of(context).pop();
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    final down = e is! KeyUpEvent;
    final c = sim.controls;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft || k == LogicalKeyboardKey.keyA) {
      c.left = down;
    } else if (k == LogicalKeyboardKey.arrowRight ||
        k == LogicalKeyboardKey.keyD) {
      c.right = down;
    } else if (k == LogicalKeyboardKey.arrowUp ||
        k == LogicalKeyboardKey.keyW) {
      c.up = down;
    } else if (k == LogicalKeyboardKey.arrowDown ||
        k == LogicalKeyboardKey.keyS) {
      c.down = down;
    } else if (k == LogicalKeyboardKey.space || k == LogicalKeyboardKey.keyX) {
      c.lunge = down;
    } else if (k == LogicalKeyboardKey.escape && down) {
      _pause();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final controlsLive = !_escapePanel && !_pauseMenu;
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        if (_escapePanel) {
          // Back on the escape panel = "Let it go".
          _letItGo();
        } else if (_pauseMenu) {
          _resume();
        } else {
          _pause();
        }
      },
      child: Scaffold(
        backgroundColor: FtPalette.letterbox,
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
                        SizedBox(
                          width: PlayScreen.leftGutter,
                          child: ControlsPad.left(
                            controls: sim.controls,
                            enabled: controlsLive,
                            onSkip: sim.state == ChaseState.intro
                                ? _skip
                                : null,
                          ),
                        ),
                        Expanded(
                          child: Center(
                            child: SizedBox(
                              key: const Key('play-field'),
                              width: Tuning.fieldWidth * s,
                              height: Tuning.fieldHeight * s,
                              child: GameWidget(game: game),
                            ),
                          ),
                        ),
                        SizedBox(
                          width: PlayScreen.rightGutter,
                          child: ControlsPad.right(
                            controls: sim.controls,
                            enabled: controlsLive,
                            onPause: _pause,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                if (_pauseMenu) _panel(_pausePanel()),
                if (_escapePanel) _panel(_escapedPanel()),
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
        const ModalBarrier(dismissible: false, color: Color(0xAA170F21)),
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
            child: const Text(Strings.leaveChase),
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

  Widget _escapedPanel() => Column(
    key: const Key('escape-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      const PixelText(Strings.escapedTitle, scale: 3, color: FtPalette.skyTeal),
      const SizedBox(height: 12),
      const Text(Strings.escapedBody, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OutlinedButton(
            key: const Key('let-it-go'),
            onPressed: _letItGo,
            child: const Text(Strings.letItGo),
          ),
          FilledButton.icon(
            key: const Key('second-wind'),
            icon: const Icon(Icons.ondemand_video),
            onPressed: _secondWind,
            label: const Text(Strings.secondWind),
          ),
        ],
      ),
    ],
  );
}
