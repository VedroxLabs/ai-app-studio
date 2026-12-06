// Raw store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/story-chair/app with:
//   python3 test_store/make_store_fonts.py      # needs fontTools; once
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then
//   python3 test_store/compose_store.py
// which frames the raw captures (build/store_raw/, git-ignored) with the
// caption band from art/design/screenshot-direction.png and writes
// apps/story-chair/store/screenshots/{en,hi}/*.png (1080x1920, 24-bit RGB)
// and apps/story-chair/store/feature-graphic.png (1024x500).
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so every glyph would render as a box. The flutter-tester device used by
// `flutter run` has no such flag; FLUTTER_TEST keeps the headless automated
// test binding. The bundled Noto Sans Devanagari (OFL) is loaded from
// assets/fonts so Hindi is shaped as on a phone. The bundled Noto Sans lacks
// "●" and "✓" (a phone draws them from its fallback fonts), so
// make_store_fonts.py writes Noto Sans copies with those two glyphs added from
// DejaVu Sans to build/store_fonts/ (git-ignored, never shipped); this harness
// refuses to run without them.
//
// Every screen is the real app (StudioApp + real screens + bundled decks)
// with the test fakes from test/helpers.dart in place of plugins: no
// microphone is opened, nothing is recorded or shared, and the ads service is
// never initialised, so no ad slot appears. The storyteller name "Kamla" and
// the answered questions are demo data; the questions are shipped deck text.
// This file lives outside test/ so the QA suite does not run it.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:baithak_voice/app/strings.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/stories/story_card.dart';
import 'package:baithak_voice/theme/bv_palette.dart';

import '../test/helpers.dart';

const _raw = '../build/store_raw';
const _storeFonts = 'build/store_fonts';

String get _sdkFonts {
  final root = Platform.environment['FLUTTER_ROOT'] ?? '/home/user/sdk/flutter';
  return '$root/bin/cache/artifacts/material_fonts';
}

Future<void> _loadFont(String family, String dir, List<String> files) async {
  final loader = FontLoader(family);
  for (final f in files) {
    final bytes = File('$dir/$f').readAsBytesSync();
    loader.addFont(Future.value(ByteData.sublistView(bytes)));
  }
  await loader.load();
}

/// Decodes the eight button glyphs with real time before any screen is
/// built (asset images started inside fake time may never finish), so the
/// screens find them in the image cache.
Future<void> _glyphs(WidgetTester tester) async {
  await tester.runAsync(() async {
    for (final g in const [
      'speak', 'stop', 'play', 'send', 'listen', 'another', 'saved', 'shelf', //
    ]) {
      final done = Completer<void>();
      final stream = AssetImage('assets/glyphs/$g.png').resolve(
        ImageConfiguration(bundle: rootBundle, devicePixelRatio: 2.625),
      );
      final listener = ImageStreamListener(
        (_, _) => done.isCompleted ? null : done.complete(),
        onError: (_, _) => done.isCompleted ? null : done.complete(),
      );
      stream.addListener(listener);
      await done.future.timeout(
        const Duration(seconds: 10),
        onTimeout: () => throw StateError('glyph $g did not load'),
      );
      // Keep the listener: the cache holds the image while it is listened to.
      _keep.add((stream, listener));
    }
  });
}

final _keep = <(ImageStream, ImageStreamListener)>[];

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Today's question in every shot (shipped deck text, "Music and radio days").
const _todayId = 'q016';

/// Answered earlier (shipped deck text), newest first on My Stories.
const _answered = [
  ('q026', 6, 18),
  ('q032', 5, 11),
  ('q008', 4, 10),
  ('q001', 3, 17),
];

Map<String, Object> _prefs(AppLang lang, {bool micExplained = true}) => {
  ...Harness.returning(lang: lang.code, micExplained: micExplained),
  'bv.name': 'Kamla',
  'bv.reminder_on': true,
  'bv.reminder_hour': 10,
  'bv.reminder_minute': 0,
  'bv.queue': jsonEncode({
    'currentId': _todayId,
    'answeredOn': null,
    'used': [for (final a in _answered) a.$1],
  }),
};

void _seed(Harness h, AppLang lang) {
  final bank = loadBank();
  final other = lang == AppLang.en ? AppLang.hi : AppLang.en;
  for (final (id, day, hour) in _answered.reversed) {
    final q = bank.byId(id)!;
    final at = DateTime(2026, 12, day, hour, 5);
    final path = h.stories.newRecordingPath(at);
    File(path).writeAsBytesSync([0, 0, 0, 24, 102, 116, 121, 112]);
    h.stories.add(
      path: path,
      questionId: id,
      question: q.text(lang),
      otherQuestion: q.text(other),
      createdAt: at,
    );
  }
}

Future<void> _tapKey(WidgetTester tester, String key) async {
  await tester.ensureVisible(find.byKey(Key(key)));
  await tester.pump();
  await tester.tap(find.byKey(Key(key)));
  await pumpFor(tester, const Duration(milliseconds: 800));
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.ensureVisible(find.text(text).first);
  await tester.pump();
  await tester.tap(find.text(text).first);
  await pumpFor(tester, const Duration(milliseconds: 800));
}

