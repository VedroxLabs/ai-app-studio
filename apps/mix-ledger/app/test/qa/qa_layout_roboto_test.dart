// QA (attempt 1): small screens at 1.3x text with Roboto metrics (the
// builder's layout tests use the test font). 320 x 568 and 320 x 640, nav bar
// 0 and 48 dp, keyboard open on the editor, Log a run, Clip test and the
// calculator, confirm dialogs, and a banner sweep on Batches against every
// tappable (cards, chips, fields included).
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mix_ledger/features/engine/batch.dart';
import 'package:mix_ledger/features/engine/rules.dart';
import 'package:studio_core/studio_core.dart';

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
  for (final root in roots) {
    if (File('$root/$rel/Roboto-Regular.ttf').existsSync()) return '$root/$rel';
  }
  throw StateError('Roboto not found. Tried: ${roots.join(', ')}');
}

List<Batch> _ledger() {
  final dev = Batch(
    id: 1,
    type: BathType.developer,
    label: 'Wide label for a developer bath, max 40',
    mixed: DateTime(2026, 10, 1),
    volumeMl: 20000,
    capacityCenti: 100000,
    shelfDays: 3650,
    baseSec: 3600,
    rule: const ReuseRule.replenish(z: 500),
    tempNote: 'T' * 200,
  );
  for (var i = 0; i < 3; i++) {
    dev.runs.add(
      RunEntry(
        at: DateTime(2026, 11, i + 1),
        lines: const [
          RunLine(label: '135-36', eqCenti: 100, count: 99),
          RunLine(label: '4×5 sheet', eqCenti: 25, count: 99),
        ],
        equivCenti: 12375,
        timeSec: 3600,
        replenishCentiMl: 500 * 12375,
        note: 'N' * 200,
      ),
    );
  }
  final fix =
      Batch(
          id: 2,
          type: BathType.blix,
          label: 'Blix with a rather long label here ok',
          mixed: DateTime(2026, 11, 1),
          capacityCenti: 1600,
        )
        ..clips.addAll([
          ClipTest(
            at: DateTime(2026, 11, 2),
            clearTenths: 300,
            multiplierTenths: 25,
          ),
          ClipTest(
            at: DateTime(2026, 11, 3),
            clearTenths: 5999,
            multiplierTenths: 30,
          ),
        ]);
  final pct = Batch(
    id: 3,
    type: BathType.developer,
    label: 'Percent rule developer batch label',
    mixed: DateTime(2026, 11, 20),
    capacityCenti: 1600,
    shelfDays: 60,
    baseSec: 390,
    rule: const ReuseRule.percent(xTenths: 255, n: 100),
  );
  final dumped = Batch(
    id: 4,
    type: BathType.other,
    label: 'Dumped other bath',
    mixed: DateTime(2026, 9, 1),
    dumpedOn: DateTime(2026, 12, 1),
  );
  return [dev, fix, pct, dumped];
}

void _clean(WidgetTester tester, String where) {
  final e = tester.takeException();
  expect(e, isNull, reason: '$where: $e');
}

Future<void> _walk(WidgetTester tester, String where) async {
  final l = mainList();
  tester.state<ScrollableState>(l).position.jumpTo(0);
  await tester.pumpAndSettle();
  _clean(tester, where);
  await expectLater(
    tester,
    meetsGuideline(androidTapTargetGuideline),
    reason: where,
  );
  for (var i = 0; i < 25; i++) {
    await tester.drag(mainList(), const Offset(0, -300));
    await tester.pumpAndSettle();
    _clean(tester, where);
  }
}

void _keyboard(WidgetTester tester, bool on) {
  tester.view.viewInsets = FakeViewPadding(bottom: on ? 260 * 3 : 0);
}

final _tappable = find.byWidgetPredicate(
  (w) =>
      w is InkResponse ||
      w is ButtonStyleButton ||
      w is EditableText ||
      w is RawChip ||
      w is Switch,
);

