import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/app/studio_app.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

Future<StudioServices> readyServices({bool firstSession = false}) async {
  final services = fakeStudioServices(firstSession: firstSession);
  await services.ads.initialize();
  return services;
}

FakeAdsService adsOf(StudioServices s) => s.ads as FakeAdsService;

Future<void> boot(WidgetTester tester, StudioServices services) async {
  await tester.pumpWidget(StudioApp(services: services));
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) async {
  final finder = find.text(text);
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// Home -> example -> Make plan -> Plan result.
Future<void> makeExamplePlan(WidgetTester tester) async {
  await tapText(tester, Strings.tryExample);
  await tapText(tester, Strings.calculate);
}

Future<void> advance(WidgetTester tester, int times) async {
  for (var i = 0; i < times; i++) {
    await tester.tap(find.byKey(const Key('work-tap-area')));
    await tester.pumpAndSettle();
  }
}

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('boots to an empty home with an example', (tester) async {
    await boot(tester, await readyServices());
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(find.text(Strings.emptyExample), findsOneWidget);
    expect(find.text(Strings.newPlan), findsOneWidget);
  });

  testWidgets('create and save a plan from the example', (tester) async {
    await boot(tester, await readyServices());
    await makeExamplePlan(tester);
    expect(
      find.text('Dec 1 at each end every 7th row ×4, then every 6th row ×2'),
      findsOneWidget,
    );
    expect(find.textContaining('the last on row 40 of 40'), findsOneWidget);
    await tapText(tester, Strings.savePlan);
    expect(find.text('60 → 48 sts over 40 rows'), findsOneWidget);
    expect(find.text('Row 1 of 40'), findsOneWidget);
  });

  testWidgets('a plan typed in by hand, using the New plan button', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.newPlan);
    await tapText(tester, Strings.modeInRow);
    await tester.enterText(find.byKey(const Key('field-start')), '64');
    await tester.enterText(find.byKey(const Key('field-target')), '72');
    await tapText(tester, Strings.fabricRound);
    await tapText(tester, Strings.calculate);
    expect(find.text('*K8, M1; rep from * 8 times'), findsOneWidget);
  });

  testWidgets('AC3: impossible input shows an error, not a plan', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.newPlan);
    await tester.enterText(find.byKey(const Key('field-start')), '80');
    await tester.enterText(find.byKey(const Key('field-target')), '50');
    await tester.enterText(find.byKey(const Key('field-rows')), '10');
    await tapText(tester, Strings.calculate);
    expect(find.byKey(const Key('plan-error')), findsOneWidget);
    expect(find.text(Strings.errTooFewRows(30, 15, 10)), findsOneWidget);
    expect(find.text(Strings.resultTitle), findsNothing);
  });

  testWidgets('over-limit input shows an error, not a plan', (tester) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.newPlan);
    await tester.enterText(find.byKey(const Key('field-start')), '9999');
    await tester.enterText(find.byKey(const Key('field-target')), '1');
    await tester.enterText(find.byKey(const Key('field-rows')), '9999');
    await tapText(tester, Strings.placeOneEdge);
    await tapText(tester, Strings.calculate);
    expect(find.byKey(const Key('plan-error')), findsOneWidget);
    expect(find.text(Strings.errStitchesOverLimit(2000)), findsOneWidget);
    expect(find.text(Strings.resultTitle), findsNothing);
  });

  testWidgets('work mode: advance, undo, and no ads', (tester) async {
    final services = await readyServices();
    await boot(tester, services);
    await makeExamplePlan(tester);
    final bannersBefore = adsOf(services).bannersCreated;
    await tapText(tester, Strings.startWorking);
    expect(find.text('Row 1 of 40'), findsOneWidget);
    expect(find.text('Next shaping: row 7 (in 6)'), findsOneWidget);
    await advance(tester, 6);
    expect(find.text('Row 7 of 40'), findsOneWidget);
    expect(find.text('Dec 1 at each end'), findsOneWidget);
    await advance(tester, 1);
    expect(find.text('Row 8 of 40'), findsOneWidget);
    await tester.tap(find.byTooltip(Strings.undo));
    await tester.pumpAndSettle();
    expect(find.text('Row 7 of 40'), findsOneWidget);
    expect(adsOf(services).bannersCreated, bannersBefore);
    expect(find.byType(BannerSlot), findsNothing);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('AC5: progress survives recreating the app', (tester) async {
    await boot(tester, await readyServices());
    await makeExamplePlan(tester);
    await tapText(tester, Strings.startWorking);
    await advance(tester, 11);
    expect(find.text('Row 12 of 40'), findsOneWidget);

    // Tear the app down and start it again from storage.
    await tester.pumpWidget(const SizedBox());
    SharedPreferences.resetStatic();
    await boot(tester, await readyServices());
    expect(find.text('Row 12 of 40'), findsOneWidget);
    await tapText(tester, '60 → 48 sts over 40 rows');
    await tapText(tester, Strings.continueWorking);
    expect(find.text('Row 12 of 40'), findsOneWidget);
  });

  testWidgets('finishing a plan celebrates; the ad waits until Work mode '
      'is left', (tester) async {
    final services = await readyServices();
    await boot(tester, services);
    await tapText(tester, Strings.newPlan);
    await tapText(tester, Strings.modeInRow);
    await tester.enterText(find.byKey(const Key('field-start')), '10');
    await tester.enterText(find.byKey(const Key('field-target')), '12');
    await tapText(tester, Strings.fabricRound);
    await tapText(tester, Strings.calculate);
    await tapText(tester, Strings.startWorking);
    expect(find.text('Step 1 of 2'), findsOneWidget);
    await advance(tester, 2);
    expect(find.text(Strings.completeTitle), findsOneWidget);
    expect(adsOf(services).interstitialsShown, 0);
    await tapText(tester, Strings.backToPlans);
    expect(find.text(Strings.planDone), findsOneWidget);
    expect(adsOf(services).interstitialsShown, 1);
  });

  testWidgets('saving a plan is a natural break for an interstitial', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    await makeExamplePlan(tester);
    await tapText(tester, Strings.savePlan);
    expect(adsOf(services).interstitialsShown, 1);
  });

  testWidgets('no interstitial in the first session, even after 90 s', (
    tester,
  ) async {
    final services = fakeStudioServices(firstSession: true);
    // A pacer whose clock says the session started long ago.
    var now = DateTime(2026, 12, 2, 10);
    final ads = FakeAdsService(pacer: InterstitialPacer(clock: () => now));
    final strict = StudioServices(
      consent: services.consent,
      ads: ads,
      analytics: services.analytics,
      session: services.session,
      privacyPolicyUrl: services.privacyPolicyUrl,
    );
    await ads.initialize();
    now = now.add(const Duration(minutes: 10));
    await boot(tester, strict);
    await makeExamplePlan(tester);
    await tapText(tester, Strings.savePlan);
    expect(ads.interstitialsShown, 0);
  });

  testWidgets('no interstitial in a fresh first session', (tester) async {
    final services = await readyServices(firstSession: true);
    await boot(tester, services);
    await makeExamplePlan(tester);
    await tapText(tester, Strings.savePlan);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('no banner on the first screen of the first session', (
    tester,
  ) async {
    final services = await readyServices(firstSession: true);
    await boot(tester, services);
    expect(adsOf(services).bannersCreated, 0);
  });

  testWidgets('returning user gets a banner slot on home', (tester) async {
    final services = await readyServices();
    await boot(tester, services);
    expect(adsOf(services).bannersCreated, 1);
  });

  testWidgets('settings: policy, licences, credits and terminology', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text(Strings.credits), findsOneWidget);
    await tapText(tester, Strings.terminologyUk);
    await tester.pageBack();
    await tester.pumpAndSettle();

    await tapText(tester, Strings.newPlan);
    await tapText(tester, Strings.modeButtonholes);
    await tester.enterText(find.byKey(const Key('field-band')), '100');
    await tester.enterText(find.byKey(const Key('field-holes')), '7');
    await tapText(tester, Strings.calculate);
    expect(find.textContaining('cast off 2'), findsWidgets);
  });

  testWidgets('every screen fits a small phone at 1.3x text', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await boot(tester, await readyServices());
    await makeExamplePlan(tester);
    await tapText(tester, Strings.startWorking);
    await advance(tester, 6);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, Strings.newPlan);
    await tapText(tester, Strings.modeButtonholes);
    expect(tester.takeException(), isNull);
  });
}
