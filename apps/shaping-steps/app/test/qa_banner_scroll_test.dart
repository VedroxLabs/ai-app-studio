// Added by qa (gate attempt 4): the Plan result banner lives in a lazy
// ListView. Scrolling it off screen and back must not request a new banner
// (user-driven ad refresh, AdMob 30 s minimum).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('scrolling Plan result does not re-request its banner', (
    tester,
  ) async {
    final services = fakeStudioServices(firstSession: false);
    await services.ads.initialize();
    final ads = services.ads as FakeAdsService;
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();

    await tester.tap(find.text(Strings.tryExample));
    await tester.pumpAndSettle();
    final calc = find.text(Strings.calculate);
    await tester.ensureVisible(calc);
    await tester.pumpAndSettle();
    await tester.tap(calc);
    await tester.pumpAndSettle();

    final banner = find.byKey(const Key('result-banner-area'));
    expect(banner, findsOneWidget);
    final before = ads.bannersCreated;
    final list = find.byType(ListView).first;
    for (var i = 0; i < 5; i++) {
      await tester.fling(list, const Offset(0, -3000), 3000);
      await tester.pumpAndSettle();
      await tester.fling(list, const Offset(0, 3000), 3000);
      await tester.pumpAndSettle();
    }
    expect(banner, findsOneWidget);
    expect(ads.bannersCreated, before);
  });
}
