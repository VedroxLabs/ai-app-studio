import 'dart:convert';
import 'dart:io';

import 'package:cable_harp/game/engine/long_span.dart';
import 'package:cable_harp/game/engine/span.dart';
import 'package:cable_harp/game/engine/swing_sim.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/bot.dart';

Span loadSpan(int id) => Span.fromJson(
  jsonDecode(
    File('assets/levels/span_${id.toString().padLeft(2, '0')}.json')
        .readAsStringSync(),
  ) as Map<String, dynamic>,
);

void main() {
  for (var id = 1; id <= 30; id++) {
    test('a bot that releases on the rising swing clears span $id', () {
      final sim = SwingSim(loadSpan(id));
      final bot = SwingBot();
      while (!sim.finished && sim.time < 400) {
        bot.drive(sim);
        sim.advance(1 / 60);
        sim.clearEvents();
      }
      expect(
        sim.reachedEnd,
        isTrue,
        reason:
            'state ${sim.state} t ${sim.time} x ${sim.hx} '
            'falls ${sim.fallsTotal}\n${bot.log.join('\n')}',
      );
      expect(sim.catches, greaterThanOrEqualTo(sim.span.cables.length));
      // ignore: avoid_print
      print(
        'span $id: ${sim.time.toStringAsFixed(1)} s, falls ${sim.fallsTotal}, catches ${sim.catches}',
      );
    });
  }

  test('Long Span: the bot swings a long way on 5 seeds', () {
    final rules = LongSpanRules.fromJson(
      jsonDecode(File('assets/levels/long_span.json').readAsStringSync())
          as Map<String, dynamic>,
    );
    for (var seed = 1; seed <= 5; seed++) {
      final (span, grower) = rules.create(seed);
      final sim = SwingSim(span, grower: grower);
      final bot = SwingBot();
      while (!sim.finished && sim.time < 180) {
        bot.drive(sim);
        sim.advance(1 / 60);
        sim.clearEvents();
      }
      // ignore: avoid_print
      print(
        'seed $seed: ${sim.metres} m, falls ${sim.fallsTotal}, ${sim.state}',
      );
      expect(sim.metres, greaterThan(400));
    }
  });
}
