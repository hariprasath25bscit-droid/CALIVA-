import 'package:caliva/models/calendar_event.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Local reminder notifications for planned cultural activities.
///
/// - Schedules with the device's local timezone (IANA) so reminders fire at
///   the user-selected local date/time.
/// - Uses a deterministic notification id per event to prevent duplicates when
///   rescheduling or when the app restarts.
/// - No-ops gracefully when notifications are unavailable/denied.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const androidChannelId = 'caliva_reminders';
  static const androidChannelName = 'Cultural reminders';
  static const androidChannelDescription =
      'Reminders for planned cultural activities and milestones.';

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;

  bool get isInitialized => _initialized;

  /// Stable 31-bit positive id for an event (prevents duplicates).
  static int notificationIdFor(String eventId) => eventId.hashCode & 0x7fffffff;

  Future<void> init() async {
    if (_initialized) return;
    try {
      tz_data.initializeTimeZones();
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Fall back to UTC if timezone name is unavailable.
      try {
        tz_data.initializeTimeZones();
        tz.setLocalLocation(tz.UTC);
      } catch (_) {}
    }

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);
    try {
      await _plugin.initialize(settings: settings);
      _initialized = true;
    } catch (e) {
      debugPrint('Notification init skipped: $e');
      _initialized = false;
    }
  }

  /// Requests notification permission where required (Android 13+). Returns
  /// true when permission is granted or not required.
  Future<bool> requestPermission() async {
    try {
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      final granted = await android?.requestNotificationsPermission();
      return granted ?? true;
    } catch (e) {
      debugPrint('Notification permission request failed: $e');
      return false;
    }
  }

  /// Schedules (or replaces) the reminder for [event]. Does nothing when the
  /// event has no reminder, is completed, or the reminder time is in the past.
  Future<void> scheduleForEvent(
    CalendarEvent event, {
    required String title,
    required String body,
  }) async {
    if (!_initialized) return;
    final id = notificationIdFor(event.id);
    // Always cancel first so edits/reschedules never create duplicates.
    await cancelForEvent(event.id);
    if (event.completed || event.reminderAt == null) return;

    final now = tz.TZDateTime.now(tz.local);
    final when = tz.TZDateTime.from(event.reminderAt!, tz.local);
    if (!when.isAfter(now)) return;

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        androidChannelId,
        androidChannelName,
        channelDescription: androidChannelDescription,
        importance: Importance.high,
        priority: Priority.high,
      ),
    );
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: when,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      );
    } on PlatformException catch (e) {
      debugPrint('Notification schedule failed for ${event.id}: $e');
    } catch (e) {
      debugPrint('Notification schedule failed for ${event.id}: $e');
    }
  }

  Future<void> cancelForEvent(String eventId) async {
    if (!_initialized) return;
    try {
      await _plugin.cancel(id: notificationIdFor(eventId));
    } catch (_) {
      // ignore
    }
  }

  /// Re-syncs all reminders (e.g. on startup or timezone/device change).
  Future<void> rescheduleAll(
    List<CalendarEvent> events, {
    required String Function(CalendarEvent) titleFor,
    required String Function(CalendarEvent) bodyFor,
  }) async {
    if (!_initialized) return;
    for (final event in events) {
      await scheduleForEvent(
        event,
        title: titleFor(event),
        body: bodyFor(event),
      );
    }
  }
}
