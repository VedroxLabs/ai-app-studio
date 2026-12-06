import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../saved/play_button.dart';
import '../stories/send.dart';
import '../stories/story_store.dart';

/// Screen 8: the shelf. Play, Send, Delete (with confirm) per story,
/// "Send all", the backup note [SC-7].
///
/// Ads [SC-10]: the only ad placement in the app. One [ContentBanner] at the
/// end of the scrolling content, below the backup note, so it never sits
/// next to a Send control; [ContentBanner] keeps 32 dp clear above and
/// below. Never in the first session.
class MyStoriesScreen extends StatefulWidget {
  const MyStoriesScreen({super.key});

  @override
  State<MyStoriesScreen> createState() => _MyStoriesScreenState();
}

class _MyStoriesScreenState extends State<MyStoriesScreen> {
  @override
  void initState() {
    super.initState();
    AppScope.servicesOf(context).analytics.logScreen('my_stories');
  }

  Future<void> _delete(Story story) async {
    final s = Strings.of(context);
    final ok = await confirm(
      context,
      title: s.deleteStoryTitle,
      body: '${story.question}\n\n${s.deleteStoryBody}',
      confirmLabel: s.delete,
      cancelLabel: s.cancel,
    );
    if (!ok || !mounted) return;
    final deps = AppScope.depsOf(context);
    await deps.player.stop();
    deps.stories.delete(story);
    if (!mounted) return;
    setState(() {});
    showNotice(context, s.storyDeleted);
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final deps = AppScope.depsOf(context);
    final services = AppScope.servicesOf(context);
    final stories = deps.stories.all();
    final text = Theme.of(context).textTheme;
    return Scaffold(
      appBar: AppBar(title: Text(s.myStories)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 20, 20, 8),
          children: [
            if (stories.isNotEmpty) ...[
              BigButton(
                label: s.sendAll,
                glyph: Glyph.send,
                primary: true,
                onPressed: () => sendAll(context),
              ),
              gap24,
            ],
            for (final st in stories)
              _StoryCard(
                key: ValueKey(st.id),
                story: st,
                date: s.formatDate(st.createdAt),
                onSend: () => sendStory(context, st),
                onDelete: () => _delete(st),
              ),
            Text(
              s.backupNote,
              key: const Key('backup-note'),
              style: stories.isEmpty ? text.titleMedium : text.bodySmall,
            ),
            ContentBanner(
              ads: services.ads,
              session: services.session,
              hideInFirstSession: true,
            ),
          ],
        ),
      ),
    );
  }
}

class _StoryCard extends StatelessWidget {
  const _StoryCard({
    super.key,
    required this.story,
    required this.date,
    required this.onSend,
    required this.onDelete,
  });

  final Story story;
  final String date;
  final VoidCallback onSend;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final text = Theme.of(context).textTheme;
    return Card(
      color: Theme.of(context).colorScheme.surface,
      margin: const EdgeInsets.only(bottom: 20),
      shape: RoundedRectangleBorder(
        side: const BorderSide(width: 1.5),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(date, style: text.bodySmall),
            const SizedBox(height: 4),
            Text(story.question, style: text.titleMedium),
            gap16,
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                PlayButton(story: story, compact: true),
                OutlinedButton.icon(
                  onPressed: onSend,
                  icon: const GlyphIcon(Glyph.send, size: 26),
                  label: Text(s.send),
                ),
                OutlinedButton(onPressed: onDelete, child: Text(s.delete)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
