/// Categories a dated plan item can belong to.
abstract final class EventCategory {
  static const String task = 'Task';
  static const String milestone = 'Milestone';
  static const String festival = 'Festival';
  static const String community = 'Community';
  static const String personal = 'Personal';

  static const List<String> all = [
    task,
    milestone,
    festival,
    community,
    personal,
  ];
}

/// A dated task / milestone in the user's cultural calendar plan.
/// Pure Dart (no Flutter imports) so it is unit-testable without a widget tree.
class CalendarEvent {
  const CalendarEvent({
    required this.id,
    required this.title,
    required this.description,
    required this.date,
    this.category = EventCategory.task,
    this.region = 'General',
    this.completed = false,
    this.reminderAt,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;

  /// Date-only value (time components ignored).
  final DateTime date;
  final String category;

  /// Cultural region tag (see `Regions` in utilities/regions.dart).
  /// 'General' for personal items not tied to a region; older saved
  /// events without this field also load as 'General'.
  final String region;
  final bool completed;

  /// Optional local date/time for a reminder notification. Null means no
  /// reminder. Persisted as ISO8601; older saved events load as null.
  final DateTime? reminderAt;
  final DateTime createdAt;

  bool get hasReminder => reminderAt != null;

  CalendarEvent copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? category,
    String? region,
    bool? completed,
    Object? reminderAt = _unset,
  }) {
    return CalendarEvent(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      category: category ?? this.category,
      region: region ?? this.region,
      completed: completed ?? this.completed,
      reminderAt: identical(reminderAt, _unset)
          ? this.reminderAt
          : reminderAt as DateTime?,
      createdAt: createdAt,
    );
  }

  static const Object _unset = Object();

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'date': DateTime(date.year, date.month, date.day).toIso8601String(),
    'category': category,
    'region': region,
    'completed': completed,
    'reminderAt': reminderAt?.toIso8601String(),
    'createdAt': createdAt.toIso8601String(),
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    final reminderRaw = json['reminderAt'] as String?;
    final parsedDate = DateTime.parse(json['date'] as String);
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      // Normalise to a date-only local value so legacy records that carried a
      // time component still land on the right calendar day and sort evenly.
      date: DateTime(parsedDate.year, parsedDate.month, parsedDate.day),
      category: json['category'] as String? ?? EventCategory.task,
      region: json['region'] as String? ?? 'General',
      completed: json['completed'] as bool? ?? false,
      reminderAt: reminderRaw == null ? null : DateTime.tryParse(reminderRaw),
      createdAt:
          DateTime.tryParse(json['createdAt'] as String? ?? '') ??
          DateTime.now(),
    );
  }

  @override
  bool operator ==(Object other) =>
      other is CalendarEvent &&
      other.id == id &&
      other.title == title &&
      other.description == description &&
      other.date == date &&
      other.category == category &&
      other.region == region &&
      other.completed == completed &&
      other.reminderAt == reminderAt &&
      other.createdAt == createdAt;

  @override
  int get hashCode => Object.hash(
    id,
    title,
    description,
    date,
    category,
    region,
    completed,
    reminderAt,
    createdAt,
  );

  @override
  String toString() =>
      'CalendarEvent($id, $title, $date, $category, done=$completed, reminder=$reminderAt)';
}
