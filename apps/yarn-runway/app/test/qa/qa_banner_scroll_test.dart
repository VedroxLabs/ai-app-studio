// QA-added (attempt 3): the in-content banner must never sit under the
// "New check" button at any scroll position, not only at the end.
import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';
import 'package:yarn_runway/app/studio_app.dart';
import 'package:yarn_runway/features/home/projects_screen.dart';

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({
      'yarn_runway.projects': jsonEncode([
        for (var i = 0; i < 12; i++)
          exampleProject.copyWith(id: '$i', name: 'Project $i').toJson(),
      ]),
    });
  });

  testWidgets('Projects: banner never overlaps the FAB while scrolling', (
    tester,
  ) async {
    // Typical small phone: 360 x 690 dp.
    tester.view.physicalSize = const Size(1080, 2070);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    final services = fakeStudioServices();
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    final list = find.byType(Scrollable).first;
    for (var i = 0; i < 8; i++) {
      await tester.drag(list, const Offset(0, -1500));
      await tester.pumpAndSettle();
    }
    // Rework 3 (flutter-builder): the FAB became a pinned bottom
    // "New check" button; the sweep and the 320 x 50 model are unchanged.
    final fab = tester.getRect(find.byKey(const Key('new-check')));
    final viewport = tester.getRect(list);
    final position = tester.state<ScrollableState>(list).position;
    final end = position.pixels;
    final overlaps = <double>[];
    var maxTop = double.negativeInfinity;
    // In tests the fake banner never loads, so the slot has zero size. Model
    // the real 320 x 50 dp banner from the slot's top edge. Items after the
    // slot then sit 50 dp lower in reality, which only moves the banner
    // further up at the end of the list, so sweeping back still covers the
    // FAB band.
    for (var back = 0.0; back <= 300 && end - back >= 0; back += 5) {
      position.jumpTo(end - back);
      await tester.pump();
      final slot = find.byType(BannerSlot);
      if (slot.evaluate().isEmpty) break;
      final top = tester.getRect(slot).top;
      maxTop = top > maxTop ? top : maxTop;
      final banner = Rect.fromLTWH(viewport.center.dx - 160, top, 320, 50);
      final visible = banner.intersect(viewport);
      if (visible.height > 0 && visible.width > 0 && visible.overlaps(fab)) {
        overlaps.add(back);
      }
    }
    // The sweep must actually move the banner into the FAB's height band.
    expect(maxTop + 50, greaterThan(fab.top));
    expect(
      overlaps,
      isEmpty,
      // Rework 3 (flutter-builder): guarded, because `overlaps.first` threw
      // while building the message whenever the list was empty (the pass case).
      reason: overlaps.isEmpty
          ? null
          : 'a 320x50 banner sits under the FAB ($fab) when the list is '
                'scrolled back ${overlaps.first}..${overlaps.last} dp from the '
                'test end (about 50 dp more with a real, loaded 50 dp banner)',
    );
  });
}
