import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';

/// Rules of thumb, unlocked by play.
class FieldNotesScreen extends StatelessWidget {
  const FieldNotesScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.fieldNotes)),
      body: ListView(
        padding: EdgeInsets.only(top: 8, bottom: 16 + bottom),
        children: [
          for (final n in ctx.content.notes)
            if (ctx.store.isNoteUnlocked(n.id))
              Card(
                key: Key('note-${n.id}'),
                margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(n.title, style: t.titleMedium),
                      const SizedBox(height: 6),
                      Text(n.body, style: t.bodyMedium),
                    ],
                  ),
                ),
              )
            else
              ListTile(
                key: Key('note-${n.id}'),
                leading: const Icon(Icons.lock_outline),
                title: Text(n.title),
                subtitle: Text(
                  Strings.noteLocked(ctx.content.rollForNote(n.id)?.id ?? 0),
                ),
              ),
          ContentBanner(
            ads: ctx.services.ads,
            session: ctx.services.session,
            hideInFirstSession: true,
          ),
        ],
      ),
    );
  }
}
