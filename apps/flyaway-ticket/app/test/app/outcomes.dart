import 'package:flyaway_ticket/features/results/results_screen.dart';
import 'package:flyaway_ticket/game/engine/chase_bot.dart';
import 'package:flyaway_ticket/game/engine/chase_sim.dart';
import 'package:flyaway_ticket/game/engine/tuning.dart';

import '../disk.dart';

/// A caught chase [id] (played by the bot).
ChaseOutcome caught(int id) {
  final sim = runBot(ChaseSim(diskContent.chase(id)));
  return ChaseOutcome(
    sim: sim,
    caught: true,
    seconds: sim.endTime,
    stars: sim.stars,
    score: sim.score,
    riverLeftMetres: sim.riverLeftMetres.round(),
    newBest: true,
    best: sim.score,
    bestTime: sim.endTime,
  );
}

/// An escaped chase [id] (Tove stood still).
ChaseOutcome escaped(int id) {
  final sim = ChaseSim(diskContent.chase(id))..skipIntro();
  sim.controls.left = true;
  while (!sim.finished) {
    sim.advance(Tuning.step);
    sim.clearEvents();
  }
  return ChaseOutcome(
    sim: sim,
    caught: false,
    seconds: sim.endTime,
    stars: 0,
    score: 0,
    riverLeftMetres: 0,
    newBest: false,
  );
}
