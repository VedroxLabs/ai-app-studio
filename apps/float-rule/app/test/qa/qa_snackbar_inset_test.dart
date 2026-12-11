// QA gate (float-rule, attempt 6): the "No ad available" SnackBar must not
// cover the Undo/Hint bar, including on phones with a navigation bar inset
// (edge-to-edge at targetSdk 36: 48 dp three-button bar, ~24 dp gesture bar).
import 'package:float_rule/app/game_context.dart';
import 'package:float_rule/features/play/play_screen.dart';
import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../helpers.dart';

/// Ads are ready but the rewarded request reports no fill.
class NoFillAds extends FakeAdsService {
  @override
  Future<RewardedResult> showRewarded({
    required void Function() onReward,
  }) async => RewardedResult.unavailable;
}

void main() {
  final catalog = loadCatalogFromDisk();

  for (final size in [const Size(320, 568), const Size(360, 640)]) {
    for (final inset in [0.0, 24.0, 48.0]) {
      for (final scale in [1.0, 1.3]) {
        testWidgets('SnackBar clears the buttons: $size x$scale nav=$inset', (
          tester,
        ) async {
          tester.view.physicalSize = size * 3;
          tester.view.devicePixelRatio = 3;
          tester.view.padding = FakeViewPadding(bottom: inset * 3);
          tester.platformDispatcher.textScaleFactorTestValue = scale;
          addTearDown(tester.view.reset);
          addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
          // ignore: invalid_use_of_visible_for_testing_member
          SharedPreferences.resetStatic();
          SharedPreferences.setMockInitialValues({
            'float_rule.hints': 0,
            'float_rule.stars': '{"1":3,"2":3,"3":3,"4":3,"5":3}',
          });
          final ads = NoFillAds();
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
            catalog: catalog,
          );
          await tester.pumpWidget(
            MaterialApp(
              home: PlayScreen(ctx: ctx, level: catalog.byId(6)!),
            ),
          );
          Future<void> frames([int n = 5]) async {
            for (var i = 0; i < n; i++) {
              await tester.pump(const Duration(milliseconds: 100));
            }
          }

          await frames();
          await tester.tap(find.byKey(const Key('hint')));
          await frames();
          await tester.tap(find.byKey(const Key('watch-ad')));
          await frames(8);
          final snack = find
              .descendant(
                of: find.byType(SnackBar),
                matching: find.byType(Material),
              )
              .first;
          final snackBottom = tester.getRect(snack).bottom;
          for (final key in const [Key('undo'), Key('hint')]) {
            expect(
              snackBottom,
              lessThanOrEqualTo(tester.getRect(find.byKey(key)).top),
              reason: 'SnackBar covers $key',
            );
          }
          expect(tester.takeException(), isNull);
        });
      }
    }
  }
}
