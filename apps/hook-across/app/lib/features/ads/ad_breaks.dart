import 'package:studio_core/studio_core.dart';

/// The only interstitial placement in Hook Across: leaving the Result screen
/// after the session's 2nd or later conversion (spec.md "Ads" table).
///
/// The shared pacer enforces the 90 s gap but would allow an interstitial
/// 90 s into a first session. The spec says never in the first session, so
/// that rule is added here, as in yarn-runway.
class AdBreaks {
  AdBreaks(this.services);

  final StudioServices services;
  int _conversions = 0;

  /// Conversions run in this app session.
  int get conversionsThisSession => _conversions;

  void recordConversion() => _conversions++;

  bool _suppressed = false;

  /// Runs [pop] (a programmatic pop, e.g. clearing the stack for text shared
  /// in from another app) without counting it as the user leaving Result.
  /// An interstitial there would greet the user as they arrive (QA D5).
  void withoutBreak(void Function() pop) {
    _suppressed = true;
    try {
      pop();
    } finally {
      _suppressed = false;
    }
  }

  Future<bool> leftResult() async {
    if (_suppressed) return false;
    if (_conversions < 2) return false;
    if (services.session.isFirstSession) return false;
    return services.ads.maybeShowInterstitial(isFirstSession: false);
  }
}
