// QA (attempt 1): small landscape screens and large system text. Every
// screen in spec.md must lay out without overflow or exceptions, the play
// field must keep a whole-pixel scale >= 1 field px, and the controls stay
// in the gutters.
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/features/results/results_screen.dart';
import 'package:boiler_shift/features/settings/settings_screen.dart';
import 'package:boiler_shift/features/shifts/shift_select_screen.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../app/ads_policy_test.dart' show won;
import '../helpers.dart';

void main() {
  setUp(() => freshPrefs(starsUpTo(12)));

  for (final size in const [Size(568, 320), Size(640, 360)]) {
    for (final scale in const [1.3, 2.0]) {
      testWidgets('all screens at $size, text x$scale', (tester) async {
        landscape(tester, size: size);
        tester.platformDispatcher.textScaleFactorTestValue = scale;
        addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
        final ctx = await makeCtx();

        await pumpTitle(tester, ctx);
        expect(tester.takeException(), isNull, reason: 'title');
        expect(find.byKey(const Key('clock-in')), findsOneWidget);

        await push(tester, ShiftSelectScreen(ctx: ctx));
        expect(tester.takeException(), isNull, reason: 'shift select');

        await push(tester, SettingsScreen(ctx: ctx));
        expect(tester.takeException(), isNull, reason: 'settings');

        await push(tester, ResultsScreen(ctx: ctx, outcome: won(4)));
        await pumpFor(tester, ResultsScreen.inputDelay);
        expect(tester.takeException(), isNull, reason: 'results');

        await push(tester, PlayScreen.shift(ctx: ctx, id: 30));
        await pumpFor(tester, const Duration(milliseconds: 300));
        expect(tester.takeException(), isNull, reason: 'play');
        final field = tester.getRect(find.byKey(const Key('play-field')));
        // Whole physical pixels per field pixel, at least 2.
        final phys = field.width * 2.625 / Tuning.fieldWidth;
        expect((phys - phys.round()).abs(), lessThan(1e-6));
        expect(phys.round(), greaterThanOrEqualTo(2));
        for (final k in ['btn-pause']) {
          final r = tester.getRect(find.byKey(Key(k)));
          expect(r.overlaps(field), isFalse, reason: k);
        }
        await tester.tap(find.byKey(const Key('btn-pause')));
        await pumpFor(tester, const Duration(milliseconds: 300));
        expect(find.byKey(const Key('pause-panel')), findsOneWidget);
        expect(tester.takeException(), isNull, reason: 'pause panel');
      });
    }
  }
}
