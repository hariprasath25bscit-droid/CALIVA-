import 'package:caliva/models/calendar_event.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('CalendarEvent reminder round-trips through JSON', () {
    final event = CalendarEvent(
      id: '1',
      title: 'Pongal prep',
      description: 'Buy ingredients',
      date: DateTime(2026, 1, 14),
      reminderAt: DateTime(2026, 1, 13, 9, 0),
      createdAt: DateTime(2026, 1, 1),
    );
    final json = event.toJson();
    final restored = CalendarEvent.fromJson(json);
    expect(restored.reminderAt, event.reminderAt);
  });
}
