/// Fakes for widget and unit tests in ads-free apps.
///
/// `import 'package:studio_base/testing.dart';`
/// (`package:studio_core/testing.dart` re-exports everything here.)
library;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'studio_base.dart';

class FakeSessionTracker implements SessionTracker {
  FakeSessionTracker({this.firstSession = false});

  bool firstSession;

  @override
  bool get isFirstSession => firstSession;

  @override
  Future<void> start() async {}
}

class RecordingAnalyticsService implements AnalyticsService {
  final List<String> events = [];

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) =>
      events.add(name);

  @override
  void logScreen(String screenName) => events.add('screen:$screenName');
}

/// Mocks the storage behind the real [PrefsSessionTracker], so tests can use
/// the production tracker (which reports "first session" until `start()`)
/// without depending on `shared_preferences` themselves. 0 means a fresh
/// install.
@visibleForTesting
void mockPreviousSessions(int previousSessions) {
  // This library is test-only support (never imported by app code).
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.setMockInitialValues({
    if (previousSessions > 0) 'studio.session_count': previousSessions,
  });
}

/// Fully faked [StudioBaseServices] for tests of ads-free apps.
StudioBaseServices fakeStudioBaseServices({bool firstSession = false}) =>
    StudioBaseServices(
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: firstSession),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
