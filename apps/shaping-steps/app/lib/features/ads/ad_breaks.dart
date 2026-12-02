import 'package:studio_core/studio_core.dart';

/// Requests an interstitial at a natural break (spec.md "Ads" table).
///
/// The spec says interstitials are **never** shown in the first session.
/// The shared pacer would allow one after 90 s of a first session, so this
/// app adds the stricter rule here. Never call this from Work mode.
Future<void> naturalBreak(StudioServices services) async {
  if (services.session.isFirstSession) return;
  await services.ads.maybeShowInterstitial(isFirstSession: false);
}
