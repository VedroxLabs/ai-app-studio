import 'dart:io';

import 'package:archive/archive.dart';
import 'package:material_ui/material_ui.dart';

import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../core/services.dart';
import 'story_store.dart';

/// Send one story [SC-6]: a fresh user tap opens the system share sheet with
/// the .m4a and, if enabled, the picture card. No default recipient, no
/// direct messenger intent, no automatic send.
Future<void> sendStory(BuildContext context, Story story) async {
  final ctrl = AppScope.read(context);
  final deps = AppScope.depsOf(context);
  final s = ctrl.strings;
  try {
    final files = [ShareFile(deps.stories.fileOf(story).path, 'audio/mp4')];
    if (ctrl.includeCard) {
      final png = await deps.cards.render(
        CardData(
          question: story.question,
          otherQuestion: story.otherQuestion,
          date: s.formatDate(story.createdAt),
          name: ctrl.name,
        ),
      );
      final dir = deps.stories.cardsDir..createSync(recursive: true);
      final card = File('${dir.path}/${story.id}.png')
        ..writeAsBytesSync(png, flush: true);
      files.add(ShareFile(card.path, 'image/png'));
    }
    await deps.sharer.share(files, text: story.question);
  } catch (_) {
    if (context.mounted) showNotice(context, s.sendFailed);
  }
}

/// Builds the "Send all" zip in the app cache [SC-5].
File buildStoriesZip({
  required StoryStore store,
  required Directory cacheDir,
  required String Function(DateTime) formatDate,
}) {
  final stories = store.all();
  final archive = Archive();
  final index = StringBuffer();
  for (var i = 0; i < stories.length; i++) {
    final st = stories[i];
    final d = st.createdAt;
    final name =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}_${(i + 1).toString().padLeft(3, '0')}.m4a';
    archive.add(ArchiveFile.bytes(name, store.fileOf(st).readAsBytesSync()));
    index.writeln('$name  ·  ${formatDate(d)}');
    index.writeln(st.question);
    if (st.otherQuestion.isNotEmpty) index.writeln(st.otherQuestion);
    index.writeln();
  }
  archive.add(ArchiveFile.string('questions.txt', index.toString()));
  final dir = Directory('${cacheDir.path}/export')..createSync(recursive: true);
  return File('${dir.path}/baithak-voice-stories.zip')
    ..writeAsBytesSync(ZipEncoder().encodeBytes(archive), flush: true);
}

/// "Send all": zip in cache → share sheet → the zip is deleted [SC-5].
Future<void> sendAll(BuildContext context) async {
  final ctrl = AppScope.read(context);
  final deps = AppScope.depsOf(context);
  File? zip;
  try {
    zip = buildStoriesZip(
      store: deps.stories,
      cacheDir: deps.cacheDir,
      formatDate: ctrl.strings.formatDate,
    );
    await deps.sharer.share([ShareFile(zip.path, 'application/zip')]);
  } catch (_) {
    if (context.mounted) showNotice(context, ctrl.strings.sendFailed);
  } finally {
    if (zip != null && zip.existsSync()) zip.deleteSync();
  }
}
