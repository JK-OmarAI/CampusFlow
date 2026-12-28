# CampusFlow — University Student Companion

![Weighted GPA fixture. CS 301 at grade A adds 12 points, CS 240 at B adds 12 and DES 215 at A minus adds 11.1. 35.1 points over ten credits gives 3.51.](docs/overview.png)

CampusFlow helps students track their timetable, deadlines, attendance, GPA and study time in one Android app. The planner works offline in English and Arabic. Select **Continue with Demo Student** to try the sample records, or register a local account to start with an empty planner.

<!-- BW-VA1 -->
## Workflow map

The calculator reads course data into editable rows. Changing a scenario does not rewrite course grades.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="docs/visual-architecture/workflow-dark.png">
  <img src="docs/visual-architecture/workflow-light.png" alt="CampusFlow · Courses → GPA editor → Weight grades → GPA banner" width="100%">
</picture>

[Light SVG](docs/visual-architecture/workflow-light.svg) · [Dark SVG](docs/visual-architecture/workflow-dark.svg) · [Source references](docs/visual-architecture/SOURCES.md) · [Editable data](docs/visual-architecture/diagram.json)

<details>
<summary>System architecture</summary>

![CampusFlow components and boundaries](docs/visual-architecture/architecture.png)

[Open architecture SVG](docs/visual-architecture/architecture.svg)

</details>

<!-- /BW-VA1 -->

## Check the GPA example

The [weighted GPA test](test/gpa_and_schedule_test.dart) uses 3 credits at A, 4 at B and 3 at A−. Together they earn 35.1 quality points. Dividing by 10 credits gives **3.51**. The [calculator](lib/core/utils/gpa_scale.dart) skips invalid grades and nonpositive credit hours.

## Screenshots

<details>
<summary>View the original dashboard and tools in the app’s own colors</summary>

These two Flutter widget captures show the demo account in dark mode at 390 × 844 logical pixels. The test harness rendered the actual app with Roboto and Material icons. Dates and progress reflect the sample data at capture time.

| Dashboard | Student Tools |
| --- | --- |
| <img src="docs/dashboard.png" width="300" alt="Dashboard showing weekly progress, GPA and quick actions"> | <img src="docs/tools.png" width="300" alt="Five tools for GPA, focus, book search, analytics and settings"> |

</details>

## Packages

The project uses Flutter and `flutter_localizations` from the SDK. [pubspec.lock](pubspec.lock) pins the resolved versions.

| Package | Purpose |
| --- | --- |
| `material_ui` 1.14.0 | Material components and themes |
| `flutter_riverpod` 2.6.1 | Shared application state and service injection |
| `go_router` 14.8.1 | Protected routes and tab navigation |
| `dio` 5.11.1 | Open Library search |
| `shared_preferences` 2.5.6 | Local accounts, preferences and student records |
| `crypto` 3.0.8 | Salted password hashes for local demo accounts |
| `cupertino_icons` 1.0.9 | Declared icon package. The current screens use Material icons |
| `flutter_test` (SDK), `flutter_lints` 6.0.0 | Widget and unit testing, static checks |

## How the requirements work

