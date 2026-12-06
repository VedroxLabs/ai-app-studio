import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import 'app/app_config.dart';
import 'app/boiler_shift_app.dart';
import 'app/orientation.dart';
import 'features/ads/ad_breaks.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Lists the Material Icons font (CC BY 4.0) on the licences page.
  registerStudioLicenses();
  await lockLandscape();
  // Same services as StudioServices.production, with the interstitial
  // pacer set to the spec's 180 s gap (Google test ad IDs by default).
  final services = StudioServices(
    consent: const UmpConsentService(),
    ads: GoogleAdsService(
      pacer: InterstitialPacer(minInterval: AdBreaks.minGap),
    ),
    analytics: const DebugAnalyticsService(),
    session: PrefsSessionTracker(),
    privacyPolicyUrl: AppConfig.privacyPolicyUrl,
  );
  // UI starts at once; consent and ads follow in the background. Ads stay
  // off until bootstrap finishes and consent allows them.
  runApp(BoilerShiftApp(services: services));
  await StudioBootstrap(services).run();
}
