import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithak_voice/app/strings.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/recording/mic_declined_screen.dart';
import 'package:baithak_voice/features/recording/recording_screen.dart';
import 'package:baithak_voice/features/saved/saved_screen.dart';

import 'helpers.dart';

/// Acceptance 2: at 200% system font on a 360 x 640 dp phone no text clips
/// on screens 1-9 (any overflow fails the test), in both languages.
void main() {
  late Harness h;

  void smallPhone(WidgetTester tester) {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(360, 640);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  }

  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.ensureVisible(find.text(text).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text(text).first);
    await tester.pumpAndSettle();
  }

  Future<void> tapKey(WidgetTester tester, String key) async {
    await tester.ensureVisible(find.byKey(Key(key)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(key)));
    await tester.pumpAndSettle();
  }

  tearDown(() => h.dispose());

  for (final lang in AppLang.values) {
    final s = Strings(lang);

    testWidgets('screens 1-2 at 200% (${lang.code})', (tester) async {
      smallPhone(tester);
      h = Harness();
      await h.pump(tester, deviceLang: lang);
      expect(find.text(s.hindiButton), findsOneWidget);
      await tapText(
        tester,
        lang == AppLang.hi ? s.hindiButton : s.englishButton,
      );
      expect(find.text(s.setupTitle), findsOneWidget);
      await tapText(tester, s.start);
      expect(tester.takeException(), isNull);
    });

    testWidgets('screens 3-6 at 200% (${lang.code})', (tester) async {
      smallPhone(tester);
      h = Harness(mic: MicStatus.denied, onRequest: MicStatus.granted);
      await h.pump(
        tester,
        prefs: Harness.returning(lang: lang.code, micExplained: false),
      );
      await tapKey(tester, 'speak');
      expect(find.text(s.micExplainBody), findsOneWidget);
      await tapText(tester, s.continueLabel);
      expect(find.byType(RecordingScreen), findsOneWidget);
      await tester.pump(const Duration(minutes: 14, seconds: 30));
      expect(find.byKey(const Key('countdown')), findsOneWidget);
      h.recorder.interrupt();
      await tester.pumpAndSettle();
      expect(find.byType(SavedScreen), findsOneWidget);
      expect(find.text(s.autoStoppedInterrupted), findsOneWidget);
    });

    testWidgets('screen 7 at 200% (${lang.code})', (tester) async {
      smallPhone(tester);
      h = Harness(mic: MicStatus.permanentlyDenied);
      await h.pump(tester, prefs: Harness.returning(lang: lang.code));
      await tapKey(tester, 'speak');
      expect(find.byType(MicDeclinedScreen), findsOneWidget);
    });

    testWidgets('screens 8-9 at 200% (${lang.code})', (tester) async {
      smallPhone(tester);
      h = Harness();
      for (var i = 0; i < 3; i++) {
        final at = DateTime(2026, 12, 1 + i);
        final path = h.stories.newRecordingPath(at);
        File(path).writeAsBytesSync([i]);
        h.stories.add(
          path: path,
          questionId: 'q00${i + 1}',
          question: loadBank().questions[i].text(lang),
          otherQuestion: '',
          createdAt: at,
        );
      }
      await h.pump(tester, prefs: Harness.returning(lang: lang.code));
      await tapText(tester, s.myStories);
      expect(find.text(s.sendAll), findsOneWidget);
      await tester.drag(find.byType(ListView), const Offset(0, -3000));
      await tester.pumpAndSettle();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tapText(tester, s.settings);
      await tester.drag(
        find.byType(SingleChildScrollView).first,
        const Offset(0, -6000),
      );
      await tester.pumpAndSettle();
      expect(find.text(s.credits), findsOneWidget);
    });
  }
}
