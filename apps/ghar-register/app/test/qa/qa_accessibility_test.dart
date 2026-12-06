// QA (attempt 1): large text up to 2.0× on a 360 × 640 dp phone in Hindi
// and English, and tap targets (Android 48 dp guideline; spec asks 56 dp
// for the Aaj controls).
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/register/models.dart';
import 'package:ghar_register/features/register/store.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import '../layout_test.dart' show visitAll;

MemoryRegisterStore bigStore(String lang) {
  final store = seededStore(
    lang: lang,
    settings: {'hindiNumerals': 'true'},
    vendors: [
      ...standardVendors(),
      vendor(
        4,
        'paani',
        'A very long vendor name for the water can',
        ServiceShape.count,
        unit: 'can',
      ),
    ],
  );
  store.entries[(1, testToday.key)] = Entry(
    vendorId: 1,
    day: testToday,
    mark: DayMark.changed,
    qty: 12.25,
  );
  return store;
}

void main() {
  setUp(rootBundle.clear);

  for (final lang in ['hi', 'en']) {
    testWidgets('QA $lang at 2.0× on 360 × 640: no overflow on any screen', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        store: bigStore(lang),
        viewSize: const Size(360, 640),
        deviceLanguage: lang,
      );
      await visitAll(tester);
      // Month grid, not covered by visitAll.
      await tapKey(tester, 'tab-aaj');
      await tester.tap(
        find
            .descendant(
              of: find.byKey(const Key('row-1')),
              matching: find.byType(InkWell),
            )
            .first,
      );
      await settle(tester);
      expect(tester.takeException(), isNull, reason: 'month');
    });

    testWidgets('QA $lang at 2.0×: first run screens', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(
        tester,
        store: seededStore(lang: null, setupDone: false, vendors: []),
        viewSize: const Size(360, 640),
        firstSession: true,
      );
      expect(tester.takeException(), isNull);
      await tapKey(tester, lang == 'hi' ? 'lang-hi' : 'lang-en');
      await settle(tester);
      expect(tester.takeException(), isNull);
      await tapKey(tester, 'preset-bai');
      await settle(tester);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('QA tap targets ≥ 48 dp (Android guideline) on main screens', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, viewSize: const Size(360, 640), firstSession: true);
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await tapKey(tester, 'away');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    tester.state<NavigatorState>(find.byType(Navigator).first).pop();
    await tester.pumpAndSettle();
    for (final tab in ['tab-vendors', 'tab-hisaab', 'tab-settings']) {
      await tapKey(tester, tab);
      await expectLater(
        tester,
        meetsGuideline(androidTapTargetGuideline),
        reason: tab,
      );
    }
    await tapKey(tester, 'tab-hisaab');
    await tapKey(tester, 'hisaab-vendor-1');
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    handle.dispose();
  });

  for (final scale in [1.0, 2.0]) {
    testWidgets('QA Aaj controls are ≥ 56 dp (spec) at $scale×', (
      tester,
    ) async {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await pumpApp(tester, viewSize: const Size(360, 640));
      for (final k in ['minus-1', 'plus-1', 'absent-1', 'leave-1', 'leave-3']) {
        final f = find.byKey(Key(k));
        await tester.scrollUntilVisible(
          f,
          100,
          scrollable: find
              .descendant(
                of: find.byKey(const Key('aaj-list')),
                matching: find.byType(Scrollable),
              )
              .first,
        );
        final r = tester.getRect(f);
        expect(r.width, greaterThanOrEqualTo(56), reason: '$k @ $scale');
        expect(r.height, greaterThanOrEqualTo(56), reason: '$k @ $scale');
      }
    });
  }
}
