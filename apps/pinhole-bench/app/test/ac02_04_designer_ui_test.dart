// AC 2–4 on screen: the Designer shows the spec numbers and warnings.
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pinhole_bench/app/strings.dart';
import 'package:pinhole_bench/features/designer/designer_screen.dart';
import 'package:pinhole_bench/features/engine/optics.dart';

import 'support/harness.dart';

Future<void> openDesigner(WidgetTester tester) async {
  await boot(tester, await readyServices(firstSession: true));
  expect(find.byType(DesignerScreen), findsOneWidget);
}

void main() {
  setUp(() {
    resetData();
    clearAssets();
  });

  testWidgets('AC 2: 50 mm Rayleigh on 135; then Petzval', (tester) async {
    await openDesigner(tester);
    expect(textOf(tester, 'out-optimal'), '0.32 mm');
    expect(textOf(tester, 'out-f'), 'f/159');
    expect(textOf(tester, 'out-drill'), '0.3 mm');
    expect(textOf(tester, 'out-angle'), '46.8°');
    await choose(
      tester,
      'constant',
      Strings.constantName(ConstantKind.petzval),
    );
    expect(textOf(tester, 'out-optimal'), '0.26 mm');
    expect(textOf(tester, 'out-f'), 'f/193');
  });

  testWidgets('AC 3: 135 → 0.5 stop, no warning; 4×5 → 3.5 stops, strong '
      'vignetting; 0.3 mm material → cuts the corners', (tester) async {
    await openDesigner(tester);
    expect(textOf(tester, 'out-falloff'), '0.5 stops');
    expect(find.text(Strings.noWarning), findsOneWidget);
    await choose(tester, 'format', '4×5 in (96×120)');
    expect(textOf(tester, 'out-falloff'), '3.5 stops');
    expect(find.byKey(const Key('warn-strongVignetting')), findsOneWidget);
    expect(find.text('Strong vignetting'), findsOneWidget);
    expect(find.byKey(const Key('warn-cutsCorners')), findsNothing);
    await enter(tester, 'thickness', '0.3');
    expect(find.text('Hole edge cuts the corners'), findsOneWidget);
  });

  testWidgets('AC 4: measured Ø 0.40 → f/125, +27 % vs optimal', (
    tester,
  ) async {
    await openDesigner(tester);
    await tapFinder(tester, find.text(Strings.modeMeasured));
    await enter(tester, 'measured', '0.40');
    expect(textOf(tester, 'out-f'), 'f/125');
    expect(textOf(tester, 'out-vs-optimal'), '+27 % vs optimal');
  });

  testWidgets('custom format and custom constant are typed', (tester) async {
    await openDesigner(tester);
    await choose(tester, 'format', 'Paper / custom W×H');
    expect(find.byKey(const Key('fix-inputs')), findsOneWidget);
    await enter(tester, 'width', '36');
    await enter(tester, 'height', '24');
    expect(textOf(tester, 'out-angle'), '46.8°');
    await choose(tester, 'constant', Strings.constantName(ConstantKind.custom));
    await enter(tester, 'custom-constant', '1.9');
    expect(textOf(tester, 'out-f'), 'f/159');
  });

  testWidgets('out-of-range inputs show inline errors and block saving', (
    tester,
  ) async {
    await openDesigner(tester);
    Future<void> bad(String key, String value, String error) async {
      await enter(tester, key, value);
      expect(find.text(error), findsOneWidget, reason: key);
      expect(
        tester
            .widget<FilledButton>(find.byKey(const Key('save-camera')))
            .onPressed,
        isNull,
      );
    }

    await bad('focal', '4', 'Enter 5–500 mm');
    await bad('focal', '501', 'Enter 5–500 mm');
    await enter(tester, 'focal', '50');
    await bad('thickness', '2', 'Enter 0.01–1 mm');
    await enter(tester, 'thickness', '0.05');
    await tapFinder(tester, find.text(Strings.modeMeasured));
    await bad('measured', '6', 'Enter 0.05–5 mm');
    await bad('measured', '0.01', 'Enter 0.05–5 mm');
    await enter(tester, 'measured', '0.4');
    await choose(tester, 'constant', Strings.constantName(ConstantKind.custom));
    await bad('custom-constant', '3', 'Enter 1.0–2.5');
  });
}
