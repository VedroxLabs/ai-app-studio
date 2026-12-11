import 'chase.dart';

/// Daily Wind (spec "Content set"): one district, seed = the local date,
/// offline. The layout is that district's last (longest) chase.
class DailyWind {
  const DailyWind(this.date, this.seed, this.district);

  factory DailyWind.forDate(DateTime local) {
    final day = DateTime.utc(local.year, local.month, local.day);
    final seed = local.year * 10000 + local.month * 100 + local.day;
    final epochDay = day.millisecondsSinceEpoch ~/ Duration.millisecondsPerDay;
    return DailyWind(
      seed,
      seed,
      District.values[epochDay % District.values.length],
    );
  }

  /// yyyymmdd.
  final int date;
  final int seed;
  final District district;

  int get layoutId => district.index * 6 + 6;
}
