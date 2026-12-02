// QA-added: production start-up order. main.dart calls runApp() first and
// StudioBootstrap afterwards, so Projects is built before ads are ready.
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';
import 'package:yarn_runway/app/studio_app.dart';

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets(
    'returning user: Projects banner appears once bootstrap finishes',
    (tester) async {
      final services = fakeStudioServices();
      await tester.pumpWidget(StudioApp(services: services));
      await tester.pumpAndSettle();
      expect((services.ads as FakeAdsService).bannersCreated, 0);
      await StudioBootstrap(services).run();
      await tester.pumpAndSettle();
      expect((services.ads as FakeAdsService).bannersCreated, 1);
    },
  );

  testWidgets(
    'first session: still no Projects banner after bootstrap finishes',
    (tester) async {
      final services = fakeStudioServices(firstSession: true);
      await tester.pumpWidget(StudioApp(services: services));
      await tester.pumpAndSettle();
      await StudioBootstrap(services).run();
      await tester.pumpAndSettle();
      expect((services.ads as FakeAdsService).bannersCreated, 0);
    },
  );
}
