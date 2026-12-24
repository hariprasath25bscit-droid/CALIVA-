import 'package:caliva/providers/calendar_provider.dart';
import 'package:caliva/providers/theme_provider.dart';
import 'package:caliva/screens/calendar_screen.dart';
import 'package:caliva/screens/guide_screen.dart';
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
  });

  final CalendarProvider calendarProvider;
  final ThemeProvider themeProvider;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: themeProvider,
      builder: (context, _) {
        return MaterialApp(
          title: 'CALIVA',
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light(),
          darkTheme: AppTheme.dark(),
          themeMode: themeProvider.mode,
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
  });

  final CalendarProvider calendarProvider;
  final ThemeProvider themeProvider;

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  int _index = 0;

  void _goTo(int index) => setState(() => _index = index);

  @override
  Widget build(BuildContext context) {
    final screens = [
      HomeScreen(
        provider: widget.calendarProvider,
        onOpenGuide: () => _goTo(3),
        onOpenPlan: () => _goTo(2),
      ),
      CalendarScreen(provider: widget.calendarProvider),
      PlanScreen(provider: widget.calendarProvider),
      GuideScreen(provider: widget.calendarProvider),
      SettingsScreen(
        themeProvider: widget.themeProvider,
        calendarProvider: widget.calendarProvider,
      ),
    ];

    return Scaffold(
      body: IndexedStack(index: _index, children: screens),
      bottomNavigationBar: ListenableBuilder(
        listenable: widget.calendarProvider,
        builder: (context, _) {
          final overdue = widget.calendarProvider.overdue.length;
          return NavigationBar(
            selectedIndex: _index,
            onDestinationSelected: _goTo,
            destinations: [
              const NavigationDestination(
                icon: Icon(Icons.home_outlined),
                selectedIcon: Icon(Icons.home),
                label: 'Home',
              ),
              const NavigationDestination(
                icon: Icon(Icons.calendar_month_outlined),
                selectedIcon: Icon(Icons.calendar_month),
                label: 'Calendar',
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
                label: 'My Plan',
                tooltip: overdue > 0 ? 'My Plan, $overdue overdue' : 'My Plan',
              ),
              const NavigationDestination(
                icon: Icon(Icons.menu_book_outlined),
                selectedIcon: Icon(Icons.menu_book),
                label: 'Guide',
              ),
              const NavigationDestination(
                icon: Icon(Icons.settings_outlined),
                selectedIcon: Icon(Icons.settings),
                label: 'Settings',
              ),
            ],
          );
        },
      ),
    );
  }
}
