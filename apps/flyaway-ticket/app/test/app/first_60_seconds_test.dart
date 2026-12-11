// AC 8: scripted run from cold start through chase 1. No escape before
// 60 s, the hints in order, a catch, and no ad of any kind in the first
// session.
import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/app/flyaway_app.dart';
import 'package:flyaway_ticket/app/strings.dart';
import 'package:flyaway_ticket/features/play/play_screen.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:flyaway_ticket/features/results/results_screen.dart';
import 'package:flyaway_ticket/game/audio/game_audio.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../disk.dart';
import '../helpers.dart';

void main() {
  setUp(freshPrefs);

  testWidgets('cold start -> Chase -> chase 1 -> Results, no ads', (
    tester,
  ) async {
    landscape(tester);
    final ads = FakeAdsService();
    final consent = FakeConsentService();
    final services = StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: true),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    final store = await ProgressStore.load();
    await tester.pumpWidget(
      FlyawayApp(
        services: services,
        store: store,
        content: diskContent,
        audio: const SilentAudio(),
      ),
    );
    // 1. Launch, consent (UMP), then Title with no ad.
    await StudioBootstrap(services).run();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(consent.calls.first, 'gatherConsent');
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);

    // 2. "Chase" starts chase 1 (fixed seed); the ticket flips out of
    // Tove's hand for 3 s (skippable; not skipped here).
    expect(find.textContaining('Chase 1'), findsOneWidget);
    await tapAndWait(
      tester,
      find.byKey(const Key('chase')),
      const Duration(milliseconds: 100),
    );
    final sim = gameOf(tester).sim;
    expect(sim.chase.id, 1);
    expect(sim.chase.tutorial, isTrue);
    expect(sim.state, ChaseState.intro);
    expect(find.byKey(const Key('btn-skip')), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(PlayScreen),
        matching: find.byType(BannerSlot),
      ),
      findsNothing,
    );

    final bot = ChaseBot();
    final hints = <Hint>[];
    var sawRingHot = false;
    while (!sim.finished && sim.time < 100) {
      bot.drive(sim);
      // A first-time player lunges when the hint says so.
      if (sim.hint != Hint.lunge) sim.controls.lunge = false;
      await tester.pump(const Duration(milliseconds: 16));
      final h = sim.hint;
      if (h != null && (hints.isEmpty || hints.last != h)) hints.add(h);
      if (sim.ringHot) sawRingHot = true;
      if (sim.time < 60) {
        expect(sim.state, isNot(ChaseState.escaped));
      }
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    }
    expect(find.byKey(const Key('btn-skip')), findsNothing);
    expect(
      sim.caught,
      isTrue,
      reason: '${sim.state} ${sim.time} ${sim.x} lane ${sim.lane} $hints',
    );
    // 5. The catch lands in the 30-60 s stretch the spec scripts.
    expect(sim.endTime, inInclusiveRange(30, 60));
    // 3-5. Hints in order: sprint, laundry, vault, then the lunge.
    expect(hints.first, Hint.sprint);
    final order = [Hint.sprint, Hint.laundry, Hint.vault];
    var k = 0;
    for (final h in hints) {
      if (k < order.length && h == order[k]) k++;
    }
    expect(k, order.length, reason: '$hints');
    expect(sawRingHot, isTrue);
    expect(hints.last, Hint.lunge, reason: '$hints');
    expect(Strings.hint(Hint.sprint), 'HOLD ▶ TO SPRINT');
    expect(Strings.hint(Hint.laundry), 'SNAPPING LAUNDRY = GUST COMING');
    expect(Strings.hint(Hint.vault), '▲ AT THE CRATES TO VAULT UP');
    expect(Strings.hint(Hint.lunge), 'LUNGE!');

    // 7. Catch, then the Results card (no banner in the first session).
    await pumpFor(tester, const Duration(milliseconds: 1200));
    expect(find.byType(ResultsScreen), findsOneWidget);
    expect(find.text('CHASE 1: CAUGHT!'), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
    expect(store.stars(1), greaterThanOrEqualTo(1));
    expect(store.unlocked(2), isTrue);

    await pumpFor(tester, ResultsScreen.inputDelay);
    await tapAndWait(tester, find.byKey(const Key('results-menu')));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
    expect(ads.rewardedRequests, 0);
  });

  testWidgets('Skip jumps past the opening flip', (tester) async {
    landscape(tester);
    final ctx = await makeCtx(firstSession: true);
    await pumpTitle(tester, ctx);
    await tapAndWait(
      tester,
      find.byKey(const Key('chase')),
      const Duration(milliseconds: 100),
    );
    final sim = gameOf(tester).sim;
    expect(sim.state, ChaseState.intro);
    await tester.tap(find.byKey(const Key('btn-skip')));
    await tester.pump();
    expect(sim.state, ChaseState.running);
    expect(sim.time, greaterThanOrEqualTo(Tuning.introSeconds));
    await tester.pump();
    expect(find.byKey(const Key('btn-skip')), findsNothing);
    await pumpFor(tester, const Duration(seconds: 4));
  });
}