1. **Navigation.** [GoRouter](lib/routing/app_router.dart) redirects signed-out users to login and signed-in users away from authentication screens. Selecting a course pushes `/courses/:id`. The details screen uses that ID to find the current course.
2. **Responsive UI.** The dashboard groups metrics in rows and columns. Focus Timer stacks the countdown over its progress indicator. Schedule builds weekly rows lazily with `ListView.builder`. [Student Tools](lib/screens/tools/tools_hub_screen.dart) adapts its five destinations to one, two or three grid columns.
3. **Forms.** [Sign-in](lib/screens/auth/login_screen.dart) calls `validate()` on a `GlobalKey<FormState>` before submission. Each `TextFormField` displays localized feedback from [validators](lib/core/utils/validators.dart).
4. **Networking.** [LibraryApiService](lib/services/library_api_service.dart) sends a GET to Open Library. [BookItem](lib/models/book_item.dart) maps search records with `fromOpenLibraryDoc` and restores saved favorites with `fromJson`. [LibraryNotifier](lib/providers/library_provider.dart) ignores stale results, requests 20 records per page and removes duplicate IDs. Scrolling near the end requests another page. The screen shows loading, empty results and distinct connection, timeout and server messages. Retry repeats the failed page without discarding earlier books. The offline sample catalog is labeled.
5. **Persistence.** [StorageService](lib/services/storage_service.dart) wraps SharedPreferences. Course, task and favorite keys include the local user ID. Theme and language preferences apply across accounts. Providers reload saved values when recreated.
6. **Theming and assets.** [AppTheme](lib/core/theme/app_theme.dart) defines the light and dark Material themes, colors and text styles. The login screen displays the original CampusFlow launcher artwork with `Image.asset`. [pubspec.yaml](pubspec.yaml) registers [the PNG](assets/campusflow.png).
7. **State and lifecycle.** Riverpod keeps business logic in notifiers. Screens watch state with `ref.watch` and invoke actions with `ref.read`. Stateful screens own and dispose their editing controllers. Short-lived editors use form-managed fields. Reusable display widgets receive their data through constructors.

## Architecture & Folder Structure

```text
lib/
├── main.dart                         # SharedPreferences bootstrap & ProviderScope
├── app.dart                          # MaterialApp.router, theme/locale/RTL & lifecycle observer
├── core/
│   ├── l10n/app_localizations.dart   # English & Arabic LocalizationsDelegate
│   ├── theme/app_theme.dart          # Material 3 Dark (navy/indigo/violet/emerald) & Light themes
│   ├── utils/                        # Localized date/time, validators, GPA scale, ID generator
│   └── widgets/                      # CustomPainter CampusEmblem, SectionHeader, EmptyState, dialogs
├── models/                           # Immutable data classes with toJson / fromJson
├── services/                         # StorageService (scoped + StorageException), AuthCrypto, DemoSeedService, LibraryApiService (Dio)
├── providers/                        # Riverpod Notifiers (auth, locale, theme, courses, schedule, tasks, focus, library, stats)
├── routing/app_router.dart           # GoRouter with auth redirect guard & StatefulShellRoute
└── screens/
    ├── auth/                         # Login & Register screens (clearly labeled Local Demo Auth)
    ├── shell/                        # Bottom NavigationBar shell
    ├── dashboard/                    # Home dashboard
    ├── courses/                      # Courses list & Course detail
    ├── schedule/                     # Daily/Weekly schedule with conflict detection
    ├── tasks/                        # Searchable/filterable task manager
    └── tools/                        # Tools hub, GPA, Focus Timer, Library, Analytics, Profile
```

---

## Installation & Build Commands

### Prerequisites
- Flutter 3.50.3 stable with Dart 3.14.3 (verified toolchain)
- Java 17 (JDK), Android SDK and an Android device or emulator for `flutter run`. Check the Android toolchain with `flutter doctor`.

### Run from the folder containing pubspec.yaml
```bash
flutter pub get
dart format lib test
flutter analyze
flutter test
flutter run
```

### Build Release APK
```bash
flutter build apk --release
```
The release APK is generated at `build/app/outputs/flutter-apk/app-release.apk`.

---

The Android release configuration uses the local debug signing key for university testing. Keep signing keys private. The APK belongs in a release attachment or a separate download.

## Local Demo Limitations

- **Local-Only Authentication**: Accounts are stored on-device in `SharedPreferences` using salted SHA-256 hashes. There is no remote backend, password reset email, or multi-device sync.
- **Reference 4.0 GPA Scale**: GPA calculations use a standard 4.0 letter-grade scale (`A=4.0`, `A-=3.7`, ..., `F=0.0`). Always verify against your institution's official registrar grading policy.
- **Offline Study Library Fallback**: Live book search requires internet access to `openlibrary.org`. All other features work completely offline, and the Study Library provides a clearly labeled offline sample catalog fallback when the network is unavailable.
- **Demo account** uses synthetic sample records. Use the demo button for evaluation and avoid entering real credentials.
