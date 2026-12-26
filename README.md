# CALIVA

## Application name
**CALIVA** (Cultural Calendar)

## Application ID
`com.caliva.app` (Android)

## End user
People who want to discover and keep track of cultural traditions, festivals, customs, and historical observances—especially across regions—and plan their own cultural activities with reminders. The app is designed for general users (including Tamil-speaking users) who want a simple, offline-friendly cultural calendar and planner on Android.

## Features
- **Cultural calendar (monthly view):** accurate month grid with previous/next/Today navigation, device-local “today” highlight, selected-date details, and regional filtering.
- **Cultural repository:** source-backed cultural entries (festivals, traditions, customs, historical) organized by category and region, with search, category/region filters, detailed views, and verified source links. Unverified historical/background details are shown as unavailable (no invented facts).
- **Discovery & bookmarks:** browse/search/filter cultural content, view details, bookmark entries; bookmarks persist locally and update immediately.
- **Cultural content management:** structured catalog with add/update/remove/import/export (JSON) validation to prevent duplicate/invalid entries; changes persist locally and are reflected across the app.
- **Planner:** create/edit/delete cultural activity plans (tasks/milestones) with title, description, date, category, and region; mark complete; upcoming/pending/completed views; calendar/list planning context; all plan data persisted locally.
- **Reminders/notifications:** optional local reminder per planned activity (user-selected date/time), Android notification permission handling, timezone-aware scheduling, reschedule on app start/locale change, and duplicate-notification prevention (stable per-event notification id).
- **Localization:** English and Tamil (Flutter gen-l10n), language selection in Settings, locale-aware dates/times/calendar formatting, localized UI labels/messages/notifications.
- **Theming & UX:** light/dark/system theme, Material 3 responsive UI, reusable components, accessible labels.

## Technical flow
1. **Startup (`lib/main.dart`)**: initializes Flutter bindings, creates `SharedPreferences` storage, initializes the local notification service (timezone + permission request), loads persisted theme/locale/bookmarks/plan/catalog, seeds sample plan items only on first launch, then runs the app.
2. **App shell (`lib/app.dart`)**: provides `ChangeNotifier` state (`ThemeProvider`, `LocaleProvider`, `CalendarProvider`, `BookmarkProvider`) and a shared `CulturalRepository` to screens via a lightweight provider scope; builds MaterialApp with EN/TA localization delegates.
3. **Data layer**:
   - Models: `CalendarEvent`, `CulturalEntry`/`CulturalSource` (JSON-serializable, pure Dart).
   - Repositories: `CalendarRepositoryImpl` and `BookmarkRepositoryImpl` persist to `SharedPreferences`; `CulturalRepository` exposes query/filter APIs over a validated `CulturalCatalog` and persists user-managed catalog edits.
   - Validation: `CulturalContentValidator` enforces required fields, controlled category/region, valid month/day, and https source references.
4. **State/UI**: screens (`home`, `calendar`, `plan`, `discover`, `bookmarks`, `settings`, detail/form screens) listen with `ListenableBuilder` and render reusable widgets. Calendar uses device-local date math (`DateFormatters`) and regional filters.
5. **Reminders**: when a plan item with a reminder is saved/updated/deleted/completed, `CalendarProvider` schedules/cancels a local notification through `NotificationService` (deterministic notification id prevents duplicates). Reminders are resynced on load and when language changes.
6. **Localization**: ARB files (`lib/l10n/app_en.arb`, `app_ta.arb`) generate `AppLocalizations`; UI reads strings via `context.l10n` and formats dates via locale-aware `DateFormatters`.

## Project structure
- `lib/models` – data models
- `lib/repositories` – repository/catalog/data access
- `lib/services` – storage and notifications
- `lib/providers` – app state (`ChangeNotifier`)
- `lib/screens` – UI screens
- `lib/widgets` – reusable UI components
- `lib/theme` – theme/tokens
- `lib/utilities` – date/region/helpers
- `lib/l10n` – localization (ARB + generated)
- `test` – unit/widget tests

## Run / build (Android)
```bash
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run
flutter build apk --release
```

Release APK output: `build/app/outputs/flutter-apk/app-release.apk`## Development notes
- Run lutter gen-l10n after changing ARB files.
- Run dart format . before committing.

## Test
```bash
flutter test
```

## Scope
- Tamil-culture focused content and regions.
- Android-only Flutter application.
- English and Tamil UI support.


## Repository
https://github.com/hariprasath25bscit-droid/CALIVA-

