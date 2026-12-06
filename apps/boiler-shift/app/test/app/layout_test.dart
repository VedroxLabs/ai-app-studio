// Spec "Screens": landscape, integer-scaled field letterboxed in soot,
// controls >= 56 dp in the side gutters and never over the field.
import 'package:boiler_shift/app/orientation.dart';
import 'package:boiler_shift/features/play/play_screen.dart';
import 'package:boiler_shift/game/engine/tuning.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers.dart';
import 'rewarded_test.dart' show simOf;

void main() {
  setUp(freshPrefs);

  test('landscape lock', () {
    expect(appOrientations, [
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
    ]);
  });

  test('field scale is a whole number of physical pixels', () {
    for (final (size, dpr) in const [
      (Size(914, 411), 2.625),
      (Size(760, 360), 2.0),
      (Size(640, 360), 1.5),
      (Size(1280, 800), 2.0),
    ]) {
      final s = PlayScreen.fieldScale(size, dpr);
      final px = s * dpr;
      expect(px, closeTo(px.roundToDouble(), 1e-9), reason: '$size');
      expect(px, greaterThanOrEqualTo(1));
      expect(
        Tuning.fieldWidth * s + PlayScreen.leftGutter + PlayScreen.rightGutter,
        lessThanOrEqualTo(size.width + 1e-6),
      );
      expect(Tuning.fieldHeight * s, lessThanOrEqualTo(size.height + 1e-6));
    }
  });

  for (final size in const [Size(914, 411), Size(760, 360), Size(640, 320)]) {
    testWidgets('controls >= 56 dp, outside the field at $size', (
      tester,
    ) async {
      landscape(tester, size: size);
      final ctx = await makeCtx();
      await pumpTitle(tester, ctx);
      await push(tester, PlayScreen.shift(ctx: ctx, id: 1));
      final field = tester.getRect(find.byKey(const Key('play-field')));
      expect(field.width / field.height, closeTo(320 / 176, 0.01));
      for (final k in [
        'btn-left',
        'btn-right',
        'btn-up',
        'btn-down',
        'btn-jump',
        'btn-crank',
        'btn-pause',
      ]) {
        final r = tester.getRect(find.byKey(Key(k)));
        expect(r.width, greaterThanOrEqualTo(56), reason: k);
        expect(r.height, greaterThanOrEqualTo(56), reason: k);
        expect(r.overlaps(field), isFalse, reason: '$k over the field');
      }
    });
  }

  testWidgets('holding gutter buttons drives Ebba', (tester) async {
    landscape(tester);
    final ctx = await makeCtx();
    await pumpTitle(tester, ctx);
    await push(tester, PlayScreen.shift(ctx: ctx, id: 1));
    final gesture = await tester.startGesture(
      tester.getCenter(find.byKey(const Key('btn-right'))),
    );
    await pumpFor(tester, const Duration(milliseconds: 500));
    await gesture.up();
    await tester.pump();
    // Ebba starts at column 4 (x = 36 px).
    expect(simOf(tester).x, greaterThan(40));
  });
}
