import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/orientation.dart';
import 'app/studio_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await lockPortrait();
  // Credits bundled assets (Material Icons font, CC BY 4.0) on the licence page.
  registerStudioLicenses();
  final services = StudioServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  // Start the UI right away and gather consent in the background, so the
  // first frame is never blocked by the network. Ads stay off until
  // bootstrap finishes and consent allows them.
  // No reminder scheduler until compliance pre-approves the notification
  // permissions (AppConfig.dumpRemindersEnabled).
  runApp(StudioApp(services: services));
  await StudioBootstrap(services).run();
}
