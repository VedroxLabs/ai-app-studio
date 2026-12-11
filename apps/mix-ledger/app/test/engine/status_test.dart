// AC5 (engine part): status thresholds, worst wins.
import 'package:flutter_test/flutter_test.dart';
import 'package:mix_ledger/features/engine/status.dart';

BatchStatus st({
  int used = 0,
  int? cap,
  int age = 0,
  int? shelf,
  bool clip = false,
  bool exhausted = false,
  bool dumped = false,
}) => statusOf(
  usedCenti: used,
  capacityCenti: cap,
  ageDays: age,
  shelfDays: shelf,
  hasClipTest: clip,
  fixerExhausted: exhausted,
  dumped: dumped,
);

void main() {
  test('capacity 16: u 0 Fresh, 12 In use, 13 Near limit, 16 Dump', () {
    expect(st(used: 0, cap: 1600), BatchStatus.fresh);
    expect(st(used: 1200, cap: 1600), BatchStatus.inUse);
    expect(st(used: 1280, cap: 1600), BatchStatus.nearLimit);
    expect(st(used: 1300, cap: 1600), BatchStatus.nearLimit);
    expect(st(used: 1600, cap: 1600), BatchStatus.dump);
    expect(st(used: 1700, cap: 1600), BatchStatus.dump);
  });

  test('shelf life 60 d: age 47 In use, 48 Near limit, 60 Dump', () {
    expect(st(used: 100, age: 47, shelf: 60), BatchStatus.inUse);
    expect(st(used: 100, age: 48, shelf: 60), BatchStatus.nearLimit);
    expect(st(used: 0, age: 60, shelf: 60), BatchStatus.dump);
  });

  test('without capacity or shelf life those triggers are off', () {
    expect(st(used: 100000, age: 9999), BatchStatus.inUse);
  });

  test('fixer exhausted or marked dumped is Dump; worst wins', () {
    expect(st(clip: true, exhausted: true), BatchStatus.dump);
    expect(st(dumped: true), BatchStatus.dump);
    expect(st(used: 1300, cap: 1600, age: 60, shelf: 60), BatchStatus.dump);
  });

  test('a clip test alone moves Fresh to In use', () {
    expect(st(clip: true), BatchStatus.inUse);
  });

  test('age counts calendar days across DST', () {
    expect(daysBetween(DateTime(2026, 3, 1), DateTime(2026, 4, 1, 23)), 31);
    expect(daysBetween(DateTime(2026, 10, 1), DateTime(2026, 11, 30)), 60);
  });
}
