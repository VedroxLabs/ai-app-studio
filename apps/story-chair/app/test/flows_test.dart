import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roz_ek_sawal/app/app_config.dart';
import 'package:roz_ek_sawal/app/strings.dart';
import 'package:roz_ek_sawal/features/core/services.dart';
import 'package:roz_ek_sawal/features/recording/recording_screen.dart';
import 'package:roz_ek_sawal/features/saved/saved_screen.dart';
import 'package:roz_ek_sawal/features/today/today_screen.dart';
import 'package:studio_core/studio_core.dart';

import 'helpers.dart';

void main() {
  late Harness h;

  tearDown(() => h.dispose());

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

  group('first run', () {
    testWidgets('Language → Setup → Today, no ads anywhere', (tester) async {
      h = Harness();
      await h.pump(tester);
      expect(find.text(en.hindiButton), findsOneWidget);
      await tapText(tester, en.englishButton);
      expect(find.text(en.setupTitle), findsOneWidget);
      expect(
        find.text(en.reminderOff),
        findsOneWidget,
        reason: 'off by default',
      );
      await tapText(tester, en.start);
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.byKey(const Key('today-question')), findsOneWidget);
      expect(h.ads.bannersCreated, 0);
      expect(h.mic.requests, 0, reason: 'never asks for the mic at launch');
    });

    testWidgets('choosing हिन्दी switches every screen to Hindi', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester);
      await tapText(tester, hi.hindiButton);
      expect(find.text(hi.setupTitle), findsOneWidget);
      await tapText(tester, hi.start);
      expect(find.text(hi.speak), findsOneWidget);
      expect(find.text(hi.todayHeading), findsOneWidget);
    });

    testWidgets('storyteller name from setup is kept', (tester) async {
      h = Harness();
      await h.pump(tester);
      await tapText(tester, en.englishButton);
      await tester.enterText(find.byType(TextField).first, '  Kamla ');
      await tester.pumpAndSettle();
      await tapText(tester, en.start);
      expect(h.controller.name, 'Kamla');
    });

    testWidgets('after first run the app opens straight on Today [U6]', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning());
      expect(find.byType(TodayScreen), findsOneWidget);
    });

    testWidgets('device language hi preselects Hindi', (tester) async {
      h = Harness();
      await h.pump(tester, deviceLang: AppLang.hi);
      expect(h.controller.lang, AppLang.hi);
    });
  });

  group('three taps [U6]', () {
    testWidgets(
      'Speak → Stop → Send opens the share sheet with the .m4a and card',
      (tester) async {
        h = Harness(mic: MicStatus.granted);
        await h.pump(tester, prefs: Harness.returning());
        final question = tester
            .widget<Text>(find.byKey(const Key('today-question')))
            .data!;

        await tapKey(tester, 'speak'); // 1
        expect(find.byType(RecordingScreen), findsOneWidget);
        expect(h.recorder.isOpen, isTrue);
        expect(h.awake.on, isTrue, reason: 'screen kept on while recording');
        expect(find.text(en.recordingBanner), findsOneWidget);

        await tapKey(tester, 'stop'); // 2
        expect(find.byType(SavedScreen), findsOneWidget);
        expect(h.recorder.isOpen, isFalse);
        expect(h.awake.on, isFalse);
        expect(h.haptics, isTrue);
        expect(find.text(en.saved), findsOneWidget);
        expect(find.byKey(const Key('auto-stop-notice')), findsNothing);

        await tapText(tester, en.send); // 3
        expect(h.sharer.shares, hasLength(1));
        final files = h.sharer.shares.single;
        expect(files.first.path, endsWith('.m4a'));
        expect(files.first.mimeType, 'audio/mp4');
        expect(files.last.mimeType, 'image/png');
        expect(h.sharer.existedAtShare.single, isTrue);

        final stories = h.stories.all();
        expect(stories, hasLength(1));
        expect(stories.single.question, question);
        expect(h.controller.answeredToday(DateTime(2026, 12, 7)), isTrue);

        await tapText(tester, en.done);
        expect(find.byType(TodayScreen), findsOneWidget);
        expect(find.text(en.answeredToday), findsOneWidget);
      },
    );

    testWidgets('picture card can be switched off', (tester) async {
      h = Harness(mic: MicStatus.granted);
      await h.pump(
        tester,
        prefs: {...Harness.returning(), 'bv.include_card': false},
      );
      await tapKey(tester, 'speak');
      await tapKey(tester, 'stop');
      await tapText(tester, en.send);
      expect(h.sharer.shares.single, hasLength(1));
      expect(h.cards.renders, 0);
    });

    testWidgets('nothing is shared without a Send tap [SC-6]', (tester) async {
      h = Harness(mic: MicStatus.granted);
      await h.pump(tester, prefs: Harness.returning());
      await tapKey(tester, 'speak');
      await tapKey(tester, 'stop');
      await tapText(tester, en.done);
      expect(h.sharer.shares, isEmpty);
    });

    testWidgets('Record again keeps the question and records a new clip', (
      tester,
    ) async {
      h = Harness(mic: MicStatus.granted);
      await h.pump(tester, prefs: Harness.returning());
      await tapKey(tester, 'speak');
      await tapKey(tester, 'stop');
      h.now = DateTime(2026, 12, 7, 9, 5);
      await tapText(tester, en.recordAgain);
      expect(find.byType(RecordingScreen), findsOneWidget);
      await tapKey(tester, 'stop');
      expect(h.stories.all(), hasLength(2));
    });
  });

  group('mic explanation [SC-2] and declined [SC-4]', () {
    testWidgets('shown on the first Speak tap; Continue asks the system once', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning(micExplained: false));
      expect(find.text(en.micExplainBody), findsNothing);
      await tapKey(tester, 'speak');
      expect(find.text(en.micExplainBody), findsOneWidget);
      expect(h.mic.requests, 0, reason: 'explanation comes before the dialog');
      await tapText(tester, en.continueLabel);
      expect(h.mic.requests, 1);
      expect(find.byType(RecordingScreen), findsOneWidget);
      await tapKey(tester, 'stop');
      await tapText(tester, en.done);
      // Second time: no explanation, straight to recording.
      await tapKey(tester, 'speak');
      expect(find.text(en.micExplainBody), findsNothing);
      expect(find.byType(RecordingScreen), findsOneWidget);
      expect(h.mic.requests, 1);
    });

    testWidgets('Not now and Back both leave without asking', (tester) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning(micExplained: false));
      await tapKey(tester, 'speak');
      await tapText(tester, en.notNow);
      expect(find.byType(TodayScreen), findsOneWidget);
      await tapKey(tester, 'speak');
      expect(find.text(en.micExplainBody), findsOneWidget);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(h.mic.requests, 0);
      expect(h.recorder.started, isEmpty);
    });

    testWidgets('declined: one calm screen, Open settings, no re-prompt loop', (
      tester,
    ) async {
      h = Harness(onRequest: MicStatus.permanentlyDenied);
      await h.pump(tester, prefs: Harness.returning(micExplained: false));
      await tapKey(tester, 'speak');
      await tapText(tester, en.continueLabel);
      expect(find.text(en.micDeclinedBody), findsOneWidget);
      await tapText(tester, en.openSettings);
      expect(h.mic.settingsOpened, 1);
      await tapText(tester, en.back);
      expect(find.byType(TodayScreen), findsOneWidget);
      await tapKey(tester, 'speak');
      expect(find.text(en.micDeclinedBody), findsOneWidget);
      expect(h.mic.requests, 1, reason: 'never asks again in a loop');
      expect(h.recorder.started, isEmpty);
    });

    testWidgets('declined: questions, playback, re-share and settings work', (
      tester,
    ) async {
      h = Harness(mic: MicStatus.denied);
      final path = h.stories.newRecordingPath(DateTime(2026, 12, 1));
      File(path).writeAsBytesSync([1, 2, 3]);
      h.stories.add(
        path: path,
        questionId: 'q001',
        question: 'Old question?',
        otherQuestion: '',
        createdAt: DateTime(2026, 12, 1),
      );
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.anotherQuestion);
      await tapText(tester, en.listen);
      expect(h.speaker.spoken, isNotEmpty);
      await tapText(tester, en.myStories);
      await tapText(tester, en.play);
      expect(h.player.played, [path]);
      await tapText(tester, en.send);
      expect(h.sharer.shares, hasLength(1));
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapText(tester, en.settings);
      expect(find.text(en.deleteAll), findsOneWidget);
    });
  });

  group('mic limits [SC-3]', () {
    Future<void> startRecording(WidgetTester tester) async {
      h = Harness(mic: MicStatus.granted);
      await h.pump(tester, prefs: Harness.returning());
      await tapKey(tester, 'speak');
      expect(h.recorder.isOpen, isTrue);
    }

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      testWidgets('lifecycle $state stops, saves and tells the user', (
        tester,
      ) async {
        await startRecording(tester);
        tester.binding.handleAppLifecycleStateChanged(state);
        await tester.pump();
        tester.binding.handleAppLifecycleStateChanged(
          AppLifecycleState.resumed,
        );
        await tester.pumpAndSettle();
        expect(h.recorder.isOpen, isFalse);
        expect(h.stories.all(), hasLength(1));
        expect(find.text(en.autoStoppedLeft), findsOneWidget);
      });
    }

    testWidgets('audio-focus loss (a call) stops and saves', (tester) async {
      await startRecording(tester);
      h.recorder.interrupt();
      await tester.pumpAndSettle();
      expect(h.recorder.isOpen, isFalse);
      expect(h.stories.all(), hasLength(1));
      expect(find.text(en.autoStoppedInterrupted), findsOneWidget);
    });

    testWidgets('countdown only in the last 60 s; 15-minute cap auto-saves', (
      tester,
    ) async {
      await startRecording(tester);
      await tester.pump(const Duration(minutes: 13, seconds: 59));
      expect(find.byKey(const Key('countdown')), findsNothing);
      expect(find.text(en.elapsed('13:59')), findsOneWidget);
      await tester.pump(const Duration(seconds: 2));
      expect(find.byKey(const Key('countdown')), findsOneWidget);
      expect(find.text(en.secondsLeft(59)), findsOneWidget);
      await tester.pump(const Duration(seconds: 59));
      await tester.pumpAndSettle();
      expect(h.recorder.isOpen, isFalse);
      expect(find.text(en.autoStoppedCap), findsOneWidget);
      expect(h.stories.all(), hasLength(1));
    });

    testWidgets('Back while recording stops and saves (never loses it)', (
      tester,
    ) async {
      await startRecording(tester);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(h.recorder.isOpen, isFalse);
      expect(find.byType(SavedScreen), findsOneWidget);
    });

    testWidgets('a recorder that fails to start leaves no open mic', (
      tester,
    ) async {
      h = Harness(mic: MicStatus.granted);
      h.recorder.failStart = true;
      await h.pump(tester, prefs: Harness.returning());
      await tapKey(tester, 'speak');
      expect(find.byType(TodayScreen), findsOneWidget);
      expect(find.text(en.recordFailed), findsOneWidget);
      expect(h.awake.on, isFalse);
    });
  });

  group('My Stories', () {
    void seed(Harness h, int n) {
      for (var i = 0; i < n; i++) {
        final at = DateTime(2026, 12, 1 + i);
        final path = h.stories.newRecordingPath(at);
        File(path).writeAsBytesSync([i]);
        h.stories.add(
          path: path,
          questionId: 'q00$i',
          question: 'Question $i?',
          otherQuestion: '',
          createdAt: at,
        );
      }
    }

    testWidgets('empty state shows the backup hint [SC-7]', (tester) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.myStories);
      expect(find.text(en.backupNote), findsOneWidget);
      expect(find.text(en.sendAll), findsNothing);
    });

    testWidgets(
      'delete asks first; Cancel keeps, Delete removes the file [SC-8]',
      (tester) async {
        h = Harness();
        seed(h, 2);
        final file = h.stories.fileOf(h.stories.all().first);
        await h.pump(tester, prefs: Harness.returning());
        await tapText(tester, en.myStories);
        await tapText(tester, en.delete);
        expect(find.text(en.deleteStoryTitle), findsOneWidget);
        await tapText(tester, en.cancel);
        expect(file.existsSync(), isTrue);
        await tapText(tester, en.delete);
        await tester.tap(find.widgetWithText(FilledButton, en.delete));
        await tester.pumpAndSettle();
        expect(file.existsSync(), isFalse);
        expect(h.stories.all(), hasLength(1));
        expect(find.text('Question 1?'), findsNothing);
      },
    );

    testWidgets('Send all shares a zip from cache, then deletes it [SC-5]', (
      tester,
    ) async {
      h = Harness();
      seed(h, 3);
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.myStories);
      await tapText(tester, en.sendAll);
      final shared = h.sharer.shares.single.single;
      expect(shared.mimeType, 'application/zip');
      expect(shared.path, startsWith(h.cacheDir.path));
      expect(h.sharer.existedAtShare.single, isTrue);
      expect(File(shared.path).existsSync(), isFalse);
    });
  });

  group('ads [SC-10]', () {
    testWidgets('first session: no banner on My Stories', (tester) async {
      h = Harness(firstSession: true);
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.myStories);
      expect(h.ads.bannersCreated, 0);
    });

    testWidgets('later sessions: one banner, only on My Stories, 32 dp clear', (
      tester,
    ) async {
      h = Harness(mic: MicStatus.granted);
      final path = h.stories.newRecordingPath(DateTime(2026, 12, 1));
      File(path).writeAsBytesSync([1]);
      h.stories.add(
        path: path,
        questionId: 'q001',
        question: 'Q?',
        otherQuestion: '',
        createdAt: DateTime(2026, 12, 1),
      );
      await h.pump(tester, prefs: Harness.returning());
      // Today, Recording, Saved, Settings: none.
      await tapKey(tester, 'speak');
      await tapKey(tester, 'stop');
      await tapText(tester, en.done);
      await tapText(tester, en.settings);
      await tester.pageBack();
      await tester.pumpAndSettle();
      expect(h.ads.bannersCreated, 0);
      expect(h.ads.interstitialsShown, 0);
      await tapText(tester, en.myStories);
      expect(h.ads.bannersCreated, 1);
      expect(find.byType(ContentBanner, skipOffstage: false), findsOneWidget);
      // The banner sits below the backup note, not next to a Send button.
      final note = tester.getRect(
        find.byKey(const Key('backup-note'), skipOffstage: false),
      );
      final area = tester.getRect(
        find.byKey(ContentBanner.areaKey, skipOffstage: false),
      );
      final sends = find
          .text(en.send)
          .evaluate()
          .map((e) => tester.getRect(find.byWidget(e.widget)));
      expect(area.top, greaterThan(note.bottom));
      for (final s in sends) {
        expect(area.top - s.bottom, greaterThanOrEqualTo(ContentBanner.gap));
      }
      expect(h.ads.rewardedRequests, 0);
    });
  });

  group('G ad rating and Hindi settings tiles', () {
    test('production services request G-rated ads only', () {
      expect(AppConfig.maxAdContentRating, AdContentRating.g);
      expect(
        File('lib/main.dart').readAsStringSync(),
        contains('maxAdContentRating: AppConfig.maxAdContentRating'),
      );
    });

    testWidgets('Hindi language shows Hindi settings tiles', (tester) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning(lang: 'hi'));
      await tapText(tester, hi.settings);
      expect(find.text(StudioSettingsLabels.hindi.licences), findsOneWidget);
      expect(find.text('Open-source licences'), findsNothing);
    });
  });

  group('Today', () {
    testWidgets('Listen reads the question in the chosen language', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning(lang: 'hi'));
      await tapText(tester, hi.listen);
      final (text, lang) = h.speaker.spoken.single;
      expect(lang, AppLang.hi);
      expect(text, h.controller.bank.byId('q001')!.hi);
    });

    testWidgets('auto-read reads the question on open', (tester) async {
      h = Harness();
      await h.pump(
        tester,
        prefs: {...Harness.returning(), 'bv.auto_read': true},
      );
      expect(h.speaker.spoken, hasLength(1));
    });

    testWidgets('Another question moves on', (tester) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning());
      String current() =>
          tester.widget<Text>(find.byKey(const Key('today-question'))).data!;
      final first = current();
      await tapText(tester, en.anotherQuestion);
      expect(current(), isNot(first));
    });

    testWidgets('touch targets: buttons >= 64 dp, record button >= 160 dp', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning());
      for (final e in find.bySubtype<ButtonStyleButton>().evaluate()) {
        final size = tester.getSize(find.byWidget(e.widget));
        expect(size.height, greaterThanOrEqualTo(64));
      }
      final speak = tester.getSize(find.byKey(const Key('speak')));
      expect(speak.width, greaterThanOrEqualTo(160));
      expect(speak.height, greaterThanOrEqualTo(160));
    });
  });

  group('settings', () {
    testWidgets('Delete all my recordings confirms and removes files [SC-8]', (
      tester,
    ) async {
      h = Harness();
      final path = h.stories.newRecordingPath(DateTime(2026, 12, 1));
      File(path).writeAsBytesSync([1]);
      h.stories.add(
        path: path,
        questionId: 'q001',
        question: 'Q?',
        otherQuestion: '',
        createdAt: DateTime(2026, 12, 1),
      );
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.settings);
      expect(find.byKey(const Key('settings-backup-note')), findsOneWidget);
      expect(find.text(en.privacyLine), findsOneWidget);
      await tapText(tester, en.deleteAll);
      expect(find.text(en.deleteAllTitle), findsOneWidget);
      await tester.tap(find.widgetWithText(FilledButton, en.delete));
      await tester.pumpAndSettle();
      expect(File(path).existsSync(), isFalse);
      expect(h.stories.all(), isEmpty);
      expect(find.text('Privacy policy'), findsOneWidget);
      expect(find.text('Open-source licences'), findsOneWidget);
    });

    Future<void> setReminder(WidgetTester tester) async {
      await tapText(tester, en.settings);
      await tapText(tester, en.setReminder);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    testWidgets(
      'reminder: explanation first, then permission, generic text [SC-9]',
      (tester) async {
        h = Harness();
        await h.pump(tester, prefs: Harness.returning());
        await setReminder(tester);
        expect(find.text(en.notifyExplainBody), findsOneWidget);
        expect(h.notifications.requests, 0);
        await tapText(tester, en.continueLabel);
        expect(h.notifications.requests, 1);
        final s = h.reminders.scheduled.single;
        expect(s['body'], "Today's question is waiting");
        expect(h.controller.reminderOn, isTrue);
        await tapText(tester, en.turnReminderOff);
        expect(h.reminders.cancels, 1);
        expect(h.controller.reminderOn, isFalse);
      },
    );

    testWidgets('reminder: Not now asks nothing; refusal keeps it off', (
      tester,
    ) async {
      h = Harness();
      h.notifications.allow = false;
      await h.pump(tester, prefs: Harness.returning());
      await setReminder(tester);
      await tapText(tester, en.notNow);
      expect(h.notifications.requests, 0);
      await tapText(tester, en.setReminder);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      await tapText(tester, en.continueLabel);
      expect(h.notifications.requests, 1);
      expect(h.reminders.scheduled, isEmpty);
      expect(h.controller.reminderOn, isFalse);
      expect(find.text(en.notifyDenied), findsOneWidget);
    });

    testWidgets('language switch re-labels the app and the reminder', (
      tester,
    ) async {
      h = Harness();
      await h.pump(
        tester,
        prefs: {...Harness.returning(), 'bv.reminder_on': true},
      );
      await tapText(tester, en.settings);
      await tapText(tester, hi.hindiButton);
      expect(find.text(hi.settings), findsWidgets);
      expect(h.reminders.scheduled.single['body'], hi.notificationBody);
    });

    testWidgets('own questions: add, edit, delete; they come first', (
      tester,
    ) async {
      h = Harness();
      await h.pump(tester, prefs: Harness.returning());
      await tapText(tester, en.settings);
      await tapText(tester, en.ownQuestionsButton);
      await tapText(tester, en.addQuestion);
      await tester.enterText(find.byType(TextField), 'Tell us about the farm.');
      await tester.pumpAndSettle();
      await tapText(tester, en.save);
      expect(find.text('Tell us about the farm.'), findsOneWidget);
      await tapText(tester, en.edit);
      await tester.enterText(find.byType(TextField), 'Tell us about the mill.');
      await tester.pumpAndSettle();
      await tapText(tester, en.save);
      expect(find.text('Tell us about the mill.'), findsOneWidget);
      // Back to Today: the family question is shown after "Another question".
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tester.pageBack();
      await tester.pumpAndSettle();
      await tapText(tester, en.anotherQuestion);
      expect(find.text('Tell us about the mill.'), findsOneWidget);
      await tapText(tester, en.settings);
      await tapText(tester, en.ownQuestionsButton);
      await tapText(tester, en.delete);
      await tester.tap(find.widgetWithText(FilledButton, en.delete));
      await tester.pumpAndSettle();
      expect(find.text(en.noOwnQuestions), findsOneWidget);
    });

    testWidgets('switching every deck off shows a hint, not a crash', (
      tester,
    ) async {
      h = Harness();
      await h.pump(
        tester,
        prefs: {...Harness.returning(), 'bv.decks': <String>[]},
      );
      expect(find.text(en.noQuestions), findsOneWidget);
    });
  });
}
