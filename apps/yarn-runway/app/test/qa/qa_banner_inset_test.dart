// QA-added (attempt 4): on gesture-navigation phones the system inset must
// not eat into the reserved 320 x 50 banner area. BannerSlot wraps the
// AdWidget in SafeArea(top: false) inside a fixed 50 dp box, so any bottom
// padding still visible at the slot shrinks (or zeroes) the ad view.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';
import 'package:yarn_runway/app/strings.dart';
import 'package:yarn_runway/app/studio_app.dart';

Future<void> toEnd(WidgetTester tester) async {
  // Drag every vertical list to its end (Buy has a pinned result above it).
  final lists = find.byWidgetPredicate(
    (w) => w is Scrollable && w.axisDirection == AxisDirection.down,
  );
  for (var i = 0; i < 8; i++) {
    for (var k = 0; k < lists.evaluate().length; k++) {
      await tester.drag(lists.at(k), const Offset(0, -1500));
      await tester.pumpAndSettle();
    }
  }
}

double slotBottomInset(WidgetTester tester) =>
    MediaQuery.paddingOf(tester.element(find.byType(BannerSlot))).bottom;

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  Future<StudioServices> boot(WidgetTester tester) async {
    // 360 x 780 dp phone with a 24 dp gesture-navigation inset.
    tester.view.physicalSize = const Size(1080, 2340);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(bottom: 72);
    tester.view.viewPadding = const FakeViewPadding(bottom: 72);
    addTearDown(tester.view.reset);
    final services = fakeStudioServices();
    await services.ads.initialize();
    await tester.pumpWidget(StudioApp(services: services));
    await tester.pumpAndSettle();
    return services;
  }

  testWidgets('Projects: no system inset at the banner slot', (tester) async {
    await boot(tester);
    await toEnd(tester);
    expect(slotBottomInset(tester), 0);
  });

  testWidgets('Runway check: no system inset at the banner slot', (
    tester,
  ) async {
    await boot(tester);
    await tester.ensureVisible(find.text(Strings.tryExample));
    await tester.pumpAndSettle();
    await tester.tap(find.text(Strings.tryExample));
    await tester.pumpAndSettle();
    await toEnd(tester);
    expect(slotBottomInset(tester), 0);
  });

  testWidgets('Buy estimate: no system inset at the banner slot', (
    tester,
  ) async {
    await boot(tester);
    await tester.tap(find.byTooltip(Strings.buyEstimate));
    await tester.pumpAndSettle();
    await toEnd(tester);
    expect(slotBottomInset(tester), 0);
  });
}
