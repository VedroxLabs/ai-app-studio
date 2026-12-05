import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/float_rule_app.dart';
import 'app/orientation.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lists the Material Icons font (CC BY 4.0) on the licences page.
  registerStudioLicenses();
  await lockPortrait();
  final services = StudioServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  // UI starts at once; consent and ads follow in the background. Ads stay
  // off until bootstrap finishes and consent allows them.
  runApp(FloatRuleApp(services: services));
  await StudioBootstrap(services).run();
}
