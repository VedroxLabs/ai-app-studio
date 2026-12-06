// QA (attempt 1), defect D1 [SC-3]. The recorder start is an async platform
// call. If the app leaves the foreground (Home, a call, screen-off) while
// that call is in flight, the lifecycle event is ignored because
// `_recording` is still false, and the mic then stays open in the
// background. The `if (!mounted) _finish(null)` safety net is also dead code
// for the same reason.
import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:baithak_voice/app/strings.dart';
import 'package:baithak_voice/app/studio_app.dart';
import 'package:baithak_voice/features/core/app_controller.dart';
import 'package:baithak_voice/features/core/services.dart';

import '../helpers.dart';

class _SlowRecorder extends FakeRecorder {
  final Completer<void> gate = Completer<void>();

  @override
  Future<void> start(String path) async {
    await gate.future;
    started.add(path);
    isOpen = true;
    File(path).writeAsBytesSync([0, 0, 0, 24, 102, 116, 121, 112]);
  }

  @override
  Future<String?> stop() async {
    stops++;
    isOpen = false;
    return started.isEmpty ? null : started.last;
  }
}

void main() {
  testWidgets('app paused while the recorder is starting: mic not left open', (
    tester,
  ) async {
    final h = Harness(mic: MicStatus.granted);
    addTearDown(h.dispose);
    final slow = _SlowRecorder();
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues(Harness.returning());
    final controller = await AppController.load(
      bank: loadBank(),
      deviceLang: AppLang.en,
    );
    await h.services.ads.initialize();
    final d = h.deps;
    final deps = AppDeps(
      stories: d.stories,
      recorder: slow,
      player: d.player,
      speaker: d.speaker,
      mic: d.mic,
      notifications: d.notifications,
      reminders: d.reminders,
      sharer: d.sharer,
      cards: d.cards,
      screenAwake: d.screenAwake,
      cacheDir: d.cacheDir,
      clock: d.clock,
      haptic: () async {},
    );
    await tester.pumpWidget(
      StudioApp(services: h.services, controller: controller, deps: deps),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('speak')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));
    // The user presses Home before the platform recorder has started.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    slow.gate.complete();
    await tester.pump();
    await tester.pump();
    expect(
      slow.isOpen,
      isFalse,
      reason: 'SC-3: no recording while the app is not in the foreground',
    );
    expect(h.awake.on, isFalse);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
  });
}
