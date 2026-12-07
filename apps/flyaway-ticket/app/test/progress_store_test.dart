import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/features/progress/progress_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'helpers.dart';

void main() {
  setUp(freshPrefs);

  test(
    'chase 1 open; a catch unlocks the next; Chase goes to the next',
    () async {
      final s = await ProgressStore.load();
      expect(s.unlocked(1), isTrue);
      expect(s.unlocked(2), isFalse);
      expect(s.nextChase, 1);
      expect(s.dailyUnlocked, isFalse);
      expect(
        await s.recordCatch(1, stars: 2, score: 900, seconds: 40.04),
        isTrue,
      );
      expect(s.unlocked(2), isTrue);
      expect(s.nextChase, 2);
      expect(s.stars(1), 2);
      expect(s.bestTime(1), 40.0);
      // A worse run keeps the best stars, score and time.
      expect(
        await s.recordCatch(1, stars: 1, score: 100, seconds: 55),
        isFalse,
      );
      expect(s.stars(1), 2);
      expect(s.bestScore(1), 900);
      expect(s.bestTime(1), 40.0);
    },
  );

  test('Daily Wind opens after chase 6; best time per date', () async {
    freshPrefs(starsUpTo(6, 1));
    final s = await ProgressStore.load();
    expect(s.dailyUnlocked, isTrue);
    expect(s.dailyBest(20261207), isNull);
    expect(await s.recordDaily(20261207, 50.2), isTrue);
    expect(await s.recordDaily(20261207, 60), isFalse);
    expect(await s.recordDaily(20261207, 41.5), isTrue);
    expect(s.dailyBest(20261207), 41.5);
    expect(s.dailyBest(20261208), isNull, reason: 'new day, new board');
  });

  test('reset clears progress but keeps settings; only known keys', () async {
    final s = await ProgressStore.load();
    await s.setMusic(false);
    await s.setReduceParticles(true);
    await s.recordCatch(1, stars: 3, score: 1, seconds: 10);
    await s.recordDaily(20261207, 30);
    final prefs = await SharedPreferences.getInstance();
    expect(ProgressStore.keys.containsAll(prefs.getKeys()), isTrue);
    await s.resetProgress();
    expect(s.stars(1), 0);
    expect(s.dailyBest(20261207), isNull);
    expect(s.music, isFalse);
    expect(s.reduceParticles, isTrue);
  });
}
