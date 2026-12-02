import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../features/menu/menu_screen.dart';
import 'app_config.dart';

class StudioGameApp extends StatelessWidget {
  const StudioGameApp({super.key, required this.services});

  final StudioServices services;

  /// Visual identity comes from asset-art. Record the palette in ASSETS.md.
  static const Color seed = Color(0xFF7A4FD6);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: seed,
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      home: MenuScreen(services: services),
    );
  }
}
