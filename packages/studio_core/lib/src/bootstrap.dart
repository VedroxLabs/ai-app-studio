import 'package:flutter/foundation.dart';

import 'ads/ads_service.dart';
import 'analytics/analytics_service.dart';
import 'consent/consent_service.dart';
import 'licenses/studio_licenses.dart';
import 'session/session_tracker.dart';

/// Everything an app needs from the shared core, created once at startup.
class StudioServices {
  StudioServices({
    required this.consent,
    required this.ads,
    required this.analytics,
    required this.session,
    required this.privacyPolicyUrl,
  });

  /// Production services. [privacyPolicyUrl] must be the app's public policy.
  factory StudioServices.production({required String privacyPolicyUrl}) =>
      StudioServices(
        consent: const UmpConsentService(),
        ads: GoogleAdsService(),
        analytics: const DebugAnalyticsService(),
        session: PrefsSessionTracker(),
        privacyPolicyUrl: privacyPolicyUrl,
      );

  final ConsentService consent;
  final AdsService ads;
  final AnalyticsService analytics;
  final SessionTracker session;
  final String privacyPolicyUrl;
}

/// Startup sequence. The order is a compliance requirement:
/// 1. session tracking (local only),
/// 2. consent gathering (UMP),
/// 3. ads SDK initialisation, **only** if consent allows it.
class StudioBootstrap {
  const StudioBootstrap(this.services);

  final StudioServices services;

  Future<void> run() async {
    // Local only, no network: make sure bundled-asset licences (Material
    // Icons, CC BY 4.0) appear on the licence page even if main() did not
    // call registerStudioLicenses(). Idempotent.
    registerStudioLicenses();
    await services.session.start();
    await services.consent.gatherConsent();
    if (await services.consent.canRequestAds()) {
      try {
        await services.ads.initialize();
      } catch (e) {
        // Ads must never crash the app.
        debugPrint('Ads init failed: $e');
      }
    }
    services.analytics.logEvent('app_start', {
      'first_session': services.session.isFirstSession,
      'ads_ready': services.ads.isReady,
    });
  }

  /// Shows the UMP privacy options form, then applies the user's choice for
  /// the rest of the session (see [applyConsent]). [StudioSettingsTiles] uses
  /// this for its "Privacy options" tile.
  Future<void> showPrivacyOptions() async {
    await services.consent.showPrivacyOptions();
    await applyConsent();
  }

  /// Re-reads consent and applies it to ads immediately: if ads may no longer
  /// be requested they are disabled at once (banners removed, interstitials
  /// and rewarded ads refused); if consent now allows ads they are enabled.
  Future<void> applyConsent() async {
    bool allowed;
    try {
      allowed = await services.consent.canRequestAds();
    } catch (e) {
      // Any doubt: ads off.
      debugPrint('Consent check failed: $e');
      allowed = false;
    }
    if (!allowed) {
      await services.ads.disable();
      return;
    }
    if (services.ads.isReady) return;
    try {
      await services.ads.initialize();
    } catch (e) {
      debugPrint('Ads init failed: $e');
    }
  }
}
