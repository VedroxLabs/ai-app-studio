// QA gate (round-repeat, attempt 1): small screens with Roboto metrics.
//
// The builder's layout tests use the test font. Here Roboto is loaded from
// the Flutter SDK (as in float-rule's QA tests) and every screen is walked
// at 320 × 568, 320 × 640 and 360 × 640, at 1.0× and 1.3× text, with and
// without a 48 dp navigation bar, using a worst-case design: 8 bands with
// long names, every band breaking in the Seam view, and a Fit screen full of
// fixes. Also checks grid cells ≥ 24 dp, controls ≥ 48 dp and that the Seam
// view keeps a usable round area above its legend.
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/features/editor/band_editor_screen.dart';
import 'package:round_repeat/strings.dart';

import '../harness.dart';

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

const _longName = 'Snowflake yoke with alternating dots and crosses';

Band _band(int i, int width, {int rows = 7}) => Band(
  id: 'q$i',
  name: 'Band $i: $_longName',
  width: width,
  rows: rows,
  cells: [
    for (var y = 0; y < rows; y++)
      for (var x = 0; x < width; x++) (x + y) % 3 == 0 ? 1 : 0,
  ],
);

/// Every band breaks at 96 sts (none of these widths divides 96).
Design _seamDesign() => Design(
  id: 'seam',
  name: 'Seam: $_longName',
  bands: [
    for (final (i, w) in [5, 7, 9, 10, 11, 13, 14, 23].indexed)
      _band(i + 1, w, rows: 20),
  ],
  targetSts: 100,
  chosenCount: 96,
);

/// 8 bands 17–24: no usable count, five fixes with 9-digit counts.
Design _bigDesign() => Design(
  id: 'big',
  name: 'Big: $_longName',
  bands: [for (var w = 17; w <= 24; w++) _band(w - 16, w, rows: 20)],
  targetSts: 600,
);

final _controls = find.byWidgetPredicate(
  (w) =>
      w is ButtonStyleButton ||
      w is IconButton ||
      w is PopupMenuButton ||
      w is ChoiceChip ||
      w is ActionChip,
);

void _expectNoErrors(WidgetTester tester, String where) {
  expect(tester.takeException(), isNull, reason: where);
}

void _expectControls48(WidgetTester tester, String where, Rect screen) {
  for (final e in _controls.evaluate()) {
    final box = e.renderObject;
    if (box is! RenderBox || !box.hasSize || !box.attached) continue;
    if (find.byWidget(e.widget).hitTestable().evaluate().isEmpty) continue;
    final r = box.localToGlobal(Offset.zero) & box.size;
    if (!r.overlaps(screen)) continue;
    expect(
      box.size.height,
      greaterThanOrEqualTo(kMinInteractiveDimension - 0.01),
      reason: '$where: ${e.widget.runtimeType} ${box.size}',
    );
    expect(
      box.size.width,
      greaterThanOrEqualTo(kMinInteractiveDimension - 0.01),
      reason: '$where: ${e.widget.runtimeType} ${box.size}',
    );
  }
}

