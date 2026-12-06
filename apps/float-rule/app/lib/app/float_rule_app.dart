import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/menu/menu_screen.dart';
import '../features/progress/progress_store.dart';
import '../game/level_catalog.dart';
import 'app_config.dart';
import 'game_context.dart';
import 'strings.dart';
import 'theme.dart';

class FloatRuleApp extends StatefulWidget {
  const FloatRuleApp({
    super.key,
    required this.services,
    this.store,
    this.catalog,
  });

  final StudioServices services;

  /// Injected in tests; loaded from storage and assets otherwise.
  final ProgressStore? store;
  final LevelCatalog? catalog;

  @override
  State<FloatRuleApp> createState() => _FloatRuleAppState();
}

class _FloatRuleAppState extends State<FloatRuleApp> {
  late final Future<GameContext> _context = _load();

  Future<GameContext> _load() async {
    final store = widget.store ?? await ProgressStore.load();
    final catalog = widget.catalog ?? await LevelCatalog.load(rootBundle);
    return GameContext(
      services: widget.services,
      store: store,
      catalog: catalog,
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
          if (ctx != null) return MenuScreen(ctx: ctx);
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
