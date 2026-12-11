// Store screenshots and feature graphic for the Play listing (growth-publisher).
//
// Not part of the QA suite (`flutter test` only runs test/). Regenerate from
// apps/host-folio/app with:
//   FLUTTER_TEST=true flutter run -d flutter-tester \
//     -t test_store/store_screenshots_test.dart
// (the process exits by itself when done), then flatten the PNGs to 24-bit
// RGB (see store/listing.md). Output:
// apps/host-folio/store/screenshots/*.png (1080x1920) and
// apps/host-folio/store/feature-graphic.png (1024x500).
//
// Why `flutter run` and not `flutter test`: `flutter test` forces test fonts,
// so text would render as boxes. The flutter-tester device used by
// `flutter run` has no such flag; FLUTTER_TEST keeps the headless automated
// test binding. The app's own bundled OFL fonts (Cormorant Garamond, Inter)
// are loaded from assets/fonts/, Material Icons from the SDK.
//
// Data: a fictional host ("CL") with eight fictional guests and four dinners,
// typed in through the real FolioController API exactly as the screens would
// (addGuest, updateGuest, newDinner, setGuests, addDish, saveDinner) into the
// real SQLite store (sqflite_common_ffi, in memory, as in test/support.dart).
// Every screen is then reached through the real UI (taps, scrolls). Guard
// notes, "sat together" hints and card faces are computed by the app; nothing
// on screen is drawn by this file. No edition code is entered (no seal), no
// alcohol, no real people, no brands. "Today" is fixed at 7 Dec 2026.

import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:host_folio/app/strings.dart';
import 'package:host_folio/app/studio_app.dart';
import 'package:host_folio/app/theme.dart';
import 'package:host_folio/features/cards/card_export.dart';
import 'package:host_folio/features/cards/card_layouts.dart';
import 'package:host_folio/features/cards/card_ops.dart';
import 'package:host_folio/features/cards/card_painter.dart';
import 'package:host_folio/features/data/folio_controller.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/theme/hf_palette.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/testing.dart';

import '../test/support.dart' show newController;

const _shots = '../../store/screenshots';
const _today = Day(2026, 12, 7);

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

/// Ids of the seeded rows, by short name.
class _Seed {
  final guests = <String, String>{};
  final dinners = <String, String>{};
}

