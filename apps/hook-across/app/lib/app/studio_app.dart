import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/home/home_screen.dart';
import 'app_config.dart';
import 'theme.dart';

class StudioApp extends StatelessWidget {
  const StudioApp({super.key, required this.services});

  final StudioServices services;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      home: HomeScreen(services: services),
    );
  }
}
