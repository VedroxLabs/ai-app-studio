import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_app_noads/app/strings.dart';
import 'package:studio_app_noads/app/studio_app.dart';
import 'package:studio_base/studio_base.dart';
import 'package:studio_base/testing.dart';

void main() {
  setUp(rootBundle.clear);

  testWidgets('boots to home and lists content', (tester) async {
    await tester.pumpWidget(StudioApp(services: fakeStudioBaseServices()));
    await tester.pumpAndSettle();
    expect(find.text('Sample item one'), findsOneWidget);
  });

  testWidgets('settings has privacy policy and licences, no ad options', (
    tester,
  ) async {
    await tester.pumpWidget(StudioApp(services: fakeStudioBaseServices()));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text('Privacy options'), findsNothing);
  });

  testWidgets('opens an item and comes back', (tester) async {
    await tester.pumpWidget(StudioApp(services: fakeStudioBaseServices()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sample item one'));
    await tester.pumpAndSettle();
    expect(find.textContaining('original content set'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Sample item two'), findsOneWidget);
  });

  testWidgets('real startup order with the production session tracker', (
    tester,
  ) async {
    mockPreviousSessions(2);
    final services = StudioBaseServices(
      analytics: RecordingAnalyticsService(),
      session: PrefsSessionTracker(),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    await StudioBaseBootstrap(services).run();
    expect(services.session.isFirstSession, isFalse);
  });
}
