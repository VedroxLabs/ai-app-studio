// QA (attempt 1): every screen in spec.md (1-9, plus the own-questions
// editor) is reachable by taps from a fresh install, with no ad on any of
// them except My Stories after the first session.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/onboarding/language_screen.dart';
import 'package:baithak_voice/features/onboarding/setup_screen.dart';
import 'package:baithak_voice/features/questions/own_questions_screen.dart';
import 'package:baithak_voice/features/recording/mic_declined_screen.dart';
import 'package:baithak_voice/features/recording/mic_explain_screen.dart';
import 'package:baithak_voice/features/recording/recording_screen.dart';
import 'package:baithak_voice/features/saved/saved_screen.dart';
import 'package:baithak_voice/features/settings/settings_screen.dart';
import 'package:baithak_voice/features/shelf/my_stories_screen.dart';
import 'package:baithak_voice/features/today/today_screen.dart';
import 'package:studio_core/studio_core.dart';

import '../helpers.dart';

void main() {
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

  testWidgets('screens 1-9 reachable; no ad outside My Stories', (
    tester,
  ) async {
    final h = Harness(firstSession: true);
    addTearDown(h.dispose);
    await h.pump(tester);
    expect(find.byType(LanguageScreen), findsOneWidget); // 1
    await tapText(tester, en.englishButton);
    expect(find.byType(SetupScreen), findsOneWidget); // 2
    await tapText(tester, en.start);
    expect(find.byType(TodayScreen), findsOneWidget); // 3
    await tapKey(tester, 'speak');
    expect(find.byType(MicExplainScreen), findsOneWidget); // 4
    await tapText(tester, en.continueLabel);
    expect(find.byType(RecordingScreen), findsOneWidget); // 5
    expect(find.byType(ContentBanner), findsNothing);
    await tapKey(tester, 'stop');
    expect(find.byType(SavedScreen), findsOneWidget); // 6
    await tapText(tester, en.done);
    await tapText(tester, en.myStories);
    expect(find.byType(MyStoriesScreen), findsOneWidget); // 8
    expect(h.ads.bannersCreated, 0, reason: 'first session');
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tapText(tester, en.settings);
    expect(find.byType(SettingsScreen), findsOneWidget); // 9
    expect(find.byType(ContentBanner), findsNothing);
    await tapText(tester, en.ownQuestionsButton);
    expect(find.byType(OwnQuestionsScreen), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    await tester.pageBack();
    await tester.pumpAndSettle();
    // 7: the user turns the mic off later.
    h.mic.current = MicStatus.permanentlyDenied;
    await tapKey(tester, 'speak');
    expect(find.byType(MicDeclinedScreen), findsOneWidget);
    expect(find.byType(ContentBanner), findsNothing);
    expect(h.ads.bannersCreated, 0);
    expect(h.ads.interstitialsShown, 0);
  });
}
