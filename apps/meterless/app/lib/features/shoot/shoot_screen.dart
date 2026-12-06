import 'dart:async';

import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/engine/exposure.dart';
import '../../game/engine/roll_session.dart';
import '../../game/engine/rolls.dart';
import '../../game/meterless_game.dart';
import '../../theme/mt_palette.dart';
import '../ads/ad_breaks.dart';
import '../ads/ad_loading_overlay.dart';
import '../ads/rewarded_offer.dart';
import '../common/widgets.dart';
import 'dial.dart';
import '../sheet/contact_sheet_screen.dart';

/// Read the scene and set the dials. No ads here, ever (no banner, no
/// interstitial); the only ad is the opt-in Spot meter. Nothing on this
/// screen shows an EV, a needle or a suggested setting, except the coach
/// line on roll 1, frame 1, and the Spot meter reading the player asked for.
class ShootScreen extends StatefulWidget {
  const ShootScreen({
    super.key,
    required this.ctx,
    required this.roll,
    this.session,
    this.reshootIndex,
  });

  final GameContext ctx;
  final RollSpec roll;

  /// Given for re-shoots (the roll's session).
  final RollSession? session;

  /// Re-shoot mode: shoot only this frame, then pop.
  final int? reshootIndex;

  /// How long the film card stays up at the start of a roll.
  static const Duration filmCardTime = Duration(seconds: 3);

  @override
  State<ShootScreen> createState() => _ShootScreenState();
}

class _ShootScreenState extends State<ShootScreen> {
  late final RollSession session;
  late final MeterlessGame game;
  bool _card = false;

  /// A rewarded request is loading or showing: the screen is modal.
  final ValueNotifier<bool> _adLoading = ValueNotifier<bool>(false);
  Timer? _cardTimer;

  GameContext get ctx => widget.ctx;
  bool get _reshoot => widget.reshootIndex != null;

  @override
  void initState() {
    super.initState();
    session =
        widget.session ??
        RollSession(widget.roll, ctx.content.framesFor(widget.roll));
    game = MeterlessGame(
      frame: session.frames[widget.reshootIndex ?? session.index],
    );
    if (!_reshoot) {
      _card = true;
      _cardTimer = Timer(ShootScreen.filmCardTime, _hideCard);
      ctx.services.analytics.logEvent('roll_start', {
        'kind': widget.roll.kind.name,
        'roll': widget.roll.id,
      });
    }
  }

  @override
  void dispose() {
    _cardTimer?.cancel();
    ctx.services.ads.cancelRewarded();
    _adLoading.dispose();
    super.dispose();
  }

  void _hideCard() {
    _cardTimer?.cancel();
    if (mounted && _card) setState(() => _card = false);
  }

  bool _step(bool Function(int) f, int dir) {
    if (_adLoading.value) return false;
    final moved = f(dir);
    if (moved) {
      ctx.tick();
      setState(() {});
    }
    return moved;
  }

