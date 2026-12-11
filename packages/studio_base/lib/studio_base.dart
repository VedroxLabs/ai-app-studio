/// Ads-free shared core for every studio app.
///
/// Owned by the `platform-core` agent. Paid / ads-free apps depend on this
/// package only, so `google_mobile_ads` and UMP stay out of their dependency
/// graph and merged manifest. Ad-supported apps depend on `studio_core`,
/// which re-exports everything here. Apps must not copy or fork it.
library;

export 'src/analytics/analytics_service.dart';
export 'src/base_services.dart';
export 'src/licenses/studio_licenses.dart';
export 'src/session/session_tracker.dart';
export 'src/settings/studio_base_settings_tiles.dart';
export 'src/settings/studio_settings_labels.dart';
