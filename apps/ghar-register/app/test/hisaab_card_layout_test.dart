import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ghar_register/features/hisaab/hisaab_card.dart';
import 'package:ghar_register/features/register/day.dart';
import 'package:ghar_register/theme/gr_palette.dart';
import 'package:material_ui/material_ui.dart';

import 'helpers.dart';

void main() {
  setUp(rootBundle.clear);

  test(
    '"Paid ✓" stamp never overlaps the totals, for 4-, 5- and 6-row months',
    () {
      // Feb 2027: 4 rows. Dec 2026: 5 rows. Aug 2026: 6 rows.
      for (final m in const [Month(2027, 2), Month(2026, 12), Month(2026, 8)]) {
        final l = HisaabCardLayout.forMonth(m);
        final stamp = l.stampBounds;
        expect(stamp.top, greaterThan(l.differenceRect.bottom), reason: '$m');
        expect(stamp.top, greaterThan(l.ruleY + 8), reason: '$m');
        expect(stamp.bottom, lessThanOrEqualTo(HisaabCardLayout.pageBottom));
        expect(stamp.right, lessThanOrEqualTo(HisaabCardLayout.right));
        expect(l.stampScale, greaterThan(0.6), reason: '$m stays legible');
      }
      // The 7th grid column stays inside the page border.
      expect(
        HisaabCardSpec.contentX +
            7 * HisaabCardSpec.cellW -
            HisaabCardSpec.cellGap,
        lessThanOrEqualTo(HisaabCardSpec.width - HisaabCardSpec.pageInset),
      );
      expect(HisaabCardLayout.forMonth(const Month(2026, 8)).rows, 6);
      expect(HisaabCardLayout.forMonth(const Month(2027, 2)).rows, 4);
    },
  );

  for (final lang in ['hi', 'en']) {
    testWidgets('$lang card with Paid ✓ at 2.0× text: stamp clear of the '
        'difference', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2.0;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final app = await pumpApp(
        tester,
        store: seededStore(lang: lang, settings: {'hindiNumerals': 'true'}),
        viewSize: const Size(360, 640),
      );
      await tapKey(tester, 'tab-hisaab');
      await tapKey(tester, 'hisaab-vendor-1');
      await tester.enterText(find.byKey(const Key('asked-field')), '99999');
      await tapKey(tester, 'settle');
      await settle(tester);
      await tapKey(tester, 'paid-toggle');
      expect(app.store.settlements.values.single.paid, isTrue);
      expect(tester.takeException(), isNull);
      await tester.drag(find.byType(Scrollable).last, const Offset(0, 2000));
      await tester.pumpAndSettle();
      final card = tester.widget<HisaabCard>(find.byType(HisaabCard));
      expect(card.data.paid, isTrue);
      final l = HisaabCardLayout.forMonth(card.data.month);
      expect(l.stampBounds.overlaps(l.differenceRect), isFalse);
      // The card is painted in fixed card space: system text scale does not
      // change its layout.
      final rect = tester.getRect(find.byType(HisaabCard));
      expect(rect.width / rect.height, closeTo(1080 / 1350, 0.01));
    });
  }
}
