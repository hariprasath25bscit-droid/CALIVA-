import 'package:caliva/models/calendar_event.dart';

/// Contract the UI depends on. Persistence details live in the implementation,
/// so storage can be swapped (file, database, sync) without touching screens.
abstract class CalendarRepository {
  Future<List<CalendarEvent>> getAll();
  Future<void> add(CalendarEvent event);
  Future<void> update(CalendarEvent event);
  Future<void> delete(String id);
}
