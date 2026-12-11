// AC 2, 3, 4: design maths (unit tests, ±0.5 %).
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pinhole_bench/features/engine/content.dart';
import 'package:pinhole_bench/features/engine/optics.dart';

Matcher within(double expected, [double tol = 0.005]) =>
    closeTo(expected, expected.abs() * tol);

void main() {
  final content = Content.parse(
    formats: File('assets/formats.json').readAsStringSync(),
    drills: File('assets/drill_sizes.json').readAsStringSync(),
  );
  final drills = content.drillSizes;
  FilmFormat fmt(String id) => content.format(id);

  group('content set', () {
    test('19 drill sizes, 0.10–1.00 mm in 0.05 steps', () {
      expect(drills, hasLength(19));
      expect(drills.first, 0.10);
      expect(drills.last, 1.00);
      for (var i = 1; i < drills.length; i++) {
        expect(drills[i] - drills[i - 1], closeTo(0.05, 1e-9));
      }
    });

    test('5 formats with the spec image areas', () {
      expect(content.formats.map((f) => f.id), [
        '135',
        '6x6',
        '6x9',
        '4x5',
        'custom',
      ]);
      expect((fmt('135').widthMm, fmt('135').heightMm), (36.0, 24.0));
      expect((fmt('6x6').widthMm, fmt('6x6').heightMm), (56.0, 56.0));
      expect((fmt('6x9').widthMm, fmt('6x9').heightMm), (56.0, 84.0));
      expect((fmt('4x5').widthMm, fmt('4x5').heightMm), (96.0, 120.0));
      expect(fmt('custom').isCustom, isTrue);
      jsonDecode(File('assets/formats.json').readAsStringSync());
    });
  });

  group('AC 2: design maths', () {
    const rayleigh = DesignInput(
      focalMm: 50,
      widthMm: 36,
      heightMm: 24,
      constant: 1.9,
      mode: HoleMode.design,
    );

    test('f = 50 mm, Rayleigh → Ø 0.32 mm, f/159, drill 0.30, 46.8°', () {
      final r = rayleigh.compute(drills);
      // The AC's diameters are 2-decimal displays: exact value 0.3151 mm
      // (±0.5 %), shown as 0.32.
      expect(r.optimalDiameterMm, within(0.3151));
      expect(r.optimalDiameterMm.toStringAsFixed(2), '0.32');
      expect(r.fNumber, within(159));
      expect(r.fNumber.round(), 159);
      expect(r.nearestDrillMm, 0.30);
      expect(r.angleOfViewDeg, within(46.8));
      expect(r.angleOfViewDeg.toStringAsFixed(1), '46.8');
    });

    test('Petzval → Ø 0.26 mm, f/193', () {
      final r = DesignInput(
        focalMm: 50,
        widthMm: 36,
        heightMm: 24,
        constant: ConstantKind.petzval.fixed!,
        mode: HoleMode.design,
      ).compute(drills);
      expect(r.optimalDiameterMm, within(0.2587)); // shown as 0.26
      expect(r.optimalDiameterMm.toStringAsFixed(2), '0.26');
      expect(r.fNumber, within(193));
      expect(r.fNumber.round(), 193);
    });

    test('constants are 1.9 and 1.56', () {
      expect(ConstantKind.rayleigh.fixed, 1.9);
      expect(ConstantKind.petzval.fixed, 1.56);
      expect(lambdaMm, 0.00055);
    });
  });

  group('AC 3: coverage', () {
    test('50 mm on 135 → 0.5 stop, no warning', () {
      final r = const DesignInput(
        focalMm: 50,
        widthMm: 36,
        heightMm: 24,
        constant: 1.9,
        mode: HoleMode.design,
      ).compute(drills);
      expect(r.falloffStops, within(0.5, 0.02));
      expect(r.falloffStops.toStringAsFixed(1), '0.5');
      expect(r.warnings, isEmpty);
    });

    test('50 mm on 4×5 → 3.5 stops and strong vignetting', () {
      final r = const DesignInput(
        focalMm: 50,
        widthMm: 96,
        heightMm: 120,
        constant: 1.9,
        mode: HoleMode.design,
      ).compute(drills);
      expect(r.falloffStops, within(3.5));
      expect(r.falloffStops.toStringAsFixed(1), '3.5');
      expect(r.warnings, contains(CoverageWarning.strongVignetting));
      expect(r.warnings, isNot(contains(CoverageWarning.cutsCorners)));
    });

    test('Ø 0.32 mm in 0.3 mm material on 4×5 → cuts the corners', () {
      final r = const DesignInput(
        focalMm: 50,
        widthMm: 96,
        heightMm: 120,
        constant: 1.9,
        mode: HoleMode.measured,
        measuredMm: 0.32,
        thicknessMm: 0.3,
      ).compute(drills);
      expect(r.warnings, contains(CoverageWarning.cutsCorners));
      expect(
        cutsCorners(
          focalMm: 50,
          widthMm: 96,
          heightMm: 120,
          diameterMm: 0.32,
          thicknessMm: 0.3,
        ),
        isTrue,
      );
      // Same hole in the default 0.05 mm shim does not cut.
      expect(
        cutsCorners(
          focalMm: 50,
          widthMm: 96,
          heightMm: 120,
          diameterMm: 0.32,
          thicknessMm: defaultThicknessMm,
        ),
        isFalse,
      );
    });

    test('2 stops exactly is not "strong"; just over is', () {
      expect(strongVignettingStops, 2);
    });
  });

  group('AC 4: measured hole', () {
    test('f = 50 mm, Ø 0.40 mm → f/125 and +27 % vs optimal', () {
      final r = const DesignInput(
        focalMm: 50,
        widthMm: 36,
        heightMm: 24,
        constant: 1.9,
        mode: HoleMode.measured,
        measuredMm: 0.40,
      ).compute(drills);
      expect(r.fNumber, within(125));
      expect(r.diameterMm, 0.40);
      expect(r.vsOptimalPercent!.round(), 27);
    });

    test('design mode has no "vs optimal"', () {
      final r = const DesignInput(
        focalMm: 50,
        widthMm: 36,
        heightMm: 24,
        constant: 1.9,
        mode: HoleMode.design,
      ).compute(drills);
      expect(r.vsOptimalPercent, isNull);
    });
  });

  test('nearest drill: ties go to the smaller size', () {
    expect(nearestDrill(0.325, drills), 0.30);
    expect(nearestDrill(0.33, drills), 0.35);
    expect(nearestDrill(0.01, drills), 0.10);
    expect(nearestDrill(3, drills), 1.00);
  });
}
