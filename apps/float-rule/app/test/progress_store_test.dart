import 'package:float_rule/features/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

/// Simulates an app restart: a fresh SharedPreferences instance that only
/// sees what was written to storage.
Future<ProgressStore> restart() async {
  final prefs = await SharedPreferences.getInstance();
  final saved = {for (final k in prefs.getKeys()) k: prefs.get(k)!};
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  SharedPreferences.setMockInitialValues(saved);
  return ProgressStore.load();
}

void main() {
  final catalog = loadCatalogFromDisk();

  setUp(() {
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    SharedPreferences.setMockInitialValues({});
  });

  test('fresh install: 3 free hints, sound on, standard palette', () async {
    final store = await ProgressStore.load();
    expect(store.hints, 3);
    expect(store.sound, isTrue);
    expect(store.colourBlind, isFalse);
    expect(store.totalStars, 0);
    expect(store.adsAllowed, isFalse);
    expect(store.continueLevel(catalog).id, 1);
  });

  test('progress, stars, hints and settings persist across restarts', () async {
    final store = await ProgressStore.load();
    await store.recordResult(1, 3);
    await store.recordResult(2, 2);
    expect(store.useHint(), isTrue);
    await store.setColourBlind(true);
    await store.setSound(false);
    await store.saveWork('{"id":3}');

    final again = await restart();
    expect(again.starsFor(1), 3);
    expect(again.starsFor(2), 2);
    expect(again.totalStars, 5);
    expect(again.hints, 2);
    expect(again.colourBlind, isTrue);
    expect(again.sound, isFalse);
    expect(again.savedWork, '{"id":3}');
    expect(again.continueLevel(catalog).id, 3);
  });

  test('best result is kept and finishing clears work in progress', () async {
    final store = await ProgressStore.load();
    await store.saveWork('x');
    await store.recordResult(1, 3);
    await store.recordResult(1, 1);
    expect(store.starsFor(1), 3);
    expect(store.savedWork, isNull);
  });

  test('hints: +1 per rewarded ad, capped at 5 held', () async {
    final store = await ProgressStore.load();
    expect(await store.addHint(), isTrue);
    expect(await store.addHint(), isTrue);
    expect(store.hints, 5);
    expect(store.canEarnHint, isFalse);
    expect(await store.addHint(), isFalse);
    expect(store.hints, 5);
    for (var i = 0; i < 5; i++) {
      expect(store.useHint(), isTrue);
    }
    expect(store.useHint(), isFalse);
    expect((await restart()).hints, 0);
  });

  test('levels unlock in order; packs at 40 and 90 stars', () async {
    final store = await ProgressStore.load();
    final pack2 = catalog.packs[1];
    final pack3 = catalog.packs[2];
    expect(store.isLevelUnlocked(catalog, catalog.byId(1)!), isTrue);
    expect(store.isLevelUnlocked(catalog, catalog.byId(2)!), isFalse);
    await store.recordResult(1, 1);
    expect(store.isLevelUnlocked(catalog, catalog.byId(2)!), isTrue);

    for (var id = 1; id <= 13; id++) {
      await store.recordResult(id, 3);
    }
    expect(store.totalStars, 39);
    expect(store.isPackUnlocked(pack2), isFalse);
    expect(store.isLevelUnlocked(catalog, catalog.byId(21)!), isFalse);
    await store.recordResult(14, 1);
    expect(store.totalStars, 40);
    expect(store.isPackUnlocked(pack2), isTrue);
    expect(store.isLevelUnlocked(catalog, catalog.byId(21)!), isTrue);
    expect(store.isLevelUnlocked(catalog, catalog.byId(22)!), isFalse);

    for (var id = 14; id <= 29; id++) {
      await store.recordResult(id, 3);
    }
    expect(store.totalStars, 87);
    expect(store.isPackUnlocked(pack3), isFalse);
    await store.recordResult(30, 3);
    expect(store.isPackUnlocked(pack3), isTrue);
  });

  test('corrupt stored stars do not crash', () async {
    SharedPreferences.setMockInitialValues({'float_rule.stars': 'nope'});
    final store = await ProgressStore.load();
    expect(store.totalStars, 0);
  });
}
