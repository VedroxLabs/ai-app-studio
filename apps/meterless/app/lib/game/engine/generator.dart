/// Seeded frame generator. Same roll spec → same frames, on any device.
library;

import 'rng.dart';
import 'rolls.dart';
import 'scenes.dart';

/// Scene seeds are drawn from 0..[seedSpace)-1.
const int seedSpace = 1 << 16;

/// Builds the frames of [roll]. Rejects (and redraws) any frame whose target
/// the roll's camera and dial step cannot set exactly, any repeat of an
/// (archetype, seed) pair within the roll, and an archetype repeated on two
/// frames in a row when the pool allows it.
List<FrameSpec> generateFrames(RollSpec roll, Map<String, Archetype> scenes) {
  final rng = Rng(roll.seed);
  final out = <FrameSpec>[];
  final seen = <String>{};
  final pool = [for (final id in roll.pool) scenes[id]!];
  final reachable = pool
      .where((a) => _anyReachable(a, roll))
      .map((a) => a.id)
      .toSet();
  if (reachable.isEmpty) {
    throw StateError('roll ${roll.id}: no reachable archetype in the pool');
  }
  var guard = 0;
  while (out.length < roll.frames) {
    if (++guard > 100000) {
      throw StateError('roll ${roll.id}: could not fill ${roll.frames} frames');
    }
    final forced = out.isEmpty ? roll.first : null;
    final a = forced != null ? scenes[forced]! : pool[rng.nextInt(pool.length)];
    final seed = rng.nextInt(seedSpace);
    final hidden = roll.hidden ? rng.nextInt(3) - 1 : 0;
    if (forced == null &&
        reachable.length > 1 &&
        out.isNotEmpty &&
        out.last.archetype.id == a.id) {
      continue;
    }
    final frame = FrameSpec(a, seed, hidden);
    if (!roll.camera.canReach(frame.targetThirds(roll.film), roll.step)) {
      continue;
    }
    if (!seen.add(frame.key)) continue;
    out.add(frame);
  }
  return out;
}

bool _anyReachable(Archetype a, RollSpec roll) {
  for (final h in roll.hidden ? const [-1, 0, 1] : const [0]) {
    if (roll.camera.canReach(
      FrameSpec(a, 0, h).targetThirds(roll.film),
      roll.step,
    )) {
      return true;
    }
  }
  return false;
}
