import 'dart:async';
import 'dart:io';

import 'package:material_ui/material_ui.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/bv_palette.dart';
import '../common/widgets.dart';
import '../core/app_controller.dart';
import '../core/app_scope.dart';
import '../core/services.dart';
import '../questions/question.dart';
import '../saved/saved_screen.dart';

/// Why a recording ended without the Stop button.
enum AutoStop { left, interrupted, cap }

/// Screen 5 [SC-3]. The microphone is open only while this screen records:
/// it starts on entry (the Speak tap) and stops on Stop, Back, the 15-minute
/// cap, audio-focus loss (calls), or any lifecycle change away from
/// `resumed` (background, screen off, another window on top). Every stop
/// saves the file. No foreground service, no background recording, screen
/// kept on with the window flag. No ad.
class RecordingScreen extends StatefulWidget {
  const RecordingScreen({super.key, required this.question});

  final Question question;

  @override
  State<RecordingScreen> createState() => _RecordingScreenState();
}

class _RecordingScreenState extends State<RecordingScreen>
    with WidgetsBindingObserver {
  Timer? _ticker;
  StreamSubscription<void>? _interruptions;
  Duration _elapsed = Duration.zero;
  String? _path;
  bool _recording = false;
  bool _finishing = false;

  /// Set when the app leaves the foreground, even while the recorder is
  /// still starting [SC-3].
  bool _leftForeground = false;
  late final AppDeps _deps;
  late final AppController _ctrl;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _deps = AppScope.depsOf(context);
    _ctrl = AppScope.read(context);
    _start();
  }

  Future<void> _start() async {
    final deps = _deps;
    final path = deps.stories.newRecordingPath(deps.clock());
    try {
      _interruptions = deps.recorder.interruptions.listen(
        (_) => _finish(AutoStop.interrupted),
      );
      await deps.recorder.start(path);
    } catch (_) {
      unawaited(_interruptions?.cancel());
      if (!mounted) return;
      showNotice(context, Strings.of(context).recordFailed);
      Navigator.of(context).pop();
      return;
    }
    _path = path;
    // The mic is open from here on: any stop path below releases it.
    _recording = true;
    final foreground =
        WidgetsBinding.instance.lifecycleState == null ||
        WidgetsBinding.instance.lifecycleState == AppLifecycleState.resumed;
    if (!mounted || _leftForeground || !foreground) {
      // Home, a call or screen-off while starting, or the screen is gone:
      // stop and save at once, never record in the background.
      await _finish(AutoStop.left);
      return;
    }
    await deps.screenAwake.enable();
    if (!mounted || _leftForeground || _finishing) {
      if (!_finishing) await _finish(AutoStop.left);
      await deps.screenAwake.disable();
      return;
    }
    setState(() {});
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      setState(() => _elapsed += const Duration(seconds: 1));
      if (_elapsed >= AppConfig.maxClip) _finish(AutoStop.cap);
    });
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) return;
    _leftForeground = true;
    _finish(AutoStop.left);
  }

  /// Stops the recorder and saves the clip. Runs at most once.
  Future<void> _finish(AutoStop? reason) async {
    if (_finishing || !_recording) return;
    _finishing = true;
    _ticker?.cancel();
    final deps = _deps;
    final ctrl = _ctrl;
    String? path;
    try {
      path = await deps.recorder.stop() ?? _path;
    } catch (_) {
      path = _path;
    }
    _recording = false;
    unawaited(_interruptions?.cancel());
    await deps.screenAwake.disable();
    if (path == null || !File(path).existsSync()) {
      if (mounted) {
        showNotice(context, ctrl.strings.recordFailed);
        Navigator.of(context).pop();
      }
      return;
    }
    final now = deps.clock();
    final story = deps.stories.add(
      path: path,
      questionId: widget.question.id,
      question: widget.question.text(ctrl.lang),
      otherQuestion: widget.question.otherText(ctrl.lang),
      createdAt: now,
    );
    ctrl.markAnswered(now);
    if (!mounted) return;
    await Navigator.of(context).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => SavedScreen(
          story: story,
          question: widget.question,
          reason: reason,
        ),
      ),
    );
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _ticker?.cancel();
    if (_recording && !_finishing) {
      // Safety net: never leave the microphone open.
      _deps.recorder.stop();
      _deps.screenAwake.disable();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final ctrl = AppScope.of(context);
    final left = AppConfig.maxClip - _elapsed;
    return PopScope(
      canPop: false,
      // Back works like Stop: the answer is saved, never lost.
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _finish(null);
      },
      child: Scaffold(
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Colour + text, never colour alone.
                Container(
                  key: const Key('recording-banner'),
                  color: BvPalette.recording,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 20,
                  ),
                  child: Text(
                    s.recordingBanner,
                    textAlign: TextAlign.center,
                    style: AppTheme.text(
                      28,
                      bold: true,
                      color: BvPalette.warmIvory,
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(
                        widget.question.text(ctrl.lang),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      gap24,
                      Text(
                        s.elapsed(formatClock(_elapsed)),
                        textAlign: TextAlign.center,
                        style: AppTheme.text(28, bold: true),
                      ),
                      if (_recording && left <= AppConfig.countdownFrom) ...[
                        gap16,
                        Text(
                          s.secondsLeft(left.inSeconds),
                          key: const Key('countdown'),
                          textAlign: TextAlign.center,
                          style: AppTheme.text(24, bold: true),
                        ),
                      ],
                      gap24,
                      Center(
                        child: RoundActionButton(
                          key: const Key('stop'),
                          label: s.stop,
                          glyph: Glyph.stop,
                          onPressed: _recording ? () => _finish(null) : null,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
