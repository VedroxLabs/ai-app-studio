import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../app/theme.dart';
import '../../theme/bv_palette.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../questions/question.dart';
import '../recording/recording_screen.dart';
import '../stories/send.dart';
import '../stories/story_store.dart';
import 'play_button.dart';

/// Screen 6: "Saved ✓", Play, Send, Record again, Done. No ad.
class SavedScreen extends StatefulWidget {
  const SavedScreen({
    super.key,
    required this.story,
    required this.question,
    this.reason,
  });

  final Story story;
  final Question question;
  final AutoStop? reason;

  @override
  State<SavedScreen> createState() => _SavedScreenState();
}

class _SavedScreenState extends State<SavedScreen> {
  @override
  void initState() {
    super.initState();
    final haptic =
        AppScope.depsOf(context).haptic ?? HapticFeedback.heavyImpact;
    haptic();
  }

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final notice = switch (widget.reason) {
      AutoStop.left => s.autoStoppedLeft,
      AutoStop.interrupted => s.autoStoppedInterrupted,
      AutoStop.cap => s.autoStoppedCap,
      null => null,
    };
    return Scaffold(
      appBar: AppBar(title: Text(s.appTitle), automaticallyImplyLeading: false),
      body: PageBody(
        children: [
          const Center(
            child: GlyphIcon(
              Glyph.saved,
              key: Key('saved-glyph'),
              size: 72,
              color: BvPalette.deepMaroon,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            s.saved,
            textAlign: TextAlign.center,
            style: AppTheme.text(AppTheme.questionSize, bold: true),
          ),
          if (notice != null) ...[
            gap16,
            Container(
              key: const Key('auto-stop-notice'),
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                border: Border.all(width: 2),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Text(notice),
            ),
          ],
          gap16,
          Text(
            widget.story.question,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          gap24,
          PlayButton(story: widget.story),
          gap16,
          BigButton(
            label: s.send,
            glyph: Glyph.send,
            primary: true,
            onPressed: () => sendStory(context, widget.story),
          ),
          gap16,
          BigButton(
            label: s.recordAgain,
            glyph: Glyph.speak,
            onPressed: () async {
              await AppScope.depsOf(context).player.stop();
              if (!context.mounted) return;
              await Navigator.of(context).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => RecordingScreen(question: widget.question),
                ),
              );
            },
          ),
          gap16,
          BigButton(
            label: s.done,
            onPressed: () async {
              await AppScope.depsOf(context).player.stop();
              if (context.mounted) Navigator.of(context).pop();
            },
          ),
        ],
      ),
    );
  }
}
