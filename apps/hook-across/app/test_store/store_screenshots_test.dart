// Store screenshots for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/hook-across/app with:
//   python3 test_store/make_store_fonts.py      # needs fontTools; once
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output:
// apps/hook-across/store/screenshots/*.png (1080x1920) and
// apps/hook-across/store/feature-graphic.png (1024x500).
//
// Same harness as apps/round-repeat/app/test_store: `flutter run` on the
// headless flutter-tester device instead of `flutter test`, because
// `flutter test` forces box-glyph test fonts. One difference: this app shows
// "→" and "↔" (direction labels, rules, change rows), which the SDK's Roboto
// lacks, and flutter-tester has no glyph fallback. make_store_fonts.py
// writes Roboto copies with those two glyphs added from DejaVu Sans to
// build/store_fonts/ (git-ignored, never shipped); this harness loads them
// when present and refuses to run without them, so no box glyph reaches the
// store. On a phone the arrows come from the system font as usual.
// Ads are never initialised, so no ad slot appears in the screenshots.
// Every screen is reached through the real flow (example, paste, convert,
// save); nothing is drawn by hand.
// This file lives outside test/ so the QA suite does not run it, which makes
// the analyzer treat SharedPreferences' @visibleForTesting mocks as non-test use.
// ignore_for_file: invalid_use_of_visible_for_testing_member

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/strings.dart';
import 'package:hook_across/app/studio_app.dart';
import 'package:hook_across/app/theme.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/result/diff_text.dart';
import 'package:hook_across/features/share/share_channel.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/testing.dart';

const _shots = '../../store/screenshots';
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

const _roboto = [
  'Roboto-Regular.ttf',
  'Roboto-Medium.ttf',
  'Roboto-Bold.ttf',
  'Roboto-Light.ttf',
];

/// An original US-terms pattern written for these screenshots.
const _usPattern = '''Mint Shell Edging
Hook: H-8 (5 mm). Yarn: worsted cotton.

Row 1: ch 26, sc in 2nd ch from hook and in each ch across, turn. (25 sts)
Row 2: ch 1, sc in first st, *skip 2 sts, 5 dc in next st, skip 2 sts, sc in next st* across, turn.
Row 3: ch 3, 2 dc in first st, *sc in center dc of next shell, 5 dc in next sc* across, ending 3 dc in last st.
Fasten off and weave in ends with a tapestry needle.''';

/// Mixed on purpose: US "sc" and UK "htr" in the same lines.
const _mixedPattern = '''Round 1: ch 2, 8 sc in second ch from hook.
Round 2: 2 htr in each st around, sl st to join. (16 sts)
Round 3: ch 1, *sc in next st, 2 htr in next st* around.''';

/// Shares nothing in and records nothing out.
class _NoShare implements ShareChannel {
  @override
  Stream<void> get pendingTextReady => const Stream.empty();

  @override
  Future<String?> takePendingText() async => null;

  @override
  Future<bool> shareText(String text) async => true;
}

