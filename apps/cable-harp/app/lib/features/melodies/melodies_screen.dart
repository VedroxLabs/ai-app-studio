import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/game_context.dart';
import '../../app/strings.dart';
import '../../game/audio/game_audio.dart';
import '../../game/audio/melody_player.dart';
import '../../theme/ch_palette.dart';
import '../common/pixel_widgets.dart';

/// Screen 5: up to 20 kept melodies: play, rename, delete, share.
class MelodiesScreen extends StatefulWidget {
  const MelodiesScreen({super.key, required this.ctx});

  final GameContext ctx;

  @override
  State<MelodiesScreen> createState() => _MelodiesScreenState();
}

class _MelodiesScreenState extends State<MelodiesScreen> {
  late final MelodyPlayer _player = MelodyPlayer(ctx.audio);
  int _playing = -1;

  GameContext get ctx => widget.ctx;

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  void _toggle(int i) {
    if (_playing == i) {
      _player.stop();
      setState(() => _playing = -1);
      return;
    }
    _player.play(ctx.store.melodies[i]);
    setState(() => _playing = i);
  }

  Future<void> _rename(int i) async {
    final name = await showDialog<String>(
      context: context,
      builder: (_) => _RenameDialog(initial: ctx.store.melodies[i].name),
    );
    if (name == null || name.isEmpty) return;
    await ctx.store.renameMelody(i, name);
    if (mounted) setState(() {});
  }

  Future<void> _delete(int i) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: const Text(Strings.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(c).pop(false),
            child: const Text(Strings.cancel),
          ),
          FilledButton(
            key: const Key('delete-confirm'),
            onPressed: () => Navigator.of(c).pop(true),
            child: const Text(Strings.delete),
          ),
        ],
      ),
    );
    if (ok != true) return;
    _player.stop();
    ctx.audio.play(Sfx.delete);
    await ctx.store.deleteMelody(i);
    if (mounted) setState(() => _playing = -1);
  }

  Future<void> _share(int i) async {
    ctx.audio.play(Sfx.share);
    final ok = await ctx.sharer.share(ctx.store.melodies[i]);
    if (!ok && mounted) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text(Strings.shareFailed)));
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = ctx.store.melodies;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.melodiesTitle)),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          children: [
            Text(
              Strings.melodiesCount(list.length),
              style: Theme.of(context).textTheme.bodySmall
                  ?.copyWith(color: ChPalette.greyLight),
            ),
            if (list.isEmpty)
              const Padding(
                padding: EdgeInsets.symmetric(vertical: 24),
                child: Text(Strings.noMelodies, key: Key('no-melodies')),
              ),
            for (var i = 0; i < list.length; i++)
              Card(
                key: Key('melody-$i'),
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        children: [
                          IconButton(
                            key: Key('melody-play-$i'),
                            tooltip: Strings.replay,
                            onPressed: () => _toggle(i),
                            icon: Icon(
                              _playing == i ? Icons.stop : Icons.play_arrow,
                            ),
                          ),
                          Expanded(
                            child: Text(
                              list[i].name,
                              style: Theme.of(context).textTheme.titleSmall,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          IconButton(
                            key: Key('melody-rename-$i'),
                            tooltip: Strings.rename,
                            onPressed: () => _rename(i),
                            icon: const Icon(Icons.edit),
                          ),
                          IconButton(
                            key: Key('melody-share-$i'),
                            tooltip: Strings.shareWav,
                            onPressed: () => _share(i),
                            icon: const Icon(Icons.share),
                          ),
                          IconButton(
                            key: Key('melody-delete-$i'),
                            tooltip: Strings.delete,
                            onPressed: () => _delete(i),
                            icon: const Icon(Icons.delete_outline),
                          ),
                        ],
                      ),
                      ValueListenableBuilder<int>(
                        valueListenable: _player.current,
                        builder: (_, n, _) => MelodyScore(
                          melody: list[i],
                          highlight: _playing == i ? n : -1,
                          height: 48,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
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

/// Owns its text controller, so it is disposed with the dialog (after the
/// exit animation), not while the field is still on screen.
class _RenameDialog extends StatefulWidget {
  const _RenameDialog({required this.initial});
  final String initial;

  @override
  State<_RenameDialog> createState() => _RenameDialogState();
}

class _RenameDialogState extends State<_RenameDialog> {
  late final TextEditingController _c = TextEditingController(
    text: widget.initial,
  );

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AlertDialog(
    title: const Text(Strings.rename),
    content: TextField(
      key: const Key('rename-field'),
      controller: _c,
      autofocus: true,
      maxLength: 32,
    ),
    actions: [
      TextButton(
        onPressed: () => Navigator.of(context).pop(),
        child: const Text(Strings.cancel),
      ),
      FilledButton(
        key: const Key('rename-save'),
        onPressed: () => Navigator.of(context).pop(_c.text.trim()),
        child: const Text(Strings.save),
      ),
    ],
  );
}
