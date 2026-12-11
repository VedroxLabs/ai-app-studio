import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../features/data/folio_controller.dart';
import '../features/home/home_shell.dart';
import '../features/platform/file_export.dart';
import '../features/welcome/welcome_screen.dart';
import 'app_config.dart';
import 'scope.dart';
import 'theme.dart';

class StudioApp extends StatelessWidget {
  const StudioApp({
    super.key,
    required this.services,
    required this.controller,
    this.files = const FileExport(),
  });

  final StudioBaseServices services;
  final FolioController controller;
  final FileExport files;

  @override
  Widget build(BuildContext context) {
    return FolioScope(
      controller: controller,
      files: files,
      child: ListenableBuilder(
        listenable: controller,
        builder: (context, _) => MaterialApp(
          title: AppConfig.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: switch (controller.themeMode) {
            'light' => ThemeMode.light,
            'dark' => ThemeMode.dark,
            _ => ThemeMode.system,
          },
          home: controller.onboarded
              ? HomeShell(services: services)
              : const WelcomeScreen(),
        ),
      ),
    );
  }
}
