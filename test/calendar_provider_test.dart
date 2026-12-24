import 'package:caliva/models/calendar_event.dart';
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
}
