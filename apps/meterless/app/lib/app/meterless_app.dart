import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/audio/sfx.dart';
import '../features/home/home_screen.dart';
import '../features/progress/progress_store.dart';
import '../game/content.dart';
import 'app_config.dart';
import 'game_context.dart';
import 'strings.dart';
import 'theme.dart';

class MeterlessApp extends StatefulWidget {
  const MeterlessApp({
    super.key,
    required this.services,
    this.store,
    this.content,
    this.sfx,
    this.clock,
  });

  final StudioServices services;

  /// Injected in tests; loaded from storage and assets otherwise.
  final ProgressStore? store;
  final Content? content;
  final Sfx? sfx;
  final DateTime Function()? clock;

  @override
  State<MeterlessApp> createState() => _MeterlessAppState();
}

class _MeterlessAppState extends State<MeterlessApp> {
  late final Future<GameContext> _context = _load();

  Future<GameContext> _load() async {
    final store = widget.store ?? await ProgressStore.load();
    final content = widget.content ?? await Content.load(rootBundle);
    return GameContext(
      services: widget.services,
      store: store,
      content: content,
      sfx: widget.sfx ?? AudioSfx(enabled: () => store.sound),
      clock: widget.clock,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      themeMode: ThemeMode.light,
      home: FutureBuilder<GameContext>(
        future: _context,
        builder: (context, snapshot) {
          final ctx = snapshot.data;
          if (ctx != null) return HomeScreen(ctx: ctx);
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
