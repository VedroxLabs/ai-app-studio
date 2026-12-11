import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/studio_app.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Credits bundled assets (Material Icons font, CC BY 4.0) on the licence page.
  registerStudioLicenses();
  registerFontLicenses();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  final services = StudioServices.production(
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
    maxAdContentRating: AppConfig.maxAdContentRating,
  );
  // Start the UI right away and gather consent in the background, so the
  // first frame is never blocked by the network. Ads stay off until
  // bootstrap finishes and consent allows them.
  runApp(StudioApp(services: services));
  await StudioBootstrap(services).run();
}

/// Noto Sans Devanagari is bundled under the SIL OFL 1.1 (ASSETS.md); its
/// licence text is listed on the "Open-source licences" page.
void registerFontLicenses() {
  LicenseRegistry.addLicense(() async* {
    final text = await rootBundle.loadString('assets/fonts/OFL.txt');
    yield LicenseEntryWithLineBreaks(const ['Noto Sans Devanagari'], text);
  });
}
