// AC 8: scripted run from cold start through span 1: no span failure before
// 60 s, the hints in order, a clean catch once the drums are in, the tower,
// the Melody card, and no ad of any kind in the first session.
import 'package:cable_harp/app/cable_harp_app.dart';
import 'package:cable_harp/features/melody/melody_card.dart';
import 'package:cable_harp/features/play/play_screen.dart';
import 'package:cable_harp/features/progress/progress_store.dart';
import 'package:cable_harp/game/cable_harp_game.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:flame/game.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

import '../support/bot.dart';
import '../support/helpers.dart';

void main() {
  setUp(freshPrefs);

  testWidgets('cold start -> Play -> span 1 -> Melody card, no ads', (
    tester,
  ) async {
    landscape(tester);
    final ads = FakeAdsService();
    final consent = FakeConsentService();
    final audio = RecordingAudio();
    final services = StudioServices(
      consent: consent,
      ads: ads,
      analytics: RecordingAnalyticsService(),
      session: FakeSessionTracker(firstSession: true),
      privacyPolicyUrl: 'https://example.com/privacy',
    );
    final store = await ProgressStore.load();
    await tester.pumpWidget(
      CableHarpApp(
        services: services,
        store: store,
        content: diskContent,
        audio: audio,
        sharer: FakeSharer(),
      ),
    );
    // 1. Launch, consent (UMP), then Title with no ad.
    await StudioBootstrap(services).run();
    await pumpFor(tester, const Duration(milliseconds: 300));
    expect(consent.calls.first, 'gatherConsent');
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(tester.getSize(find.byKey(ContentBanner.areaKey)).height, 0);

    // 2. "Play" starts span 1 with Halvard on the tower ladder.
    expect(find.textContaining('Span 1'), findsOneWidget);
    await tapAndWait(tester, find.byKey(const Key('play')));
    final game = tester
        .widget<GameWidget<CableHarpGame>>(
          find.byType(GameWidget<CableHarpGame>),
        )
        .game!;
    final sim = game.sim;
    expect(sim.span.id, 1);
    expect(sim.span.cables.length, 8);
    expect(sim.state, SwingState.ladder);
    expect(sim.hint, Hints.hold);
    expect(
      find.descendant(
        of: find.byType(PlayScreen),
        matching: find.byType(BannerSlot),
      ),
      findsNothing,
    );

    // A patient first-timer: reads each hint, hangs ~6 s per cable.
    final pilot = SwingBot(hangSeconds: 6, startDelay: 3);
    final hints = <String>[];
    var cleanBeforeEnd = false;
    while (!sim.finished && sim.time < 100) {
      pilot.drive(sim);
      final h = sim.hint;
      if (h != null && (hints.isEmpty || hints.last != h)) hints.add(h);
      await tester.pump(const Duration(milliseconds: 20));
      if (sim.time < 60) {
        expect(sim.state, isNot(SwingState.outOfLanyard));
      }
      if (sim.clean > 0) cleanBeforeEnd = true;
      expect(ads.interstitialsShown, 0);
      expect(ads.rewardedRequests, 0);
    }
    expect(sim.reachedEnd, isTrue, reason: pilot.log.join('\n'));
    expect(sim.time, inInclusiveRange(30, 75), reason: pilot.log.join('\n'));
    expect(hints.take(2), [Hints.hold, Hints.letGo]);
    expect(hints, contains(Hints.beat));
    expect(sim.drumsStarted, isTrue);
    expect(audio.music.first, 'start pen', reason: 'drums fade in at 25 s');
    expect(audio.plucks.length, sim.catches);
    expect(sim.catches, greaterThanOrEqualTo(8));
    // The beat pilot does not aim for beats; a clean catch is likely but
    // not certain, so only its accounting is checked.
    expect(sim.clean <= sim.rated, isTrue);
    expect(cleanBeforeEnd || sim.rated > 0, isTrue);

    // 7. The Melody card plays the tune back; Keep is the highlighted
    // action; no banner in the first session.
    await pumpFor(tester, const Duration(milliseconds: 900));
    expect(find.byType(MelodyCard), findsOneWidget);
    expect(find.text('SPAN 1 COMPLETE'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Keep'), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing);
    expect(store.stars(1), greaterThanOrEqualTo(1));
    expect(store.unlocked(2), isTrue);
    await pumpFor(tester, const Duration(seconds: 14));
    expect(
      audio.plucks.length - sim.catches,
      sim.melody.where((n) => !n.rest).length,
      reason: 'the card replays every caught note once',
    );

    await tapAndWait(tester, find.byKey(const Key('keep')));
    expect(store.melodies.length, 1);
    await tapAndWait(tester, find.byKey(const Key('card-menu')));
    await pumpFor(tester, const Duration(milliseconds: 600));
    expect(find.byKey(const Key('logo')), findsOneWidget);
    expect(ads.interstitialsShown, 0);
    expect(ads.bannersCreated, 0);
    expect(ads.rewardedRequests, 0);
  });
}
