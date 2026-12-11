import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../home/home_screen.dart';

/// Campaign map: 50 rolls in 5 chapters, with stars and lock state.
class RollSelectScreen extends StatelessWidget {
  const RollSelectScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.rollSelect)),
      body: ListenableBuilder(
        listenable: ctx.store,
        builder: (context, _) => ListView(
          padding: EdgeInsets.only(bottom: 16 + bottom),
          children: [
            for (final ch in ctx.content.chapters) ...[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                child: Text(
                  Strings.chapter(ch.id, ch.title),
                  style: t.titleMedium,
                ),
              ),
              for (final r in ctx.content.rolls.where(
                (r) => r.chapter == ch.id,
              ))
                ListTile(
                  key: Key('roll-${r.id}'),
                  minTileHeight: 56,
                  enabled: ctx.store.isUnlocked(r.id),
                  leading: SizedBox(
                    width: 32,
                    child: Center(child: Text('${r.id}', style: t.titleMedium)),
                  ),
                  title: Text(r.title),
                  subtitle: Text(
                    ctx.store.isUnlocked(r.id)
                        ? '${r.film.label} · ${r.camera.label} · '
                              '${Strings.framesChip(r.frames)}'
                        : Strings.lockedRoll(r.id - 1),
                  ),
                  trailing: ctx.store.isUnlocked(r.id)
                      ? StarsText(ctx.store.starsFor(r.id))
                      : const Icon(Icons.lock_outline),
                  onTap: () => openRoll(context, ctx, r),
                ),
            ],
            ContentBanner(
              ads: ctx.services.ads,
              session: ctx.services.session,
              hideInFirstSession: true,
            ),
          ],
        ),
      ),
    );
  }
}
