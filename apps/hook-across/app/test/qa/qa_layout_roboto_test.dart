// QA (attempt 1): small screens at 1.3x text with Roboto metrics.
//
// The builder's layout tests use the test font. These load Roboto from the
// Flutter SDK (as float-rule's QA tests do) and walk every screen, sheet and
// dialog on 320 x 568 and 320 x 640 dp at 1.3x, with and without a 48 dp
// navigation bar, plus the keyboard on Detect, Glossary and the title
// dialog. Tap targets are checked with androidTapTargetGuideline, and the
// banner is swept in 10 dp steps against every tappable widget (cards, chips
// and text fields included, not only buttons).
import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/app/strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../support/fixtures.dart';
import '../support/harness.dart';

String _fontsDir() {
  const rel = 'bin/cache/artifacts/material_fonts';
  final roots = <String>[];
  final env = Platform.environment['FLUTTER_ROOT'];
  if (env != null && env.isNotEmpty) roots.add(env);
  var dir = File(Platform.resolvedExecutable).parent;
  for (var i = 0; i < 8; i++) {
    roots.add(dir.path);
    dir = dir.parent;
  }
  for (final p in (Platform.environment['PATH'] ?? '').split(':')) {
    if (p.isNotEmpty && File('$p/flutter').existsSync()) {
      roots.add(Directory(p).parent.path);
    }
  }
  for (final root in roots) {
    if (File('$root/$rel/Roboto-Regular.ttf').existsSync()) return '$root/$rel';
  }
  throw StateError('Roboto not found. Tried: ${roots.join(', ')}');
}

const _longTitle =
    'Lilac Ripple Coaster, Granny Square Blanket Edition, Part 2';

/// [n] saved patterns with 59-character titles.
Map<String, Object> _longTitlePrefs(int n) {
  final values = savedPrefs(n);
  final index = jsonDecode(values['hook_across.index']! as String) as List;
  for (final e in index) {
    (e as Map<String, dynamic>)['title'] = _longTitle;
  }
  values['hook_across.index'] = jsonEncode(index);
  return values;
}

void _setup(WidgetTester tester, Size size, double nav) {
  setPhone(tester, size);
  tester.view.padding = FakeViewPadding(bottom: nav * 3);
}

void _keyboard(WidgetTester tester, bool on) {
  tester.view.viewInsets = FakeViewPadding(bottom: on ? 260 * 3 : 0);
}

void _noOverflow(WidgetTester tester, String where) {
  final e = tester.takeException();
  expect(e, isNull, reason: '$where: $e');
}

final _tappable = find.byWidgetPredicate(
  (w) =>
      w is InkResponse ||
      w is ButtonStyleButton ||
      w is EditableText ||
      w is RawChip ||
      w is Switch,
);

/// Banner area vs every visible tappable widget: ≥ 32 dp and a divider.
Future<int> _sweep(WidgetTester tester, Finder list) async {
  for (var i = 0; i < 12; i++) {
    await tester.drag(list, const Offset(0, -1500));
    await tester.pumpAndSettle();
  }
  final position = tester.state<ScrollableState>(list).position;
  final viewport = tester.getRect(list);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    final area = find.byKey(ContentBanner.areaKey);
    if (area.evaluate().isNotEmpty) {
      final full = tester.getRect(area);
      expect(full.size, ContentBanner.size);
      final banner = full.intersect(viewport);
      if (banner.width > 0 && banner.height > 0) {
        checked++;
        final dividers = [
          for (final e in find.byType(Divider).evaluate())
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy +
                (e.renderObject! as RenderBox).size.height / 2,
        ];
        for (final e in _tappable.evaluate()) {
          final box = e.renderObject;
          if (box is! RenderBox || !box.attached || !box.hasSize) continue;
          final r = (box.localToGlobal(Offset.zero) & box.size).intersect(
            Offset.zero & tester.view.physicalSize / 3,
          );
          if (r.width <= 0 || r.height <= 0) continue;
          if (r.overlaps(banner)) {
            fail('${e.widget.runtimeType} overlaps the banner at $p');
          }
          final below = r.top >= banner.bottom;
          final gap = below ? r.top - banner.bottom : banner.top - r.bottom;
          expect(
            gap,
            greaterThanOrEqualTo(ContentBanner.gap),
            reason: '${e.widget.runtimeType} at scroll $p',
          );
          final lo = below ? banner.bottom : r.bottom;
          final hi = below ? r.top : banner.top;
          expect(
            dividers.any((y) => y >= lo && y <= hi),
            isTrue,
            reason: 'no divider between banner and ${e.widget.runtimeType}',
          );
        }
      }
    }
    if (p <= 0) break;
  }
  return checked;
}

