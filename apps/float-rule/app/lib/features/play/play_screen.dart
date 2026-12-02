import 'dart:async';

import 'package:flame/game.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/float_rule_game.dart';
import '../../game/logic/level_data.dart';
import '../../game/stitch_palette.dart';
import '../ads/rewarded_hint.dart';
import 'complete_panel.dart';
import 'tutorial_overlay.dart';

/// Hosts one level. No banner and no interstitial here: the only ad on
/// this screen is the opt-in rewarded hint, and only after level 3.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.ctx, required this.level});

  final GameContext ctx;
  final LevelData level;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late final FloatRuleGame _game;
  String? _overlay;
  bool _complete = false;
  int _stars = 0;

  GameContext get ctx => widget.ctx;
  LevelData get level => widget.level;

  @override
  void initState() {
    super.initState();
    ctx.services.analytics.logEvent('level_start', {'level': level.id});
    _game = FloatRuleGame(
      level: level,
      palette: ctx.palette,
      savedWork: ctx.store.savedWork,
      onStitch: _onStitch,
      onSolved: _onSolved,
      onRevealed: () {
        if (mounted) setState(() => _complete = true);
      },
    );
    if (level.tutorial != null && !ctx.store.isCompleted(level.id)) {
      _overlay = level.tutorial;
    }
  }

  void _onStitch() {
    if (ctx.store.sound) {
      // Built-in system click: no sound asset. Never let it throw.
      unawaited(
        SystemSound.play(SystemSoundType.click).catchError((Object _) {}),
      );
    }
    if (!_game.puzzle.solved) ctx.store.saveWork(_game.puzzle.encode());
  }

  void _onSolved() {
    _stars = _game.puzzle.stars;
    ctx.store.recordResult(level.id, _stars);
    ctx.adBreaks.levelCompleted();
    ctx.services.analytics.logEvent('level_end', {
      'level': level.id,
      'stars': _stars,
    });
  }

  /// True while an opt-in rewarded request is loading or showing. Hint is
  /// disabled meanwhile, so no second sheet or request can start.
  final ValueNotifier<bool> _adLoading = ValueNotifier<bool>(false);

  @override
  void dispose() {
    _adLoading.dispose();
    super.dispose();
  }

  Future<void> _hint() async {
    if (_game.puzzle.solved || _adLoading.value) return;
    if (ctx.store.hints > 0) {
      if (_game.useHint()) ctx.store.useHint();
      return;
    }
    final offer = ctx.adBreaks.canOfferRewardedHint;
    final watch = await showModalBottomSheet<bool>(
      context: context,
      showDragHandle: true,
      // Lets the sheet grow past the default 9/16 cap; the content scrolls
      // if it still does not fit (small phones, 1.3x text, nav bar).
      isScrollControlled: true,
      builder: (context) {
        final insets = MediaQuery.paddingOf(context);
        return SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            24 + insets.left,
            0,
            24 + insets.right,
            24 + insets.bottom,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                Strings.outOfHints,
                style: Theme.of(context).textTheme.titleLarge,
              ),
              const SizedBox(height: 8),
              Text(offer ? Strings.hintAdOffer : Strings.hintsLater),
              const SizedBox(height: 24),
              // Buttons stack instead of overflowing when space is tight.
              OverflowBar(
                alignment: MainAxisAlignment.end,
                overflowAlignment: OverflowBarAlignment.end,
                spacing: 8,
                overflowSpacing: 8,
                children: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    child: Text(offer ? Strings.notNow : Strings.close),
                  ),
                  if (offer)
                    FilledButton.icon(
                      key: const Key('watch-ad'),
                      icon: const Icon(Icons.ondemand_video),
                      onPressed: () => Navigator.of(context).pop(true),
                      label: const Text(Strings.watchAd),
                    ),
                ],
              ),
            ],
          ),
        );
      },
    );
    if (watch != true || !mounted || _adLoading.value) return;
    final messenger = ScaffoldMessenger.of(context);
    _adLoading.value = true;
    RewardedResult outcome;
    try {
      outcome = await requestRewarded(
        ctx.services.ads,
        onReward: ctx.store.addHint,
      );
    } finally {
      // Cleared on every result (rewarded, not rewarded, unavailable).
      // After dispose the notifier is gone and the result is dropped.
      if (mounted) _adLoading.value = false;
    }
    if (!mounted) return;
    if (outcome == RewardedResult.unavailable) {
      // Floats above the Undo/Hint bar so it never covers the buttons.
      messenger.showSnackBar(
        const SnackBar(
          content: Text(Strings.noAdAvailable),
          behavior: SnackBarBehavior.floating,
          margin: EdgeInsets.fromLTRB(16, 0, 16, 88),
        ),
      );
    }
  }

  Future<void> _next() async {
    // Natural break: the only interstitial placement in the game.
    await ctx.adBreaks.beforeNextLevel();
    if (!mounted) return;
    final next = ctx.catalog.byId(level.id + 1);
    final navigator = Navigator.of(context);
    if (next != null && ctx.store.isLevelUnlocked(ctx.catalog, next)) {
      navigator.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => PlayScreen(ctx: ctx, level: next),
        ),
      );
    } else {
      navigator.pop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final overlay = _overlay;
    return Scaffold(
      appBar: AppBar(
        title: Text(Strings.level(level.id)),
        actions: [
          IconButton(
            key: const Key('rules'),
            tooltip: Strings.rules,
            icon: const Icon(Icons.help_outline),
            onPressed: () =>
                setState(() => _overlay = level.tutorial ?? 'rules'),
          ),
          ValueListenableBuilder<int>(
            valueListenable: _game.changes,
            builder: (context, _, _) => IconButton(
              key: const Key('restart'),
              tooltip: Strings.restart,
              icon: const Icon(Icons.restart_alt),
              onPressed: _game.puzzle.solved ? null : _game.restart,
            ),
          ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Stack(
          children: [
            Column(
              children: [
                _Badges(level: level),
                Expanded(child: GameWidget(game: _game)),
                // The Complete panel takes the controls' place, so the
                // knitted motif stays fully visible above it.
                if (_complete)
                  CompletePanel(
                    name: level.name,
                    stars: _stars,
                    noHints: _game.puzzle.hintsUsed == 0,
                    noMistakes: _game.puzzle.mistakes == 0,
                    onLevels: () => Navigator.of(context).pop(),
                    onNext: _next,
                  )
                else
                  _Controls(
                    game: _game,
                    ctx: ctx,
                    adLoading: _adLoading,
                    onHint: _hint,
                  ),
              ],
            ),
            if (overlay != null)
              TutorialOverlay(
                tutorial: Tutorial.byKey[overlay] ?? Tutorial.byKey['rules']!,
                palette: ctx.palette,
                onClose: () => setState(() => _overlay = null),
              ),
          ],
        ),
      ),
    );
  }
}

class _Badges extends StatelessWidget {
  const _Badges({required this.level});

  final LevelData level;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
      child: Wrap(
        spacing: 8,
        children: [
          if (level.floatLimitShown)
            Chip(
              key: const Key('float-badge'),
              avatar: const Icon(Icons.linear_scale, size: 18),
              label: Text(Strings.floatBadge(level.floatLimit)),
              visualDensity: VisualDensity.compact,
            ),
          if (level.round)
            const Chip(
              key: Key('round-badge'),
              avatar: Icon(Icons.loop, size: 18),
              label: Text(Strings.roundBadge),
              visualDensity: VisualDensity.compact,
            ),
        ],
      ),
    );
  }
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.game,
    required this.ctx,
    required this.adLoading,
    required this.onHint,
  });

  final FloatRuleGame game;
  final GameContext ctx;
  final ValueListenable<bool> adLoading;
  final VoidCallback onHint;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([game.changes, ctx.store, adLoading]),
      builder: (context, _) {
        final solved = game.puzzle.solved;
        final loading = adLoading.value;
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  key: const Key('undo'),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: game.puzzle.canUndo ? game.undo : null,
                  icon: const Icon(Icons.undo),
                  label: const Text(Strings.undo),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: FilledButton.tonalIcon(
                  key: const Key('hint'),
                  style: FilledButton.styleFrom(
                    minimumSize: const Size.fromHeight(48),
                  ),
                  onPressed: solved || loading ? null : onHint,
                  icon: loading
                      ? const SizedBox.square(
                          dimension: 18,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Badge(
                          label: Text('${ctx.store.hints}'),
                          backgroundColor: StitchPalette.rust,
                          child: const Icon(Icons.lightbulb_outline),
                        ),
                  label: Text(loading ? Strings.loadingAd : Strings.hint),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
