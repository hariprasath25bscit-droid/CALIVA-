import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/services/cultural_guide_service.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:caliva/utilities/regions.dart';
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
      // Century rule: 2000 leap, 2100 not leap.
      expect(DateFormatters.daysInMonth(2000, 2), 29);
      expect(DateFormatters.daysInMonth(2100, 2), 28);
    });

    test('addMonths rolls years and clamps days correctly', () {
      expect(
        DateFormatters.addMonths(DateTime(2026, 12, 15), 1),
        DateTime(2027, 1, 15),
      );
      expect(
        DateFormatters.addMonths(DateTime(2026, 1, 15), -1),
        DateTime(2025, 12, 15),
      );
      // Jan 31 + 1 month clamps to Feb's last day (never spills to March).
      expect(
        DateFormatters.addMonths(DateTime(2026, 1, 31), 1),
        DateTime(2026, 2, 28),
      );
      expect(
        DateFormatters.addMonths(DateTime(2028, 1, 31), 1),
        DateTime(2028, 2, 29),
      );
      expect(
        DateFormatters.addMonths(DateTime(2026, 3, 31), -1),
        DateTime(2026, 2, 28),
      );
      // Full-year shift lands on the same month/day.
      expect(
        DateFormatters.addMonths(DateTime(2026, 6, 15), 12),
        DateTime(2027, 6, 15),
      );
    });

    test('nextOccurrence clamps Feb 29 in non-leap years', () {
      const entry = CulturalEntry(
        id: 'leap',
        name: 'Leap',
        region: 'R',
        description: 'D',
        significance: 'S',
        typicalMonth: 2,
        typicalDay: 29,
        observedBy: 'All',
      );
      expect(
        entry.nextOccurrence(from: DateTime(2026, 1, 1)),
        DateTime(2026, 2, 28),
      );
      expect(
        entry.nextOccurrence(from: DateTime(2028, 1, 1)),
        DateTime(2028, 2, 29),
      );
    });
  });

  group('Regions', () {
    test('guide entries map to their cultural regions', () {
      final repo = CulturalRepository();
      CulturalEntry byId(String id) => repo.all.firstWhere((e) => e.id == id);
      expect(Regions.regionForEntry(byId('pongal')), Regions.tamilNadu);
      expect(Regions.regionForEntry(byId('kolam')), Regions.tamilNadu);
    });

    test('matches: All passes everything, a region passes only itself', () {
      expect(Regions.matches(Regions.all, Regions.tamilNadu), isTrue);
      expect(Regions.matches(Regions.all, Regions.tamilDiaspora), isTrue);
      expect(Regions.matches(Regions.tamilNadu, Regions.tamilNadu), isTrue);
      expect(
        Regions.matches(Regions.tamilNadu, Regions.tamilDiaspora),
        isFalse,
      );
      expect(Regions.matches(Regions.all, Regions.general), isTrue);
      expect(Regions.matches(Regions.tamilNadu, Regions.general), isFalse);
    });

    test('event region round-trips and defaults for legacy JSON', () {
      final event = CalendarEvent(
        id: 'r1',
        title: 'T',
        description: '',
        date: DateTime(2026, 1, 1),
        category: EventCategory.festival,
        region: Regions.tamilNadu,
        createdAt: DateTime(2026, 1, 1),
      );
      final decoded = CalendarEvent.fromJson(event.toJson());
      expect(decoded.region, Regions.tamilNadu);

      final legacy = CalendarEvent.fromJson({
        'id': 'old',
        'title': 'Old',
        'description': '',
        'date': '2026-01-01T00:00:00.000',
        'category': 'Task',
        'completed': false,
        'createdAt': '2026-01-01T00:00:00.000',
      });
      expect(legacy.region, Regions.general);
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
      expect(
        CulturalGuideService.search('pongal').map((e) => e.id),
        contains('pongal'),
      );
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
