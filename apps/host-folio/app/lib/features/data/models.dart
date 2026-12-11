/// Host Folio data model. Guest fields are limited to compliance-prebuild
/// HF-3: name, likes, avoids, private notes and links to dinners. Never add
/// contact, photo, birthday or health fields here.
library;

/// A date with no time of day, stored as `yyyy-mm-dd`.
class Day implements Comparable<Day> {
  const Day(this.year, this.month, this.day);

  factory Day.fromDateTime(DateTime d) => Day(d.year, d.month, d.day);

  factory Day.parse(String s) {
    final parts = s.split('-').map(int.parse).toList();
    return Day(parts[0], parts[1], parts[2]);
  }

  final int year;
  final int month;
  final int day;

  DateTime toDateTime() => DateTime(year, month, day);

  String get iso =>
      '${year.toString().padLeft(4, '0')}-${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  @override
  int compareTo(Day other) => iso.compareTo(other.iso);

  bool isBefore(Day other) => compareTo(other) < 0;

  @override
  bool operator ==(Object other) => other is Day && other.iso == iso;

  @override
  int get hashCode => iso.hashCode;

  @override
  String toString() => iso;
}

class Guest {
  const Guest({
    required this.id,
    required this.name,
    this.likes = '',
    this.avoids = const [],
    this.notes = '',
    this.sample = false,
  });

  final String id;

  /// Name or nickname.
  final String name;

  /// Free text.
  final String likes;

  /// Short free phrases, e.g. "not fond of coriander".
  final List<String> avoids;

  /// The host's private notes (incl. "hosted us on ..." lines).
  final String notes;

  /// Part of the removable sample table.
  final bool sample;

  /// First word of the name, used in guard notes ("Priya had this ...").
  String get shortName {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return trimmed;
    return trimmed.split(RegExp(r'\s+')).first;
  }

  Guest copyWith({
    String? name,
    String? likes,
    List<String>? avoids,
    String? notes,
  }) => Guest(
    id: id,
    name: name ?? this.name,
    likes: likes ?? this.likes,
    avoids: avoids ?? this.avoids,
    notes: notes ?? this.notes,
    sample: sample,
  );
}

/// A dish in the host's dish book. [key] is the normalised name.
class Dish {
  const Dish({
    required this.key,
    required this.name,
    this.notes = '',
    this.sample = false,
  });

  final String key;
  final String name;
  final String notes;
  final bool sample;

  Dish copyWith({String? name, String? notes}) => Dish(
    key: key,
    name: name ?? this.name,
    notes: notes ?? this.notes,
    sample: sample,
  );
}

class Course {
  const Course({required this.name, this.dishKeys = const []});

  final String name;

  /// Dish book keys, in menu order.
  final List<String> dishKeys;

  Course copyWith({String? name, List<String>? dishKeys}) =>
      Course(name: name ?? this.name, dishKeys: dishKeys ?? this.dishKeys);
}

enum TableShape {
  round(2, 14),
  long(4, 20);

  const TableShape(this.minSeats, this.maxSeats);

  final int minSeats;
  final int maxSeats;
}

class Dinner {
  const Dinner({
    required this.id,
    required this.date,
    this.occasion = '',
    this.guestIds = const [],
    this.courses = const [],
    this.shape = TableShape.round,
    this.seatCount = 6,
    this.seats = const {},
    this.keptAnyway = const {},
    this.thanksNote = '',
    this.sample = false,
  });

  final String id;
  final Day date;
  final String occasion;
  final List<String> guestIds;
  final List<Course> courses;
  final TableShape shape;
  final int seatCount;

  /// Seat index → guest id.
  final Map<int, String> seats;

  /// Guard note keys the host dismissed with "Keep anyway" for this dinner.
  final Set<String> keptAnyway;

  /// Message printed on thank-you cards.
  final String thanksNote;
  final bool sample;

  Iterable<String> get dishKeys => courses.expand((c) => c.dishKeys);

  Dinner copyWith({
    Day? date,
    String? occasion,
    List<String>? guestIds,
    List<Course>? courses,
    TableShape? shape,
    int? seatCount,
    Map<int, String>? seats,
    Set<String>? keptAnyway,
    String? thanksNote,
  }) => Dinner(
    id: id,
    date: date ?? this.date,
    occasion: occasion ?? this.occasion,
    guestIds: guestIds ?? this.guestIds,
    courses: courses ?? this.courses,
    shape: shape ?? this.shape,
    seatCount: seatCount ?? this.seatCount,
    seats: seats ?? this.seats,
    keptAnyway: keptAnyway ?? this.keptAnyway,
    thanksNote: thanksNote ?? this.thanksNote,
    sample: sample,
  );
}

/// Everything the app knows, in memory. Small enough to hold whole.
class Folio {
  Folio({
    Map<String, Guest>? guests,
    Map<String, Dish>? dishes,
    Map<String, Dinner>? dinners,
  }) : guests = guests ?? {},
       dishes = dishes ?? {},
       dinners = dinners ?? {};

  final Map<String, Guest> guests;
  final Map<String, Dish> dishes;
  final Map<String, Dinner> dinners;

  bool get hasSample =>
      guests.values.any((g) => g.sample) ||
      dinners.values.any((d) => d.sample) ||
      dishes.values.any((d) => d.sample);
}

/// Normalises a dish name for the dish book: case-insensitive, trimmed,
/// inner whitespace collapsed.
String dishKey(String name) =>
    name.trim().toLowerCase().replaceAll(RegExp(r'\s+'), ' ');

/// Collapses whitespace for display while keeping the host's casing.
String tidyName(String name) => name.trim().replaceAll(RegExp(r'\s+'), ' ');
