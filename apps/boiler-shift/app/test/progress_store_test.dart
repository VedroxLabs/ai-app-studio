import 'package:boiler_shift/features/progress/progress_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(freshPrefs);

  test('a fresh install: shift 1 open, everything else locked', () async {
    final s = await ProgressStore.load();
    expect(s.unlocked(1), isTrue);
    expect(s.unlocked(2), isFalse);
    expect(s.overtimeUnlocked, isFalse);
    expect(s.nextShift, 1);
    expect(s.music && s.sfx && s.scanlines && s.haptics, isTrue);
  });

  test('one star unlocks the next shift; bests only go up', () async {
    final s = await ProgressStore.load();
    expect(await s.recordShift(1, stars: 1, score: 500), isTrue);
    expect(s.unlocked(2), isTrue);
    expect(s.nextShift, 2);
    expect(await s.recordShift(1, stars: 3, score: 400), isFalse);
    expect(s.stars(1), 3);
    expect(s.best(1), 500);
    // Survives a restart.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.resetStatic();
    final again = await ProgressStore.load();
    expect(again.stars(1), 3);
    expect(again.best(1), 500);
  });

  test('Overtime opens after shift 10', () async {
    freshPrefs(starsUpTo(10, 1));
    final s = await ProgressStore.load();
    expect(s.overtimeUnlocked, isTrue);
    expect(await s.recordOvertime(120), isTrue);
    expect(await s.recordOvertime(90), isFalse);
    expect(s.overtimeBest, 120);
  });

  test('only the documented keys are written', () async {
    final s = await ProgressStore.load();
    await s.recordShift(1, stars: 2, score: 300);
    await s.recordOvertime(10);
    await s.setMusic(false);
    await s.setSfx(false);
    await s.setScanlines(false);
    await s.setHaptics(false);
    final keys = (await SharedPreferences.getInstance()).getKeys();
    expect(keys.difference(ProgressStore.keys), isEmpty);
  });

  test('reset clears stars and bests, keeps settings', () async {
    freshPrefs(starsUpTo(5));
    final s = await ProgressStore.load();
    await s.setMusic(false);
    await s.resetProgress();
    expect(s.stars(1), 0);
    expect(s.totalStars, 0);
    expect(s.music, isFalse);
  });
}
