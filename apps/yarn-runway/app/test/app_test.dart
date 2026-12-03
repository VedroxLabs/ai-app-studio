import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart'
    show ButtonStyleButton, Divider, FloatingActionButton;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';
import 'package:yarn_runway/app/strings.dart';
import 'package:yarn_runway/app/studio_app.dart';
import 'package:yarn_runway/features/home/projects_screen.dart';

Future<StudioServices> readyServices({
  bool firstSession = false,
  InterstitialPacer? pacer,
}) async {
  final base = fakeStudioServices(firstSession: firstSession);
  final services = pacer == null
      ? base
      : StudioServices(
          consent: base.consent,
          ads: FakeAdsService(pacer: pacer),
          analytics: base.analytics,
          session: base.session,
          privacyPolicyUrl: base.privacyPolicyUrl,
        );
  await services.ads.initialize();
  return services;
}

FakeAdsService adsOf(StudioServices s) => s.ads as FakeAdsService;

Future<void> boot(WidgetTester tester, StudioServices services) async {
  await tester.pumpWidget(StudioApp(services: services));
  await tester.pumpAndSettle();
}

Future<void> restart(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox());
  SharedPreferences.resetStatic();
  await boot(tester, await readyServices());
}

/// Builds and scrolls to [finder], which may sit lower in a lazy list.
Future<void> reveal(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(
      finder,
      300,
      scrollable: find.byType(Scrollable).first,
    );
  }
  await tester.ensureVisible(finder);
}

