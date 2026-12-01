import 'package:flutter/foundation.dart';

/// Analytics facade.
///
/// The pilot has no Firebase project yet, so the default implementation only
/// logs in debug builds. When the Founder creates a Firebase project (free
/// Spark plan), platform-core adds a `FirebaseAnalyticsService` here. App
/// code does not change.
///
/// Rule: never log personal data or free-text user input.
abstract class AnalyticsService {
  void logEvent(String name, [Map<String, Object> params = const {}]);
  void logScreen(String screenName);
}

class DebugAnalyticsService implements AnalyticsService {
  const DebugAnalyticsService();

  @override
  void logEvent(String name, [Map<String, Object> params = const {}]) {
    if (kDebugMode) debugPrint('[analytics] $name $params');
  }

  @override
  void logScreen(String screenName) =>
      logEvent('screen_view', {'screen': screenName});
}