void main() {
  setUpAll(() async {
    final loader = FontLoader('Roboto');
    for (final w in ['Regular', 'Medium', 'Bold']) {
      final bytes = File('${_fontsDir()}/Roboto-$w.ttf').readAsBytesSync();
      loader.addFont(Future.value(ByteData.sublistView(bytes)));
    }
    await loader.load();
  });

  setUp(() {
    resetPrefs();
    rootBundle.clear();
  });

  for (final size in const [Size(320, 568), Size(320, 640)]) {
    for (final nav in const [0.0, 48.0]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} nav $nav';

      testWidgets('$tag: Detect verdicts, dialog, keyboard', (tester) async {
        _setup(tester, size, nav);
        await boot(tester, await readyServices());
        await tapKey(tester, 'paste-pattern');
        for (final text in [
          'ch 4, 12 dc, tr, dtr, ss, sl st, treble, double crochet, ch',
          'sc, hdc, skip, yo, gauge, htr, miss, yrh, tension, cast off',
          'sc, sc, sc, sc, hdc, hdc, skip, yo, htr, miss',
          'x' * 50001,
        ]) {
          await typePattern(tester, text);
          await tester.drag(mainList(), const Offset(0, -2000));
          await tester.pumpAndSettle();
          _noOverflow(tester, text.substring(0, 10));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        }
        await typePattern(tester, '2 htr, miss 1');
        await tapFinder(tester, find.byKey(const Key('pick-us')));
        expect(find.byKey(const Key('confirm-against')), findsOneWidget);
        _noOverflow(tester, 'confirm dialog');
        await tester.tap(find.text(Strings.cancel));
        await tester.pumpAndSettle();

        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _noOverflow(tester, 'Detect with keyboard');
        _keyboard(tester, false);
        await tester.pumpAndSettle();
      });

      testWidgets('$tag: Result, sheets, save and limit dialogs', (
        tester,
      ) async {
        _setup(tester, size, nav);
        resetPrefs(_longTitlePrefs(99));
        await boot(tester, await readyServices());
        await tapKey(tester, 'paste-pattern');
        await typePattern(
          tester,
          'Hook: 5 mm (H-8). Yarn: DK, 4-ply.\n'
          '${'Round 1: ch 2 (counts as 1 htr), *2 htr in next st, miss 1* x6, '
                  'ss to join. (24 sts)\n' * 6}',
        );
        await tapKey(tester, 'convert');
        _noOverflow(tester, 'Result');
        for (final k in ['save', 'copy', 'share']) {
          final r = tester.getRect(find.byKey(Key(k)));
          expect(r.height, greaterThanOrEqualTo(48), reason: k);
          expect(r.width, greaterThanOrEqualTo(48), reason: k);
          expect(r.bottom, lessThanOrEqualTo(size.height - nav + 0.01));
        }
        await tapKey(tester, 'changes-button');
        _noOverflow(tester, 'Changes sheet');
        for (final e in find.byType(ListTile).evaluate()) {
          final box = e.renderObject! as RenderBox;
          expect(box.size.height, greaterThanOrEqualTo(48));
        }
        await tester.tap(find.byKey(const Key('change-row-0')));
        await tester.pumpAndSettle();
        _noOverflow(tester, 'change detail sheet');
        await tester.tapAt(const Offset(160, 20));
        await tester.pumpAndSettle();
        await tester.tapAt(const Offset(160, 20));
        await tester.pumpAndSettle();

        await tapKey(tester, 'show-original');
        _noOverflow(tester, 'Show original');

        await tapKey(tester, 'save');
        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _noOverflow(tester, 'title dialog with keyboard');
        await tester.tap(find.byKey(const Key('title-save')));
        await tester.pumpAndSettle();
        _keyboard(tester, false);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('rename')), findsOneWidget);

        // 100 saved now: the next save asks to delete one.
        await back(tester);
        await tapKey(tester, 'convert');
        await tapKey(tester, 'save');
        expect(find.byKey(const Key('limit-body')), findsOneWidget);
        _noOverflow(tester, 'limit dialog');
        await tester.tap(find.text(Strings.cancel));
        await tester.pumpAndSettle();
      });

      testWidgets('$tag: Patterns, Glossary, Settings + banner sweeps', (
        tester,
      ) async {
        _setup(tester, size, nav);
        resetPrefs(_longTitlePrefs(3));
        await boot(tester, await readyServices());
        _noOverflow(tester, 'Patterns');
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        expect(await _sweep(tester, mainList()), greaterThan(0));

        await tester.tap(find.byTooltip(Strings.glossaryTitle));
        await tester.pumpAndSettle();
        final list = find
            .descendant(
              of: find.byKey(const Key('glossary-list')),
              matching: find.byType(Scrollable),
            )
            .first;
        expect(await _sweep(tester, list), greaterThan(0));
        for (final c in ['stitches', 'hooks', 'yarn', 'other']) {
          await tester.tap(find.byKey(Key('filter-$c')));
          await tester.pumpAndSettle();
          _noOverflow(tester, 'Glossary $c');
          expect(await _sweep(tester, list), greaterThan(0), reason: c);
        }
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await tester.tap(find.byKey(const Key('glossary-search')));
        _keyboard(tester, true);
        await tester.enterText(find.byKey(const Key('glossary-search')), 'zz');
        await tester.pumpAndSettle();
        _noOverflow(tester, 'Glossary with keyboard, no results');
        _keyboard(tester, false);
        await back(tester);

        await tester.tap(find.byTooltip(Strings.settingsTitle));
        await tester.pumpAndSettle();
        _noOverflow(tester, 'Settings');
        await tapText(tester, Strings.credits);
        _noOverflow(tester, 'Credits');
      });
    }
  }

  testWidgets('100 saved long titles: Patterns scrolls to the end cleanly', (
    tester,
  ) async {
    _setup(tester, const Size(320, 568), 48);
    resetPrefs(_longTitlePrefs(100));
    await boot(tester, await readyServices());
    expect(await _sweep(tester, mainList()), greaterThan(0));
    _noOverflow(tester, 'Patterns 100');
  });
}
