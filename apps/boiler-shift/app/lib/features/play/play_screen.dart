import 'dart:math';

import 'package:flame/game.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/boiler_shift_game.dart';
import '../../game/engine/room.dart';
import '../../game/engine/scoring.dart';
import '../../game/engine/shift_sim.dart';
import '../../game/engine/tuning.dart';
import '../../theme/bs_palette.dart';
import '../ads/rewarded_offer.dart';
import '../common/pixel_widgets.dart';
import '../results/results_screen.dart';
import 'controls_pad.dart';

/// Screen 3: one shift (or an Overtime run). No ad of any kind is built
/// here: the field sits between two control gutters, letterboxed in soot.
class PlayScreen extends StatefulWidget {
  const PlayScreen._({super.key, required this.ctx, required this.room});

  factory PlayScreen.shift({
    Key? key,
    required GameContext ctx,
    required int id,
  }) => PlayScreen._(key: key, ctx: ctx, room: ctx.content.shift(id));

  factory PlayScreen.overtime({Key? key, required GameContext ctx}) =>
      PlayScreen._(key: key, ctx: ctx, room: ctx.content.overtime);

  final GameContext ctx;
  final Room room;

  /// Control gutters (dp). Buttons are [ControlsPad.button] (>= 56 dp).
  static const double leftGutter = ControlsPad.button * 2 + 8 * 3;
  static const double rightGutter = ControlsPad.button + 12 * 2;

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
  late final BoilerShiftGame game;
  bool _burst = false;
  bool _pauseMenu = false;
  bool _leaving = false;

  GameContext get ctx => widget.ctx;
  Room get room => widget.room;
  ShiftSim get sim => game.sim;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    game = BoilerShiftGame(
      room: room,
      label: room.isOvertime
          ? Strings.overtimeLabel
          : Strings.shiftLabel(room.id),
      audio: ctx.audio,
      haptics: () => ctx.store.haptics,
      scanlines: ctx.store.scanlines,
      onBurst: _onBurst,
      onWhistle: _onWhistle,
    );
    ctx.services.analytics.logEvent('level_start', {
      'level': room.isOvertime ? 'overtime' : '${room.id}',
    });
    ctx.audio.startMusic();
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
    if (state != AppLifecycleState.resumed && !_burst && !sim.finished) {
      _pause();
    }
  }

  void _pause() {
    if (_pauseMenu || _burst || _leaving) return;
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

  void _onBurst(int gauge) {
    game.halted = true;
    sim.controls.clear();
    ctx.audio.pauseMusic();
    if (!mounted) return;
    // A spare gauge is offered once per attempt; after that the run ends.
    if (sim.spareUsed) {
      _finish();
    } else {
      setState(() => _burst = true);
    }
  }

  void _onWhistle() {
    game.halted = true;
    sim.controls.clear();
    _finish();
  }

  Future<void> _spare() async {
    final outcome = await runRewarded(
      context,
      ads: ctx.services.ads,
      title: Strings.spareOfferTitle,
      body: Strings.spareOfferBody,
    );
    if (!mounted || outcome != RewardedOutcome.granted) return;
    if (sim.continueWithSpare()) {
      setState(() => _burst = false);
      ctx.audio.resumeMusic();
      game.resumeAfterSpare();
    }
  }

  Future<void> _finish() async {
    if (_leaving) return;
    _leaving = true;
    ctx.audio.stopMusic();
    final reached = sim.reachedWhistle;
    if (reached || room.isOvertime) ctx.adBreaks.shiftCompleted();
    final ShiftOutcome outcome;
    if (room.isOvertime) {
      final score = overtimeScore(seconds: sim.time, bleeds: sim.bleeds);
      outcome = ShiftOutcome(
        room: room,
        reachedWhistle: false,
        peak: sim.peak,
        bleeds: sim.bleeds,
        seconds: sim.time,
        stars: 0,
        score: score,
        newBest: await ctx.store.recordOvertime(score),
        best: ctx.store.overtimeBest ?? score,
      );
    } else {
      final stars = starsFor(reachedWhistle: reached, peak: sim.peak);
      final score = reached
          ? shiftScore(bleeds: sim.bleeds, peak: sim.peak)
          : 0;
      final newBest = reached
          ? await ctx.store.recordShift(room.id, stars: stars, score: score)
          : false;
      outcome = ShiftOutcome(
        room: room,
        reachedWhistle: reached,
        peak: sim.peak,
        bleeds: sim.bleeds,
        seconds: sim.time,
        stars: stars,
        score: score,
        newBest: newBest,
        best: ctx.store.best(room.id),
      );
    }
    ctx.services.analytics.logEvent('level_end', {
      'level': room.isOvertime ? 'overtime' : '${room.id}',
      'result': reached ? 'whistle' : 'burst',
    });
    if (!mounted) return;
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
        builder: (_) => room.isOvertime
            ? PlayScreen.overtime(ctx: ctx)
            : PlayScreen.shift(ctx: ctx, id: room.id),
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
    } else if (k == LogicalKeyboardKey.space) {
      c.jump = down;
    } else if (k == LogicalKeyboardKey.keyX || k == LogicalKeyboardKey.enter) {
      c.crank = down;
    } else if (k == LogicalKeyboardKey.escape && down) {
      _pause();
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final controlsLive = !_burst && !_pauseMenu;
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
        backgroundColor: BsPalette.soot,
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
                if (_burst) _panel(_burstPanel()),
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
        const ModalBarrier(dismissible: false, color: Color(0xAA16161D)),
        Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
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
            child: const Text(Strings.quitShift),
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

  Widget _burstPanel() => Column(
    key: const Key('burst-panel'),
    mainAxisSize: MainAxisSize.min,
    children: [
      const PixelText(Strings.gaugeBurst, scale: 3, color: BsPalette.alarmRed),
      const SizedBox(height: 12),
      const Text(Strings.burstBody, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Wrap(
        alignment: WrapAlignment.center,
        spacing: 12,
        runSpacing: 12,
        children: [
          OutlinedButton(
            key: const Key('clock-out'),
            onPressed: () {
              setState(() => _burst = false);
              _finish();
            },
            child: const Text(Strings.clockOut),
          ),
          FilledButton.icon(
            key: const Key('spare-gauge'),
            icon: const Icon(Icons.ondemand_video),
            onPressed: _spare,
            label: const Text(Strings.spareGauge),
          ),
        ],
      ),
    ],
  );
}
