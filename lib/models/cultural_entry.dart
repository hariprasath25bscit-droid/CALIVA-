/// One entry in CALIVA's built-in cultural calendar guide.
/// Pure Dart so guide data can be tested without Flutter.
class CulturalEntry {
  const CulturalEntry({
    required this.id,
    required this.name,
    required this.region,
    required this.description,
    required this.significance,
    required this.typicalMonth,
    this.typicalDay,
    required this.observedBy,
  });

  final String id;
  final String name;
  final String region;

  /// What happens / how it is celebrated.
  final String description;

  /// Why it matters culturally.
  final String significance;

  /// Usual month (1-12); many lunar festivals shift slightly each year.
  final int typicalMonth;

  /// Usual day-of-month when fixed, otherwise null.
  final int? typicalDay;

  final String observedBy;

  /// Next plausible date of this entry on/after [from]
  /// (same month/day this year, or next year if already passed).
  DateTime nextOccurrence({DateTime? from}) {
    final now = from ?? DateTime.now();
    // Clamp the day to the month's actual length (e.g. day 29 in a
    // non-leap February becomes Feb 28 instead of rolling into March).
    int clampedDay(int year) {
      final lastDay = DateTime(year, typicalMonth + 1, 0).day;
      return (typicalDay ?? 1).clamp(1, lastDay);
    }

    var candidate = DateTime(now.year, typicalMonth, clampedDay(now.year));
    final today = DateTime(now.year, now.month, now.day);
    if (candidate.isBefore(today)) {
      candidate = DateTime(
        now.year + 1,
        typicalMonth,
        clampedDay(now.year + 1),
      );
    }
    return candidate;
  }
}
