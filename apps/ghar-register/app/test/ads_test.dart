import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import 'helpers.dart';

Rect? bannerRect(WidgetTester tester) {
  final f = find.byKey(ContentBanner.areaKey);
  if (f.evaluate().isEmpty) return null;
  return tester.getRect(f);
}

/// Vertical gap between two rects (0 if they overlap).
double gap(Rect a, Rect b) {
  if (a.bottom <= b.top) return b.top - a.bottom;
  if (b.bottom <= a.top) return a.top - b.bottom;
  return 0;
}

/// The PDF was shared and the Settings tile is idle again.
bool pdfDone(WidgetTester tester, TestApp app) =>
    app.sharer.paths.isNotEmpty &&
    find.byType(CircularProgressIndicator).evaluate().isEmpty;

void main() {
  setUp(rootBundle.clear);

  group('AC9 first session: no ad of any kind', () {
    testWidgets('no banner on Aaj or Vendors, PDF made without an ad', (
      tester,
    ) async {
      final app = await pumpApp(tester, firstSession: true);
      expect(app.ads.isReady, isTrue);
      expect(find.byType(ContentBanner), findsNothing);
      await tapKey(tester, 'tab-vendors');
      expect(find.byType(ContentBanner), findsNothing);
      await tapKey(tester, 'tab-settings');
      expect(find.text('Make the year PDF'), findsOneWidget);
      await tester.tap(find.byKey(const Key('year-pdf')));
      await waitFor(tester, () => pdfDone(tester, app));
      expect(app.ads.rewardedRequests, 0);
      expect(app.pdf.made, 1);
      expect(app.ads.bannersCreated, 0);
      expect(app.ads.interstitialsShown, 0);
    });
  });

  group('AC9 returning user', () {
    testWidgets('banners only on Aaj and Vendors', (tester) async {
      final app = await pumpApp(tester);
      expect(find.byType(ContentBanner), findsOneWidget);
      expect(app.ads.bannersCreated, 1);

      await tapKey(tester, 'tab-vendors');
      expect(find.byType(ContentBanner), findsOneWidget);
      expect(app.ads.bannersCreated, 2);

      await tapKey(tester, 'tab-hisaab');
      expect(find.byType(ContentBanner), findsNothing);
      await tapKey(tester, 'hisaab-vendor-1');
      expect(find.byType(ContentBanner), findsNothing);
      await tapKey(tester, 'settle');
      await settle(tester);
      expect(find.byType(ContentBanner), findsNothing, reason: 'card');
      await tapKey(tester, 'card-done');

      await tapKey(tester, 'tab-settings');
      expect(find.byType(ContentBanner), findsNothing);

      await tapKey(tester, 'tab-aaj');
      await tapKey(tester, 'away');
      expect(find.text('Going away'), findsOneWidget);
      await tapKey(tester, 'away-mark');
      expect(app.ads.bannersCreated, 3, reason: 'only the Aaj re-entry');
      expect(app.ads.interstitialsShown, 0);
    });

    testWidgets('banner appears once bootstrap makes ads ready', (
      tester,
    ) async {
      final app = await pumpApp(tester, adsReady: false);
      expect(find.byType(ContentBanner), findsNothing);
      await StudioBootstrap(app.services).run();
      await tester.pumpAndSettle();
      expect(find.byType(ContentBanner), findsOneWidget);
      expect(app.ads.bannersCreated, 1);
    });

    testWidgets('no banner when consent does not allow ads', (tester) async {
      final app = await pumpApp(tester, allowAds: false, adsReady: false);
      await StudioBootstrap(app.services).run();
      await tester.pumpAndSettle();
      expect(find.byType(ContentBanner), findsNothing);
      expect(app.ads.bannersCreated, 0);
    });
  });

  group('GR-4 clearance sweep', () {
    for (final screen in ['aaj', 'vendors']) {
      testWidgets('every control on $screen stays ≥ 24 dp from the banner', (
        tester,
      ) async {
        final store = seededStore(
          vendors: [
            for (var i = 1; i <= 8; i++)
              vendor(
                i,
                i.isEven ? 'bai' : 'doodh',
                'Vendor $i',
                i.isEven ? ServiceShape.presence : ServiceShape.quantity,
                unit: 'L',
              ),
          ],
        );
        await pumpApp(tester, store: store, viewSize: const Size(360, 640));
        if (screen == 'vendors') await tapKey(tester, 'tab-vendors');
        final banner = bannerRect(tester)!;
        expect(banner.height, ContentBanner.size.height);
        final list = find.byKey(
          Key(screen == 'aaj' ? 'aaj-list' : 'vendors-list'),
        );
        final viewport = tester.getRect(list);
        var checked = 0;
        for (var step = 0; step < 30; step++) {
          final controls = find.byWidgetPredicate((w) {
            final k = w.key;
            if (k is! ValueKey<String>) return false;
            return RegExp(
              r'^(minus|plus|absent|leave|vendor-menu|vendor|add-vendor)-?\d*$',
            ).hasMatch(k.value);
          });
          for (final e in controls.evaluate()) {
            final r = tester.getRect(find.byWidget(e.widget));
            final visible = r.intersect(viewport);
            if (visible.height <= 0 || visible.width <= 0) continue;
            expect(
              gap(visible, banner),
              greaterThanOrEqualTo(24),
              reason: '${e.widget.key} at $r vs banner $banner',
            );
            checked++;
          }
          await tester.drag(list, const Offset(0, -120));
          await tester.pumpAndSettle();
        }
        expect(checked, greaterThan(20));
        // Every control in the screen is above the banner, not under it.
        expect(viewport.bottom, lessThanOrEqualTo(banner.top - 24));
      });
    }
  });

  group('GR-6 rewarded year PDF', () {
    testWidgets('opt-in label, always grants, failed load offers retry', (
      tester,
    ) async {
      final app = await pumpApp(tester);
      await tapKey(tester, 'tab-settings');
      expect(find.text('Watch an ad to make the year PDF'), findsOneWidget);
      app.ads.rewardedResult = RewardedResult.unavailable;
      await tapKey(tester, 'year-pdf');
      expect(find.byKey(const Key('rewarded-offer')), findsOneWidget);
      expect(app.ads.rewardedRequests, 0, reason: 'offer before any load');
      await tapKey(tester, 'watch-ad');
      expect(find.byKey(const Key('ad-failed')), findsOneWidget);
      app.ads.rewardedResult = RewardedResult.notRewarded;
      await tester.tap(find.byKey(const Key('ad-retry')));
      await waitFor(tester, () => pdfDone(tester, app));
      expect(app.ads.rewardedRequests, 2);
      expect(app.pdf.made, 1, reason: 'granted even when closed early');
      expect(app.pdf.lastPages, hasLength(3));
      expect(app.sharer.mimeTypes.single, 'application/pdf');
      expect(File(app.sharer.paths.single).existsSync(), isFalse);
      expect(app.ads.interstitialsShown, 0);
    });
  });

  testWidgets('GR-6 Cancel on the loading overlay stops the request', (
    tester,
  ) async {
    final app = await pumpApp(tester);
    app.ads.holdRewardedLoad = true;
    await tapKey(tester, 'tab-settings');
    await tapKey(tester, 'year-pdf');
    await tester.tap(find.byKey(const Key('watch-ad')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('ad-loading')), findsOneWidget);
    await tester.tap(find.byKey(const Key('cancel-ad')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.byKey(const Key('ad-loading')), findsNothing);
    app.ads.completeRewardedLoad();
    await tester.pumpAndSettle();
    expect(app.ads.rewardedShown, 0);
    expect(app.ads.lateRewardedDiscarded, 1);
    expect(app.pdf.made, 0);
  });

  test('GR-5: no interstitial code path in v1', () {
    final dartFiles = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart'));
    for (final f in dartFiles) {
      final src = f.readAsStringSync();
      expect(src.contains('maybeShowInterstitial'), isFalse, reason: f.path);
      expect(src.contains('InterstitialAd'), isFalse, reason: f.path);
      expect(src.contains('google_mobile_ads'), isFalse, reason: f.path);
    }
  });

  test('test ad IDs only', () {
    final manifest = File('android/app/build.gradle.kts').readAsStringSync();
    final ids = RegExp(r'ca-app-pub-(\d{16})').allMatches(manifest);
    for (final m in ids) {
      expect(m.group(1), '3940256099942544');
    }
    expect(FakeAdsService, isNotNull);
  });
}
