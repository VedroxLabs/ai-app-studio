import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:yarn_runway/features/projects/project.dart';
import 'package:yarn_runway/features/runway/runway.dart';
import 'package:yarn_runway/features/storage/app_store.dart';
import 'package:yarn_runway/features/units/units.dart';

const example = Project(
  id: '',
  name: 'Scarf',
  colours: [YarnColour(before: 50, after: 47.6)],
  rowsNeeded: 18,
  rowsDone: 30,
);

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  test('JSON round trip keeps every reading', () {
    const p = Project(
      id: '1',
      name: 'Hat',
      kind: RowKind.round,
      colours: [
        YarnColour(
          name: 'Navy',
          before: 30,
          after: 28,
          sampleRows: 2,
          stripeRows: 2,
          remaining: 20,
        ),
        YarnColour(name: 'Cream', before: 25, after: 24, stripeRows: 1),
      ],
      rowsNeeded: 12,
      rowsDone: 4,
      shaping: Shaping(
        sampleStitches: 96,
        change: -8,
        every: 3,
        stitchesNow: 88,
      ),
      marginPercent: 5,
      weighings: 3,
    );
    final back = Project.tryFromJson(p.toJson())!;
    expect(back.toJson(), p.toJson());
    expect(Project.tryFromJson({'id': 1}), isNull);
  });

  test('AC5: re-weighing updates the verdict', () {
    final first = example.result()!;
    expect(first.verdict, Verdict.tight);
    // Ten rows later the ball weighs 30 g and 8 rows are left to work.
    final later = example.reweigh(remaining: [30], rowsNeeded: 8);
    final r = later.result()!;
    expect(r.rowsLeft, 11); // (30 − 3.6) / 2.4 = 11
    expect(r.verdict, Verdict.makesIt);
    expect(later.rowsDone, 40);
    expect(later.weighings, 2);
    expect(later.colours.single.perRow, closeTo(2.4, 1e-9));
  });

  test('AC5: readings and settings survive a restart', () async {
    final store = await AppStore.load();
    final saved = await store.add(example);
    await store.update(saved.reweigh(remaining: [30], rowsNeeded: 8));
    await store.setWeightUnit(WeightUnit.ounces);
    await store.setLengthUnit(LengthUnit.inches);
    await store.setBindOffRows(2);

    SharedPreferences.resetStatic();
    final again = await AppStore.load();
    expect(again.projects, hasLength(1));
    final p = again.projects.single;
    expect(p.name, 'Scarf');
    expect(p.colours.single.remaining, 30);
    expect(p.rowsNeeded, 8);
    expect(again.weightUnit, WeightUnit.ounces);
    expect(again.lengthUnit, LengthUnit.inches);
    expect(again.bindOffRows, 2);
    // Bind-off allowance 2 rows: (30 − 4.8) / 2.4 = 10.5.
    expect(again.resultFor(p)!.rowsLeft, 10);
  });

  test(
    'runway results are memoised per project and bind-off setting',
    () async {
      final store = await AppStore.load();
      final p = await store.add(example);
      final r1 = store.resultFor(p);
      expect(identical(store.resultFor(p), r1), isTrue);
      await store.setBindOffRows(3);
      final r2 = store.resultFor(p)!;
      expect(identical(r2, r1), isFalse);
      expect(r2.rowsLeft, 16); // (47.6 − 7.2) / 2.4 = 16.8
    },
  );

  test('corrupt storage starts empty instead of crashing', () async {
    SharedPreferences.setMockInitialValues({'yarn_runway.projects': '{oops'});
    final store = await AppStore.load();
    expect(store.projects, isEmpty);
  });

  test('delete removes a project', () async {
    final store = await AppStore.load();
    final p = await store.add(example);
    await store.delete(p.id);
    expect(store.projects, isEmpty);
  });

  test('number parsing and formatting', () {
    expect(parseNumber('47,6'), 47.6);
    expect(parseNumber(' 50 '), 50);
    expect(parseNumber('abc'), isNull);
    expect(parseWhole('+2'), 2);
    expect(parseWhole('−1'), -1);
    expect(formatWeight(47.6, WeightUnit.grams), '47.6 g');
    expect(formatWeight(50, WeightUnit.ounces), '1.76 oz');
    expect(
      weightFieldText(toGrams(1.68, WeightUnit.ounces), WeightUnit.ounces),
      '1.68',
    );
  });
}