Future<int> _bannerSweep(WidgetTester tester) async {
  final l = mainList();
  final position = tester.state<ScrollableState>(l).position;
  for (var k = 0; k < 20; k++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  final viewport = tester.getRect(l);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    final area = find.byKey(ContentBanner.areaKey);
    if (area.evaluate().isNotEmpty) {
      final banner = tester.getRect(area).intersect(viewport);
      if (banner.width > 0 && banner.height > 0) {
        checked++;
        final dividers = [
          for (final e in find.byType(Divider).evaluate())
            (e.renderObject! as RenderBox).localToGlobal(Offset.zero).dy +
                (e.renderObject! as RenderBox).size.height / 2,
        ];
        final appBarBottom = tester.getRect(find.byType(AppBar)).bottom;
        for (final e in _tappable.evaluate()) {
          final box = e.renderObject;
          if (box is! RenderBox || !box.attached || !box.hasSize) continue;
          var r = box.localToGlobal(Offset.zero) & box.size;
          if (r.bottom <= appBarBottom) continue;
          if (r.top < viewport.bottom) r = r.intersect(viewport);
          if (r.width <= 0 || r.height <= 0) continue;
          expect(r.overlaps(banner), isFalse, reason: 'overlap at $p');
          final below = r.top >= banner.bottom;
          final gap = below ? r.top - banner.bottom : banner.top - r.bottom;
          expect(
            gap,
            greaterThanOrEqualTo(ContentBanner.gap),
            reason: '${e.widget.runtimeType} at $p',
          );
          final lo = below ? banner.bottom : r.bottom;
          final hi = below ? r.top : banner.top;
          expect(
            dividers.any((y) => y >= lo && y <= hi),
            isTrue,
            reason: 'no divider: ${e.widget.runtimeType} at $p',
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
    resetStorage();
    rootBundle.clear();
  });

  for (final size in const [Size(320, 568), Size(320, 640)]) {
    for (final nav in const [0.0, 48.0]) {
      final tag = '${size.width.toInt()}x${size.height.toInt()} nav $nav';

      testWidgets('$tag: every screen, keyboard and dialogs fit', (
        tester,
      ) async {
        setPhone(tester, size);
        tester.view.padding = FakeViewPadding(bottom: nav * 3);
        final semantics = tester.ensureSemantics();
        seedLedger(_ledger());
        await boot(tester, await readyServices());
        await tapKey(tester, 'dumped-toggle');
        await _walk(tester, 'Batches');

        await openBatch(tester, 1);
        await _walk(tester, 'Detail dev');
        await tapKey(tester, 'log-run');
        for (var i = 0; i < 15; i++) {
          await tester.tap(find.byKey(const Key('inc-135-36')));
        }
        await tester.pumpAndSettle();
        _clean(tester, 'Log a run');
        await tester.tap(find.byKey(const Key('run-note')));
        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _clean(tester, 'Log a run + keyboard');
        _keyboard(tester, false);
        await tester.pumpAndSettle();
        await closeSheet(tester);
        await tapKey(tester, 'mark-dumped');
        _clean(tester, 'dump dialog');
        await tester.tap(find.byKey(const Key('confirm-cancel')));
        await tester.pumpAndSettle();
        await tapKey(tester, 'edit-batch');
        await _walk(tester, 'Editor');
        await tester.tap(find.byKey(const Key('field-temp')));
        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _clean(tester, 'Editor + keyboard');
        _keyboard(tester, false);
        await tester.pumpAndSettle();
        await back(tester);
        await back(tester);

        await openBatch(tester, 3);
        await _walk(tester, 'Detail percent');
        await back(tester);

        await openBatch(tester, 2);
        await _walk(tester, 'Detail blix');
        await tapKey(tester, 'clip-test');
        await enter(tester, 'clip-typed', '61.5');
        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _clean(tester, 'Clip + keyboard');
        _keyboard(tester, false);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await _walk(tester, 'Clip test');
        await back(tester);
        await tapKey(tester, 'delete-batch');
        _clean(tester, 'delete dialog');
        await tester.tap(find.byKey(const Key('confirm-cancel')));
        await tester.pumpAndSettle();
        await back(tester);

        await openMenu(tester, 'calculator');
        await enter(tester, 'calc-n', '999.99');
        await enter(tester, 'calc-volume', '19999.9');
        _keyboard(tester, true);
        await tester.pumpAndSettle();
        _clean(tester, 'Calculator + keyboard');
        _keyboard(tester, false);
        FocusManager.instance.primaryFocus?.unfocus();
        await tester.pumpAndSettle();
        await _walk(tester, 'Calculator');
        expect(await _bannerSweep(tester), greaterThan(0));
        await back(tester);

        await openMenu(tester, 'settings');
        await _walk(tester, 'Settings');
        await back(tester);
        semantics.dispose();
      });

      testWidgets('$tag: Batches banner sweep vs every tappable', (
        tester,
      ) async {
        setPhone(tester, size);
        tester.view.padding = FakeViewPadding(bottom: nav * 3);
        seedLedger(_ledger());
        await boot(tester, await readyServices());
        await tapKey(tester, 'dumped-toggle');
        expect(await _bannerSweep(tester), greaterThan(0));
      });
    }
  }
}
