import 'package:caliva/app.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/repositories/bookmark_repository.dart';
import 'package:caliva/repositories/calendar_repository_impl.dart';
import 'package:caliva/screens/bookmarks_screen.dart';
import 'package:caliva/services/storage_service.dart';
import 'package:caliva/utilities/date_formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  testWidgets('CALIVA shell shows Home with bottom navigation', (tester) async {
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
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('CALIVA'), findsOneWidget);
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Calendar'), findsOneWidget);
    expect(find.text('My Plan'), findsOneWidget);
    expect(find.text('Discover'), findsWidgets);
    expect(find.text('Saved'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Your Tamil cultural calendar'), findsOneWidget);
  });

  testWidgets('Discover tab searches and filters cultural entries', (
    tester,
  ) async {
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
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover').first);
    await tester.pumpAndSettle();

    expect(find.text('Discover Tamil culture'), findsOneWidget);

    // Search filters results down to the matching entry.
    await tester.enterText(find.byType(TextField), 'Pongal');
    await tester.pumpAndSettle();
    expect(find.text('Pongal'), findsWidgets);
    expect(find.text('Kolam'), findsNothing);
  });

  testWidgets('bookmarking in Discover immediately appears in Saved', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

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
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Discover').first);
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'Pongal');
    await tester.pumpAndSettle();
    // The search field's own text also matches 'Pongal', plus the result card.
    expect(find.text('Pongal'), findsWidgets);

    await tester.tap(find.byTooltip('Bookmark Pongal'));
    await tester.pumpAndSettle();
    expect(bookmarks.isBookmarked('pongal'), isTrue);
    expect(find.byTooltip('Remove Pongal bookmark'), findsOneWidget);

    // Saved tab reflects the bookmark immediately.
    // (IndexedStack keeps Discover mounted, so scope finds to Saved.)
    await tester.tap(find.text('Saved'));
    await tester.pumpAndSettle();
    final savedPongal = find.descendant(
      of: find.byType(BookmarksScreen),
      matching: find.text('Pongal'),
    );
    expect(savedPongal, findsOneWidget);

    // Detail view: source reference shown; unverified history labelled.
    await tester.tap(savedPongal);
    await tester.pumpAndSettle();
    expect(find.text('Pongal | Britannica'), findsOneWidget);
    expect(
      find.textContaining(
        'Historical background for Pongal is not yet available',
      ),
      findsOneWidget,
    );
  });

  testWidgets('plan flow: create, complete, and filter pending/completed', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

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
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('My Plan'));
    await tester.pumpAndSettle();
    expect(find.text('No plans yet'), findsOneWidget);

    // Create a dated task with title + description (date defaults to today).
    await tester.tap(find.byType(FloatingActionButton));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.byType(TextFormField).first,
      'Prepare pongal dish',
    );
    await tester.enterText(
      find.byType(TextFormField).at(1),
      'Buy jaggery and sugarcane',
    );
    await tester.tap(find.text('Add to my plan'));
    await tester.pumpAndSettle();

    expect(find.text('Prepare pongal dish'), findsOneWidget);
    expect(find.text('Buy jaggery and sugarcane'), findsOneWidget);
    expect(find.textContaining('1 pending'), findsOneWidget);

    // Complete it via the checkbox.
    await tester.tap(find.byType(Checkbox));
    await tester.pumpAndSettle();
    expect(find.textContaining('0 pending'), findsOneWidget);
    expect(find.textContaining('1 completed'), findsOneWidget);

    // Pending filter hides it; Completed filter shows it.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Pending'));
    await tester.pumpAndSettle();
    expect(find.text('Prepare pongal dish'), findsNothing);

    final completedChip = find.widgetWithText(ChoiceChip, 'Completed');
    await tester.ensureVisible(completedChip);
    await tester.tap(completedChip);
    await tester.pumpAndSettle();
    expect(find.text('Prepare pongal dish'), findsOneWidget);

    // Data was persisted locally (survives a restart).
    final restarted = CalendarProvider(CalendarRepositoryImpl(storage));
    await restarted.load();
    expect(restarted.events.single.title, 'Prepare pongal dish');
    expect(restarted.events.single.completed, isTrue);
  });

  testWidgets('Tamil locale: interface, dates and calendar are localized', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final storage = InMemoryStorage();
    await storage.write('caliva.locale', 'ta');
    final calendar = CalendarProvider(CalendarRepositoryImpl(storage));
    final theme = ThemeProvider(storage);
    final bookmarks = BookmarkProvider(BookmarkRepositoryImpl(storage));
    final locales = LocaleProvider(storage);
    await calendar.load();
    await bookmarks.load();
    await locales.load();
    expect(locales.isTamil, isTrue);

    await tester.pumpWidget(
      CALIVAApp(
        calendarProvider: calendar,
        themeProvider: theme,
        bookmarkProvider: bookmarks,
        localeProvider: locales,
      ),
    );
    await tester.pumpAndSettle();

    // Bottom navigation in Tamil.
    expect(find.text('முகப்பு'), findsOneWidget);
    expect(find.text('நாட்காட்டி'), findsWidgets);
    expect(find.text('என் திட்டம்'), findsWidgets);
    expect(find.text('கண்டறி'), findsWidgets);
    expect(find.text('சேமித்தவை'), findsOneWidget);
    expect(find.text('அமைப்புகள்'), findsOneWidget);
    // Home heading in Tamil.
    expect(find.text('உங்கள் தமிழ் பண்பாட்டு நாட்காட்டி'), findsOneWidget);

    // Calendar month title follows the Tamil locale.
    await tester.tap(find.text('நாட்காட்டி').first);
    await tester.pumpAndSettle();
    final now = DateTime.now();
    expect(
      find.textContaining(
        '${DateFormatters.monthName(now.month, 'ta')} ${now.year}',
      ),
      findsOneWidget,
    );

    // Tamil search matches localized Tamil content, not only stored English.
    await tester.tap(find.text('கண்டறி').first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'பொங்கல்');
    await tester.pumpAndSettle();
    expect(find.text('பொங்கல்'), findsWidgets);
    expect(find.text('கோலம்'), findsNothing);

    // Switching back to English updates the complete interface.
    await locales.setLocale(const Locale('en'));
    await tester.pumpAndSettle();
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('முகப்பு'), findsNothing);
  });
}
