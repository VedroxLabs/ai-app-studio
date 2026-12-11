import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import 'app/app_config.dart';
import 'app/studio_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Credits bundled assets (Material Icons font, CC BY 4.0) on the licence page.
  registerStudioLicenses();
  final services = StudioBaseServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  // Ads-free: no consent form and no ads SDK. Bootstrap is local only.
  runApp(StudioApp(services: services));
  await StudioBaseBootstrap(services).run();
}
