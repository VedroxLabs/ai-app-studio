import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/progress/progress_store.dart';
import '../features/title/title_screen.dart';
import '../game/audio/game_audio.dart';
import '../game/content.dart';
import 'app_config.dart';
import 'game_context.dart';
import 'share.dart';
import 'strings.dart';
import 'theme.dart';

class CableHarpApp extends StatefulWidget {
  const CableHarpApp({
    super.key,
    required this.services,
    this.store,
    this.content,
    this.audio,
    this.sharer,
    this.clock,
  });

  final StudioServices services;

  /// Injected in tests; loaded from storage and assets otherwise.
  final ProgressStore? store;
  final Content? content;
  final GameAudio? audio;
  final MelodySharer? sharer;
  final DateTime Function()? clock;

  @override
  State<CableHarpApp> createState() => _CableHarpAppState();
}

class _CableHarpAppState extends State<CableHarpApp> {
  late final Future<GameContext> _context = _load();

  Future<GameContext> _load() async {
    final store = widget.store ?? await ProgressStore.load();
    final content = widget.content ?? await Content.load(rootBundle);
    final audio =
        widget.audio ??
        FlameGameAudio(musicOn: () => store.music, sfxOn: () => store.sfx);
    // Audio problems must never block the game.
    audio.preload().catchError((Object _) {});
    return GameContext(
      services: widget.services,
      store: store,
      content: content,
      audio: audio,
      sharer: widget.sharer,
      clock: widget.clock,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      themeMode: ThemeMode.dark,
      home: FutureBuilder<GameContext>(
        future: _context,
        builder: (context, snapshot) {
          final ctx = snapshot.data;
          if (ctx != null) return TitleScreen(ctx: ctx);
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: snapshot.hasError
                    ? const Text(
                        Strings.loadFailed,
                        textAlign: TextAlign.center,
                      )
                    : const Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 16),
                          Text(Strings.loading),
                        ],
                      ),
              ),
            ),
          );
        },
      ),
    );
  }
}
