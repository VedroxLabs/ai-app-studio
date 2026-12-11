import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/engine/rolls.dart';
import '../../theme/mt_palette.dart';
import '../common/widgets.dart';
import '../notes/field_notes_screen.dart';
import '../rolls/roll_select_screen.dart';
import '../settings/settings_screen.dart';
import '../shoot/shoot_screen.dart';

void openRoll(BuildContext context, GameContext ctx, RollSpec roll) =>
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => ShootScreen(ctx: ctx, roll: roll),
      ),
    );

/// Start screen. No ad in the first session; a ContentBanner at the end of
/// the content afterwards.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final store = ctx.store;
    final content = ctx.content;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            key: const Key('open-settings'),
            tooltip: Strings.settings,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => SettingsScreen(ctx: ctx)),
            ),
          ),
        ],
      ),
      body: ListenableBuilder(
        listenable: store,
        builder: (context, _) {
          final next = store.continueRoll(content.rolls.length);
          final roll = content.roll(next);
          final today = ctx.clock();
          final dailyStars = store.dailyStars(dailySeed(today));
          // The banner spans the full width (320 dp ad on a 320 dp phone);
          // everything else is inset.
          return ListView(
            padding: EdgeInsets.only(top: 8, bottom: 16 + bottom),
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _ProgressStrip(ctx: ctx, chapter: roll.chapter),
                    const SizedBox(height: 8),
                    Text(
                      Strings.starsTotal(store.totalStars),
                      key: const Key('stars-total'),
                      style: t.bodyMedium,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      key: const Key('load-film'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(64),
                      ),
                      onPressed: () => openRoll(context, ctx, roll),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            Strings.loadFilm,
                            style: t.titleLarge?.copyWith(
                              color: MtPalette.warmGrey,
                            ),
                          ),
                          Text(
                            store.allDone(content.rolls.length)
                                ? Strings.allDone
                                : Strings.rollLine(roll.id, roll.title),
                            textAlign: TextAlign.center,
                            style: t.bodyMedium?.copyWith(
                              color: MtPalette.warmGrey,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    _MenuTile(
                      key: const Key('all-rolls'),
                      icon: Icons.view_list_outlined,
                      title: Strings.allRolls,
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => RollSelectScreen(ctx: ctx),
                        ),
                      ),
                    ),
                    _MenuTile(
                      key: const Key('daily-roll'),
                      icon: Icons.today_outlined,
                      title: Strings.dailyRoll,
                      subtitle: !store.dailyUnlocked
                          ? Strings.dailyLocked
                          : (dailyStars != null
                                ? '${Strings.dailyDone} · ${starString(dailyStars)}'
                                : null),
                      onTap: store.dailyUnlocked
                          ? () => openRoll(context, ctx, content.daily(today))
                          : null,
                    ),
                    _MenuTile(
                      key: const Key('free-play'),
                      icon: Icons.shuffle,
                      title: Strings.freePlay,
                      subtitle: store.freeUnlocked
                          ? Strings.freeHelp
                          : Strings.freeLocked,
                      onTap: store.freeUnlocked
                          ? () => openRoll(
                              context,
                              ctx,
                              content.free(
                                ctx.clock().microsecondsSinceEpoch & 0x7FFFFFFF,
                              ),
                            )
                          : null,
                    ),
                    _MenuTile(
                      key: const Key('field-notes'),
                      icon: Icons.menu_book_outlined,
                      title: Strings.fieldNotes,
                      subtitle:
                          '${store.unlockedNotes.length} / '
                          '${content.notes.length}',
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => FieldNotesScreen(ctx: ctx),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              ContentBanner(
                ads: ctx.services.ads,
                session: ctx.services.session,
                hideInFirstSession: true,
              ),
            ],
          );
        },
      ),
    );
  }
}

class _MenuTile extends StatelessWidget {
  const _MenuTile({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.onTap,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    minTileHeight: 56,
    leading: Icon(icon),
    title: Text(title),
    subtitle: subtitle == null ? null : Text(subtitle!),
    trailing: onTap == null ? const Icon(Icons.lock_outline) : null,
    enabled: onTap != null,
    onTap: onTap,
  );
}

/// The current chapter's ten rolls, with stars.
class _ProgressStrip extends StatelessWidget {
  const _ProgressStrip({required this.ctx, required this.chapter});
  final GameContext ctx;
  final int chapter;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final rolls = ctx.content.rolls.where((r) => r.chapter == chapter);
    final title = ctx.content.chapters.firstWhere((c) => c.id == chapter).title;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(Strings.chapter(chapter, title), style: t.titleSmall),
        const SizedBox(height: 6),
        Row(
          key: const Key('progress-strip'),
          children: [
            for (final r in rolls)
              Expanded(
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 1),
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  color: ctx.store.starsFor(r.id) > 0
                      ? MtPalette.ink
                      : MtPalette.ink.withValues(alpha: 0.08),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Column(
                      children: [
                        Text(
                          '${r.id}',
                          style: TextStyle(
                            color: ctx.store.starsFor(r.id) > 0
                                ? MtPalette.warmGrey
                                : MtPalette.ink,
                          ),
                        ),
                        StarsText(
                          ctx.store.starsFor(r.id),
                          style: TextStyle(
                            color: ctx.store.starsFor(r.id) > 0
                                ? MtPalette.warmGrey
                                : MtPalette.ink,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}
