import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

Detection detect(String s) => engine.detect(s);

void main() {
  group('detector (AC1)', () {
    test('bundled UK sample: Looks UK, htr ×6, miss ×3', () {
      final d = detect(examplePattern());
      expect(d.kind, VerdictKind.uk);
      expect(hitList(d.evidence), 'htr ×6, miss ×3');
      expect(d.preselect, Dialect.uk);
      expect(d.usHits, isEmpty);
    });

    test("shared terms only: Can't tell, dc ×1, ch ×1, ss ×1", () {
      final d = detect('ch 4, 12 dc in ring, ss to join');
      expect(d.kind, VerdictKind.cantTell);
      expect(hitList(d.sharedHits), 'dc ×1, ch ×1, ss ×1');
      expect(d.preselect, isNull);
    });

    test('"sc 2, htr 2": Mixed, nothing preselected', () {
      final d = detect('sc 2, htr 2');
      expect(d.kind, VerdictKind.mixed);
      expect(d.preselect, isNull);
      expect(hitList(d.usHits), 'sc ×1');
      expect(hitList(d.ukHits), 'htr ×1');
    });

    test('sc ×4, htr ×1 hits: Mostly US with htr as a conflict', () {
      final d = detect('sc in next st, 2 sc in next, sc, sc. htr in last.');
      expect(d.kind, VerdictKind.mostlyUs);
      expect(hitList(d.evidence), 'sc ×4');
      expect(hitList(d.conflicts), 'htr ×1');
      expect(d.preselect, Dialect.us);
    });

    test('Mostly UK at exactly 3×', () {
      final d = detect('miss 1, htr, yrh, sc');
      expect(d.kind, VerdictKind.mostlyUk);
      expect(hitList(d.conflicts), 'sc ×1');
    });

    test('just under 3× is Mixed', () {
      expect(detect('sc, hdc, sc, sc, htr, miss').kind, VerdictKind.mixed);
    });

    test('pure US pattern: Looks US', () {
      final d = detect(
        'Ch 10. Row 1: sc in 2nd ch from hook, hdc, skip 1, yo.',
      );
      expect(d.kind, VerdictKind.us);
      expect(hitList(d.evidence), 'sc ×1, hdc ×1, skip ×1, yo ×1');
    });

    test('empty text: Can\'t tell with no hits', () {
      final d = detect('');
      expect(d.kind, VerdictKind.cantTell);
      expect(d.sharedHits, isEmpty);
    });

    test('tr and dtr are shared, never evidence (spec correction)', () {
      final d = detect('tr, dtr, treble, double crochet');
      expect(d.kind, VerdictKind.cantTell);
      expect(d.usHits, isEmpty);
      expect(d.ukHits, isEmpty);
      expect(
        hitList(d.sharedHits),
        'tr ×1, dtr ×1, treble ×1, double crochet ×1',
      );
    });

    test('whole words only: "miss" inside "missing" does not count', () {
      expect(
        detect('missing piece, scissors, yoke').kind,
        VerdictKind.cantTell,
      );
    });

    test('case-insensitive', () {
      final d = detect('HTR, Htr, htr');
      expect(hitList(d.ukHits), 'htr ×3');
    });

    test('longest phrase wins: half double crochet is US, not shared dc', () {
      final d = detect('half double crochet');
      expect(hitList(d.usHits), 'half double crochet ×1');
      expect(d.sharedHits, isEmpty);
    });

    test('yarn round hook and yarn over count as phrases', () {
      expect(hitList(detect('yarn round hook').ukHits), 'yarn round hook ×1');
      expect(hitList(detect('yarn  over').usHits), 'yarn over ×1');
    });

    test('knitting terms: tension, cast off, stocking stitch are UK', () {
      final d = detect('Tension: 20 sts. Cast off. Stocking stitch.');
      expect(d.kind, VerdictKind.uk);
      expect(hitList(d.ukHits), 'tension ×1, cast off ×1, stocking stitch ×1');
    });

    test('knitting terms: gauge, bind off, stockinette are US', () {
      final d = detect('Gauge: 20 sts. Bind off. Stockinette.');
      expect(d.kind, VerdictKind.us);
    });

    test('numbers next to a term still count ("2sc", "sc2tog")', () {
      expect(hitList(detect('2sc, sc2tog').usHits), 'sc ×2');
    });

    test('evidence ties keep term-table order', () {
      expect(hitList(detect('miss, htr').ukHits), 'htr ×1, miss ×1');
    });

    test('detection survives a JSON round trip', () {
      final d = detect(examplePattern());
      final back = Detection.fromJson(Map<String, dynamic>.from(d.toJson()));
      expect(back.kind, d.kind);
      expect(back.evidence, d.evidence);
      expect(back.sharedHits, d.sharedHits);
    });
  });
}
