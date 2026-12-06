import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/home/projects_screen.dart';
import '../features/storage/app_store.dart';
import 'app_config.dart';
import 'strings.dart';
import 'theme.dart';

class StudioApp extends StatefulWidget {
  const StudioApp({super.key, required this.services});

  final StudioServices services;

  @override
  State<StudioApp> createState() => _StudioAppState();
}

class _StudioAppState extends State<StudioApp> {
  late final Future<AppStore> _store = AppStore.load();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: FutureBuilder<AppStore>(
        future: _store,
        builder: (context, snapshot) {
          final store = snapshot.data;
          if (store != null) {
            return ProjectsScreen(services: widget.services, store: store);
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
