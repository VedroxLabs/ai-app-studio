import 'package:material_ui/material_ui.dart';

import '../core/app_scope.dart';
import '../core/services.dart';
import '../questions/question.dart';
import 'mic_declined_screen.dart';
import 'mic_explain_screen.dart';
import 'recording_screen.dart';

/// Speak tap → (first time: explanation → system dialog) → Recording.
///
/// [SC-2] The explanation appears in context, on the first Speak tap only,
/// before the system dialog. "Not now" or Back leaves without asking.
/// [SC-4] A refusal leads to one calm screen; the app never re-prompts in a
/// loop: after the first request it only reads the status.
Future<void> startSpeaking(BuildContext context, Question question) async {
  final ctrl = AppScope.read(context);
  final deps = AppScope.depsOf(context);
  final nav = Navigator.of(context);
  MicStatus status;
  if (!ctrl.micExplained) {
    final go = await nav.push<bool>(
      MaterialPageRoute(builder: (_) => const MicExplainScreen()),
    );
    if (go != true) return;
    await ctrl.setMicExplained();
    status = await deps.mic.request();
  } else {
    status = await deps.mic.status();
  }
  if (status != MicStatus.granted) {
    await nav.push<void>(
      MaterialPageRoute(builder: (_) => const MicDeclinedScreen()),
    );
    return;
  }
  await nav.push<void>(
    MaterialPageRoute(builder: (_) => RecordingScreen(question: question)),
  );
}
