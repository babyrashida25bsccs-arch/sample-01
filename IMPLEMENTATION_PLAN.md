# LostPawFinder — Architecture & Implementation Plan

> **Repository:** `greatest/` (Flutter app in `Source-Code/`, release APKs in `apk/`)  
> **Target Package:** `lost_paw_finder` (`com.example.lost_paw_finder`)  
> **Platform:** Android (primary), Web (secondary preview)  
> **UI Framework:** Flutter, Dart (`^3.14.3`), Material 3 (`material_ui`)  
> **Status:** Planning Complete — Ready for Implementation

---

## 1. Repository & Development Conventions

All work stays strictly inside the existing repository layout while preserving `setup/`, `.agents/`, `assets/`, `apk/`, `CHANGELOG.md`, `PROMPT.md`, and `opencode.json`.

```text
greatest/
├── Source-Code/                    # All flutter commands run here
│   ├── lib/
│   │   ├── main.dart               # Entry point & dependency bootstrap
│   │   ├── app.dart                # LostPawFinderApp shell, theme, navigation
│   │   ├── core/                   # Constants, enums, result types, app config
│   │   ├── models/                 # Data models & JSON serialization
│   │   ├── providers/              # ChangeNotifier / state controllers
│   │   ├── routes/                 # Named route definitions & route helpers
│   │   ├── screens/                # Feature screens (Home, Map/Explore, Post, Alerts, Profile, Details)
│   │   ├── services/               # Auth, repository/DB, storage, matching, notifications
│   │   ├── theme/                  # Material 3 light/dark ThemeData & tokens
│   │   ├── utils/                  # Validators, formatters, distance/match helpers
│   │   └── widgets/                # Reusable UI components
│   ├── test/                       # Unit & widget tests
│   └── android/                    # Android Gradle & Manifest config
├── apk/                            # Final release APKs (e.g., apk/LostPawFinder.apk)
├── assets/screenshots/             # Screenshots for README.md
└── IMPLEMENTATION_PLAN.md          # This roadmap
```

**Development Workflow**
- Run `flutter pub get`, `flutter analyze`, `flutter test`, and `flutter build apk --release` from `Source-Code/`.
- Copy release APKs from `Source-Code/build/app/outputs/flutter-apk/app-release.apk` to `apk/LostPawFinder.apk`.
- Keep changes modular and verify each milestone with `flutter analyze` and `flutter test`.

---

## 2. Application Architecture

LostPawFinder follows a clean **Feature-Oriented MVVM / Repository** architecture using the existing `lib/` directories:

```mermaid
flowchart TD
    UI["Screens & Reusable Widgets"] --> State["Providers (ChangeNotifier)"]
    State --> Services["Services (Auth, Matching, Notifications, Storage)"]
    State --> Repo["ReportRepository / SightingRepository"]
    Repo --> Local["Local Store (SharedPreferences / SQLite-ready)"]
    Repo --> Remote["Backend Adapter (REST / Firebase-ready interface)"]
    Services --> Local
    Services --> Remote
```

- **UI Layer (`screens/`, `widgets/`, `theme/`)**: Stateless/stateful Material 3 views consuming state via providers; no direct storage or matching logic in widgets.
- **State Layer (`providers/`)**:
  - `AuthProvider`: manages session state, current user profile, sign-in/sign-out.
  - `ReportsProvider`: manages missing/found reports, active filters, search, CRUD, and match computation.
  - `NotificationsProvider`: manages in-app alerts, unread count, and mark-as-read state.
  - `ThemeProvider`: optional light/dark/system theme mode persistence.
- **Service Layer (`services/`)**:
  - `AuthService`: local mock/offline auth by default, structured behind an interface for Firebase Auth or REST JWT drop-in.
  - `StorageService`: persists JSON-encoded data locally via `shared_preferences` (initial phase) and handles image path/base64 or cloud URL storage abstraction.
  - `MatchingService`: scores potential matches between **missing** and **found** pet reports.
  - `NotificationService`: generates in-app match/sighting/status notifications and provides a hook for local/push notifications.
- **Data Layer (`models/`)**: Immutable Dart classes with `toJson()`, `fromJson()`, and `copyWith()`.

---

## 3. Navigation & Screens

### Bottom Navigation Shell (`IndexedStack` in `app.dart`)
1. **Home** (`HomeScreen`) — Quick summary, urgent nearby missing/found feed, quick "Report Lost" / "Report Found" CTA cards, recent matches banner.
2. **Explore** (`ExploreScreen`) — Searchable, filterable directory of all Missing and Found reports (species, breed, color, status, distance/area, date). Toggle between List and Map-preview/Area-grouped view.
3. **Report** (`CreateReportScreen`) — Guided form to submit a **Missing Pet** or **Found Pet** report (type, photo picker placeholder/path, pet attributes, last-seen location, date/time, contact preference).
4. **Alerts** (`AlertsScreen`) — Match suggestions, sighting updates, and report status changes with unread badges.
5. **Profile** (`ProfileScreen`) — User info, "My Reports", saved/watched pets, theme & notification preferences, sign in/out.

