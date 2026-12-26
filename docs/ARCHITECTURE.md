# Architecture

CALIVA uses a lightweight layered structure:

- **UI**: screens/widgets render state.
- **State**: ChangeNotifier providers (calendar, bookmarks, theme, locale).
- **Data**: repositories + local storage (SharedPreferences).
- **Domain models**: pure Dart models for plans and cultural entries.
- **Services**: notifications and storage adapters.
- **Localization**: Flutter gen-l10n ARB files.
