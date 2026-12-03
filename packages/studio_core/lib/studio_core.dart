/// Shared services for every studio app and game.
///
/// Owned by the `platform-core` agent. Apps and games depend on this package
/// and must not copy or fork it.
library;

export 'src/ads/ad_unit_ids.dart';
export 'src/ads/ads_service.dart';
export 'src/ads/banner_slot.dart';
export 'src/ads/content_banner.dart';
export 'src/ads/interstitial_pacer.dart';
export 'src/analytics/analytics_service.dart';
export 'src/bootstrap.dart';
export 'src/consent/consent_service.dart';
export 'src/licenses/studio_licenses.dart';
export 'src/session/session_tracker.dart';
export 'src/settings/studio_settings_tiles.dart';
