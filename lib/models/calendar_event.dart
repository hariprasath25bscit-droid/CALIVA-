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
    this.completed = false,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String description;

  /// Date-only value (time components ignored).
  final DateTime date;
  final String category;
  final bool completed;
  final DateTime createdAt;

  CalendarEvent copyWith({
    String? title,
    String? description,
    DateTime? date,
    String? category,
    bool? completed,
  }) {
    return CalendarEvent(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      date: date ?? this.date,
      category: category ?? this.category,
      completed: completed ?? this.completed,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'description': description,
    'date': DateTime(date.year, date.month, date.day).toIso8601String(),
    'category': category,
    'completed': completed,
    'createdAt': createdAt.toIso8601String(),
  };

  factory CalendarEvent.fromJson(Map<String, dynamic> json) {
    return CalendarEvent(
      id: json['id'] as String,
      title: json['title'] as String? ?? '',
      description: json['description'] as String? ?? '',
      date: DateTime.parse(json['date'] as String),
      category: json['category'] as String? ?? EventCategory.task,
      completed: json['completed'] as bool? ?? false,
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
      other.completed == completed &&
      other.createdAt == createdAt;

  @override
  int get hashCode =>
      Object.hash(id, title, description, date, category, completed, createdAt);

  @override
  String toString() =>
      'CalendarEvent($id, $title, $date, $category, done=$completed)';
}
