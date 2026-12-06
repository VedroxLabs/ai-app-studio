import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/cameras/cameras_screen.dart';
import '../features/engine/content.dart';
import '../features/platform/device.dart';
import '../features/platform/notifications.dart';
import '../features/storage/app_store.dart';
import 'app_config.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatefulWidget {
  const StudioApp({
    super.key,
    required this.services,
    this.clock,
    this.haptics,
    this.screen,
    this.reminders,
  });

  final StudioServices services;

  /// Device seams. Tests pass fakes; production uses the defaults.
  final Clock? clock;
  final Haptics? haptics;
  final ScreenAwake? screen;
  final ReminderScheduler? reminders;

  @override
  State<StudioApp> createState() => _StudioAppState();
}

class _StudioAppState extends State<StudioApp> with WidgetsBindingObserver {
  late final Future<AppScope> _scope = _load();
  AppScope? _loaded;

  Future<AppScope> _load() async {
    final results = await Future.wait<Object>([
      AppStore.load(),
      rootBundle.loadString('assets/formats.json'),
      rootBundle.loadString('assets/drill_sizes.json'),
    ]);
    final scope = AppScope(
      services: widget.services,
      store: results[0] as AppStore,
      content: Content.parse(
        formats: results[1] as String,
        drills: results[2] as String,
      ),
      clock: widget.clock ?? DateTime.now,
      haptics: widget.haptics ?? const SystemHaptics(),
      screen: widget.screen ?? const PlatformScreenAwake(),
      reminders: widget.reminders ?? LocalReminderScheduler(),
    );
    if (!mounted) {
      scope.dispose();
    } else {
      _loaded = scope;
    }
    return scope;
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Back from another app: show the right remainder at once.
    if (state == AppLifecycleState.resumed) _loaded?.countdown.tick();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _loaded?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: FutureBuilder<AppScope>(
        future: _scope,
        builder: (context, snapshot) {
          final scope = snapshot.data;
          if (scope != null) {
            // Designer first [B2]: with no camera saved, the app opens on
            // the Designer.
            return CamerasScreen(
              scope: scope,
              openDesigner: scope.store.cameras.isEmpty,
            );
          }
          return Scaffold(
            body: Center(
              child: snapshot.hasError
                  ? const Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(Strings.loadError),
                    )
                  : const CircularProgressIndicator(),
            ),
          );
        },
      ),
    );
  }
}
