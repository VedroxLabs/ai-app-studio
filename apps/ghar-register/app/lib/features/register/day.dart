/// A calendar day with no time and no time zone. Arithmetic goes through UTC
/// so daylight-saving changes can never skip or repeat a day.
class Day implements Comparable<Day> {
  const Day(this.year, this.month, this.day);

  factory Day.fromDateTime(DateTime t) => Day(t.year, t.month, t.day);

  /// Inverse of [key].
  factory Day.fromKey(int key) =>
      Day(key ~/ 10000, (key ~/ 100) % 100, key % 100);

  final int year;
  final int month;
  final int day;

  DateTime get _utc => DateTime.utc(year, month, day);

  /// yyyymmdd, used as the storage key.
  int get key => year * 10000 + month * 100 + day;

  /// 1 = Monday ... 7 = Sunday.
  int get weekday => _utc.weekday;

  Day add(int days) => Day.fromDateTime(_utc.add(Duration(days: days)));

  /// Whole days from this day to [other] (positive if [other] is later).
  int daysUntil(Day other) => other._utc.difference(_utc).inDays;

  bool isBefore(Day other) => key < other.key;
  bool isAfter(Day other) => key > other.key;

  Day get firstOfMonth => Day(year, month, 1);

  static int daysInMonth(int year, int month) =>
      DateTime.utc(year, month + 1, 0).day;

  /// Every day of the month, in order.
  static List<Day> monthDays(int year, int month) => [
    for (var d = 1; d <= daysInMonth(year, month); d++) Day(year, month, d),
  ];

  @override
  int compareTo(Day other) => key.compareTo(other.key);

  @override
  bool operator ==(Object other) => other is Day && other.key == key;

  @override
  int get hashCode => key;

  @override
  String toString() =>
      '$year-${month.toString().padLeft(2, '0')}-${day.toString().padLeft(2, '0')}';
}

/// A calendar month.
class Month implements Comparable<Month> {
  const Month(this.year, this.month);

  factory Month.of(Day d) => Month(d.year, d.month);

  final int year;
  final int month;

  int get key => year * 100 + month;

  int get length => Day.daysInMonth(year, month);

  Day get first => Day(year, month, 1);
  Day get last => Day(year, month, length);

  Month get previous =>
      month == 1 ? Month(year - 1, 12) : Month(year, month - 1);
  Month get next => month == 12 ? Month(year + 1, 1) : Month(year, month + 1);

  bool contains(Day d) => d.year == year && d.month == month;

  @override
  int compareTo(Month other) => key.compareTo(other.key);

  @override
  bool operator ==(Object other) => other is Month && other.key == key;

  @override
  int get hashCode => key;

  @override
  String toString() => '$year-$month';
}
