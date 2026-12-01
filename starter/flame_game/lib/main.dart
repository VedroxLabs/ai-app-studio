import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/studio_game_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final services = StudioServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  runApp(StudioGameApp(services: services));
  await StudioBootstrap(services).run();
}
