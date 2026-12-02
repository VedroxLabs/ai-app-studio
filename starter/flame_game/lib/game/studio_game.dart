import 'dart:math';

import 'package:flame/game.dart';

import 'components/target.dart';
import 'level.dart';

enum GameResult { won, lost }

/// Sample core loop: tap targets before they vanish. Builders replace this
/// with the spec's core loop. Keep the hooks: [onFinished] and the
/// level-driven parameters.
class StudioGame extends FlameGame {
  StudioGame({required this.level, required this.onFinished, Random? random})
    : _random = random ?? Random();

  final Level level;
  final void Function(GameResult result, int score) onFinished;
  final Random _random;

  int score = 0;
  int spawned = 0;
  double elapsed = 0;
  double _spawnTimer = 0;
  bool finished = false;

  double get _spawnInterval => level.timeLimitSeconds / (level.targets + 1);

  @override
  void update(double dt) {
    super.update(dt);
    if (finished) return;
    elapsed += dt;
    _spawnTimer += dt;
    if (spawned < level.targets && _spawnTimer >= _spawnInterval) {
      _spawnTimer = 0;
      _spawn();
    }
    if (elapsed >= level.timeLimitSeconds) {
      _finish();
    }
  }

  void _spawn() {
    spawned++;
    final r = level.targetRadius;
    final pos = Vector2(
      r + _random.nextDouble() * max(1, size.x - 2 * r),
      r + _random.nextDouble() * max(1, size.y - 2 * r),
    );
    add(
      Target(
        position: pos,
        radius: r,
        lifetime: level.targetLifetimeSeconds,
        onHit: () {
          score++;
          if (score >= level.targets) _finish();
        },
        onExpired: () {},
      ),
    );
  }

  void _finish() {
    if (finished) return;
    finished = true;
    final won = score >= (level.targets * 0.6).ceil();
    onFinished(won ? GameResult.won : GameResult.lost, score);
  }
}