Future<void> pumpFor(WidgetTester tester, Duration d) async {
  const step = Duration(milliseconds: 100);
  var left = d;
  while (left > Duration.zero) {
    await tester.pump(step);
    left -= step;
  }
}

Future<void> _shot(WidgetTester tester, AppLang lang, String name) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 100)),
    );
    await tester.pump();
  }
  tester.binding.scheduleFrame();
  await tester.pump();
  await expectLater(
    find.byType(MaterialApp).first,
    matchesGoldenFile('$_raw/${lang.code}/$name.png'),
  );
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/story-chair/app (see header).');
  }
  if (!File('$_storeFonts/NotoSans-Regular.ttf').existsSync()) {
    throw StateError('Run python3 test_store/make_store_fonts.py first.');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    const noto = ['NotoSans-Regular.ttf', 'NotoSans-Bold.ttf'];
    const deva = [
      'NotoSansDevanagari-Regular.ttf',
      'NotoSansDevanagari-Bold.ttf',
    ];
    await _loadFont('NotoSans', _storeFonts, noto);
    await _loadFont('NotoSansDevanagari', 'assets/fonts', deva);
    // Flutter-tester default family, so any unstyled text uses Noto Sans too.
    await _loadFont('DejaVu Sans', _storeFonts, noto);
    await _loadFont('Roboto', _storeFonts, noto);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  for (final lang in AppLang.values) {
    final s = Strings(lang);

    testWidgets('${lang.code} 01 today', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness(mic: MicStatus.granted);
      addTearDown(h.dispose);
      _seed(h, lang);
      await h.pump(tester, prefs: _prefs(lang), adsReady: false);
      await _shot(tester, lang, '01-today');
    });

    testWidgets('${lang.code} 02 recording', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness(mic: MicStatus.granted);
      addTearDown(h.dispose);
      _seed(h, lang);
      await h.pump(tester, prefs: _prefs(lang), adsReady: false);
      await _tapKey(tester, 'speak');
      expect(h.recorder.isOpen, isTrue);
      await pumpFor(tester, const Duration(minutes: 2, seconds: 14));
      await _shot(tester, lang, '02-recording');
      await _tapKey(tester, 'stop');
    });

    testWidgets('${lang.code} 03 saved', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness(mic: MicStatus.granted);
      addTearDown(h.dispose);
      _seed(h, lang);
      await h.pump(tester, prefs: _prefs(lang), adsReady: false);
      await _tapKey(tester, 'speak');
      await pumpFor(tester, const Duration(seconds: 3));
      await _tapKey(tester, 'stop');
      expect(find.text(s.saved), findsOneWidget);
      await _shot(tester, lang, '03-saved');
    });

    testWidgets('${lang.code} 04 picture card', (tester) async {
      tester.view.physicalSize = const Size(1080, 1350);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final q = loadBank().byId(_todayId)!;
      final other = lang == AppLang.en ? AppLang.hi : AppLang.en;
      final data = CardData(
        question: q.text(lang),
        otherQuestion: q.text(other),
        date: s.formatDate(DateTime(2026, 12, 7)),
        name: 'Kamla',
      );
      await tester.pumpWidget(
        MaterialApp(
          debugShowCheckedModeBanner: false,
          home: ColoredBox(
            color: BvPalette.warmIvory,
            child: CustomPaint(
              size: const Size(1080, 1350),
              painter: _CardPainter(data),
            ),
          ),
        ),
      );
      await _shot(tester, lang, '04-card');
    });

    testWidgets('${lang.code} 05 my stories', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness();
      addTearDown(h.dispose);
      _seed(h, lang);
      await h.pump(tester, prefs: _prefs(lang), adsReady: false);
      await _tapText(tester, s.myStories);
      expect(h.ads.bannersCreated, 0);
      await _shot(tester, lang, '05-my-stories');
    });

    testWidgets('${lang.code} 06 mic explanation', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness();
      addTearDown(h.dispose);
      await h.pump(
        tester,
        prefs: _prefs(lang, micExplained: false),
        adsReady: false,
      );
      await _tapKey(tester, 'speak');
      expect(find.text(s.micExplainBody), findsOneWidget);
      expect(h.mic.requests, 0);
      await _shot(tester, lang, '06-mic-explain');
    });

    testWidgets('${lang.code} 07 setup', (tester) async {
      _phone(tester);
      await _glyphs(tester);
      final h = Harness();
      addTearDown(h.dispose);
      await h.pump(
        tester,
        prefs: {
          'bv.lang': lang.code,
          'bv.lang_chosen': true,
          'bv.reminder_on': true,
          'bv.reminder_hour': 10,
          'bv.reminder_minute': 0,
        },
        adsReady: false,
      );
      expect(find.text(s.setupTitle), findsWidgets);
      await tester.enterText(find.byType(TextField).first, 'Kamla');
      await tester.pump();
      FocusManager.instance.primaryFocus?.unfocus();
      await pumpFor(tester, const Duration(milliseconds: 600));
      await _shot(tester, lang, '07-setup');
    });
  }
}

class _CardPainter extends CustomPainter {
  const _CardPainter(this.data);

  final CardData data;

  @override
  void paint(Canvas canvas, Size size) => paintStoryCard(canvas, data);

  @override
  bool shouldRepaint(covariant _CardPainter old) => false;
}
