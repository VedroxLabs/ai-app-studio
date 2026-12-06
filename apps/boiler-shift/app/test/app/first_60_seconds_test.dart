// AC 6: scripted run from cold start through shift 1. No burst before
// 60 s, the whistle at 90 s, and no ad anywhere in the first session.
import 'package:boiler_shift/app/boiler_shift_app.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/progress/progress_store.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/game/audio/game_audio.dart';
import 'package:boiler_shift/game/boiler_shift_game.dart';
import 'package:boiler_shift/game/engine/shift_sim.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../disk.dart';
import '../helpers.dart';
import 'autopilot.dart';

void main() {
  setUp(freshPrefs);

  testWidgets('cold start -> Clock in -> shift 1 -> Results, no ads', (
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
      BoilerShiftApp(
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

    // 2. "Clock in" starts shift 1.
    expect(find.textContaining('Shift 1'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('clock-in')));
    final game = tester
        .widget<GameWidget<BoilerShiftGame>>(
          find.byType(GameWidget<BoilerShiftGame>),
        )
        .game!;
    final sim = game.sim;
    expect(sim.room.id, 1);
    expect(sim.room.gauges.length, 3);
    expect(sim.y, 21 * 8, reason: 'Ebba starts on the lower catwalk');
    expect(sim.hint, 'Walk ▶ to the valve');
    expect(
      find.descendant(
        of: find.byType(PlayScreen),
        matching: find.byType(BannerSlot),
      ),
      findsNothing,
    );

    final pilot = ShiftOneAutopilot();
    final hints = <String>{};
    while (!sim.finished && sim.time < 100) {
      pilot.drive(sim);
      final h = sim.hint;
      if (h != null) hints.add(h);
      await tester.pump(const Duration(milliseconds: 20));
      if (sim.time < 60) {
        expect(sim.state, ShiftState.running, reason: pilot.log.join('\n'));
      }
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    }
    expect(pilot.phase, greaterThanOrEqualTo(11), reason: pilot.log.join('\n'));
    expect(sim.reachedWhistle, isTrue, reason: pilot.log.join('\n'));
    expect(sim.time, closeTo(90, 0.1));
    expect(
      hints,
      containsAll(<String>[
        'Walk ▶ to the valve',
        'Hold Crank to bleed it',
        'Steam blocks the way for 2 s',
        '▲ climb to gauge 2',
        'Jump into the floor vent',
      ]),
    );

    // 7. Whistle, then the Results card (no banner in the first session).
    await pumpFor(tester, const Duration(milliseconds: 800));
    expect(find.byType(ResultsScreen), findsOneWidget);
    expect(find.text('SHIFT 1 COMPLETE'), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);
    expect(store.stars(1), greaterThanOrEqualTo(1));
    expect(store.unlocked(2), isTrue);

    await tapAndWait(tester, find.byKey(const Key('results-menu')));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
    expect(ads.rewardedRequests, 0);
  });
}
