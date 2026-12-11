import 'package:flutter_test/flutter_test.dart';
import 'package:shaping_steps/app/strings.dart';
import 'package:shaping_steps/features/plan/plan_models.dart';
import 'package:shaping_steps/features/plan/plan_text.dart';

void main() {
  test('over-rows summary for the AC2 example', () {
    final plan = computePlan(
      const PlanSpec(kind: PlanKind.overRows, start: 60, target: 48, rows: 40),
    );
    expect(
      plan.summary,
      'Dec 1 at each end every 7th row ×4, then every 6th row ×2',
    );
    expect(plan.steps, hasLength(40));
    expect(plan.steps[6].instruction, 'Dec 1 at each end');
    expect(plan.steps[0].instruction, Strings.workEven);
    expect(plan.steps.last.stitchesAfter, 48);
    expect(plan.nextShapingIndex(7), 13);
  });

  test('crochet wording, US and UK', () {
    const spec = PlanSpec(
      kind: PlanKind.inRow,
      craft: Craft.crochet,
      fabric: Fabric.round,
      start: 24,
      target: 30,
    );
    expect(
      computePlan(spec).summary,
      '*sc 3, 2 sc in next st; rep from * 6 times',
    );
    expect(
      computePlan(spec, terminology: Terminology.uk).summary,
      '*dc 3, 2 dc in next st; rep from * 6 times',
    );
  });

  test('crochet over-rows decreases use sc2tog', () {
    final plan = computePlan(
      const PlanSpec(
        kind: PlanKind.overRows,
        craft: Craft.crochet,
        start: 30,
        target: 20,
        rows: 10,
      ),
    );
    expect(plan.summary, startsWith('sc2tog at each end every 2nd row'));
  });

  test('rounds are called rounds', () {
    final plan = computePlan(
      const PlanSpec(
        kind: PlanKind.overRows,
        fabric: Fabric.round,
        placement: Placement.evenly,
        perRow: 8,
        start: 96,
        target: 64,
        rows: 20,
      ),
    );
    expect(plan.unit, Strings.unitRound);
    expect(plan.summary, 'Dec 8 evenly every 5th round ×4');
    expect(plan.steps[4].instruction, startsWith('Dec 8 evenly: *K10, k2tog'));
  });

  test('buttonhole steps: one per hole, closing margin, return row', () {
    final plan = computePlan(
      const PlanSpec(kind: PlanKind.buttonholes, start: 100, holes: 7),
    );
    expect(plan.steps, hasLength(9));
    expect(plan.steps.first.instruction, 'K10, BO 2 (buttonhole 1 of 7)');
    expect(plan.summary, 'K10, BO 2, *K11, BO 2; rep from * 6 times, K10');
    final uk = computePlan(
      const PlanSpec(kind: PlanKind.buttonholes, start: 100, holes: 7),
      terminology: Terminology.uk,
    );
    expect(uk.steps.first.instruction, contains('cast off 2'));
  });

  test('ordinals', () {
    expect(Strings.ordinal(1), '1st');
    expect(Strings.ordinal(2), '2nd');
    expect(Strings.ordinal(3), '3rd');
    expect(Strings.ordinal(11), '11th');
    expect(Strings.ordinal(22), '22nd');
  });

  test('errors become readable messages', () {
    try {
      computePlan(
        const PlanSpec(
          kind: PlanKind.overRows,
          start: 80,
          target: 50,
          rows: 10,
        ),
      );
      fail('expected an error');
    } on PlanException catch (e) {
      expect(errorMessage(e), contains('Not possible'));
    }
  });

  test('spec survives a JSON round trip', () {
    const spec = PlanSpec(
      kind: PlanKind.overRows,
      craft: Craft.crochet,
      fabric: Fabric.round,
      start: 96,
      target: 64,
      rows: 20,
      placement: Placement.evenly,
      perRow: 8,
    );
    final back = PlanSpec.fromJson(spec.toJson());
    expect(back.toJson(), spec.toJson());
  });
}
