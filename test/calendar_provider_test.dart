import 'dart:convert';

import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart'
    show CalendarRepositoryImpl;
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEvent _event(String id, DateTime date, {bool completed = false}) =>
    CalendarEvent(
      id: id,
      title: 'Event $id',
      description: '',
      date: date,
      completed: completed,
      createdAt: DateTime(2026, 12, 1),
    );

void main() {
  test('provider persists add, toggle and delete through repository', () async {
    final storage = InMemoryStorage();
    final provider = CalendarProvider(CalendarRepositoryImpl(storage));
    await provider.load();
    expect(provider.events, isEmpty);

    final today = DateTime.now();
    await provider.addEvent(_event('a', today));
    await provider.addEvent(_event('b', today.add(const Duration(days: 2))));

    expect(provider.events.length, 2);
    expect(provider.upcoming.length, 2);

    // A fresh repository over the same storage sees persisted data.
    final reloaded = CalendarProvider(CalendarRepositoryImpl(storage));
    await reloaded.load();
    expect(reloaded.events.length, 2);

    final first = reloaded.events.first;
    await reloaded.toggleCompleted(first);
    expect(reloaded.events.first.completed, isTrue);
    expect(reloaded.completedCount, 1);

    await reloaded.deleteEvent(first.id);
    expect(reloaded.events.length, 1);
  });

  test('category filter narrows filteredEvents', () async {
    final provider = CalendarProvider(
      CalendarRepositoryImpl(InMemoryStorage()),
    );
    await provider.load();
    await provider.addEvent(
      _event('f', DateTime.now()).copyWith(category: EventCategory.festival),
    );
    await provider.addEvent(_event('t', DateTime.now()));

    provider.setCategoryFilter(EventCategory.festival);
    expect(provider.filteredEvents.length, 1);
    expect(provider.filteredEvents.single.category, EventCategory.festival);

    provider.setCategoryFilter('All');
    expect(provider.filteredEvents.length, 2);
  });

  test('edit, completion and deletion persist across restart', () async {
    final storage = InMemoryStorage();
    final provider = CalendarProvider(CalendarRepositoryImpl(storage));
    await provider.load();

    final created = _event(
      'x',
      DateTime.now(),
    ).copyWith(title: 'Original title', description: 'Original notes');
    await provider.addEvent(created);

    // Edit title/description/date, then complete it.
    final edited = created.copyWith(
      title: 'Updated title',
      description: 'Updated notes',
      date: DateTime.now().add(const Duration(days: 3)),
      category: EventCategory.milestone,
    );
    await provider.updateEvent(edited);
    await provider.toggleCompleted(edited);

    // Pending filter excludes the completed item; Completed includes it.
    provider.setCategoryFilter('Pending');
    expect(provider.filteredEvents, isEmpty);
    expect(provider.pendingCount, 0);
    expect(provider.completedCount, 1);
    provider.setCategoryFilter('Completed');
    expect(provider.filteredEvents.single.title, 'Updated title');

    // Restart: a fresh provider over the same storage sees the edit.
    final restarted = CalendarProvider(CalendarRepositoryImpl(storage));
    await restarted.load();
    final restored = restarted.events.single;
    expect(restored.title, 'Updated title');
    expect(restored.description, 'Updated notes');
    expect(restored.category, EventCategory.milestone);
    expect(restored.completed, isTrue);

    // Delete persists too.
    await restarted.deleteEvent(restored.id);
    final restartedAgain = CalendarProvider(CalendarRepositoryImpl(storage));
    await restartedAgain.load();
    expect(restartedAgain.events, isEmpty);
  });

  test(
    'upcomingThisWeek counts a seven-day window without counting overdue',
    () async {
      final provider = CalendarProvider(
        CalendarRepositoryImpl(InMemoryStorage()),
      );
      await provider.load();
      final now = DateTime.now();
      final today = DateTime(now.year, now.month, now.day);
      await provider.addEvent(_event('today', today));
      await provider.addEvent(
        _event('day6', today.add(const Duration(days: 6))),
      );
      await provider.addEvent(
        _event('day7', today.add(const Duration(days: 7))),
      );
      await provider.addEvent(_event('done', today, completed: true));
      await provider.addEvent(
        _event('yesterday', today.subtract(const Duration(days: 1))),
      );
      expect(provider.upcomingThisWeek, 2);
    },
  );

  test('one malformed stored event does not discard valid events', () async {
    final storage = InMemoryStorage();
    final valid = _event('valid', DateTime(2026, 12, 26)).toJson();
    await storage.write(
      CalendarRepositoryImpl.storageKey,
      jsonEncode([
        {'id': 'broken'},
        valid,
      ]),
    );
    final provider = CalendarProvider(CalendarRepositoryImpl(storage));
    await provider.load();
    expect(provider.events.map((e) => e.id), ['valid']);
  });

  test('legacy event date with a time component normalises to date-only', () {
    final event = CalendarEvent.fromJson({
      'id': 'legacy',
      'title': 'Legacy event',
      'description': '',
      'date': '2026-12-26T18:45:00.000',
      'createdAt': '2026-12-01T10:00:00.000',
    });
    expect(event.date, DateTime(2026, 12, 26));
  });
}
