/// Batch status, worst wins (spec.md "Rules" → Status).
enum BatchStatus { fresh, inUse, nearLimit, dump }

/// Whole days from [from] to [to], by calendar date (DST-safe).
int daysBetween(DateTime from, DateTime to) => DateTime.utc(
  to.year,
  to.month,
  to.day,
).difference(DateTime.utc(from.year, from.month, from.day)).inDays;

BatchStatus statusOf({
  required int usedCenti,
  int? capacityCenti,
  required int ageDays,
  int? shelfDays,
  required bool hasClipTest,
  required bool fixerExhausted,
  required bool dumped,
  bool oneShot = false,
  int runs = 0,
}) {
  if (dumped || fixerExhausted) return BatchStatus.dump;
  if (oneShot && runs > 0) return BatchStatus.dump;
  if (capacityCenti != null && usedCenti >= capacityCenti) {
    return BatchStatus.dump;
  }
  if (shelfDays != null && ageDays >= shelfDays) return BatchStatus.dump;
  // ≥ 80 %, in integers: 5u ≥ 4c.
  if (capacityCenti != null && usedCenti * 5 >= capacityCenti * 4) {
    return BatchStatus.nearLimit;
  }
  if (shelfDays != null && ageDays * 5 >= shelfDays * 4) {
    return BatchStatus.nearLimit;
  }
  if (usedCenti == 0 && !hasClipTest) return BatchStatus.fresh;
  return BatchStatus.inUse;
}
