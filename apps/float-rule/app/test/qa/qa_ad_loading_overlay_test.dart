// QA gate (float-rule, attempt 7): the modal "Loading ad…" state.
//
// While a rewarded ad loads, the overlay must fit with Cancel fully visible
// on 320 x 568 and 360 x 640 phones at 1.0x and 1.3x text, with and without
// a 48 dp navigation bar, using Roboto metrics. The AppBar back button is
// blocked, system back acts as Cancel, and after Cancel a new request can
// show exactly one ad while the first, late load is discarded.
import 'dart:io';

import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/app/strings.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

String _fontsDir() {
  const rel = 'bin/cache/artifacts/material_fonts';
  final roots = <String>[];
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) roots.add(env);
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    roots.add(dir.path);
    dir = dir.parent;
  }
  for (final p in (Platform.environment['PATH'] ?? '').split(':')) {
    if (p.isNotEmpty && File('$p/flutter').existsSync()) {
      roots.add(Directory(p).parent.path);
    }
  }
  for (final root in roots) {
    if (File('$root/$rel/Roboto-Regular.ttf').existsSync()) return '$root/$rel';
  }
  throw StateError('Roboto not found. Tried: ${roots.join(', ')}');
}

Future<(FakeAdsService, GameContext)> _context() async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({
    'float_rule.hints': 0,
    'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
  });
  final ads = FakeAdsService()..holdRewardedLoad = true;
  await ads.initialize();
  final ctx = GameContext(
    services: StudioServices(
      consent: FakeConsentService(),
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: false),
      privacyPolicyUrl: 'https://example.com/privacy',
    ),
    store: await ProgressStore.load(),
    catalog: loadCatalogFromDisk(),
  );
  return (ads, ctx);
}

Future<void> _frames(WidgetTester tester, [int n = 5]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

Future<void> _watchAd(WidgetTester tester) async {
  await tester.tap(find.byKey(const Key('hint')));
  await _frames(tester);
  await tester.tap(find.byKey(const Key('watch-ad')));
  await _frames(tester);
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold']) {
      final bytes = File('${_fontsDir()}/Roboto-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  for (final inset in [0.0, 48.0]) {
    for (final size in [const Size(320, 568), const Size(360, 640)]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('overlay fits: $size x$scale nav=$inset', (tester) async {
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          tester.view.padding = FakeViewPadding(bottom: inset * 3);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          final (ads, ctx) = await _context();
          await tester.pumpWidget(
            MaterialApp(
              theme: ThemeData(fontFamily: 'Roboto'),
              home: PlayScreen(ctx: ctx, level: ctx.catalog.byId(6)!),
            ),
          );
          await _frames(tester);
          await _watchAd(tester);
          expect(find.byKey(const Key('ad-loading')), findsOneWidget);
          expect(find.text(Strings.loadingAd), findsWidgets);
          expect(tester.takeException(), isNull, reason: 'overflow');
          final cancel = tester.getRect(find.byKey(const Key('cancel-ad')));
          expect(cancel.top, greaterThanOrEqualTo(0));
          expect(cancel.bottom, lessThanOrEqualTo(size.height - inset));
          expect(cancel.right, lessThanOrEqualTo(size.width));
          await tester.tap(find.byKey(const Key('cancel-ad')));
          await _frames(tester);
          expect(find.byKey(const Key('ad-loading')), findsNothing);
          expect(ads.isFullScreenBusy, isFalse);
        });
      }
    }
  }

  testWidgets('AppBar back is blocked; system back cancels; retry shows one '
      'ad and the late first load is discarded', (tester) async {
    final (ads, ctx) = await _context();
    final nav = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      MaterialApp(
        navigatorKey: nav,
        home: Builder(
          builder: (context) => Scaffold(
            body: Center(
              child: TextButton(
                key: const Key('open'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) =>
                        PlayScreen(ctx: ctx, level: ctx.catalog.byId(6)!),
                  ),
                ),
                child: const Text('open'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await _frames(tester);
    await _watchAd(tester);
    expect(ads.rewardedRequests, 1);
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);

    // AppBar back sits under the modal barrier.
    await tester.tap(find.byType(BackButton), warnIfMissed: false);
    await _frames(tester);
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);

    // System back = Cancel, still on Play.
    await nav.currentState!.maybePop();
    await _frames(tester);
    expect(find.byType(PlayScreen), findsOneWidget);
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    expect(ads.isFullScreenBusy, isFalse);
    expect(find.text(Strings.noAdAvailable), findsNothing);

    // The first load arrives late: discarded, nothing shown, no hint.
    ads.completeRewardedLoad();
    await _frames(tester);
    expect(ads.rewardedShown, 0);
    expect(ads.lateRewardedDiscarded, 1);
    expect(ctx.store.hints, 0);

    // Retry: one request, one ad, one hint.
    await _watchAd(tester);
    expect(ads.rewardedRequests, 2);
    ads.completeRewardedLoad();
    await _frames(tester);
    expect(ads.rewardedShown, 1);
    expect(ctx.store.hints, 1);
    expect(find.byKey(const Key('ad-loading')), findsNothing);

    // Next system back leaves Play normally.
    await nav.currentState!.maybePop();
    await _frames(tester, 10);
    expect(find.byType(PlayScreen), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
