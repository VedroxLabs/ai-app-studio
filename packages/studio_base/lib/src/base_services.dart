import 'analytics/analytics_service.dart';
import 'licenses/studio_licenses.dart';
import 'session/session_tracker.dart';

/// The ads-free shared services, created once at startup.
///
/// Ads-free apps use this directly. `StudioServices` in `studio_core` extends
/// it with consent and ads, so widgets that take [StudioBaseServices] work in
/// both kinds of app.
class StudioBaseServices {
  StudioBaseServices({
    required this.analytics,
    required this.session,
    required this.privacyPolicyUrl,
  });

  /// Production services. [privacyPolicyUrl] must be the app's public policy.
  factory StudioBaseServices.production({required String privacyPolicyUrl}) =>
      StudioBaseServices(
        analytics: const DebugAnalyticsService(),
        session: PrefsSessionTracker(),
        privacyPolicyUrl: privacyPolicyUrl,
      );

  final AnalyticsService analytics;
  final SessionTracker session;
  final String privacyPolicyUrl;
}

/// Startup sequence for ads-free apps: licences, then session tracking
/// (local only). No consent form, no ads, no network.
///
/// Ad-supported apps use `StudioBootstrap` from `studio_core` instead.
class StudioBaseBootstrap {
  const StudioBaseBootstrap(this.services);

  final StudioBaseServices services;

  Future<void> run() async {
    registerStudioLicenses();
    await services.session.start();
    services.analytics.logEvent('app_start', {
      'first_session': services.session.isFirstSession,
    });
  }
}
