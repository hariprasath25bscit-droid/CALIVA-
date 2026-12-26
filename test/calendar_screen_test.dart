import 'package:caliva/app.dart';
import 'package:caliva/models/calendar_event.dart';
import 'package:caliva/models/cultural_entry.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/utilities/regions.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';

CalendarEvent _event(String id, DateTime date, {String region = 'General'}) =>
    CalendarEvent(
      id: id,
      title: id,
      description: '',
      date: date,
      region: region,
      createdAt: DateTime(2026, 12, 1),
    );

void main() {
  testWidgets('month navigation, today selection and regional filter', (
    tester,
  ) async {
    // Tall surface so the month grid and selected-day details are all built.
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorage();
    final calendar = CalendarProvider(CalendarRepositoryImpl(storage));
    final theme = ThemeProvider(storage);
    final bookmarks = BookmarkProvider(BookmarkRepositoryImpl(storage));
    final locales = LocaleProvider(storage);
    await bookmarks.load();
    await locales.load();
    await calendar.load();
    final today = DateFormatters.dateOnly(DateTime.now());
    await calendar.addEvent(_event('Today plan item', today));
    await calendar.addEvent(
      _event('Diaspora today item', today, region: 'Tamil diaspora'),
    );
    await calendar.addEvent(
      _event('Tamil Nadu today item', today, region: 'Tamil Nadu'),
    );

    await tester.pumpWidget(
      CALIVAApp(
        calendarProvider: calendar,
        themeProvider: theme,
        bookmarkProvider: bookmarks,
        localeProvider: locales,
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    // Opens on the device's current month, today selected with its details.
    final thisMonth = '${_monthName(today.month)} ${today.year}';
    expect(find.text(thisMonth), findsOneWidget);
    expect(find.text('Today plan item'), findsOneWidget);

    // Next month (correctly rolled over), then back twice.
    final next = DateTime(today.year, today.month + 1);
    await tester.tap(find.byTooltip('Next month'));
    await tester.pumpAndSettle();
    expect(find.text('${_monthName(next.month)} ${next.year}'), findsOneWidget);
    // Selection moves into the new month (clamped) instead of showing the
    // previous month's selected day details under the new month.
    final selectedNext = DateTime(
      next.year,
      next.month,
      today.day.clamp(1, DateFormatters.daysInMonth(next.year, next.month)),
    );
    expect(find.text(DateFormatters.formatDate(selectedNext)), findsOneWidget);
    expect(find.text(DateFormatters.formatDate(today)), findsNothing);

    final prev = DateTime(today.year, today.month - 1);
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Previous month'));
    await tester.pumpAndSettle();
    expect(find.text('${_monthName(prev.month)} ${prev.year}'), findsOneWidget);

    // Back to today: month and selection restored to the device date.
    // (The header 'Today' button is the first 'Today' text in the tree.)
    await tester.tap(find.text('Today').first);
    await tester.pumpAndSettle();
    expect(find.text(thisMonth), findsOneWidget);

    // Regional filter narrows today's plan items.
    final regionChip = find.widgetWithText(ChoiceChip, 'Tamil diaspora');
    await tester.ensureVisible(regionChip);
    await tester.tap(regionChip);
    await tester.pumpAndSettle();
    expect(find.text('Diaspora today item'), findsOneWidget);
    expect(find.text('Tamil Nadu today item'), findsNothing);
    expect(find.text('Today plan item'), findsNothing);
  });

  testWidgets('calendar day details use the shared (editable) catalog', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final today = DateFormatters.dateOnly(DateTime.now());
    final repository = CulturalRepository([
      CulturalEntry(
        id: 'custom-fest',
        name: 'Custom Observance',
        region: 'Tamil Nadu, India',
        regionCategory: Regions.tamilNadu,
        category: CulturalCategory.festival,
        description: 'Custom description',
        significance: 'Custom significance',
        typicalMonth: today.month,
        typicalDay: today.day,
        observedBy: 'Test community',
      ),
    ]);
    final storage = InMemoryStorage();
    final calendar = CalendarProvider(CalendarRepositoryImpl(storage));
    final theme = ThemeProvider(storage);
    final bookmarks = BookmarkProvider(BookmarkRepositoryImpl(storage));
    final locales = LocaleProvider(storage);
    await calendar.load();
    await bookmarks.load();
    await locales.load();

    await tester.pumpWidget(
      CALIVAApp(
        calendarProvider: calendar,
        themeProvider: theme,
        bookmarkProvider: bookmarks,
        localeProvider: locales,
        culturalRepository: repository,
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Calendar'));
    await tester.pumpAndSettle();

    // Appears once in the selected-day details and once in the month list.
    expect(find.text('Custom Observance'), findsNWidgets(2));
    // Seed-only entries are not shown when they are not in the shared catalog.
    expect(find.text('Pongal'), findsNothing);
  });
}

String _monthName(int month) => DateFormatters.monthName(month);
