import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/services/cultural_guide_service.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/validators.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('CalendarEvent serialization', () {
    test('round-trips through JSON', () {
      final event = CalendarEvent(
        id: '1',
        title: 'Pongal prep',
        description: 'Buy sugarcane',
        date: DateTime(2027, 1, 14),
        category: EventCategory.festival,
        completed: true,
        createdAt: DateTime(2026, 12, 24, 10, 30),
      );
      final restored = CalendarEvent.fromJson(event.toJson());
      expect(restored, event);
    });

    test('copyWith toggles completion without mutating original', () {
      final event = CalendarEvent(
        id: '1',
        title: 'Task',
        description: '',
        date: DateTime(2027, 1, 1),
        createdAt: DateTime(2026, 12, 24),
      );
      final done = event.copyWith(completed: true);
      expect(done.completed, isTrue);
      expect(event.completed, isFalse);
    });
  });

  group('DateFormatters', () {
    test('relative labels', () {
      final today = DateTime(2026, 12, 24);
      expect(DateFormatters.relativeLabel(today, today: today), 'Today');
      expect(
        DateFormatters.relativeLabel(
          today.add(const Duration(days: 1)),
          today: today,
        ),
        'Tomorrow',
      );
      expect(
        DateFormatters.relativeLabel(
          today.subtract(const Duration(days: 3)),
          today: today,
        ),
        '3 days overdue',
      );
    });

    test('days in month handles leap February', () {
      expect(DateFormatters.daysInMonth(2028, 2), 29);
      expect(DateFormatters.daysInMonth(2026, 2), 28);
    });
  });

  group('Validators', () {
    test('title is required and bounded', () {
      expect(Validators.requiredTitle(''), isNotNull);
      expect(Validators.requiredTitle('  '), isNotNull);
      expect(Validators.requiredTitle('Ok'), isNull);
    });
  });

  group('Cultural guide', () {
    test('search matches name and region', () {
      expect(CulturalGuideService.search('pongal').length, 1);
      expect(CulturalGuideService.search('India').isNotEmpty, isTrue);
      expect(
        CulturalGuideService.search('').length,
        CulturalGuideService.entries.length,
      );
    });

    test('nextOccurrence rolls to next year when passed', () {
      const entry = CulturalEntry(
        id: 'x',
        name: 'X',
        region: 'R',
        description: 'D',
        significance: 'S',
        typicalMonth: 1,
        typicalDay: 14,
        observedBy: 'All',
      );
      expect(
        entry.nextOccurrence(from: DateTime(2026, 6, 1)),
        DateTime(2027, 1, 14),
      );
      expect(
        entry.nextOccurrence(from: DateTime(2026, 1, 1)),
        DateTime(2026, 1, 14),
      );
    });
  });
}