Future<void> _toEnd(WidgetTester tester) async {
  final list = find.byType(Scrollable).first;
  final p = tester.state<ScrollableState>(list).position;
  for (var i = 0; i < 10; i++) {
    p.jumpTo(p.maxScrollExtent);
    await tester.pumpAndSettle();
  }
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

  testWidgets('app text is laid out with Roboto', (tester) async {
    seed(const []);
    await boot(tester);
    final p = tester.renderObject<RenderParagraph>(find.text('Round Repeat'));
    expect(p.text.style?.fontFamily, 'Roboto');
  });

  for (final (w, h) in [(320.0, 568.0), (320.0, 640.0), (360.0, 640.0)]) {
    for (final scale in [1.0, 1.3]) {
      for (final nav in [0.0, 48.0]) {
        final label =
            '${w.toInt()}×${h.toInt()} ${scale}x nav ${nav.toInt()} dp';
        testWidgets('every screen fits, $label', (tester) async {
          phone(tester, w, h, textScale: scale, bottomInset: nav);
          final screen = Rect.fromLTWH(0, 0, w, h);
          seed([_seamDesign(), _bigDesign()]);
          final share = ShareLog();
          await boot(tester, share: share);
          Future<void> check(String where) async {
            await tester.pumpAndSettle();
            _expectNoErrors(tester, '$label $where');
            _expectControls48(tester, '$label $where', screen);
          }

          await check('designs');
          await _toEnd(tester);
          await check('designs end');

          // Worst-case Fit: 8 bands 17–24, nothing usable, 5 fixes.
          await tapText(tester, 'Big: $_longName');
          await check('stack big');
          await _toEnd(tester);
          await check('stack big end');
          expect(
            tester
                .widget<ButtonStyleButton>(find.byKey(const Key('open-seam')))
                .onPressed,
            isNull,
            reason: 'no usable count, Seam view disabled',
          );
          await tapKey(tester, 'open-fit');
          await check('fit big');
          await reveal(tester, find.byKey(const Key('count-range-error')));
          await reveal(tester, find.byKey(const Key('use-count')));
          expect(
            tester
                .widget<ButtonStyleButton>(find.byKey(const Key('use-count')))
                .onPressed,
            isNull,
          );
          await _toEnd(tester);
          await check('fit big end');
          await reveal(tester, find.byKey(const Key('fix-4')));
          await check('fit big fix 5');
          await toTop(tester);
          await tapText(tester, Strings.modeCircumference);
          await check('fit circumference');
          await back(tester);

          // Editor on a 24 × 20 band: cells ≥ 24 dp, tools reachable.
          await tapKey(tester, 'band-7');
          await check('editor 24×20');
          final grid = tester.getRect(
            find.byWidgetPredicate(
              (w) => w is CustomPaint && w.painter is GridPainter,
            ),
          );
          expect(grid.width / 24, greaterThanOrEqualTo(minCellSize));
          expect(grid.height / 20, greaterThanOrEqualTo(minCellSize));
          for (final k in ['tool-remove-row', 'colour-1', 'editor-undo']) {
            await reveal(tester, find.byKey(Key(k)));
            expect(
              find.byKey(Key(k)).hitTestable(),
              findsOneWidget,
              reason: '$label $k reachable',
            );
          }
          // Grid area keeps some room above the tools.
          final gridViewport = tester.getRect(
            find.byKey(const Key('grid-scroll-v')),
          );
          expect(gridViewport.height, greaterThanOrEqualTo(minCellSize * 3));
          await back(tester);
          await back(tester);

          // Seam view: 8 breaking bands with long names.
          await tapText(tester, 'Seam: $_longName');
          await tapKey(tester, 'open-seam');
          await check('seam');
          final viewer = tester.getRect(find.byKey(const Key('seam-viewer')));
          expect(
            viewer.height,
            greaterThanOrEqualTo(120),
            reason: '$label round area is ${viewer.height} dp tall',
          );
          expect(viewer.bottom, lessThanOrEqualTo(h - nav + 0.01));
          for (var i = 0; i < 8; i++) {
            final row = find.byKey(Key('break-$i'));
            await tester.ensureVisible(row);
            await tester.pumpAndSettle();
            final r = tester.getRect(row);
            expect(r.bottom, lessThanOrEqualTo(h - nav + 0.01), reason: '$i');
          }
          _expectNoErrors(tester, '$label seam legend');
          await tapKey(tester, 'export');
          await check('export sheet');
          for (final k in ['export-full', 'export-repeats']) {
            final r = tester.getRect(find.byKey(Key(k)));
            expect(r.bottom, lessThanOrEqualTo(h - nav + 0.01), reason: k);
          }
          await tester.tap(find.byKey(const Key('export-repeats')));
          await tester.pump();
          for (var i = 0; i < 300 && share.shared.isEmpty; i++) {
            await tester.runAsync(
              () => Future<void>.delayed(const Duration(milliseconds: 10)),
            );
            await tester.pump();
          }
          await check('after export');
          expect(share.shared, hasLength(1));
          await back(tester);

          await tapKey(tester, 'palette-0');
          await check('swatch sheet');
          await tester.tapAt(const Offset(10, 10));
          await tester.pumpAndSettle();
          await back(tester);

          // Library (the stack is full at 8 bands, so open it from home).
          await tapKey(tester, 'open-library');
          await check('library');
          await tapKey(tester, 'width-24');
          await check('library 24');
          await back(tester);
          await tester.tap(find.byTooltip(Strings.settingsTitle));
          await check('settings');
          await back(tester);
        });
      }
    }
  }

  testWidgets('landscape 640 × 320 at 1.3×: editor and Seam view build', (
    tester,
  ) async {
    phone(tester, 640, 320, textScale: 1.3);
    seed([_seamDesign()]);
    await boot(tester);
    await tapText(tester, 'Seam: $_longName');
    _expectNoErrors(tester, 'stack');
    await tapKey(tester, 'band-7');
    _expectNoErrors(tester, 'editor');
    await back(tester);
    await tapKey(tester, 'open-seam');
    _expectNoErrors(tester, 'seam');
  });
}
