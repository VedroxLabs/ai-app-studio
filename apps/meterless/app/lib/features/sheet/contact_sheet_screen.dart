import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/content.dart';
import '../../game/engine/exposure.dart';
import '../../game/engine/reasons.dart';
import '../../game/engine/roll_session.dart';
import '../../game/engine/rolls.dart';
import '../../game/render/scene_colors.dart';
import '../../game/render/scene_painter.dart';
import '../../theme/mt_palette.dart';
import '../ads/ad_breaks.dart';
import '../ads/ad_loading_overlay.dart';
import '../ads/rewarded_offer.dart';
import '../common/widgets.dart';
import '../shoot/shoot_screen.dart';

/// The reveal [B2]: every frame re-rendered at the player's exposure, with
/// a signed tag, a grade word and, on tap, the reason. No banner here; an
/// interstitial may follow only when the player leaves.
class ContactSheetScreen extends StatefulWidget {
  const ContactSheetScreen({
    super.key,
    required this.ctx,
    required this.session,
  });

  final GameContext ctx;
  final RollSession session;

  /// Develop animation length.
  static const Duration developTime = Duration(seconds: 2);

  /// How long each frame takes to fade in; the first starts at once.
  static const Duration frameFade = Duration(milliseconds: 400);

  @override
  State<ContactSheetScreen> createState() => _ContactSheetScreenState();
}

