import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../app/app_scope.dart';
import '../../app/strings.dart';
import '../common/widgets.dart';
import '../engine/time_format.dart';
import '../storage/models.dart';
import 'countdown_controller.dart';

/// Running exposures. No ads on this screen. Leaving it after a completed
/// frame is the app's only interstitial break (see AdBreaks); a frame
/// ending never triggers one.
class CountdownScreen extends StatefulWidget {
  const CountdownScreen({super.key, required this.scope});

  final AppScope scope;

  @override
  State<CountdownScreen> createState() => _CountdownScreenState();
}

class _CountdownScreenState extends State<CountdownScreen> {
  AppScope get scope => widget.scope;
  CountdownController get ctl => scope.countdown;

  /// Refreshes "ended … ago" labels; running digits refresh with the
  /// controller's ticker.
  Timer? _refresh;
  int? _shownSecond;

  @override
  void initState() {
    super.initState();
    _refresh = Timer.periodic(const Duration(milliseconds: 500), (_) {
      final second = scope.clock().millisecondsSinceEpoch ~/ 1000;
      if (mounted && second != _shownSecond) setState(() {});
    });
    // Catch up at once (e.g. a frame that ended while away).
    ctl.tick();
  }

  @override
  void dispose() {
    _refresh?.cancel();
    super.dispose();
  }

  Future<void> _editNote(Frame f) async {
    final note = await showDialog<String>(
      context: context,
      builder: (context) => TextPromptDialog(
        title: Strings.note,
        initial: f.note,
        maxLength: maxNoteLength,
        hint: Strings.noteHint,
        allowEmpty: true,
        cancel: Strings.cancel,
        save: Strings.save,
        fieldKey: const Key('note-field'),
        saveKey: const Key('note-save'),
      ),
    );
    if (note != null) await ctl.setNote(f.id, note);
  }

  /// The frame shown in the big digits: running, else the last ended one,
  /// else the first queued one.
  Frame? _focus(List<Frame> frames) {
    final now = scope.clock();
    Frame? ended;
    for (final f in frames) {
      final s = ctl.stateOf(f, now);
      if (s == FrameState.running) return f;
      if (s == FrameState.ended &&
          (ended == null || f.endAt!.isAfter(ended.endAt!))) {
        ended = f;
      }
    }
    return ended ?? frames.firstOrNull;
  }

  @override
  Widget build(BuildContext context) {
    _shownSecond = scope.clock().millisecondsSinceEpoch ~/ 1000;
    return PopScope(
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          scope.adBreaks.leftCountdown(frameRunning: ctl.isRunning);
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text(Strings.countdownTitle)),
        body: ListenableBuilder(
          listenable: Listenable.merge([ctl, scope.store]),
          builder: (context, _) {
            final frames = ctl.frames;
            if (frames.isEmpty) {
              return const Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: Text(Strings.emptyQueue, textAlign: TextAlign.center),
                ),
              );
            }
            final focus = _focus(frames);
            return ListView(
              key: const Key('countdown-list'),
              padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
              children: [
                if (focus != null) _BigDigits(frame: focus, ctl: ctl),
                const SizedBox(height: 8),
                for (var i = 0; i < frames.length; i++)
                  _FrameTile(
                    key: ValueKey(frames[i].id),
                    index: i,
                    frame: frames[i],
                    ctl: ctl,
                    onNote: () => _editNote(frames[i]),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _BigDigits extends StatelessWidget {
  const _BigDigits({required this.frame, required this.ctl});

  final Frame frame;
  final CountdownController ctl;

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    final t = Theme.of(context).textTheme;
    final state = ctl.stateOf(frame);
    final String digits;
    String? sub;
    switch (state) {
      case FrameState.running:
        digits = formatRemaining(ctl.remaining(frame));
        sub = Strings.running;
      case FrameState.ended:
        digits = '0.0';
        sub = Strings.endedAgo(ctl.endedAgo(frame));
      case FrameState.queued:
        digits = isTimeable(frame.seconds)
            ? formatRemaining(
                Duration(milliseconds: (frame.seconds * 1000).round()),
              )
            : Strings.tooLongShort;
        sub = Strings.ready;
    }
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      color: state == FrameState.ended ? s.secondary : null,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 20, horizontal: 16),
        child: Column(
          children: [
            FittedBox(
              child: Text(
                digits,
                key: const Key('big-digits'),
                style: t.displayLarge?.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                  fontWeight: FontWeight.w600,
                  color: state == FrameState.ended ? s.onSecondary : null,
                ),
              ),
            ),
            Text(
              sub,
              key: const Key('big-sub'),
              style: t.titleMedium?.copyWith(
                color: state == FrameState.ended ? s.onSecondary : null,
              ),
            ),
            if (state == FrameState.ended)
              Text(
                Strings.closeShutter,
                style: t.bodyMedium?.copyWith(color: s.onSecondary),
                textAlign: TextAlign.center,
              ),
          ],
        ),
      ),
    );
  }
}

class _FrameTile extends StatelessWidget {
  const _FrameTile({
    super.key,
    required this.index,
    required this.frame,
    required this.ctl,
    required this.onNote,
  });

  final int index;
  final Frame frame;
  final CountdownController ctl;
  final VoidCallback onNote;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    final state = ctl.stateOf(frame);
    final anyRunning = ctl.isRunning;
    final String status = switch (state) {
      FrameState.queued => Strings.ready,
      FrameState.running => formatRemaining(ctl.remaining(frame)),
      FrameState.ended => Strings.endedAgo(ctl.endedAgo(frame)),
    };
    final id = frame.id;
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 4),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 12, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(Strings.frameTitle(index + 1), style: t.titleMedium),
            Text(
              Strings.frameLine(
                frame.cameraName,
                frame.filmName,
                frame.seconds,
              ),
            ),
            Text(status, key: Key('status-$id'), style: t.bodySmall),
            if (frame.note.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 4),
                child: Text(
                  frame.note,
                  key: Key('note-$id'),
                  style: t.bodyMedium?.copyWith(fontStyle: FontStyle.italic),
                ),
              ),
            Wrap(
              spacing: 4,
              children: [
                if (state == FrameState.running)
                  FilledButton(
                    key: Key('stop-$id'),
                    onPressed: () => ctl.stop(id),
                    child: const Text(Strings.stop),
                  )
                else
                  FilledButton(
                    key: Key('start-$id'),
                    onPressed: anyRunning || !isTimeable(frame.seconds)
                        ? null
                        : () => ctl.start(id),
                    child: Text(
                      state == FrameState.ended ? Strings.again : Strings.start,
                    ),
                  ),
                TextButton(
                  key: Key('note-btn-$id'),
                  onPressed: onNote,
                  child: Text(
                    frame.note.isEmpty ? Strings.addNote : Strings.note,
                  ),
                ),
                TextButton(
                  key: Key('remove-$id'),
                  onPressed: state == FrameState.running
                      ? null
                      : () => ctl.remove(id),
                  child: const Text(Strings.remove),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