Future<(FolioController, _Seed)> _seed({String theme = 'light'}) async {
  final c = await newController(today: _today);
  final s = _Seed();
  await c.finishWelcome(initials: 'CL', crest: 'wreath');
  await c.setTheme(theme);

  Future<void> guest(
    String name, {
    String likes = '',
    List<String> avoids = const [],
    String notes = '',
  }) async {
    final g = await c.addGuest(name);
    await c.updateGuest(
      Guest(id: g.id, name: g.name, likes: likes, avoids: avoids, notes: notes),
    );
    s.guests[name.split(' ').first] = g.id;
  }

  await guest(
    'Priya N.',
    likes: 'citrus desserts, a walk after dinner',
    avoids: ['mushrooms'],
    notes: 'Hosted us on 2 Nov. Brings her own tea blend.',
  );
  await guest(
    'Daniel O.',
    likes: 'anything slow-roasted',
    avoids: ['coriander'],
    notes: 'Hosted us on 18 Oct.',
  );
  await guest('Mei L.', likes: 'green vegetables, pickles', avoids: ['olives']);
  await guest('Sofia K.', likes: 'spicy starters');
  await guest(
    'Kwame A.',
    likes: 'bread in every form',
    avoids: ['not fond of fennel'],
  );
  await guest(
    'Tom H.',
    likes: 'the cheese course',
    avoids: ['prefers tea after dinner'],
  );
  await guest('Asha R.', likes: 'long, slow lunches');
  await guest('Lucas B.', likes: 'dark chocolate');

  const courses = FolioController.defaultCourses; // Starter … Coffee & tea
  Future<void> dinner(
    String key,
    Day date,
    String occasion,
    List<String> who,
    Map<String, List<String>> menu, {
    Map<int, String> seats = const {},
    int seatCount = 6,
  }) async {
    final d = await c.newDinner();
    s.dinners[key] = d.id;
    await c.saveDinner(
      c.folio.dinners[d.id]!.copyWith(date: date, occasion: occasion),
    );
    await c.setGuests(d.id, [for (final g in who) s.guests[g]!]);
    for (final entry in menu.entries) {
      for (final dish in entry.value) {
        await c.addDish(d.id, courses.indexOf(entry.key), dish);
      }
    }
    await c.saveDinner(
      c.folio.dinners[d.id]!.copyWith(
        seatCount: seatCount,
        seats: {for (final e in seats.entries) e.key: s.guests[e.value]!},
      ),
    );
  }

  await dinner(
    'summer',
    const Day(2026, 9, 20),
    'Late summer lunch',
    ['Priya', 'Asha', 'Lucas', 'Sofia'],
    {
      'Starter': ['Chilled tomato soup'],
      'Main': ['Saffron fish stew', 'Crushed new potatoes'],
      'Dessert': ['Lemon posset'],
    },
    seats: {0: 'Priya', 1: 'Asha', 2: 'Lucas', 3: 'Sofia'},
    seatCount: 4,
  );
  await dinner(
    'autumn',
    const Day(2026, 11, 14),
    'Autumn supper',
    ['Priya', 'Daniel', 'Mei', 'Kwame', 'Lucas', 'Tom'],
    {
      'Starter': ['Roast squash soup'],
      'Main': ['Slow-roasted lamb shoulder'],
      'Sides': ['Green beans with toasted almonds'],
      'Dessert': ['Pear and cardamom tart'],
      'Coffee & tea': ['Coffee, ginger biscuits'],
    },
    seats: {
      0: 'Priya',
      1: 'Daniel',
      2: 'Mei',
      3: 'Kwame',
      4: 'Lucas',
      5: 'Tom',
    },
  );
  await dinner(
    'solstice',
    const Day(2026, 12, 19),
    'Winter solstice supper',
    ['Priya', 'Daniel', 'Sofia', 'Kwame', 'Mei', 'Tom'],
    {
      'Starter': ['Wild mushroom tartlets'],
      'Main': ['Saffron fish stew'],
      'Sides': ['Herb salad with coriander and lime', 'Roast carrots, honey'],
      'Dessert': ['Quince and almond cake'],
      'Coffee & tea': ['Mint tea, dark chocolate thins'],
    },
    seats: {
      0: 'Priya',
      1: 'Daniel',
      2: 'Sofia',
      3: 'Kwame',
      4: 'Mei',
      5: 'Tom',
    },
  );
  await dinner(
    'sunday',
    const Day(2027, 1, 10),
    'Sunday lunch',
    ['Asha', 'Lucas', 'Sofia'],
    {
      'Main': ['Slow-roasted lamb shoulder'],
      'Dessert': ['Quince and almond cake'],
    },
  );
  return (c, s);
}

void _phone(WidgetTester tester) {
  // Real elevation shadows from the first frame (the test default draws
  // outlines instead), restored before the binding's invariant check.
  debugDisableShadows = false;
  addTearDown(() => debugDisableShadows = true);
  tester.view.physicalSize = const Size(1080, 1920);
  tester.view.devicePixelRatio = 2.625;
  addTearDown(tester.view.reset);
}

/// Lets real I/O (SQLite, SVG decoding) finish, then settles fake time.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 150)),
    );
    await tester.pump(const Duration(milliseconds: 300));
  }
  await tester.pumpAndSettle();
}

Future<FolioController> _boot(
  WidgetTester tester, {
  String theme = 'light',
}) async {
  final r = await tester.runAsync(() => _seed(theme: theme));
  final c = r!.$1;
  await tester.pumpWidget(
    StudioApp(services: fakeStudioBaseServices(), controller: c),
  );
  await _settle(tester);
  return c;
}

