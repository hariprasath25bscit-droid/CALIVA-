import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/repositories/calendar_repository.dart';
import 'package:caliva/services/notification_service.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:flutter/foundation.dart';

/// App state for the user's calendar plan.
/// A plain [ChangeNotifier] (no third-party state package) so the app stays
/// dependency-light; screens listen via [ListenableBuilder].
class CalendarProvider extends ChangeNotifier {
  CalendarProvider(this._repository, {this.notifications});

  final CalendarRepository _repository;
  final NotificationService? notifications;

  /// Localized strings used when scheduling reminder notifications.
  /// Set by the app when locale changes so reminders use the active language.
  String reminderTitlePrefix = 'Reminder';
  String reminderBodyFallback = 'You have a planned cultural activity.';

  List<CalendarEvent> _events = [];
  bool _isLoading = true;
  String _categoryFilter = 'All';

  List<CalendarEvent> get events => List.unmodifiable(_events);
  bool get isLoading => _isLoading;
  String get categoryFilter => _categoryFilter;

  Future<void> load() async {
    _isLoading = true;
    notifyListeners();
    _events = await _repository.getAll();
    _isLoading = false;
    notifyListeners();
    await _syncReminders();
  }

  Future<void> _syncReminders() async {
    final n = notifications;
    if (n == null) return;
    await n.rescheduleAll(
      _events,
      titleFor: (e) => '$reminderTitlePrefix: ${e.title}',
      bodyFor: (e) =>
          e.description.trim().isEmpty ? reminderBodyFallback : e.description,
    );
  }

  Future<void> _syncReminderFor(CalendarEvent event) async {
    final n = notifications;
    if (n == null) return;
    await n.scheduleForEvent(
      event,
      title: '$reminderTitlePrefix: ${event.title}',
      body: event.description.trim().isEmpty
          ? reminderBodyFallback
          : event.description,
    );
  }

  /// Call when the app language changes so future/active reminders use the
  /// selected locale.
  Future<void> updateReminderLanguage({
    required String titlePrefix,
    required String bodyFallback,
  }) async {
    reminderTitlePrefix = titlePrefix;
    reminderBodyFallback = bodyFallback;
    await _syncReminders();
  }

  void setCategoryFilter(String filter) {
    _categoryFilter = filter;
    notifyListeners();
  }

  /// Events matching the active category filter ('All' = everything),
  /// sorted by date.
  List<CalendarEvent> get filteredEvents {
    if (_categoryFilter == 'All') return events;
    if (_categoryFilter == 'Completed') {
      return _events.where((e) => e.completed).toList();
    }
    if (_categoryFilter == 'Pending') {
      return _events.where((e) => !e.completed).toList();
    }
    if (_categoryFilter == 'Upcoming') {
      final today = DateFormatters.dateOnly(DateTime.now());
      return _events
          .where(
            (e) =>
                !e.completed &&
                !DateFormatters.dateOnly(e.date).isBefore(today),
          )
          .toList();
    }
    return _events.where((e) => e.category == _categoryFilter).toList();
  }

  List<CalendarEvent> eventsOn(DateTime day) =>
      _events.where((e) => DateFormatters.isSameDay(e.date, day)).toList();

  List<CalendarEvent> get upcoming {
    final today = DateFormatters.dateOnly(DateTime.now());
    return _events
        .where(
          (e) =>
              !e.completed && !DateFormatters.dateOnly(e.date).isBefore(today),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<CalendarEvent> get overdue {
    final today = DateFormatters.dateOnly(DateTime.now());
    return _events
        .where(
          (e) =>
              !e.completed && DateFormatters.dateOnly(e.date).isBefore(today),
        )
        .toList()
      ..sort((a, b) => a.date.compareTo(b.date));
  }

  List<CalendarEvent> get todays {
    final now = DateTime.now();
    return _events.where((e) => DateFormatters.isSameDay(e.date, now)).toList();
  }

  int get completedCount => _events.where((e) => e.completed).length;

  /// Tasks/milestones not yet completed (including overdue ones).
  int get pendingCount => _events.where((e) => !e.completed).length;

  int get upcomingThisWeek {
    final today = DateFormatters.dateOnly(DateTime.now());
    // Seven-day window: today through today + 6 (today + 7 starts next week).
    final end = today.add(const Duration(days: 7));
    return _events.where((e) {
      final d = DateFormatters.dateOnly(e.date);
      return !e.completed && !d.isBefore(today) && d.isBefore(end);
    }).length;
  }

  /// Requests notification permission for reminders via the app's shared
  /// [NotificationService]; returns true when reminders can be scheduled.
  Future<bool> requestReminderPermission() async {
    final n = notifications;
    if (n == null) return true;
    return n.requestPermission();
  }

  Future<void> addEvent(CalendarEvent event) async {
    await _repository.add(event);
    _events = await _repository.getAll();
    notifyListeners();
    await _syncReminderFor(event);
  }

  Future<void> updateEvent(CalendarEvent event) async {
    await _repository.update(event);
    _events = await _repository.getAll();
    notifyListeners();
    await _syncReminderFor(event);
  }

  Future<CalendarEvent> toggleCompleted(CalendarEvent event) async {
    final updated = event.copyWith(completed: !event.completed);
    await updateEvent(updated);
    return updated;
  }

  Future<void> deleteEvent(String id) async {
    await notifications?.cancelForEvent(id);
    await _repository.delete(id);
    _events = await _repository.getAll();
    notifyListeners();
  }

  Future<void> clearCompleted() async {
    for (final e in _events.where((e) => e.completed).toList()) {
      await notifications?.cancelForEvent(e.id);
      await _repository.delete(e.id);
    }
    _events = await _repository.getAll();
    notifyListeners();
  }

  /// Adds friendly sample items on very first launch so the plan is not empty.
  /// Guarded by the caller (a persisted flag) so user deletions are respected.
  Future<void> seedSamplesIfEmpty() async {
    if (_events.isNotEmpty) return;
    final now = DateTime.now();
    final today = DateFormatters.dateOnly(now);
    final samples = [
      CalendarEvent(
        id: 'seed-visit',
        title: 'Visit the cultural heritage exhibition',
        description: 'Explore the textiles and crafts gallery with family.',
        date: today.add(const Duration(days: 2)),
        category: EventCategory.community,
        createdAt: now,
      ),
      CalendarEvent(
        id: 'seed-pongal-prep',
        title: 'Prepare traditional pongal dish',
        description:
            'Buy jaggery, rice and sugarcane for the harvest festival.',
        date: today.add(const Duration(days: 5)),
        category: EventCategory.festival,
        createdAt: now,
      ),
      CalendarEvent(
        id: 'seed-language',
        title: 'Learn 10 greetings in Tamil',
        description: 'Milestone: practise with a friend for 15 minutes.',
        date: today,
        category: EventCategory.milestone,
        createdAt: now,
      ),
    ];
    for (final s in samples) {
      await _repository.add(s);
    }
    _events = await _repository.getAll();
    notifyListeners();
  }
}
