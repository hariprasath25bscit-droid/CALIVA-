# CALIVA (Android)

CALIVA is a cultural calendar guide and planner: discover traditions
(Pongal, Diwali, Eid, Vesak, Hanukkah, Kwanzaa, and more), create a cultural
calendar plan with dated tasks and milestones, review upcoming activities,
and track completion. All plan data is stored on-device (offline-first).

**Android-only Flutter app** — there is intentionally no web/PWA target.

## Run / build (from this folder)

```powershell
cd Source-Code
flutter pub get
flutter run                          # connected Android device / emulator
flutter build apk --release          # APK
flutter build appbundle --release    # AAB for Play Store
flutter analyze && flutter test
```

## Architecture (`lib/`)

Clean, layered, dependency-light (only `shared_preferences` beyond Flutter):

| Folder | Purpose |
|---|---|
| `main.dart`, `app.dart` | Bootstrap, DI wiring, MaterialApp + bottom-navigation shell |
| `theme/` | `app_theme` (Material 3 light/dark), `app_colors`, `app_typography`, `app_spacing` tokens |
| `models/` | Pure-Dart `CalendarEvent`, `CulturalEntry` (JSON serialization included) |
| `services/` | `storage_service` (SharedPreferences + in-memory for tests), `cultural_guide_service` (guide data + search) |
| `repositories/` | `CalendarRepository` contract + `CalendarRepositoryImpl` (JSON persistence) |
| `providers/` | `CalendarProvider`, `ThemeProvider` — plain `ChangeNotifier`s, no state package |
| `screens/` | `home`, `calendar`, `plan`, `guide`, `guide_detail`, `event_form`, `settings` |
| `widgets/` | Reusable `EventCard`, `CategoryChip`, `EmptyState`, `SectionHeader` |
| `utilities/` | `date_formatters`, `validators` |

Screens depend on providers; providers depend on the repository contract;
the impl depends on the storage service. Swap storage (file/DB/sync) or add
a state package later without touching screens.

## Package / version

- Name: **CALIVA** (`android:label="CALIVA"`)
- applicationId: `com.caliva.app`
- Version: `1.0.0+1` (see `pubspec.yaml`)