### Secondary / Pushed Screens (`routes/app_routes.dart`)
- `AuthScreen` — Sign in / Register / Continue as Guest (local demo mode).
- `ReportDetailScreen` — Full pet card, photo gallery, status badge, attributes, last-seen/found info, contact actions, "Log a Sighting", "Mark as Reunited", and linked **Potential Matches** section.
- `SightingFormScreen` — Submit a sighting tip (location note, time, optional photo, note) attached to an existing report.
- `MatchComparisonScreen` — Side-by-side comparison of a Missing report and a Found report with match score breakdown (species, color, size, area, timing) and "Confirm Match / Notify Owner" action.
- `MyReportsScreen` — Manage reports created by the current user (edit, close, mark reunited, delete).
- `SettingsScreen` — Notification toggles, location privacy, theme mode, reset demo data.

---

## 4. Reusable Components (`lib/widgets/`)

- `PetReportCard`: displays thumbnail/placeholder, report type chip (`MISSING` / `FOUND` / `REUNITED`), pet name/title, breed/species, area, relative timestamp, and optional match score pill.
- `StatusBadge`: color-coded semantic pill (`Missing` = error/amber, `Found` = teal/primary, `Reunited` = green, `Closed` = neutral).
- `MatchScoreIndicator`: compact circular/linear score badge (e.g., `82% match`) with breakdown tags.
- `FilterChipsBar`: horizontal scrollable filter chips for type, species, size, and status.
- `EmptyStateView`: icon, concise title, helper text, and optional action button.
- `AppSearchField`: Material 3 search bar with clear button.
- `PhotoPickerCard`: displays selected pet photo or clean placeholder with add/replace/remove actions.
- `SectionHeader`: consistent title + optional "See all" action.
- `ContactActionSheet`: bottom sheet showing safe contact options (masked phone/email, copy message, in-app tip).
- `ConfirmDialog`: reusable confirmation dialog for destructive or status-changing actions.

---

## 5. Data Models (`lib/models/`)

### `UserProfile`
| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique user ID |
| `name` | `String` | Display name |
| `email` | `String` | Email address |
| `phone` | `String?` | Optional contact number |
| `defaultArea` | `String?` | Preferred neighborhood/city |
| `createdAt` | `DateTime` | Account creation timestamp |

### `PetReport`
| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique report ID |
| `ownerId` | `String` | Creator's `UserProfile.id` |
| `type` | `ReportType` | `missing` \| `found` |
| `status` | `ReportStatus` | `active` \| `matched` \| `reunited` \| `closed` |
| `petName` | `String?` | Required for missing; optional for found |
| `species` | `PetSpecies` | `dog` \| `cat` \| `bird` \| `other` |
| `breed` | `String` | Breed or mix description |
| `primaryColor` | `String` | Primary coat/plumage color |
| `size` | `PetSize` | `small` \| `medium` \| `large` |
| `distinguishingMarks` | `String` | Collar, tag, scars, markings |
| `area` | `String` | Neighborhood / locality name |
| `latitude` / `longitude` | `double?` | Optional coordinates for proximity scoring |
| `eventDate` | `DateTime` | Last seen (missing) or found date/time |
| `description` | `String` | Free-text context |
| `photoPaths` | `List<String>` | Local paths or remote URLs |
| `contactPreference` | `ContactPreference` | `inApp` \| `phone` \| `email` |
| `createdAt` / `updatedAt` | `DateTime` | Timestamps |

### `Sighting`
| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique sighting ID |
| `reportId` | `String` | Linked `PetReport.id` |
| `reporterId` | `String` | User who submitted the tip |
| `area` | `String` | Sighting locality |
| `latitude` / `longitude` | `double?` | Optional coordinates |
| `note` | `String` | Observation details |
| `photoPath` | `String?` | Optional evidence photo |
| `sightedAt` | `DateTime` | When the pet was spotted |
| `createdAt` | `DateTime` | Submission timestamp |

### `PetMatch`
| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique match ID |
| `missingReportId` | `String` | Source missing report |
| `foundReportId` | `String` | Candidate found report |
| `score` | `double` | Normalized score (`0.0` – `1.0`) |
| `reasons` | `List<String>` | Matched attributes (e.g., `Same species`, `Same area`) |
| `status` | `MatchStatus` | `suggested` \| `confirmed` \| `dismissed` |
| `createdAt` | `DateTime` | When computed |

### `AppNotification`
| Field | Type | Description |
|---|---|---|
| `id` | `String` | Unique notification ID |
| `userId` | `String` | Recipient user ID |
| `kind` | `NotificationKind` | `matchFound` \| `sightingAdded` \| `statusChanged` |
| `title` / `body` | `String` | Display copy |
| `relatedReportId` | `String?` | Deep-link target |
| `isRead` | `bool` | Unread tracking |
| `createdAt` | `DateTime` | Creation timestamp |

---

## 6. How Missing-Pet & Found-Pet Reports Work Together

