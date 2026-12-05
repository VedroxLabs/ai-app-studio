// Added by qa (gate attempt 1): dark-mode smoke test over every screen.
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('dark mode: every screen renders without exceptions', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    final services = fakeStudioServices(firstSession: false);
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();

    // Plans (home), empty state.
    expect(find.text(Strings.tryExample), findsOneWidget);
    // New plan -> Plan result.
    await _tap(tester, find.text(Strings.tryExample));
    await _tap(tester, find.text(Strings.calculate));
    expect(find.byKey(const Key('plan-summary')), findsOneWidget);
    // Work mode.
    await _tap(tester, find.text(Strings.startWorking));
    expect(find.byKey(const Key('work-progress')), findsOneWidget);
    await _tap(tester, find.byKey(const Key('work-tap-area')));
    // Back to Plans, then Settings.
    await tester.pageBack();
    await tester.pumpAndSettle();
    await _tap(tester, find.byTooltip(Strings.settingsTitle));
    expect(find.text(Strings.credits), findsWidgets);
    expect(tester.takeException(), isNull);
  });
}