  void _shoot() {
    if (_card || _adLoading.value) return;
    ctx.sfx.shutter();
    ctx.tick();
    game.fireShutter();
    if (_reshoot) {
      session.applyReshoot(widget.reshootIndex!);
      Navigator.of(context).pop(true);
      return;
    }
    session.shoot();
    if (session.done) {
      Navigator.of(context).pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) => ContactSheetScreen(ctx: ctx, session: session),
        ),
      );
      return;
    }
    ctx.sfx.advance();
    game.showFrame(session.current);
    setState(() {});
  }

  Future<void> _spot() async {
    if (_adLoading.value || !session.canSpot || _card) return;
    final watch = await showRewardedOffer(
      context,
      title: Strings.spotMeter,
      body: Strings.spotOffer(session.spotLeft),
    );
    if (!watch || !mounted || _adLoading.value || !session.canSpot) return;
    _adLoading.value = true;
    RewardedResult result;
    try {
      // The overlay blocks the shutter and dials, so the frame cannot move
      // on while the ad loads: the reward always lands on this frame.
      result = await requestRewarded(
        ctx.services.ads,
        onReward: session.grantSpot,
      );
    } finally {
      if (mounted) _adLoading.value = false;
    }
    if (!mounted) return;
    setState(() {});
    if (result == RewardedResult.unavailable) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(Strings.noAd)));
    }
  }

  void _cancelLoading() {
    ctx.services.ads.cancelRewarded();
    if (mounted) _adLoading.value = false;
  }

  Future<void> _confirmLeave() async {
    final leave = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(Strings.leaveTitle),
        content: const Text(Strings.leaveBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text(Strings.stay),
          ),
          TextButton(
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.leave),
          ),
        ],
      ),
    );
    if (leave == true && mounted) Navigator.of(context).pop();
  }

  String get _title {
    if (_reshoot) return Strings.reshootTitle(widget.reshootIndex! + 1);
    return switch (widget.roll.kind) {
      RollKind.campaign => Strings.rollLine(widget.roll.id, widget.roll.title),
      _ => widget.roll.title,
    };
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final roll = widget.roll;
    final showCoach = !_reshoot && session.index == 0 && roll.coach != null;
    final frameNo = _reshoot ? widget.reshootIndex! + 1 : session.index + 1;
    return ValueListenableBuilder<bool>(
      valueListenable: _adLoading,
      builder: (context, loading, child) => PopScope(
        canPop: !loading && (_reshoot || session.index == 0),
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          loading ? _cancelLoading() : _confirmLeave();
        },
        child: Stack(
          children: [
            child!,
            if (loading) AdLoadingOverlay(onCancel: _cancelLoading),
          ],
        ),
      ),
      child: Scaffold(
        appBar: AppBar(
          title: Text(_title, maxLines: 1, overflow: TextOverflow.ellipsis),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 16),
              child: Center(
                child: Text(
                  Strings.frameCounter(frameNo, session.frames.length),
                  key: const Key('frame-counter'),
                  style: t.titleMedium,
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Stack(
            children: [
              Column(
                children: [
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 6),
                    child: Row(
                      children: [
                        InfoChip(roll.film.label),
                        const SizedBox(width: 6),
                        InfoChip(roll.camera.label),
                        const SizedBox(width: 6),
                        InfoChip(
                          roll.step == 1
                              ? Strings.thirdsChip
                              : Strings.fullChip,
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1.5,
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: GameWidget(game: game),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (showCoach)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        roll.coach!,
                        key: const Key('coach'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyLarge,
                      ),
                    ),
                  if (!_reshoot && session.spotShownHere)
                    Padding(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
                      child: Text(
                        Strings.spotReading(session.spotEv100),
                        key: const Key('spot-reading'),
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: t.bodyMedium,
                      ),
                    ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      Expanded(
                        child: DialRow(
                          id: 'aperture',
                          caption: Strings.aperture,
                          value: apertureLabel(session.av),
                          minusTip: Strings.wider,
                          plusTip: Strings.smaller,
                          canMinus: session.canOpenUp,
                          canPlus: session.canStopDown,
                          onStep: (d) => _step(session.stepAperture, d),
                        ),
                      ),
                      Expanded(
                        child: DialRow(
                          id: 'shutter',
                          caption: roll.camera.fixedShutter
                              ? '${Strings.shutter} (${Strings.fixed})'
                              : Strings.shutter,
                          value: shutterLabel(session.tv),
                          minusTip: Strings.slower,
                          plusTip: Strings.faster,
                          canMinus: session.canSlower,
                          canPlus: session.canFaster,
                          onStep: (d) => _step(session.stepShutter, d),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                    child: Row(
                      children: [
                        Expanded(
                          child: _reshoot
                              ? const SizedBox.shrink()
                              : _SpotButton(
                                  left: session.spotLeft,
                                  enabled: session.canSpot,
                                  onPressed: _spot,
                                ),
                        ),
                        const SizedBox(width: 16),
                        _ShutterButton(onPressed: _shoot),
                      ],
                    ),
                  ),
                ],
              ),
              if (_card)
                Positioned.fill(
                  child: _FilmCard(roll: roll, onTap: _hideCard),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SpotButton extends StatelessWidget {
  const _SpotButton({
    required this.left,
    required this.enabled,
    required this.onPressed,
  });

  final int left;
  final bool enabled;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton(
    key: const Key('spot-meter'),
    style: OutlinedButton.styleFrom(
      minimumSize: const Size(48, 56),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    ),
    onPressed: enabled ? onPressed : null,
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.ondemand_video_outlined, size: 18),
            SizedBox(width: 6),
            Flexible(child: Text(Strings.spotMeter, maxLines: 1)),
          ],
        ),
        Text(
          Strings.spotLeft(left),
          style: Theme.of(context).textTheme.labelSmall,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ],
    ),
  );
}

class _ShutterButton extends StatelessWidget {
  const _ShutterButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: Strings.shutterButton,
    excludeSemantics: true,
    child: SizedBox(
      width: 72,
      height: 72,
      child: Material(
        key: const Key('shutter-button'),
        color: MtPalette.signalRed,
        shape: const CircleBorder(
          side: BorderSide(color: MtPalette.ink, width: 3),
        ),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: const Center(
            child: Icon(Icons.camera, color: Colors.white, size: 30),
          ),
        ),
      ),
    ),
  );
}

class _FilmCard extends StatelessWidget {
  const _FilmCard({required this.roll, required this.onTap});
  final RollSpec roll;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return GestureDetector(
      key: const Key('film-card'),
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: ColoredBox(
        color: MtPalette.warmGrey.withValues(alpha: 0.96),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              color: MtPalette.warmGrey,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: MtPalette.ink, width: 2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      roll.film.card,
                      textAlign: TextAlign.center,
                      style: t.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      roll.camera.card,
                      textAlign: TextAlign.center,
                      style: t.bodyMedium,
                    ),
                    const SizedBox(height: 4),
                    Text(Strings.framesChip(roll.frames), style: t.bodyMedium),
                    const SizedBox(height: 16),
                    Text(Strings.tapToStart, style: t.labelLarge),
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
