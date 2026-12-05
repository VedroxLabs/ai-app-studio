import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:round_repeat/engine/design.dart';
import 'package:round_repeat/engine/gauge.dart';
import 'package:round_repeat/engine/limits.dart';
import 'package:round_repeat/features/storage/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(() {
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  Future<AppStore> reload() async {
    SharedPreferences.resetStatic();
    return AppStore.load();
  }

  test('designs and units survive a restart', () async {
    final store = await AppStore.load();
    await store.add(testDesign([6, 8, 12], chosen: 144));
    await store.setUnit(LengthUnit.inches);
    final again = await reload();
    expect(again.designs.single.bands.map((b) => b.width), [6, 8, 12]);
    expect(again.designs.single.chosenCount, 144);
    expect(again.unit, LengthUnit.inches);
  });

  test('at most 50 designs', () async {
    final store = await AppStore.load();
    for (var i = 0; i < maxDesigns; i++) {
      expect(await store.add(testDesign([6]).copyWith(id: '$i')), isTrue);
    }
    expect(store.isFull, isTrue);
    expect(await store.add(testDesign([6]).copyWith(id: 'x')), isFalse);
    expect(store.designs.length, maxDesigns);
  });

  test('update moves a design to the top; delete removes it', () async {
    final store = await AppStore.load();
    await store.add(testDesign([6]).copyWith(id: 'a'));
    await store.add(testDesign([6]).copyWith(id: 'b'));
    await store.update(store.byId('a')!.copyWith(name: 'A'));
    expect(store.designs.first.name, 'A');
    await store.delete('a');
    expect((await reload()).designs.map((d) => d.id), ['b']);
  });

  test('damaged data is clamped or skipped, never a crash', () async {
    final good = testDesign([6]).toJson();
    SharedPreferences.setMockInitialValues({
      'round_repeat.designs': jsonEncode([
        {...good, 'stsPer10': 500, 'targetSts': 9, 'chosenCount': 9999},
        {'id': 'bad'},
        {
          ...good,
          'id': 'nine',
          'bands': [for (var i = 0; i < 9; i++) testBand(6).toJson()],
          'palette': [0],
        },
      ]),
    });
    final store = await reload();
    expect(store.designs.length, 2);
    final d = store.designs.first;
    expect(d.stsPer10, maxStsPer10);
    expect(d.targetSts, minTarget);
    expect(d.chosenCount, isNull);
    expect(store.designs.last.bands.length, maxBands);
    expect(store.designs.last.palette.length, greaterThanOrEqualTo(2));
  });

  test('corrupt JSON starts empty', () async {
    SharedPreferences.setMockInitialValues({'round_repeat.designs': '{nope'});
    expect((await reload()).designs, isEmpty);
  });

  test('design json round trip keeps every field', () {
    final d = testDesign([7, 8], target: 100, chosen: 98).copyWith(
      targetMode: TargetMode.circumference,
      circumferenceCm: 56,
      palette: [1, 2, 3, 4],
    );
    final back = Design.tryFromJson(jsonDecode(jsonEncode(d.toJson())))!;
    expect(back.toJson(), d.toJson());
  });
}
