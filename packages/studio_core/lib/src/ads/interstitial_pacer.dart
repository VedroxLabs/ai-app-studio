/// Decides whether an interstitial may be shown right now.
///
/// Encodes the studio's ad-placement policy (see
/// `checklists/pre-submission-policy.md`, section C):
/// * never during the first session's first screen,
/// * at least [minInterval] between interstitials (default 90 s),
/// * at most [maxPerSession] per session.
class InterstitialPacer {
  InterstitialPacer({
    this.minInterval = const Duration(seconds: 90),
    this.maxPerSession = 6,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Duration minInterval;
  final int maxPerSession;
  final DateTime Function() _clock;

  DateTime? _lastShown;
  DateTime? _sessionStart;
  int _shownThisSession = 0;

  /// Call when a session begins (app start or resume after a long pause).
  void startSession() {
    _sessionStart = _clock();
    _shownThisSession = 0;
  }

  /// Whether an interstitial may be shown at a natural break now.
  ///
  /// [isFirstSession] comes from [SessionTracker]. In the first session we
  /// also wait [minInterval] from session start, so the user sees real
  /// content before any full-screen ad.
  bool canShow({required bool isFirstSession}) {
    final now = _clock();
    if (_shownThisSession >= maxPerSession) return false;
    final last = _lastShown;
    if (last != null && now.difference(last) < minInterval) return false;
    if (isFirstSession) {
      final start = _sessionStart;
      if (start == null || now.difference(start) < minInterval) return false;
    }
    return true;
  }

  /// Record that an interstitial was shown.
  void recordShown() {
    _lastShown = _clock();
    _shownThisSession++;
  }
}
