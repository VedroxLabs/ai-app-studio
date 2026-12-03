import 'package:studio_core/studio_core.dart';

/// The only interstitial placement in Round Repeat: leaving the Seam view
/// after an export in that visit (spec.md "Ads" table).
///
/// The shared pacer enforces the 90 s gap but would allow an interstitial
/// 90 s into a first session. The spec says never in the first session, so
/// that rule is added here.
Future<bool> leftSeamView(StudioServices services, {required bool exported}) {
  if (!exported || services.session.isFirstSession) {
    return Future.value(false);
  }
  return services.ads.maybeShowInterstitial(isFirstSession: false);
}
