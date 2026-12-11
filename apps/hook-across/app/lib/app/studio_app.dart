import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/engine/engine.dart';
import '../features/home/patterns_screen.dart';
import '../features/share/share_channel.dart';
import '../features/storage/app_store.dart';
import 'app_config.dart';
import 'app_scope.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatefulWidget {
  const StudioApp({super.key, required this.services, this.share});

  final StudioServices services;

  /// Share intake/export. Defaults to the Android method channel.
  final ShareChannel? share;

  @override
  State<StudioApp> createState() => _StudioAppState();
}

class _StudioAppState extends State<StudioApp> {
  late final Future<AppScope> _scope = _load();

  Future<AppScope> _load() async {
    final results = await Future.wait<Object>([
      AppStore.load(),
      rootBundle.loadString('assets/terms.json'),
    ]);
    final table = TermTable.fromJson(
      jsonDecode(results[1] as String) as Map<String, dynamic>,
    );
    return AppScope(
      services: widget.services,
      store: results[0] as AppStore,
      engine: Engine(table),
      share: widget.share ?? PlatformShareChannel(),
    );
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
          if (scope != null) return PatternsScreen(scope: scope);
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
