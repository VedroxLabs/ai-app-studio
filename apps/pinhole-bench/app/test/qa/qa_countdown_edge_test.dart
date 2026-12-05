// QA: countdown edge cases — one end cue per frame, the screen flag drops
// when a frame ends or is stopped, a frame that ends while away cues late
// only within a minute, and no interstitial while leaving with a running
// frame even after an earlier completed one.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';
import 'package:studio_core/studio_core.dart';

import '../support/harness.dart';

Frame frame(String id, double s) =>
    Frame(id: id, cameraName: 'Box 40', filmName: '', seconds: s);

Future<void> toCountdown(WidgetTester tester) async {
  await tester.tap(find.text('Box 40'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open-countdown')));
  await tester.pumpAndSettle();
  expect(find.byType(CountdownScreen), findsOneWidget);
}

Future<void> tick(WidgetTester tester, [int n = 3]) async {
  for (var i = 0; i < n; i++) {
    await tester.pump(const Duration(milliseconds: 100));
  }
}

void main() {
  setUp(clearAssets);

  testWidgets('one cue at T−10 s and exactly one at 0, however many ticks; '
      'screen flag off after the end', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40)]);
    await boot(tester, await readyServices());
    await toCountdown(tester);
    await tester.tap(find.byKey(const Key('start-a')));
    await tick(tester);
    expect(screen.isOn, isTrue);
    clock.advance(const Duration(seconds: 31));
    await tick(tester, 10);
    expect(haptics.cues, hasLength(1));
    clock.advance(const Duration(seconds: 10));
    await tick(tester, 20);
    expect(haptics.cues, hasLength(2));
    expect(screen.isOn, isFalse);
    clock.advance(const Duration(seconds: 30));
    await tick(tester, 10);
    expect(haptics.cues, hasLength(2));
    await back(tester);
    await back(tester);
  });

  testWidgets('Stop drops the screen flag and gives no cue', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 120)]);
    await boot(tester, await readyServices());
    await toCountdown(tester);
    await tester.tap(find.byKey(const Key('start-a')));
    await tick(tester);
    expect(screen.isOn, isTrue);
    await tester.tap(find.byKey(const Key('stop-a')));
    await tick(tester);
    expect(screen.isOn, isFalse);
    clock.advance(const Duration(minutes: 5));
    await tick(tester);
    expect(haptics.cues, isEmpty);
    await back(tester);
    await back(tester);
  });

  testWidgets('a frame that ended 2 min ago while away gets no late cue but '
      'shows "ended … ago"', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 60)]);
    await boot(tester, await readyServices());
    await toCountdown(tester);
    await tester.tap(find.byKey(const Key('start-a')));
    await tick(tester);
    await back(tester);
    await back(tester);
    clock.advance(const Duration(minutes: 3));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tick(tester);
    await toCountdown(tester);
    expect(haptics.cues, isEmpty);
    expect(textOf(tester, 'big-sub'), contains('2:00'));
    await back(tester);
    await back(tester);
  });

  testWidgets('earlier completed frame, then leaving while another runs: no '
      'interstitial; leaving after it ends: one', (tester) async {
    final c = FakeClock();
    resetData(cameras: [camera40()], frames: [frame('a', 5), frame('b', 300)]);
    final services = await readyServices(
      pacer: InterstitialPacer(clock: c.call),
    );
    await boot(tester, services, withClock: c);
    await toCountdown(tester);
    await tester.tap(find.byKey(const Key('start-a')));
    await tick(tester);
    c.advance(const Duration(seconds: 6));
    await tick(tester);
    await tester.tap(find.byKey(const Key('start-b')));
    await tick(tester);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 0);
    await back(tester);
    c.advance(const Duration(seconds: 301));
    await tick(tester);
    await toCountdown(tester);
    await back(tester);
    expect(adsOf(services).interstitialsShown, 1);
    await back(tester);
  });
}
