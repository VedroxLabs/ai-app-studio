// QA (attempt 1), defect D2. On Android 11+ the mic dialog offers "Only
// this time"; that grant (and any grant auto-reset for an unused app, or a
// single "Don't allow") leaves the permission in a state where the system
// WILL show its dialog again. The app must ask once per Speak tap in that
// state, and keep the Declined screen for "don't ask again" only. Today the
// app only reads the status after the first explanation, so a storyteller
// who chose "Only this time" can never record again without going to
// system Settings.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/recording/mic_declined_screen.dart';
import 'package:baithak_voice/features/recording/recording_screen.dart';

import '../helpers.dart';

void main() {
  testWidgets('re-askable mic (one-time grant expired) asks once, records', (
    tester,
  ) async {
    final h = Harness(mic: MicStatus.denied, onRequest: MicStatus.granted);
    addTearDown(h.dispose);
    await h.pump(tester, prefs: Harness.returning(micExplained: true));
    await tester.tap(find.byKey(const Key('speak')));
    await tester.pumpAndSettle();
    expect(h.mic.requests, 1, reason: 'the system dialog can still be shown');
    expect(find.byType(RecordingScreen), findsOneWidget);
    expect(find.byType(MicDeclinedScreen), findsNothing);
  });

  testWidgets('"don\'t ask again" still goes straight to Declined, no ask', (
    tester,
  ) async {
    final h = Harness(mic: MicStatus.permanentlyDenied);
    addTearDown(h.dispose);
    await h.pump(tester, prefs: Harness.returning(micExplained: true));
    await tester.tap(find.byKey(const Key('speak')));
    await tester.pumpAndSettle();
    expect(h.mic.requests, 0);
    expect(find.byType(MicDeclinedScreen), findsOneWidget);
  });
}