1. **Report Creation**: Whenever a user creates or edits an active `missing` or `found` report, `ReportsProvider` saves it and immediately runs `MatchingService.findMatchesFor(report, existingReports)`.
2. **Compatibility Scoring (`MatchingService`)**:
   - **Species match** (gate / required): different species are excluded (`score = 0`).
   - **Color match** (+0.25): case-insensitive keyword overlap on `primaryColor`.
   - **Breed similarity** (+0.20): exact or partial substring match.
   - **Size match** (+0.15): exact `PetSize` match.
   - **Location proximity** (+0.25): distance-based when `latitude`/`longitude` exist, otherwise case-insensitive `area` token match.
   - **Timing plausibility** (+0.15): found date is on/after missing date (or within a 14-day window).
   - Candidates scoring `>= 0.50` create a `PetMatch` record (`status: suggested`).
3. **Notification Trigger**: Each new high-confidence match generates an `AppNotification` (`matchFound`) for the owners of both reports.
4. **Side-by-Side Verification**: Tapping a match opens `MatchComparisonScreen` showing the score breakdown and matched tags.
5. **Resolution Workflow**:
   - Confirming a match updates the `PetMatch` to `confirmed` and marks both reports as `matched`.
   - Once handed back to the owner, either party marks the case **Reunited**, updating both linked reports to `reunited` and logging a `statusChanged` notification.
   - Dismissing a match marks it `dismissed` so it does not reappear in alerts.
6. **Sightings Loop**: Community members can log a `Sighting` on any active `missing` report, immediately notifying the owner and surfacing on `ReportDetailScreen`.

---

## 7. Authentication, Storage, Notifications & Backend Integration

| Concern | Phase 1 (Local-First Prototype) | Phase 2 (Production Backend Integration) |
|---|---|---|
| **Authentication** | Local `AuthService` with Guest + demo email/password persisted in `SharedPreferences` | Firebase Auth / Supabase Auth / REST JWT implementing the same `AuthService` interface |
| **Database / Storage** | JSON collections in `SharedPreferences` (`reports`, `sightings`, `matches`, `notifications`, `session`) with seeded realistic demo data | Cloud Firestore / PostgreSQL (Supabase) or REST API via repository adapter |
| **Media Storage** | Local file paths (`image_picker` when added) with graceful Material icon/illustration placeholders | Cloud Storage / S3 / Supabase Storage with signed upload URLs and image compression |
| **Notifications** | In-app `AlertsScreen` with unread badge driven by `NotificationsProvider` | `flutter_local_notifications` + Firebase Cloud Messaging (FCM) topic/token push |
| **Privacy & Safety** | Optional masked contact info, in-app sighting tips, input validation before submit | Rate limiting, report moderation, exact-location obfuscation (show neighborhood publicly) |

---

## 8. Phased Development Roadmap

### Phase 1 — Repo Preparation & Core Shell
- Rename package/metadata from `rainwater_calculator` to `lost_paw_finder` (`pubspec.yaml`, Android `build.gradle.kts`, `AndroidManifest.xml`).
- Define `core/constants.dart`, `core/enums.dart`, and `theme/app_theme.dart` (Material 3 light & dark themes).
- Implement `models/` with JSON serialization and `copyWith()`.
- Create seed demo dataset (`core/seed_data.dart`) with realistic missing & found pets.

### Phase 2 — Services & State Layer
- Implement `StorageService`, `AuthService`, `MatchingService`, and `NotificationService`.
- Implement `AuthProvider`, `ReportsProvider`, `NotificationsProvider`, and `ThemeProvider`.
- Add unit tests for `MatchingService` scoring and model serialization.

### Phase 3 — Core Screens & Reusable Widgets
- Build shared components in `lib/widgets/`.
- Implement `HomeScreen`, `ExploreScreen` (with search & filter chips), `CreateReportScreen`, `AlertsScreen`, and `ProfileScreen`.
- Wire the 5-tab `NavigationBar` shell in `app.dart` and named routes in `routes/app_routes.dart`.

### Phase 4 — Cross-Report Workflows
- Implement `ReportDetailScreen`, `SightingFormScreen`, `MatchComparisonScreen`, `MyReportsScreen`, and `SettingsScreen`.
- Connect end-to-end flow: create report → auto-match → in-app alert → compare → confirm → mark reunited.

### Phase 5 — Verification, Polish & Release
- Run `flutter analyze` and `flutter test`; fix any warnings or failing tests.
- Capture app screenshots into `assets/screenshots/` and update `README.md` and `CHANGELOG.md`.
- Build release APK (`flutter build apk --release`) and copy to `apk/LostPawFinder.apk`.

---

## 9. Planned Dependencies

Keep initial dependencies minimal and add packages only as their phase requires them:
- **Already installed:** `flutter`, `material_ui`, `shared_preferences`, `flutter_test`, `flutter_lints`, `flutter_launcher_icons`
- **Recommended to add when building features:**
  - `provider` (for clean `ChangeNotifierProvider` wiring, optional if using `ListenableBuilder`)
  - `image_picker` (for real pet photo selection in `CreateReportScreen` and `SightingFormScreen`)
  - `uuid` (or lightweight local ID generator)
  - `intl` (date/time formatting)
