// QA gate (round-repeat, attempt 1): ad policy, export and persistence.
//
// Ads: nothing in the first session even after exports and the 90 s mark;
// the interstitial only follows an export that reached the share sheet, and
// never after a cancelled sheet or a failed export; banners keep ≥ 32 dp
// from every tappable thing (list tiles and cards included, not only
// buttons) at every 10 dp scroll step with Roboto at 1.3× on 320 dp.
// Export: both modes stay ≤ 4096 px at the extreme gauges and at the
// 600 × 160 maximum. Persistence: editor strokes, applied fixes, the chosen
// count, the seam filler flag, gauge and units all survive a restart.
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:round_repeat/app/studio_app.dart';
import 'package:round_repeat/engine/band.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/features/seam/seam_raster.dart';
import 'package:round_repeat/features/storage/app_store.dart';
import 'package:round_repeat/strings.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';

import '../harness.dart';
import '../helpers.dart';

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

Design _hat() => testDesign([8, 7], target: 100, chosen: 96, name: 'Hat');

/// Anything a finger can trigger, not only Material buttons.
bool _tappable(Widget w) =>
    (w is InkWell && w.onTap != null) ||
    (w is InkResponse && w.onTap != null) ||
    (w is ListTile && w.onTap != null) ||
    (w is GestureDetector && (w.onTap != null || w.onTapUp != null)) ||
    w is ButtonStyleButton ||
    w is IconButton ||
    w is PopupMenuButton ||
    w is ChoiceChip ||
    w is ActionChip;

