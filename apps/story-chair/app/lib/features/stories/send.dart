import 'dart:async';
import 'dart:io';
import 'dart:isolate';

import 'package:archive/archive_io.dart';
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

/// Everything the zip writer needs, as plain data so it can cross into a
/// background isolate.
class ZipJob {
  const ZipJob({
    required this.files,
    required this.index,
    required this.outPath,
  });

  /// (source path, name inside the zip).
  final List<(String, String)> files;
  final String index;
  final String outPath;
}

/// Lists the recordings for "Send all" (cheap: no file contents read).
ZipJob prepareStoriesZip({
  required StoryStore store,
  required Directory cacheDir,
  required String Function(DateTime) formatDate,
}) {
  final stories = store.all();
  final files = <(String, String)>[];
  final index = StringBuffer();
  for (var i = 0; i < stories.length; i++) {
    final st = stories[i];
    final d = st.createdAt;
    final name =
        '${d.year}-${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}_${(i + 1).toString().padLeft(3, '0')}.m4a';
    files.add((store.fileOf(st).path, name));
    index.writeln('$name  ·  ${formatDate(d)}');
    index.writeln(st.question);
    if (st.otherQuestion.isNotEmpty) index.writeln(st.otherQuestion);
    index.writeln();
  }
  final dir = Directory('${cacheDir.path}/export')..createSync(recursive: true);
  return ZipJob(
    files: files,
    index: index.toString(),
    outPath: '${dir.path}/baithak-voice-stories.zip',
  );
}

/// Writes the zip by streaming each file from disk (never whole recordings
/// in memory). Runs in a background isolate in the app ([zipInBackground]).
String writeZip(ZipJob job) {
  final out = File(job.outPath);
  if (out.existsSync()) out.deleteSync();
  final encoder = ZipFileEncoder()..create(job.outPath);
  try {
    for (final (path, name) in job.files) {
      encoder.addFileSync(File(path), name);
    }
    encoder.addArchiveFile(ArchiveFile.string('questions.txt', job.index));
  } finally {
    encoder.closeSync();
  }
  return job.outPath;
}

/// Default zip runner: off the UI thread.
Future<String> zipInBackground(ZipJob job) => Isolate.run(() => writeZip(job));

/// Builds the "Send all" zip in the app cache [SC-5] (synchronously; tests).
File buildStoriesZip({
  required StoryStore store,
  required Directory cacheDir,
  required String Function(DateTime) formatDate,
}) => File(
  writeZip(
    prepareStoriesZip(store: store, cacheDir: cacheDir, formatDate: formatDate),
  ),
);

/// "Send all": zip in cache (background isolate, with a large "Preparing…"
/// message) → share sheet → the zip is deleted [SC-5].
Future<void> sendAll(BuildContext context) async {
  final ctrl = AppScope.read(context);
  final deps = AppScope.depsOf(context);
  final s = ctrl.strings;
  final nav = Navigator.of(context);
  String? zip;
  var dialogOpen = true;
  unawaited(
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: AlertDialog(
          key: const Key('preparing'),
          content: Row(
            children: [
              const CircularProgressIndicator(),
              const SizedBox(width: 20),
              Expanded(child: Text(s.preparing)),
            ],
          ),
        ),
      ),
    ).whenComplete(() => dialogOpen = false),
  );
  try {
    zip = await deps.runZip(
      prepareStoriesZip(
        store: deps.stories,
        cacheDir: deps.cacheDir,
        formatDate: s.formatDate,
      ),
    );
    if (dialogOpen) nav.pop();
    await deps.sharer.share([ShareFile(zip, 'application/zip')]);
  } catch (_) {
    if (dialogOpen) nav.pop();
    if (context.mounted) showNotice(context, s.sendFailed);
  } finally {
    if (zip != null && File(zip).existsSync()) File(zip).deleteSync();
  }
}