Finder _mainList() => find
    .descendant(
      of: find.byType(Scaffold).last,
      matching: find.byType(Scrollable),
    )
    .first;

Future<void> _tapText(WidgetTester tester, String text) async {
  final f = find.text(text);
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: _mainList());
  }
  await tester.ensureVisible(f.first);
  await tester.pumpAndSettle();
  await tester.tap(f.first);
  await _settle(tester);
}

/// Scrolls the main list so [f] starts [gap] px under the list's top edge.
Future<void> _alignTop(WidgetTester tester, Finder f, {double gap = 8}) async {
  if (f.evaluate().isEmpty) {
    await tester.scrollUntilVisible(f, 200, scrollable: _mainList());
  }
  final list = _mainList();
  final position = tester.state<ScrollableState>(list).position;
  final dy = tester.getRect(f.first).top - tester.getRect(list).top - gap;
  position.jumpTo((position.pixels + dy).clamp(0.0, position.maxScrollExtent));
  await _settle(tester);
}

Future<void> _top(WidgetTester tester) async {
  tester.state<ScrollableState>(_mainList()).position.jumpTo(0);
  await _settle(tester);
}

Future<void> _shot(WidgetTester tester, String name) async {
  await _settle(tester);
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
    throw StateError('Run from apps/host-folio/app (see header).');
  }
  goldenFileComparator = LocalFileComparator(self.uri);
  autoUpdateGoldenFiles = true;

  setUpAll(() async {
    // A phone is touch-driven: no keyboard focus rings on screen.
    FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.alwaysTouch;
    await _loadFont(HfFonts.serif, 'assets/fonts', const [
      'CormorantGaramond-Medium.ttf',
      'CormorantGaramond-SemiBold.ttf',
      'CormorantGaramond-MediumItalic.ttf',
    ]);
    await _loadFont(HfFonts.sans, 'assets/fonts', const [
      'Inter-Regular.ttf',
      'Inter-SemiBold.ttf',
    ]);
    await _loadFont('Roboto', _sdkFonts, const [
      'Roboto-Regular.ttf',
      'Roboto-Medium.ttf',
    ]);
    await _loadFont('MaterialIcons', _sdkFonts, ['MaterialIcons-Regular.otf']);
  });

  tearDownAll(
    () => Future<void>.delayed(const Duration(seconds: 1), () => exit(0)),
  );

  testWidgets('01 dinner: notes on the menu while you plan', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapText(tester, 'Winter solstice supper');
    await _alignTop(tester, find.text(Strings.menuLabel.toUpperCase()));
    expect(find.textContaining('From your notes:'), findsWidgets);
    await _shot(tester, '01-menu-notes');
  });

  testWidgets('02 dinners: upcoming and past', (tester) async {
    _phone(tester);
    await _boot(tester);
    expect(find.text(Strings.upcoming.toUpperCase()), findsOneWidget);
    await _shot(tester, '02-dinners');
  });

  testWidgets('03 table: who sat together last time', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapText(tester, 'Winter solstice supper');
    await _tapText(tester, Strings.tableButton);
    expect(find.textContaining('sat together on 14 Nov'), findsWidgets);
    await _shot(tester, '03-table');
  });

  testWidgets('04 cards: monogrammed menu', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapText(tester, 'Winter solstice supper');
    await _tapText(tester, Strings.cardsButton);
    await _tapText(tester, Strings.layoutName('menu-margin'));
    await _top(tester);
    await _shot(tester, '04-menu-card');
  });

  testWidgets('05 cards: place cards', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapText(tester, 'Winter solstice supper');
    await _tapText(tester, Strings.cardsButton);
    await _tapText(tester, Strings.typePlace);
    await _top(tester);
    await _shot(tester, '05-place-cards');
  });

  testWidgets('06 guest: likes, avoids and history', (tester) async {
    _phone(tester);
    await _boot(tester);
    await _tapText(tester, Strings.navGuests);
    await _tapText(tester, 'Daniel O.');
    await _shot(tester, '06-guest');
  });

  testWidgets('07 dinner in Candlelight: avoids and planned notes', (
    tester,
  ) async {
    _phone(tester);
    await _boot(tester, theme: 'dark');
    await _tapText(tester, 'Winter solstice supper');
    await _alignTop(tester, find.text(Strings.courseSides));
    expect(find.textContaining('also planned for'), findsOneWidget);
    await _shot(tester, '07-candlelight');
  });

  testWidgets('08 welcome: set your mark', (tester) async {
    _phone(tester);
    final c = await tester.runAsync(() => newController(today: _today));
    await tester.pumpWidget(
      StudioApp(services: fakeStudioBaseServices(), controller: c!),
    );
    await _settle(tester);
    await tester.enterText(find.byType(TextField).first, 'CL');
    await _settle(tester);
    await _shot(tester, '08-welcome');
  });

  testWidgets('feature graphic', (tester) async {
    tester.view.physicalSize = const Size(1024, 500);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final r = await tester.runAsync(_seed);
    final c = r!.$1;
    final d = c.folio.dinners[r.$2.dinners['solstice']!]!;
    final menu = buildFace(
      layoutById('menu-salon'),
      cardContent(c, d, layoutById('menu-salon')),
    );
    CardFace place(String who) => buildFace(
      layoutById('place-tent'),
      cardContent(c, d, layoutById('place-tent'), guestId: r.$2.guests[who]),
    );

    Widget card(CardFace face, double width, double deg) => Transform.rotate(
      angle: deg * 3.1415926535 / 180,
      child: DecoratedBox(
        decoration: BoxDecoration(
          boxShadow: [
            BoxShadow(
              color: HfColors.navy.withValues(alpha: 0.16),
              blurRadius: 14,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: SizedBox(
          width: width,
          child: CardFaceView(face: face),
        ),
      ),
    );

    final key = GlobalKey();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: RepaintBoundary(
          key: key,
          child: Material(
            color: HfColors.linen,
            child: Stack(
              clipBehavior: Clip.hardEdge,
              children: [
                // The menu, lying on the table and running off the bottom.
                Positioned(left: 392, top: 150, child: card(menu, 240, -1.5)),
                Positioned(
                  left: 70,
                  top: 214,
                  child: card(place('Priya'), 230, -7),
                ),
                Positioned(
                  left: 112,
                  top: 352,
                  child: card(place('Daniel'), 230, 4),
                ),
                Positioned(
                  left: 724,
                  top: 220,
                  child: card(place('Mei'), 230, 6),
                ),
                Positioned(
                  left: 690,
                  top: 356,
                  child: card(place('Kwame'), 230, -3),
                ),
                const Positioned(
                  left: 0,
                  right: 0,
                  top: 26,
                  child: Column(
                    children: [
                      Text(
                        'Host Folio',
                        style: TextStyle(
                          fontFamily: HfFonts.serif,
                          fontWeight: FontWeight.w600,
                          fontSize: 64,
                          height: 1,
                          color: HfColors.navy,
                        ),
                      ),
                      SizedBox(height: 12),
                      Text(
                        'YOUR GUESTS  ·  YOUR MENUS  ·  YOUR CARDS',
                        style: TextStyle(
                          fontFamily: HfFonts.sans,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                          letterSpacing: 2.4,
                          color: HfColors.muted,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    await _settle(tester);
    debugDisableShadows = false;
    tester.binding.scheduleFrame();
    await tester.pump();
    try {
      await expectLater(
        find.byKey(key),
        matchesGoldenFile('../../store/feature-graphic.png'),
      );
    } finally {
      debugDisableShadows = true;
    }
  });
}