class _ContactSheetScreenState extends State<ContactSheetScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _develop = AnimationController(
    vsync: this,
    duration: ContactSheetScreen.developTime,
  );
  FieldNote? _newNote;
  bool _picking = false;
  bool _busy = false;
  bool _leaving = false;

  GameContext get ctx => widget.ctx;
  RollSession get session => widget.session;
  RollSpec get roll => session.roll;

  @override
  void initState() {
    super.initState();
    _develop.forward();
    ctx.sfx.develop();
    // Store listeners rebuild other screens: record after this build.
    WidgetsBinding.instance.addPostFrameCallback((_) => _record());
    ctx.services.analytics.logEvent('roll_end', {
      'kind': roll.kind.name,
      'roll': roll.id,
      'stars': session.stars,
    });
  }

  @override
  void dispose() {
    _develop.dispose();
    ctx.services.ads.cancelRewarded();
    super.dispose();
  }

  Future<void> _record() async {
    final stars = session.stars;
    switch (roll.kind) {
      case RollKind.campaign:
        await ctx.store.recordRoll(roll.id, stars);
        if (stars >= 1 && roll.note != null) {
          if (await ctx.store.unlockNote(roll.note!)) {
            _newNote ??= ctx.content.note(roll.note);
          }
        }
      case RollKind.daily:
        await ctx.store.recordDaily(roll.seed, stars);
      case RollKind.free:
        break;
    }
    if (mounted) setState(() {});
  }

  bool get _nextOpen =>
      roll.isCampaign &&
      ctx.content.hasRoll(roll.id + 1) &&
      ctx.store.isUnlocked(roll.id + 1);

  Future<void> _leave({required bool next}) async {
    if (_leaving) return;
    _leaving = true;
    ctx.services.ads.cancelRewarded();
    await ctx.adBreaks.leavingContactSheet();
    if (!mounted) return;
    final nav = Navigator.of(context);
    if (next) {
      nav.pushReplacement(
        MaterialPageRoute<void>(
          builder: (_) =>
              ShootScreen(ctx: ctx, roll: ctx.content.roll(roll.id + 1)),
        ),
      );
    } else {
      nav.pop();
    }
  }

  void _cancelLoading() {
    ctx.services.ads.cancelRewarded();
    if (mounted) setState(() => _busy = false);
  }

  void _startPick() => setState(() => _picking = true);

  Future<void> _reshoot(int i) async {
    if (_busy || !session.canReshoot) return;
    setState(() => _picking = false);
    final watch = await showRewardedOffer(
      context,
      title: Strings.reshoot,
      body: Strings.reshootOffer(i + 1),
    );
    if (!watch || !mounted || _busy || !session.canReshoot) return;
    setState(() => _busy = true);
    var granted = false;
    final result = await requestRewarded(
      ctx.services.ads,
      onReward: () => granted = session.grantReshoot(i),
    );
    // _busy shows the modal "Loading ad…" overlay until here.
    if (!mounted) return;
    setState(() => _busy = false);
    if (result == RewardedResult.cancelled) return;
    if (result == RewardedResult.unavailable) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(const SnackBar(content: Text(Strings.noAd)));
      return;
    }
    if (!granted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<bool>(
        builder: (_) => ShootScreen(
          ctx: ctx,
          roll: roll,
          session: session,
          reshootIndex: i,
        ),
      ),
    );
    await _record();
  }

  void _showReason(int i) {
    final r = session.results[i];
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (c) => SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(
            key: const Key('reason-sheet'),
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '${Strings.frameN(i + 1)} · ${errorTag(r.errorThirds)} · '
                '${r.grade.label}',
                style: Theme.of(c).textTheme.titleMedium,
              ),
              const SizedBox(height: 12),
              AspectRatio(
                aspectRatio: 1.5,
                child: RepaintBoundary(
                  child: CustomPaint(
                    painter: ScenePainter(
                      frame: r.frame,
                      colors: developedColors(
                        r.frame.archetype,
                        r.errorThirds,
                        roll.film,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Text(
                shortReason(r.frame.archetype, r.frame.hiddenThirds),
                style: Theme.of(c).textTheme.titleSmall,
              ),
              const SizedBox(height: 6),
              for (final line in reasonLines(r, roll.film))
                Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Text(line),
                ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () => Navigator.of(c).pop(),
                  child: const Text(Strings.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Animation<double> _fadeFor(int i, int n) {
    final total = ContactSheetScreen.developTime.inMilliseconds;
    final fade = ContactSheetScreen.frameFade.inMilliseconds;
    final start = n <= 1 ? 0.0 : i * (total - fade) / (n - 1) / total;
    final end = (start + fade / total).clamp(0.0, 1.0);
    return CurvedAnimation(
      parent: _develop,
      curve: Interval(start, end, curve: Curves.easeOut),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final results = session.results;
    final n = results.length;
    final stars = session.stars;
    final title = roll.isCampaign
        ? Strings.rollLine(roll.id, roll.title)
        : roll.title;
    final bottom = MediaQuery.paddingOf(context).bottom;
    // While the Re-shoot ad loads the sheet is modal: Home, Next roll and
    // the frames are covered, and system back acts as Cancel.
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _busy ? _cancelLoading() : _leave(next: false);
      },
      child: Stack(
        children: [
          Scaffold(
            appBar: AppBar(title: const Text(Strings.contactSheet)),
            body: CustomScrollView(
              slivers: [
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: t.titleMedium),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Text(
                              Strings.keepers(session.keepers, n),
                              key: const Key('keepers'),
                              style: t.titleLarge,
                            ),
                            StarsText(
                              stars,
                              key: const Key('stars'),
                              style: t.headlineSmall,
                            ),
                          ],
                        ),
                        if (roll.isCampaign) ...[
                          const SizedBox(height: 4),
                          Text(
                            _nextOpen
                                ? Strings.unlockedRoll(roll.id + 1)
                                : (stars == 0 ? Strings.needStar : ''),
                            style: t.bodyMedium,
                          ),
                        ],
                        if (roll.kind == RollKind.daily)
                          Text(Strings.dailyResult, style: t.bodyMedium),
                        if (_newNote != null) ...[
                          const SizedBox(height: 8),
                          Card(
                            key: const Key('new-note'),
                            color: MtPalette.warmGrey,
                            shape: RoundedRectangleBorder(
                              side: const BorderSide(color: MtPalette.ink),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: ListTile(
                              leading: const Icon(Icons.menu_book_outlined),
                              title: Text(
                                Strings.newNote,
                                style: t.labelMedium,
                              ),
                              subtitle: Text(
                                _newNote!.title,
                                style: t.titleSmall,
                              ),
                            ),
                          ),
                        ],
                        const SizedBox(height: 8),
                        Text(
                          _picking ? Strings.reshootPick : Strings.tapForReason,
                          style: t.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ),
                SliverToBoxAdapter(
                  child: ColoredBox(
                    color: MtPalette.contactSheetBase,
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: LayoutBuilder(
                        builder: (context, c) {
                          final cols = c.maxWidth >= 600 ? 4 : 3;
                          final w = (c.maxWidth - (cols - 1) * 6) / cols;
                          return Wrap(
                            spacing: 6,
                            runSpacing: 8,
                            children: [
                              for (var i = 0; i < n; i++)
                                SizedBox(
                                  width: w,
                                  child: _FrameTile(
                                    key: Key('frame-$i'),
                                    index: i,
                                    result: results[i],
                                    film: roll.film,
                                    fade: _fadeFor(i, n),
                                    picking: _picking,
                                    onTap: () =>
                                        _picking ? _reshoot(i) : _showReason(i),
                                  ),
                                ),
                            ],
                          );
                        },
                      ),
                    ),
                  ),
                ),
                SliverPadding(
                  padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + bottom),
                  sliver: SliverToBoxAdapter(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        if (session.canReshoot && !_picking)
                          OutlinedButton.icon(
                            key: const Key('reshoot'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            icon: const Icon(Icons.ondemand_video_outlined),
                            label: const Text(Strings.reshoot),
                            onPressed: _busy ? null : _startPick,
                          ),
                        if (_picking)
                          OutlinedButton(
                            key: const Key('reshoot-cancel'),
                            style: OutlinedButton.styleFrom(
                              minimumSize: const Size.fromHeight(48),
                            ),
                            onPressed: () => setState(() => _picking = false),
                            child: const Text(Strings.cancel),
                          ),
                        const SizedBox(height: 12),
                        if (_nextOpen)
                          FilledButton(
                            key: const Key('next-roll'),
                            style: FilledButton.styleFrom(
                              minimumSize: const Size.fromHeight(52),
                            ),
                            onPressed: () => _leave(next: true),
                            child: const Text(Strings.nextRoll),
                          ),
                        const SizedBox(height: 12),
                        OutlinedButton(
                          key: const Key('sheet-home'),
                          style: OutlinedButton.styleFrom(
                            minimumSize: const Size.fromHeight(48),
                          ),
                          onPressed: () => _leave(next: false),
                          child: const Text(Strings.home),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (_busy) AdLoadingOverlay(onCancel: _cancelLoading),
        ],
      ),
    );
  }
}

class _FrameTile extends StatelessWidget {
  const _FrameTile({
    super.key,
    required this.index,
    required this.result,
    required this.film,
    required this.fade,
    required this.picking,
    required this.onTap,
  });

  final int index;
  final FrameResult result;
  final Film film;
  final Animation<double> fade;
  final bool picking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final miss = result.grade == Grade.miss;
    final tag = errorTag(result.errorThirds);
    return Semantics(
      button: true,
      label:
          '${Strings.frameN(index + 1)}, $tag, ${result.grade.label}'
          '${result.reshot ? ', ${Strings.reshot}' : ''}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DecoratedBox(
                position: DecorationPosition.foreground,
                decoration: BoxDecoration(
                  border: picking
                      ? Border.all(color: MtPalette.warmGrey, width: 2)
                      : null,
                ),
                child: AspectRatio(
                  aspectRatio: 1.5,
                  child: FadeTransition(
                    opacity: fade,
                    child: RepaintBoundary(
                      child: CustomPaint(
                        painter: ScenePainter(
                          frame: result.frame,
                          colors: developedColors(
                            result.frame.archetype,
                            result.errorThirds,
                            film,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 3),
              Row(
                children: [
                  Text(
                    tag,
                    key: Key('tag-$index'),
                    style: t.labelLarge?.copyWith(color: MtPalette.warmGrey),
                  ),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 4),
                      decoration: BoxDecoration(
                        color: miss ? MtPalette.signalRed : null,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      child: Text(
                        result.grade.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: t.labelSmall?.copyWith(
                          color: miss ? Colors.white : MtPalette.warmGrey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              if (result.reshot)
                Text(
                  Strings.reshot,
                  key: Key('reshot-$index'),
                  style: t.labelSmall?.copyWith(color: MtPalette.warmGrey),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
