import 'package:studio_core/studio_core.dart';

/// The only interstitial placement in Soup Count: leaving Batch detail,
/// and only if a run or clip test was saved during that visit (spec "Ads").
///
/// The shared pacer enforces the 90 s gap but would allow an interstitial
/// 90 s into a first session; the spec says never in the first session, so
/// that rule is added here.
class AdBreaks {
  AdBreaks(this.services);

  final StudioServices services;

  Future<bool> leftDetail({required bool savedSomething}) async {
    if (!savedSomething) return false;
    if (services.session.isFirstSession) return false;
    return services.ads.maybeShowInterstitial(isFirstSession: false);
  }
}