void _phone(WidgetTester tester) {
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

Future<void> _boot(WidgetTester tester) async {
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues({});
  final dir = Directory.systemTemp.createTempSync('hook_across_store_');
  AppStore.patternsDirectory = () async => dir;
  // Asset reads go to the real engine, which fake time never waits for:
  // warm rootBundle's cache with real time first.
  await tester.runAsync(() async {
    for (final a in const ['assets/terms.json', 'assets/example_pattern.txt']) {
      await rootBundle.loadString(a);
    }
  });
  await tester.pumpWidget(
    StudioApp(
      services: fakeStudioServices(firstSession: false),
      share: _NoShare(),
    ),
  );
  await _settle(tester);
}

/// The screen's main vertical list (not the scroller inside a text field).
Finder _mainList() => find
    .byElementPredicate(
      (e) =>
          e.widget is Scrollable &&
          (e.widget as Scrollable).axisDirection == AxisDirection.down &&
          e.findAncestorWidgetOfExactType<EditableText>() == null,
    )
    .first;

/// Lets real I/O (assets, isolates) finish, then settles fake time.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 300)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

Future<void> _tap(WidgetTester tester, Finder finder) async {
  if (finder.evaluate().isEmpty) {
    await tester.scrollUntilVisible(finder, 200, scrollable: _mainList());
  }
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await _settle(tester);
}

Future<void> _tapKey(WidgetTester tester, String key) =>
    _tap(tester, find.byKey(Key(key)));

Future<void> _type(WidgetTester tester, String text) async {
  final field = find.byKey(const Key('pattern-field'));
  await tester.enterText(field, text);
  await _settle(tester);
  // Close the keyboard focus so the caret is not in the shot.
  FocusManager.instance.primaryFocus?.unfocus();
  await tester.pumpAndSettle();
}

Future<void> _top(WidgetTester tester) async {
  tester.state<ScrollableState>(_mainList()).position.jumpTo(0);
  await tester.pumpAndSettle();
}

Future<void> _back(WidgetTester tester) async {
  await tester.pageBack();
  await tester.pumpAndSettle();
}

Future<void> _save(WidgetTester tester) async {
  await _tapKey(tester, 'save');
  await _tapKey(tester, 'title-save');
}

Future<void> _shot(WidgetTester tester, String name) async {
  // Let any SnackBar time out so it is not in the shot.
  await tester.pump(const Duration(seconds: 10));
  await tester.pumpAndSettle();
  debugDisableShadows = false;
  tester.binding.scheduleFrame();
  await tester.pump();
  try {
    await expectLater(
      find.byType(StudioApp),
      matchesGoldenFile('$_shots/$name.png'),
    );
  } finally {
    debugDisableShadows = true;
  }
}

void main() {
  final self = File('test_store/store_screenshots_test.dart').absolute;
  if (!self.existsSync()) {
    throw StateError('Run from apps/hook-across/app (see header).');
  }
  if (!File('$_storeFonts/Roboto-Regular.ttf').existsSync()) {
    throw StateError('Run test_store/make_store_fonts.py first (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    await _loadFont('Roboto', _storeFonts, _roboto);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 detect: Looks UK, with the terms behind it', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'try-example');
    await _top(tester);
    expect(find.text('Looks UK'), findsOneWidget);
    expect(find.text('htr ×6'), findsOneWidget);
    await _shot(tester, '01-detect-uk');
  });

  testWidgets('02 result: every changed term highlighted', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'try-example');
    await _tapKey(tester, 'convert');
    expect(find.text(Strings.direction(Dialect.uk)), findsOneWidget);
    await _shot(tester, '02-result-diff');
  });

  testWidgets('03 result: tap a term for the original and rule', (
    tester,
  ) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'try-example');
    await _tapKey(tester, 'convert');
    await tester.ensureVisible(find.byType(DiffLine).at(4));
    await tester.pumpAndSettle();
    await tester.tapOnText(find.textRange.ofSubstring('hdc').first);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('sheet-rule')), findsOneWidget);
    await _shot(tester, '03-term-rule');
  });

  testWidgets('04 changes list: swaps and terms left as written', (
    tester,
  ) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'paste-pattern');
    await _type(tester, _usPattern);
    expect(find.text('Looks US'), findsOneWidget);
    await _tapKey(tester, 'convert');
    expect(find.textContaining('1 ambiguous'), findsOneWidget);
    await tester.tap(find.byKey(const Key('changes')));
    await tester.pumpAndSettle();
    expect(find.text('worsted (unchanged)'), findsOneWidget);
    await _shot(tester, '04-changes');
  });

  testWidgets("05 can't tell: it asks instead of guessing", (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'paste-pattern');
    await _type(tester, 'Make a ring: ch 4, 12 dc in ring, ss to join.');
    expect(find.text("Can't tell"), findsOneWidget);
    expect(find.text(Strings.chooseDialect), findsOneWidget);
    await _shot(tester, '05-cant-tell');
  });

  testWidgets('06 mixed: conflicts shown, nothing preselected', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapKey(tester, 'paste-pattern');
    await _type(tester, _mixedPattern);
    expect(find.text('Mixed'), findsOneWidget);
    await _shot(tester, '06-mixed');
  });

  testWidgets('07 glossary', (tester) async {
    _phone(tester);
    await _boot(tester);
    await tester.tap(find.byTooltip(Strings.glossaryTitle));
    await tester.pumpAndSettle();
    await _shot(tester, '07-glossary');
  });

  testWidgets('08 your patterns (saved conversions)', (tester) async {
    _phone(tester);
    await _boot(tester);
    // UK example to US.
    await _tapKey(tester, 'try-example');
    await _tapKey(tester, 'convert');
    await _save(tester);
    await _back(tester);
    await _back(tester);
    // A US pattern to UK.
    await _tapKey(tester, 'paste-pattern');
    await _type(tester, _usPattern);
    expect(find.text('Looks US'), findsOneWidget);
    await _tapKey(tester, 'convert');
    await _save(tester);
    await _back(tester);
    await _back(tester);
    expect(find.text('UK → US'), findsOneWidget);
    expect(find.text('US → UK'), findsOneWidget);
    await _shot(tester, '08-your-patterns');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final icon = MemoryImage(File('../store/icon-512.png').readAsBytesSync());
    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        home: RepaintBoundary(
          key: key,
          child: Material(
            color: AppTheme.plum,
            child: Padding(
              padding: const EdgeInsets.only(left: 64, right: 56),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Hook Across',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontWeight: FontWeight.bold,
                            fontSize: 72,
                            color: AppTheme.lilac,
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'US or UK? See the terms that decide it,\n'
                          'then check every highlighted swap.',
                          style: TextStyle(
                            fontFamily: 'Roboto',
                            fontSize: 28,
                            fontWeight: FontWeight.w500,
                            height: 1.35,
                            color: AppTheme.mintLight,
                          ),
                        ),
                        const SizedBox(height: 26),
                        Wrap(
                          spacing: 12,
                          children: [
                            for (final t in const [
                              'htr  →  hdc',
                              'tr  →  dc',
                              'miss  →  skip',
                            ])
                              _Chip(t),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 28),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(48),
                    child: Image(image: icon, width: 300, height: 300),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await tester.runAsync(() async {
      await precacheImage(icon, tester.element(find.byType(Image)));
    });
    await tester.pumpAndSettle();
    await expectLater(
      find.byKey(key),
      matchesGoldenFile('../../store/feature-graphic.png'),
    );
  });
}

/// A term swap as the Result screen tints it (mint, underlined).
class _Chip extends StatelessWidget {
  const _Chip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: AppTheme.mint.withValues(alpha: 0.22),
      borderRadius: BorderRadius.circular(10),
      border: Border.all(color: AppTheme.mint, width: 2),
    ),
    child: Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
      child: Text(
        text,
        style: const TextStyle(
          fontFamily: 'Roboto',
          fontSize: 24,
          fontWeight: FontWeight.w500,
          color: AppTheme.lilac,
        ),
      ),
    ),
  );
}
