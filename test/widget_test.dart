import 'package:caliva/app.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('CALIVA shell shows Home with bottom navigation', (tester) async {
    final storage = InMemoryStorage();
    final calendar = CalendarProvider(CalendarRepositoryImpl(storage));
    final theme = ThemeProvider(storage);
    await calendar.load();

    await tester.pumpWidget(
      CALIVAApp(calendarProvider: calendar, themeProvider: theme),
    );
    await tester.pumpAndSettle();

    expect(find.text('CALIVA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('My Plan'), findsOneWidget);
    expect(find.text('Guide'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Your cultural calendar'), findsOneWidget);
  });

  testWidgets('Guide tab opens and lists cultural entries', (tester) async {
    final storage = InMemoryStorage();
    final calendar = CalendarProvider(CalendarRepositoryImpl(storage));
    final theme = ThemeProvider(storage);
    await calendar.load();

    await tester.pumpWidget(
      CALIVAApp(calendarProvider: calendar, themeProvider: theme),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Guide'));
    await tester.pumpAndSettle();

    expect(find.text('Cultural Guide'), findsOneWidget);
    expect(find.text('Pongal'), findsOneWidget);
    // Search filters the guide down to the matching entry.
    await tester.enterText(find.byType(TextField), 'Diwali');
    await tester.pumpAndSettle();
    expect(find.text('Diwali (Deepavali)'), findsOneWidget);
    expect(find.text('Pongal'), findsNothing);
  });
}
