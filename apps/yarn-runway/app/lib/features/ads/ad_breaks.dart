import 'package:studio_core/studio_core.dart';

/// The only interstitial placement in Yarn Runway: leaving the Verdict
/// screen (spec.md "Ads" table).
///
/// The shared pacer enforces the 90 s gap but would allow an interstitial
/// 90 s into a first session. The spec says never in the first session, so
/// that rule is added here.
Future<void> leftVerdict(StudioServices services) async {
  if (services.session.isFirstSession) return;
  await services.ads.maybeShowInterstitial(isFirstSession: false);
}