/// Sweeps the first list from its end to the top in 10 dp steps and checks
/// the visible banner area against every visible tappable.
Future<int> _sweep(WidgetTester tester, String where) async {
  final list = find.byType(Scrollable).first;
  final position = tester.state<ScrollableState>(list).position;
  for (var i = 0; i < 10; i++) {
    position.jumpTo(position.maxScrollExtent);
    await tester.pumpAndSettle();
  }
  final viewport = tester.getRect(list);
  final area = find.byKey(ContentBanner.areaKey);
  var checked = 0;
  for (var p = position.pixels; ; p -= 10) {
    position.jumpTo(p < 0 ? 0 : p);
    await tester.pump();
    if (area.evaluate().isNotEmpty) {
      final banner = tester.getRect(area).intersect(viewport);
      if (banner.width > 0 && banner.height > 0) {
        checked++;
        final taps = find.byWidgetPredicate(_tappable);
        for (var i = 0; i < taps.evaluate().length; i++) {
          final e = taps.evaluate().elementAt(i);
          final box = e.renderObject;
          if (box is! RenderBox || !box.hasSize || !box.attached) continue;
          // Ignore widgets inside the banner itself.
          if (find
              .ancestor(of: taps.at(i), matching: area)
              .evaluate()
              .isNotEmpty) {
            continue;
          }
          final full = tester.getRect(taps.at(i));
          final inList = find
              .ancestor(of: taps.at(i), matching: list)
              .evaluate()
              .isNotEmpty;
          final r = inList ? full.intersect(viewport) : full;
          if (r.width <= 0 || r.height <= 0) continue;
          if (r.bottom <= viewport.top) continue; // app bar
          final gap = r.top >= banner.bottom
              ? r.top - banner.bottom
              : banner.top - r.bottom;
          expect(
            gap,
            greaterThanOrEqualTo(ContentBanner.gap - 0.01),
            reason: '$where @${p.toStringAsFixed(0)}: ${e.widget.runtimeType}',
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

  group('ads', () {
    testWidgets('first session: no ad after exports, even after 90 s', (
      tester,
    ) async {
      var now = DateTime(2026, 12, 3, 10);
      seed([_hat()]);
      final share = ShareLog();
      final services = await readyServices(
        firstSession: true,
        pacer: InterstitialPacer(clock: () => now),
      );
      adsOf(services).pacer.startSession();
      await boot(tester, services: services, share: share);
      expect(
        tester.getSize(find.byKey(ContentBanner.areaKey)).height,
        0,
        reason: 'first screen reserves no banner area',
      );
      expect(adsOf(services).bannersCreated, 0, reason: 'first screen');
      await tapText(tester, 'Hat');
      for (var i = 0; i < 3; i++) {
        now = now.add(const Duration(minutes: 5));
        await tapKey(tester, 'open-seam');
        await exportPng(tester, 'export-full', share);
        await back(tester);
      }
      expect(adsOf(services).interstitialsShown, 0);
      expect(adsOf(services).bannersCreated, 0);
    });

    testWidgets('returning: cancelled sheet or failed export is no break', (
      tester,
    ) async {
      seed([_hat()]);
      final services = await readyServices();
      var fail = true;
      var shared = 0;
      await tester.pumpWidget(
        StudioApp(
          services: services,
          share: (Uint8List png, String name) async {
            if (fail) throw const FileSystemException('share failed');
            shared++;
          },
        ),
      );
      await tester.pumpAndSettle();
      await tapText(tester, 'Hat');
      // Sheet dismissed without a choice.
      await tapKey(tester, 'open-seam');
      await tapKey(tester, 'export');
      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();
      await back(tester);
      expect(adsOf(services).interstitialsShown, 0, reason: 'cancelled');
      // Share throws: a SnackBar, and no interstitial on leaving.
      await tapKey(tester, 'open-seam');
      await tapKey(tester, 'export');
      await tester.tap(find.byKey(const Key('export-repeats')));
      for (var i = 0; i < 100; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
        if (find.text(Strings.exportFailed).evaluate().isNotEmpty) break;
      }
      expect(find.text(Strings.exportFailed), findsOneWidget);
      await tester.pumpAndSettle();
      await back(tester);
      expect(adsOf(services).interstitialsShown, 0, reason: 'failed');
      // A real export, then leaving: exactly one.
      fail = false;
      await tapKey(tester, 'open-seam');
      await tapKey(tester, 'export');
      await tester.tap(find.byKey(const Key('export-full')));
      for (var i = 0; i < 300 && shared == 0; i++) {
        await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 10)),
        );
        await tester.pump();
      }
      await tester.pumpAndSettle();
      expect(adsOf(services).interstitialsShown, 0, reason: 'still on Seam');
      await back(tester);
      expect(adsOf(services).interstitialsShown, 1);
      // Editor, Fit and Library are never breaks.
      await tapKey(tester, 'band-0');
      await back(tester);
      await tapKey(tester, 'open-fit');
      await back(tester);
      await back(tester);
      expect(adsOf(services).interstitialsShown, 1);
    });

    for (final scale in [1.0, 1.3]) {
      testWidgets('banner clear of every tappable, 320 × 568 at ${scale}x', (
        tester,
      ) async {
        phone(tester, 320, 568, textScale: scale, bottomInset: 48);
        seed([
          for (var i = 0; i < 4; i++)
            testDesign(
              [7, 8],
              target: 100,
              name: 'Design $i',
            ).copyWith(id: 'd$i'),
        ]);
        await boot(tester);
        expect(await _sweep(tester, 'designs'), greaterThan(0));
        await tapText(tester, 'Design 0');
        expect(await _sweep(tester, 'stack'), greaterThan(0));
        await tapKey(tester, 'open-fit');
        expect(await _sweep(tester, 'fit'), greaterThan(0));
        await back(tester);
        await tapKey(tester, 'add-library');
        expect(await _sweep(tester, 'library'), greaterThan(0));
        await tapKey(tester, 'width-4');
        expect(await _sweep(tester, 'library 4'), greaterThan(0));
      });
    }
  });

  group('export', () {
    Design big(double sts, double rows) => Design(
      id: 'x',
      name: 'X',
      bands: [
        for (var i = 0; i < maxBands; i++)
          Band.blank(id: 'b$i', name: 'B$i', width: 24, rows: maxBandRows),
      ],
      stsPer10: sts,
      rowsPer10: rows,
      chosenCount: 600,
    );

    for (final (sts, rows) in [(5.0, 80.0), (60.0, 5.0), (22.0, 28.0)]) {
      testWidgets('600 × 160 at $sts sts / $rows rows: both ≤ 4096 px', (
        tester,
      ) async {
        final d = big(sts, rows);
        final full = (await tester.runAsync(() => exportFullRound(d, 600)))!;
        final reps = (await tester.runAsync(() => exportRepeats(d)))!;
        for (final png in [full, reps]) {
          final (w, h) = pngSize(png.bytes);
          expect((w, h), (png.width, png.height));
          expect(w > h ? w : h, lessThanOrEqualTo(maxExportPx));
          expect(w, greaterThan(0));
          expect(h, greaterThan(0));
        }
        // The full round keeps the gauge ratio within 1 % (or 1 px).
        final want = 600 * d.aspect / 160;
        expect(full.width / full.height, closeTo(want, want * 0.01 + 0.05));
      });
    }

    testWidgets('file names are safe for any design name', (tester) async {
      expect(
        Strings.fileFull('Hat / Ålesund #1', 96),
        'hat-lesund-1-round-96.png',
      );
      expect(Strings.fileRepeats('***'), 'round-repeat-repeats.png');
    });
  });

  group('persistence', () {
    testWidgets('edits, fixes, count, filler, gauge and units survive', (
      tester,
    ) async {
      seed([
        testDesign([7, 8], target: 100, name: 'Hat'),
      ]);
      await boot(tester);
      // Units → inches.
      await tester.tap(find.byTooltip(Strings.settingsTitle));
      await tester.pumpAndSettle();
      await tapText(tester, Strings.inches);
      await back(tester);
      await tapText(tester, 'Hat');
      // A stroke in the editor.
      await tapKey(tester, 'band-0');
      final grid = find.byKey(const Key('band-grid'));
      final cell = tester.getSize(grid).width / 7;
      await tester.tapAt(tester.getTopLeft(grid) + Offset(cell * 1.5, 10));
      await tester.pumpAndSettle();
      await back(tester);
      // Gauge and a fix in Fit: widen 7→8 (two bands of 8).
      await tapKey(tester, 'open-fit');
      await enter(tester, 'field-rows', '30');
      final widen = find.descendant(
        of: find.byKey(const Key('fix-1')),
        matching: find.text(Strings.apply),
      );
      await tapFinder(tester, widen);
      await back(tester);
      // Seam filler on band 2 from the menu.
      await tapKey(tester, 'band-menu-1');
      await tapText(tester, Strings.fillerOn);
      await back(tester);

      // Restart.
      await tester.pumpWidget(const SizedBox());
      SharedPreferences.resetStatic();
      final store = (await tester.runAsync(AppStore.load))!;
      final d = store.designs.single;
      expect(store.unit.name, 'inches');
      expect(d.bands[0].width, 8, reason: 'widen applied');
      expect(d.bands[0].cell(1, 0), 1, reason: 'stroke kept');
      expect(d.bands[1].filler, isTrue);
      expect(d.rowsPer10, 30);
      expect(d.chosenCount, isNotNull);
      await boot(tester);
      expect(find.text('Hat'), findsOneWidget);
    });
  });
}
