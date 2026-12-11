import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';
import '../stories/story_store.dart';

/// Play / Stop playing toggle for one story.
class PlayButton extends StatelessWidget {
  const PlayButton({super.key, required this.story, this.compact = false});

  final Story story;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    final deps = AppScope.depsOf(context);
    final path = deps.stories.fileOf(story).path;
    return ValueListenableBuilder<String?>(
      valueListenable: deps.player.playing,
      builder: (context, playing, _) {
        final isPlaying = playing == path;
        void onPressed() =>
            isPlaying ? deps.player.stop() : deps.player.play(path);
        final label = isPlaying ? s.stopPlaying : s.play;
        final glyph = isPlaying ? Glyph.stop : Glyph.play;
        if (!compact) {
          return BigButton(label: label, glyph: glyph, onPressed: onPressed);
        }
        return OutlinedButton.icon(
          onPressed: onPressed,
          icon: GlyphIcon(glyph, size: 26),
          label: Text(label),
        );
      },
    );
  }
}
