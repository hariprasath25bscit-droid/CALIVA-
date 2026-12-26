import 'package:caliva/l10n/app_localizations.dart';
import 'package:caliva/l10n/l10n_labels.dart';
import 'package:caliva/providers/bookmark_provider.dart';
import 'package:caliva/providers/locale_provider.dart';
import 'package:caliva/repositories/cultural_repository.dart';
import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/screens/bookmarks_screen.dart';
import 'package:caliva/screens/calendar_screen.dart';
import 'package:caliva/screens/discovery_screen.dart';
import 'package:caliva/screens/home_screen.dart';
import 'package:caliva/screens/plan_screen.dart';
import 'package:caliva/screens/settings_screen.dart';
import 'package:caliva/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

/// Root widget: MaterialApp + bottom-navigation shell.
/// Providers are passed by constructor (no state-management package needed);
/// each screen rebuilds via [ListenableBuilder] when its provider notifies.
class CALIVAApp extends StatelessWidget {
  const CALIVAApp({
    super.key,
    required this.calendarProvider,
    required this.themeProvider,
    required this.bookmarkProvider,
    required this.localeProvider,
    this.culturalRepository,
  });

  final CalendarProvider calendarProvider;
  final ThemeProvider themeProvider;
  final BookmarkProvider bookmarkProvider;
  final LocaleProvider localeProvider;

  /// Shared catalog; when null (tests/previews) the shell creates the seed catalog.
  final CulturalRepository? culturalRepository;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeProvider, localeProvider]),
      builder: (context, _) {
        return MaterialApp(
          title: 'CALIVA',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeProvider.mode,
          locale: localeProvider.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          // Honour the user's font-size setting, clamped so layouts stay usable.
          builder: (context, child) {
            final media = MediaQuery.of(context);
            return MediaQuery(
              data: media.copyWith(
                textScaler: media.textScaler.clamp(
                  minScaleFactor: 1,
                  maxScaleFactor: 1.3,
                ),
              ),
              child: child ?? const SizedBox.shrink(),
            );
          },
          home: _AppShell(
            calendarProvider: calendarProvider,
            themeProvider: themeProvider,
            bookmarkProvider: bookmarkProvider,
            localeProvider: localeProvider,
            culturalRepository: culturalRepository,
          ),
        );
      },
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell({
    required this.calendarProvider,
    required this.themeProvider,
    required this.bookmarkProvider,
    required this.localeProvider,
    this.culturalRepository,
  });

  final CalendarProvider calendarProvider;
  final ThemeProvider themeProvider;
  final BookmarkProvider bookmarkProvider;
  final LocaleProvider localeProvider;
  final CulturalRepository? culturalRepository;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  /// Single shared catalog instance: content edits in Manage Cultural
  /// Content are immediately visible in Discover, Saved and Calendar.
  /// When main() supplies a persisted repository it is used as-is.
  late final CulturalRepository _culturalRepository =
      widget.culturalRepository ?? CulturalRepository();

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        provider: widget.calendarProvider,
        onOpenGuide: () => _goTo(3),
        onOpenPlan: () => _goTo(2),
      ),
      CalendarScreen(
        provider: widget.calendarProvider,
        bookmarkProvider: widget.bookmarkProvider,
        culturalRepository: _culturalRepository,
      ),
      PlanScreen(
        provider: widget.calendarProvider,
        bookmarkProvider: widget.bookmarkProvider,
        culturalRepository: _culturalRepository,
      ),
      DiscoveryScreen(
        calendarProvider: widget.calendarProvider,
        bookmarkProvider: widget.bookmarkProvider,
        repository: _culturalRepository,
      ),
      BookmarksScreen(
        bookmarkProvider: widget.bookmarkProvider,
        calendarProvider: widget.calendarProvider,
        onOpenDiscover: () => _goTo(3),
        repository: _culturalRepository,
      ),
      SettingsScreen(
        themeProvider: widget.themeProvider,
        calendarProvider: widget.calendarProvider,
        bookmarkProvider: widget.bookmarkProvider,
        culturalRepository: _culturalRepository,
        localeProvider: widget.localeProvider,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: ListenableBuilder(
        listenable: Listenable.merge([
          widget.calendarProvider,
          widget.bookmarkProvider,
        ]),
        builder: (context, _) {
          final overdue = widget.calendarProvider.overdue.length;
          final savedCount = widget.bookmarkProvider.count;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            destinations: [
              NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: context.l10n.navHome,
              ),
              NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: context.l10n.navCalendar,
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: overdue > 0,
                  label: Text('$overdue'),
                  child: const Icon(Icons.list_alt_outlined),
                ),
                selectedIcon: Badge(
                  isLabelVisible: overdue > 0,
                  label: Text('$overdue'),
                  child: const Icon(Icons.list_alt),
                ),
                label: context.l10n.navPlan,
                tooltip: overdue > 0
                    ? '${context.l10n.navPlan}, ${context.l10n.planOverdueSuffix(overdue).trim()}'
                    : context.l10n.navPlan,
              ),
              NavigationDestination(
                icon: Icon(Icons.explore_outlined),
                selectedIcon: Icon(Icons.explore),
                label: context.l10n.navDiscover,
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: const Icon(Icons.bookmark_border),
                ),
                selectedIcon: Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: const Icon(Icons.bookmark),
                ),
                label: context.l10n.navSaved,
                tooltip: savedCount > 0
                    ? context.l10n.yourBookmarks(savedCount)
                    : context.l10n.navSaved,
              ),
              NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: context.l10n.navSettings,
              ),
            ],
          );
        },
      ),
    );
  }
}
