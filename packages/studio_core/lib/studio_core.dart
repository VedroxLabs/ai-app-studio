/// Shared services for every ad-supported studio app and game.
///
/// Owned by the `platform-core` agent. Apps and games depend on this package
/// and must not copy or fork it.
///
/// Re-exports all of `package:studio_base/studio_base.dart` (analytics,
/// session tracking, licences, base settings tiles), so one import is enough.
/// Ads-free apps depend on `studio_base` directly instead, which keeps
/// `google_mobile_ads` and UMP out of their dependency graph.
library;

export 'package:studio_base/studio_base.dart';

export 'src/ads/ad_unit_ids.dart';
export 'src/ads/ads_service.dart';
export 'src/ads/banner_slot.dart';
export 'src/ads/content_banner.dart';
export 'src/ads/interstitial_pacer.dart';
export 'src/bootstrap.dart';
export 'src/consent/consent_service.dart';
export 'src/settings/studio_settings_tiles.dart';
