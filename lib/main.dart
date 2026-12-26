import 'package:caliva/app.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/services/notification_service.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';

/// CALIVA entry point (Android app).
/// Wires dependencies once, loads persisted state, then runs the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorage.create();
  final notifications = NotificationService();
  await notifications.init();
  await notifications.requestPermission();

  final calendarProvider = CalendarProvider(
    CalendarRepositoryImpl(storage),
    notifications: notifications,
  );
  final themeProvider = ThemeProvider(storage);
  final bookmarkProvider = BookmarkProvider(BookmarkRepositoryImpl(storage));
  final localeProvider = LocaleProvider(storage);
  final culturalRepository = CulturalRepository(null, null, storage);

  await themeProvider.load();
  await localeProvider.load();
  // Apply localized reminder strings before loading/syncing reminders.
  _applyReminderLocale(calendarProvider, localeProvider.locale.languageCode);
  localeProvider.onLocaleChanged = (locale) async {
    _applyReminderLocale(calendarProvider, locale.languageCode);
    // Reschedule so delivered notification text matches selected language.
    await calendarProvider.updateReminderLanguage(
      titlePrefix: calendarProvider.reminderTitlePrefix,
      bodyFallback: calendarProvider.reminderBodyFallback,
    );
  };

  await calendarProvider.load(); // also reschedules reminders
  await bookmarkProvider.load(); // restored bookmarks survive restarts
  await culturalRepository.load(); // restore user-managed catalog edits

  // Seed friendly samples only on the very first launch.
  const seededKey = 'caliva.seededV1';
  if (await storage.read(seededKey) == null) {
    await calendarProvider.seedSamplesIfEmpty();
    await storage.write(seededKey, 'true');
  }

  runApp(
    CALIVAApp(
      calendarProvider: calendarProvider,
      themeProvider: themeProvider,
      bookmarkProvider: bookmarkProvider,
      localeProvider: localeProvider,
      culturalRepository: culturalRepository,
    ),
  );
}

void _applyReminderLocale(CalendarProvider calendar, String code) {
  if (code == 'ta') {
    calendar.reminderTitlePrefix = 'நினைவூட்டல்';
    calendar.reminderBodyFallback =
        'உங்களுக்கு திட்டமிட்ட கலாச்சார செயல்பாடு உள்ளது.';
  } else {
    calendar.reminderTitlePrefix = 'Reminder';
    calendar.reminderBodyFallback = 'You have a planned cultural activity.';
  }
}
