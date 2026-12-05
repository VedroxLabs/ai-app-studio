import 'package:flutter_test/flutter_test.dart';
import 'package:studio_base/studio_base.dart';
import 'package:studio_base/testing.dart';

void main() {
  test('bootstrap starts the session and logs app_start', () async {
    final analytics = RecordingAnalyticsService();
    final services = StudioBaseServices(
      analytics: analytics,
      session: FakeSessionTracker(firstSession: true),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    await StudioBaseBootstrap(services).run();
    expect(analytics.events, ['app_start']);
  });

  test('production tracker counts sessions', () async {
    mockPreviousSessions(0);
    final services = StudioBaseServices.production(
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    expect(services.session.isFirstSession, isTrue);
    await StudioBaseBootstrap(services).run();
    expect(services.session.isFirstSession, isTrue);

    final next = PrefsSessionTracker();
    await next.start();
    expect(next.isFirstSession, isFalse);
  });
}
