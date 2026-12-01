import 'package:shared_preferences/shared_preferences.dart';

/// Tracks whether this is the user's first session. Ad rules depend on it.
abstract class SessionTracker {
  /// True during the very first app session after install.
  bool get isFirstSession;

  /// Loads state and counts this launch as a session.
  Future<void> start();
}

class PrefsSessionTracker implements SessionTracker {
  static const _key = 'studio.session_count';

  int _previousSessions = 0;

  @override
  bool get isFirstSession => _previousSessions == 0;

  @override
  Future<void> start() async {
    final prefs = await SharedPreferences.getInstance();
    _previousSessions = prefs.getInt(_key) ?? 0;
    await prefs.setInt(_key, _previousSessions + 1);
  }
}