Future<void> tapFinder(WidgetTester tester, Finder finder) async {
  await reveal(tester, finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> tapText(WidgetTester tester, String text) =>
    tapFinder(tester, find.text(text));

Future<void> tapKey(WidgetTester tester, String key) =>
    tapFinder(tester, find.byKey(Key(key)));

Future<void> enter(WidgetTester tester, String key, String text) async {
  final finder = find.byKey(Key(key));
  await reveal(tester, finder);
  await tester.pumpAndSettle();
  await tester.enterText(finder, text);
  await tester.pump();
}

/// Projects → New check → fill one-ball check → See verdict.
Future<void> runCheck(
  WidgetTester tester, {
  required String before,
  required String after,
  required String needed,
  String? done,
}) async {
  await tapText(tester, Strings.newCheck);
  await enter(tester, 'field-before', before);
  await enter(tester, 'field-after', after);
  await enter(tester, 'field-rows-needed', needed);
  if (done != null) await enter(tester, 'field-rows-done', done);
  await tapKey(tester, 'see-verdict');
}

Future<void> back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

String headline(WidgetTester tester) =>
    tester.widget<Text>(find.byKey(const Key('verdict-headline'))).data!;

Future<void> scrollToEnd(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  for (var i = 0; i < 8; i++) {
    await tester.drag(list, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }
}

final _buttons = find.byWidgetPredicate(
  (w) => w is ButtonStyleButton || w is FloatingActionButton,
);

/// Checks the visible part of the reserved 320 x 50 banner area against every
/// visible button: at least [ContentBanner.gap] apart, with a divider in between.
/// Returns false when no part of the banner is on screen.
bool checkBannerClear(WidgetTester tester, Finder list, Rect viewport) {
  final area = find.byKey(const Key('banner-area'));
  if (area.evaluate().isEmpty) return false;
  final full = tester.getRect(area);
  expect(full.size, ContentBanner.size);
  final banner = full.intersect(viewport);
  if (banner.width <= 0 || banner.height <= 0) return false;

  final inList = find
      .descendant(of: list, matching: _buttons)
      .evaluate()
      .toSet();
  final dividerFinder = find.byType(Divider);
  final dividers = [
    for (var i = 0; i < dividerFinder.evaluate().length; i++)
      tester.getRect(dividerFinder.at(i)),
  ];
  final count = _buttons.evaluate().length;
  for (var i = 0; i < count; i++) {
    final e = _buttons.evaluate().elementAt(i);
    var r = tester.getRect(_buttons.at(i));
    if (inList.contains(e)) r = r.intersect(viewport);
    if (r.width <= 0 || r.height <= 0) continue; // scrolled out of view
    final below = r.top >= banner.bottom;
    final gap = below ? r.top - banner.bottom : banner.top - r.bottom;
    expect(gap, greaterThanOrEqualTo(ContentBanner.gap), reason: '${e.widget}');
    final lo = below ? banner.bottom : r.bottom;
    final hi = below ? r.top : banner.top;
    expect(
      dividers.any((d) => d.center.dy >= lo && d.center.dy <= hi),
      isTrue,
      reason: 'no divider between banner and ${e.widget}',
    );
  }
  return true;
}

/// Sweeps every scroll position in 10 dp steps, from the end of the list back
/// to the top, and checks the banner against the buttons at each one.
Future<void> expectBannerClearWhileScrolling(WidgetTester tester) async {
  expect(_buttons, findsWidgets);
  final list = find.byType(Scrollable).first;
  await scrollToEnd(tester);
  final position = tester.state<ScrollableState>(list).position;
  final viewport = tester.getRect(list);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    if (checkBannerClear(tester, list, viewport)) checked++;
    if (p <= 0) break;
  }
  expect(checked, greaterThan(0), reason: 'banner never came into view');
}

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('boots to Projects with the example walkthrough', (tester) async {
    await boot(tester, await readyServices());
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(find.text(Strings.how3), findsOneWidget);
    expect(find.text(Strings.tryExample), findsOneWidget);
    expect(find.text(Strings.newCheck), findsOneWidget);
  });

  testWidgets('AC1: the worked example is Tight with 0 spare', (tester) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.tryExample);
    expect(find.text(Strings.checkTitle), findsOneWidget);
    await tapKey(tester, 'see-verdict');
    expect(headline(tester), 'Tight: no rows spare');
    expect(
      find.descendant(
        of: find.byKey(const Key('rows-left')),
        matching: find.text('18'),
      ),
      findsOneWidget,
    );
    expect(find.text('~2.4 g per row'), findsOneWidget);
  });

  testWidgets('AC1: 20 rows needed → Short by ~2 rows, with advice', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await runCheck(tester, before: '50', after: '47.6', needed: '20');
    expect(headline(tester), 'Short by ~2 rows');
    expect(find.text(Strings.bindOffAfter(false, 18)), findsOneWidget);
    expect(find.text(Strings.needMore('4 g')), findsOneWidget);
  });

  testWidgets('Short advice names the bind-off row when rows done is known', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await runCheck(
      tester,
      before: '50',
      after: '47,6',
      needed: '20',
      done: '30',
    );
    expect(find.text(Strings.bindOffBy(49)), findsOneWidget);
  });

  testWidgets('AC4: second weight not below the first → inline error', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await runCheck(tester, before: '50', after: '50', needed: '18');
    await tester.drag(find.byType(Scrollable).first, const Offset(0, 3000));
    await tester.pumpAndSettle();
    await reveal(tester, find.text(Strings.errAfterNotLess));
    expect(find.text(Strings.errAfterNotLess), findsOneWidget);
    expect(find.byKey(const Key('verdict-headline')), findsNothing);

    await enter(tester, 'field-after', '');
    await tapKey(tester, 'see-verdict');
    expect(find.text(Strings.errRequired), findsOneWidget);
  });

  testWidgets('AC2: shaping +2 sts every 4 rows lowers rows left', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.newCheck);
    await enter(tester, 'field-before', '50');
    await enter(tester, 'field-after', '47.6');
    await enter(tester, 'field-rows-needed', '18');
    await tapKey(tester, 'switch-shaping');
    await enter(tester, 'field-stitches', '100');
    await enter(tester, 'field-change', '+2');
    await enter(tester, 'field-every', '4');
    await tapKey(tester, 'see-verdict');
    expect(headline(tester), 'Short by ~1 row');
    expect(
      find.descendant(
        of: find.byKey(const Key('rows-left')),
        matching: find.text('17'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC3: switching g ↔ oz keeps the verdict', (tester) async {
    await boot(tester, await readyServices());
    await runCheck(tester, before: '50', after: '47.6', needed: '18');
    expect(headline(tester), 'Tight: no rows spare');
    await back(tester);

    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    await tapText(tester, 'oz');
    await tapText(tester, 'in');
    await back(tester);

    await tapText(tester, Strings.defaultProjectName);
    expect(headline(tester), 'Tight: no rows spare');
    expect(find.text('~0.08 oz per row'), findsOneWidget);
    await back(tester);

    // The same check typed in ounces.
    await runCheck(tester, before: '1.7637', after: '1.6790', needed: '18');
    expect(headline(tester), 'Tight: no rows spare');
  });

  testWidgets('AC5: readings persist and re-weighing updates the verdict', (
    tester,
  ) async {
    await boot(tester, await readyServices());
    await runCheck(tester, before: '50', after: '47.6', needed: '18');
    await tapKey(tester, 'reweigh-later');
    expect(find.text(Strings.tight), findsOneWidget);

    await restart(tester);
    expect(find.text(Strings.tight), findsOneWidget);
    expect(find.text(Strings.cardSummary(false, 18, 18)), findsOneWidget);

    await tapText(tester, Strings.defaultProjectName);
    await tapKey(tester, 'reweigh-now');
    await enter(tester, 'reweigh-w0', '30');
    await enter(tester, 'reweigh-rows', '8');
    await tapKey(tester, 'reweigh-update');
    expect(headline(tester), 'Makes it with ~3 rows spare');

    await restart(tester);
    expect(find.text(Strings.makesIt), findsOneWidget);
    expect(find.text(Strings.weighedTimes(2)), findsOneWidget);
  });

  testWidgets('stripes: per-colour weights give a verdict', (tester) async {
    await boot(tester, await readyServices());
    await tapText(tester, Strings.newCheck);
    await tapText(tester, Strings.modeStripes);
    await enter(tester, 'field-c0-rows', '2');
    await enter(tester, 'field-c0-before', '20');
    await enter(tester, 'field-c0-after', '18');
    await enter(tester, 'field-c1-rows', '2');
    await enter(tester, 'field-c1-before', '30');
    await enter(tester, 'field-c1-after', '26');
    await enter(tester, 'field-rows-needed', '8');
    await tapKey(tester, 'see-verdict');
    expect(headline(tester), 'Makes it with ~15 rows spare');
    expect(find.text(Strings.coloursTitle), findsOneWidget);
  });

  testWidgets('buy estimate from swatch weight', (tester) async {
    await boot(tester, await readyServices());
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    expect(find.text(Strings.buyIncomplete), findsOneWidget);
    await enter(tester, 'buy-swatch-w', '10');
    await enter(tester, 'buy-swatch-h', '10');
    await enter(tester, 'buy-swatch-weight', '5');
    await enter(tester, 'buy-p0-w', '50');
    await enter(tester, 'buy-p0-h', '60');
    expect(find.text('~165 g'), findsOneWidget);
    expect(find.text('4 balls of 50 g'), findsOneWidget);
  });

  testWidgets('leaving Verdict is the interstitial break (back button)', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    await tapText(tester, Strings.tryExample);
    await tapKey(tester, 'see-verdict');
    expect(adsOf(services).interstitialsShown, 0);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 1);
  });

  testWidgets('"Re-weigh later" leaves Verdict and may show one', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    await tapText(tester, Strings.tryExample);
    await tapKey(tester, 'see-verdict');
    await tapKey(tester, 'reweigh-now');
    await tapText(tester, Strings.cancel);
    expect(adsOf(services).interstitialsShown, 0);
    await tapKey(tester, 'reweigh-later');
    expect(adsOf(services).interstitialsShown, 1);
    expect(find.text(Strings.savedNote), findsOneWidget);
  });

  testWidgets('no interstitial anywhere but leaving Verdict', (tester) async {
    final services = await readyServices();
    await boot(tester, services);
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    await back(tester);
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    await back(tester);
    await tapText(tester, Strings.newCheck);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('interstitials are at least 90 s apart', (tester) async {
    var now = DateTime(2026, 12, 2, 10);
    final services = await readyServices(
      pacer: InterstitialPacer(clock: () => now),
    );
    await boot(tester, services);
    await tapText(tester, Strings.tryExample);
    await tapKey(tester, 'see-verdict');
    await back(tester);
    expect(adsOf(services).interstitialsShown, 1);

    now = now.add(const Duration(seconds: 60));
    await tapText(tester, Strings.defaultProjectName);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 1);

    now = now.add(const Duration(seconds: 31));
    await tapText(tester, Strings.defaultProjectName);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 2);
  });

  testWidgets('no interstitial in the first session, even after 10 min', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 2, 10);
    final services = await readyServices(
      firstSession: true,
      pacer: InterstitialPacer(clock: () => now),
    );
    now = now.add(const Duration(minutes: 10));
    await boot(tester, services);
    await tapText(tester, Strings.tryExample);
    await tapKey(tester, 'see-verdict');
    await back(tester);
    expect(adsOf(services).interstitialsShown, 0);
  });

  testWidgets('no banner on the first screen of the first session', (
    tester,
  ) async {
    final services = await readyServices(firstSession: true);
    await boot(tester, services);
    expect(adsOf(services).bannersCreated, 0);
  });

  testWidgets('returning user: banners on Projects, Check, Verdict, Buy', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    expect(adsOf(services).bannersCreated, 1);
    await tapText(tester, Strings.tryExample);
    await scrollToEnd(tester);
    expect(adsOf(services).bannersCreated, 2);
    await tapKey(tester, 'see-verdict');
    await scrollToEnd(tester);
    expect(find.byType(BannerSlot), findsOneWidget);
    expect(adsOf(services).bannersCreated, 3);
    await back(tester);
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    await scrollToEnd(tester);
    expect(find.byType(BannerSlot), findsOneWidget);
    expect(adsOf(services).bannersCreated, 4);
  });

  testWidgets('Projects keeps its banner when projects are added or deleted', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    expect(adsOf(services).bannersCreated, 1);
    // Walkthrough → list: same slot.
    await runCheck(tester, before: '50', after: '47.6', needed: '18');
    await back(tester);
    await runCheck(tester, before: '60', after: '57', needed: '5');
    await back(tester);
    final afterAdds = adsOf(services).bannersCreated;
    expect(afterAdds, 1 + 2 + 2); // Projects once; Check and Verdict twice.
    await tester.tap(find.byTooltip(Strings.delete).first);
    await tester.pumpAndSettle();
    await tapText(tester, Strings.delete);
    expect(adsOf(services).bannersCreated, afterAdds);
    await tester.tap(find.byTooltip(Strings.delete).first);
    await tester.pumpAndSettle();
    await tapText(tester, Strings.delete);
    // Back to the walkthrough: still the same slot.
    expect(find.text(Strings.emptyTitle), findsOneWidget);
    expect(adsOf(services).bannersCreated, afterAdds);
  });

  group('accidental-click policy: ≥32 dp and a divider between banner and '
      'buttons at every scroll position', () {
    testWidgets('Projects, empty state', (tester) async {
      await boot(tester, await readyServices());
      await scrollToEnd(tester);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Projects, long list (pinned New check)', (tester) async {
      SharedPreferences.setMockInitialValues({
        'yarn_runway.projects': jsonEncode([
          for (var i = 0; i < 12; i++)
            exampleProject.copyWith(id: '$i', name: 'Project $i').toJson(),
        ]),
      });
      await boot(tester, await readyServices());
      await scrollToEnd(tester);
      expect(find.text('Project 11'), findsOneWidget);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Runway check (See verdict pinned)', (tester) async {
      await boot(tester, await readyServices());
      await tapText(tester, Strings.tryExample);
      await scrollToEnd(tester);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Verdict (Re-weigh pinned)', (tester) async {
      await boot(tester, await readyServices());
      await tapText(tester, Strings.tryExample);
      await tapKey(tester, 'see-verdict');
      await scrollToEnd(tester);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Verdict on a small phone at 1.3x text', (tester) async {
      tester.view.physicalSize = const Size(1080, 1920);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 1.3;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await boot(tester, await readyServices());
      await runCheck(tester, before: '50', after: '47.6', needed: '20');
      await scrollToEnd(tester);
      await expectBannerClearWhileScrolling(tester);
    });

    testWidgets('Buy estimate', (tester) async {
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.buyEstimate));
      await tester.pumpAndSettle();
      await tapText(tester, Strings.addPiece);
      await scrollToEnd(tester);
      await expectBannerClearWhileScrolling(tester);
    });
  });

  testWidgets('settings: units, bind-off, policy, licences, credits, no ads', (
    tester,
  ) async {
    final services = await readyServices();
    await boot(tester, services);
    final before = adsOf(services).bannersCreated;
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    expect(find.text(Strings.unitsTitle), findsOneWidget);
    expect(find.text(Strings.bindOffTitle), findsOneWidget);
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    await tapText(tester, Strings.credits);
    expect(find.text(Strings.creditsBody), findsOneWidget);
    await tapText(tester, Strings.close);
    expect(adsOf(services).bannersCreated, before);
    expect(find.byType(BannerSlot), findsNothing);
  });

  testWidgets('every screen fits a small phone at 1.3x text', (tester) async {
    tester.view.physicalSize = const Size(1080, 1920);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 1.3;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await boot(tester, await readyServices());
    await tapText(tester, Strings.tryExample);
    await tapText(tester, Strings.modeStripes);
    await tapText(tester, Strings.modeOneBall);
    await tapKey(tester, 'switch-shaping');
    await tapKey(tester, 'see-verdict');
    await enter(tester, 'field-stitches', '100');
    await enter(tester, 'field-change', '-2');
    await enter(tester, 'field-every', '4');
    await tapKey(tester, 'see-verdict');
    await tapKey(tester, 'reweigh-now');
    await tapText(tester, Strings.cancel);
    await back(tester);
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    await back(tester);
    await tester.tap(find.byTooltip(Strings.settingsTitle));
    await tester.pumpAndSettle();
    await back(tester);
    await tapText(tester, Strings.newCheck);
    await tapText(tester, Strings.modeStripes);
    for (var i = 0; i < 3; i++) {
      if (i == 2) await tapText(tester, Strings.addColour);
      await enter(tester, 'field-c$i-rows', '2');
      await enter(tester, 'field-c$i-before', '20');
      await enter(tester, 'field-c$i-after', '18');
    }
    await enter(tester, 'field-rows-needed', '40');
    await tapKey(tester, 'see-verdict');
    expect(find.byKey(const Key('verdict-headline')), findsOneWidget);
    await reveal(tester, find.text(Strings.coloursTitle));
    expect(find.text(Strings.coloursTitle), findsOneWidget);
    await back(tester);
    expect(tester.takeException(), isNull);
  });

  testWidgets('dark mode renders Projects and Verdict', (tester) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await boot(tester, await readyServices());
    await runCheck(tester, before: '50', after: '47.6', needed: '20');
    expect(headline(tester), 'Short by ~2 rows');
    await back(tester);
    expect(find.text(Strings.short), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  group('edge-to-edge: lists end above the system navigation bar', () {
    Future<void> setInset(WidgetTester tester) async {
      tester.view.physicalSize = const Size(1080, 2070);
      tester.view.devicePixelRatio = 3;
      tester.view.padding = const FakeViewPadding(bottom: 48 * 3);
      tester.view.viewPadding = const FakeViewPadding(bottom: 48 * 3);
      addTearDown(tester.view.reset);
    }

    const screenBottom = 690.0;
    const inset = 48.0;

    testWidgets('Buy estimate', (tester) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.buyEstimate));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      final area = tester.getRect(find.byKey(const Key('banner-area')));
      expect(
        area.bottom + ContentBanner.gap,
        lessThanOrEqualTo(screenBottom - inset),
      );
    });

    testWidgets('Settings', (tester) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await scrollToEnd(tester);
      final last = tester.getRect(find.text(Strings.credits));
      expect(last.bottom, lessThanOrEqualTo(screenBottom - inset));
    });

    testWidgets('screens with a pinned bar keep it above the inset', (
      tester,
    ) async {
      await setInset(tester);
      await boot(tester, await readyServices());
      for (final key in ['new-check']) {
        final r = tester.getRect(find.byKey(Key(key)));
        expect(r.bottom, lessThanOrEqualTo(screenBottom - inset));
      }
      await tapText(tester, Strings.tryExample);
      await scrollToEnd(tester);
      expect(
        tester.getRect(find.byKey(const Key('see-verdict'))).bottom,
        lessThanOrEqualTo(screenBottom - inset),
      );
      final area = tester.getRect(find.byKey(const Key('banner-area')));
      final bar = tester.getRect(find.byKey(const Key('see-verdict')));
      expect(area.bottom + ContentBanner.gap, lessThanOrEqualTo(bar.top));
    });
  });
}
