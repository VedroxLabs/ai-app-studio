import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/batches/batches_screen.dart';
import '../features/engine/formats.dart';
import '../features/reminders/reminders.dart';
import '../features/storage/app_settings.dart';
import '../features/storage/ledger_store.dart';
import 'app_config.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatefulWidget {
  const StudioApp({
    super.key,
    required this.services,
    this.reminderScheduler,
    this.clock,
    this.monotonic,
  });

  final StudioServices services;

  /// Dump reminders' platform side. Null turns the feature off.
  final ReminderScheduler? reminderScheduler;

  /// Wall clock (tests pass a fake).
  final DateTime Function()? clock;

  /// Monotonic clock for the clip-test stopwatch (tests pass a fake).
  final Duration Function()? monotonic;

  @override
  State<StudioApp> createState() => _StudioAppState();
}

class _StudioAppState extends State<StudioApp> {
  late final Future<AppScope> _scope = _load();

  Future<AppScope> _load() async {
    final raw = await rootBundle.loadString('assets/formats.json');
    final results = await Future.wait<Object>([
      LedgerStore.load(),
      AppSettings.load(FormatTable.defaultsFromJson(raw)),
    ]);
    final settings = results[1] as AppSettings;
    final scheduler = widget.reminderScheduler;
    return AppScope(
      services: widget.services,
      store: results[0] as LedgerStore,
      settings: settings,
      reminders: scheduler == null
          ? null
          : Reminders(scheduler, settings, clock: widget.clock),
      clock: widget.clock,
      monotonic: widget.monotonic,
    );
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: FutureBuilder<AppScope>(
        future: _scope,
        builder: (context, snapshot) {
          final scope = snapshot.data;
          if (scope != null) return BatchesScreen(scope: scope);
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
