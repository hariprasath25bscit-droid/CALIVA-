import 'package:caliva/app.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:material_ui/material_ui.dart';

/// CALIVA entry point (Android app).
/// Wires dependencies once, loads persisted state, then runs the app.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final storage = await SharedPreferencesStorage.create();
  final calendarProvider = CalendarProvider(CalendarRepositoryImpl(storage));
  final themeProvider = ThemeProvider(storage);

  await themeProvider.load();
  await calendarProvider.load();

  // Seed friendly samples only on the very first launch.
  const seededKey = 'caliva.seededV1';
  if (await storage.read(seededKey) == null) {
    await calendarProvider.seedSamplesIfEmpty();
    await storage.write(seededKey, 'true');
  }

  runApp(
    CALIVAApp(calendarProvider: calendarProvider, themeProvider: themeProvider),
  );
}
