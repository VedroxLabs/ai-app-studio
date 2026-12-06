// AC 5: progression and persistence.
import 'package:flutter_test/flutter_test.dart';
import 'package:meterless/features/progress/progress_store.dart';

import 'helpers.dart';

void main() {
  setUp(freshPrefs);

  test(
    'roll 1 open; next roll unlocks with a star (>= 50 % keepers)',
    () async {
      final s = await ProgressStore.load();
      expect(s.isUnlocked(1), isTrue);
      expect(s.isUnlocked(2), isFalse);
      await s.recordRoll(1, 0);
      expect(s.isUnlocked(2), isFalse);
      await s.recordRoll(1, 1);
      expect(s.isUnlocked(2), isTrue);
      expect(s.continueRoll(50), 2);
    },
  );

  test('best stars are kept', () async {
    final s = await ProgressStore.load();
    expect(await s.recordRoll(3, 2), isTrue);
    expect(await s.recordRoll(3, 1), isFalse);
    expect(s.starsFor(3), 2);
    expect(await s.recordRoll(3, 3), isTrue);
    expect(s.totalStars, 3);
  });

  test('daily roll after R5, free play after R10', () async {
    final s = await ProgressStore.load();
    for (var r = 1; r <= 4; r++) {
      await s.recordRoll(r, 1);
    }
    expect(s.dailyUnlocked, isFalse);
    await s.recordRoll(5, 1);
    expect(s.dailyUnlocked, isTrue);
    expect(s.freeUnlocked, isFalse);
    for (var r = 6; r <= 9; r++) {
      await s.recordRoll(r, 1);
    }
    expect(s.freeUnlocked, isFalse);
    await s.recordRoll(10, 1);
    expect(s.freeUnlocked, isTrue);
  });

  test('progress survives a restart', () async {
    final s = await ProgressStore.load();
    await s.recordRoll(1, 3);
    await s.recordRoll(2, 2);
    await s.unlockNote('latitude');
    await s.recordDaily(20261205, 2);
    await s.setSound(false);
    // Restart: drop the cached instance, read storage again.
    final restarted = await reloadStore();
    expect(restarted.starsFor(1), 3);
    expect(restarted.starsFor(2), 2);
    expect(restarted.isNoteUnlocked('latitude'), isTrue);
    expect(restarted.dailyStars(20261205), 2);
    expect(restarted.sound, isFalse);
    expect(restarted.continueRoll(50), 3);
  });

  test('reset clears progress but keeps settings', () async {
    final s = await ProgressStore.load();
    await s.recordRoll(1, 3);
    await s.unlockNote('latitude');
    await s.setHaptics(false);
    await s.reset();
    final restarted = await reloadStore();
    expect(restarted.totalStars, 0);
    expect(restarted.unlockedNotes, isEmpty);
    expect(restarted.haptics, isFalse);
  });

  test('corrupt storage starts fresh', () async {
    freshPrefs({'meterless.stars': 'not json'});
    final s = await ProgressStore.load();
    expect(s.totalStars, 0);
  });
}
