// AC 8: countdown on a wall clock, screen on, cues at T−10 s and 0, notes.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/countdown/countdown_screen.dart';
import 'package:pinhole_bench/features/storage/models.dart';

import 'support/harness.dart';

Frame frame(String id, double seconds, {String note = ''}) => Frame(
  id: id,
  cameraName: 'Box 40',
  filmName: '',
  seconds: seconds,
  note: note,
);

/// Cameras → Box 40 → Exposure → Countdown.
Future<void> openCountdown(WidgetTester tester) async {
  await tester.tap(find.text('Box 40'));
  await tester.pumpAndSettle();
  await tester.tap(find.byKey(const Key('open-countdown')));
  await tester.pumpAndSettle();
  expect(find.byType(CountdownScreen), findsOneWidget);
}

/// Moves the wall clock and lets the ticker run.
Future<void> elapse(WidgetTester tester, Duration d) async {
  clock.advance(d);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 100));
}

Future<void> tap(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 100));
}

String digits(WidgetTester tester) => textOf(tester, 'big-digits');
String sub(WidgetTester tester) => textOf(tester, 'big-sub');

Future<void> awayFor(WidgetTester tester, Duration d) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
  clock.advance(d);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pump(const Duration(milliseconds: 100));
  await tester.pump(const Duration(milliseconds: 600));
}

void main() {
  setUp(clearAssets);

  testWidgets('screen stays on while running; cues at T−10 s and 0', (
    tester,
  ) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    expect(digits(tester), '40.0');
    expect(screen.isOn, isFalse);

    await tap(tester, 'start-a');
    expect(screen.isOn, isTrue, reason: 'keep-screen-on while running');
    await elapse(tester, const Duration(seconds: 29, milliseconds: 800));
    expect(haptics.cues, isEmpty);
    expect(digits(tester), '10.2');
    await elapse(tester, const Duration(milliseconds: 300)); // T−9.9 s
    expect(haptics.cues, hasLength(1), reason: 'T−10 s cue');
    await elapse(tester, const Duration(seconds: 9));
    expect(haptics.cues, hasLength(1));
    await elapse(tester, const Duration(seconds: 1));
    expect(haptics.cues, hasLength(2), reason: 'cue at 0');
    expect(screen.isOn, isFalse, reason: 'flag cleared after the end');
    expect(sub(tester), Strings.endedAgo(Duration.zero));
    expect(find.text(Strings.closeShutter), findsOneWidget);
    await elapse(tester, const Duration(seconds: 5));
    expect(haptics.cues, hasLength(2), reason: 'no repeat');
  });

  testWidgets('short exposures (< 30 s) only cue at 0', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 20)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'start-a');
    await elapse(tester, const Duration(seconds: 15));
    expect(haptics.cues, isEmpty);
    await elapse(tester, const Duration(seconds: 5));
    expect(haptics.cues, hasLength(1));
  });

  testWidgets('leaving for 60 s and returning shows the remainder', (
    tester,
  ) async {
    resetData(cameras: [camera40()], frames: [frame('a', 220)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    expect(digits(tester), '3:40');
    await tap(tester, 'start-a');
    await elapse(tester, const Duration(seconds: 10));
    expect(digits(tester), '3:30');
    await awayFor(tester, const Duration(seconds: 60));
    expect(digits(tester), '2:30');
    expect(sub(tester), Strings.running);
  });

  testWidgets('leaving for 60 s past the end shows "ended … ago"', (
    tester,
  ) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'start-a');
    await awayFor(tester, const Duration(seconds: 60));
    expect(digits(tester), '0.0');
    expect(sub(tester), 'ended 0:20 ago');
    expect(textOf(tester, 'status-a'), 'ended 0:20 ago');
  });

  testWidgets('a running frame survives a restart (wall-clock end time)', (
    tester,
  ) async {
    resetData(cameras: [camera40()], frames: [frame('a', 220)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'start-a');
    clock.advance(const Duration(seconds: 100));
    await restart(tester);
    await openCountdown(tester);
    await tester.pump(const Duration(milliseconds: 200));
    expect(digits(tester), '2:00');
  });

  testWidgets('Stop returns the frame to the queue', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'start-a');
    await elapse(tester, const Duration(seconds: 5));
    await tap(tester, 'stop-a');
    expect(sub(tester), Strings.ready);
    expect(screen.isOn, isFalse);
    expect(find.byKey(const Key('start-a')), findsOneWidget);
  });

  testWidgets('notes persist per frame', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40), frame('b', 220)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'note-btn-b');
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byKey(const Key('note-field')),
      'frame 4, 3:40, overcast',
    );
    await tester.pump();
    await tester.tap(find.byKey(const Key('note-save')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'note-b'), 'frame 4, 3:40, overcast');
    expect(find.byKey(const Key('note-a')), findsNothing);
    await restart(tester);
    await openCountdown(tester);
    expect(textOf(tester, 'note-b'), 'frame 4, 3:40, overcast');
    expect(find.byKey(const Key('note-a')), findsNothing);
  });

  testWidgets('notes are capped at 120 characters', (tester) async {
    resetData(cameras: [camera40()], frames: [frame('a', 40)]);
    await boot(tester, await readyServices());
    await openCountdown(tester);
    await tap(tester, 'note-btn-a');
    await tester.pumpAndSettle();
    await tester.enterText(find.byKey(const Key('note-field')), 'x' * 200);
    await tester.pump();
    await tester.tap(find.byKey(const Key('note-save')));
    await tester.pumpAndSettle();
    expect(textOf(tester, 'note-a'), 'x' * maxNoteLength);
  });
}
