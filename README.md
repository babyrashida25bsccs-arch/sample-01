# LostPawFinder

> **Platform:** Android (Flutter)  
> **Package ID:** `com.lostpawfinder.app`  
> **Latest Release:** `v1.0.0` — `apk/LostPawFinder-1.0.0.apk`  
> **Status:** `Prototype / Release Ready (Pending Local Flutter SDK Build)`

---

## Description

**LostPawFinder** is a community-driven Flutter Android application designed to help reunite missing pets with their families. Pet owners can quickly file detailed missing-pet reports with breed, colour, distinguishing marks, last-seen location, and date, while community members can submit found-pet reports. An integrated photo-assisted matching engine compares species, colour, breed, location, and visible traits to highlight likely matches for human verification. The app includes a 5-tab Material 3 interface (Home, Explore, Report, Alerts, Profile), privacy-safe owner-finder messaging, nearby radius alerts, offline report caching, and content moderation.

---

## Technology Used

| Category | Technology / Tool |
|---|---|
| **Framework & Language** | Flutter, Dart (`^3.14.3`) |
| **UI & Design** | Material 3 (`material_ui`, custom `LostPawFinderLogo`, light/dark themes) |
| **Local Storage & Cache** | `shared_preferences` (profile settings & offline report cache) |
| **Media & Device APIs** | `image_picker` (camera & multi-image gallery with compression) |
| **Testing & Quality** | `flutter_test`, `flutter_lints` |
| **Version Control** | Git, GitHub |

---

## Key Features

- **Splash, Onboarding & Material 3 Theme:** Custom vector paw-and-pin branding, animated splash screen, 3-slide onboarding, and responsive light/dark themes.
- **Home Dashboard:** Live Missing/Found/Reunited counters, quick action cards, community match alert banner, and horizontal pet showcases.
- **Explore, Search & Filters:** Multi-field search (name, species, breed, colour, area), type/status/area filters, sorting, and pull-to-refresh.
- **Missing & Found Pet Reporting:** Validated forms with unique IDs, timestamps, date picker, and multi-photo picker (`Camera` / `Gallery`, max 5 MB).
- **Photo-Assisted Matching:** Scores missing ↔ found pairs by species, colour, breed, area, and traits — requiring explicit human verification.
- **In-App Alerts & Messaging:** Unread badge counts, deep-linked notifications, privacy-safe chat (`ReportChatScreen`), and report moderation flagging.
- **Offline Support & Security:** Local report caching, duplicate-submission prevention, owner-only status updates, and `DELETE`-confirmed account data removal.

---

## Project Structure

```text
.
├── Source-Code/        # Flutter application (lib/, android/, web/, test/, pubspec.yaml)
├── apk/                # Compiled release APK build output (LostPawFinder-1.0.0.apk)
├── assets/
│   └── screenshots/    # App screenshots
├── IMPLEMENTATION_PLAN.md
├── CHANGELOG.md
└── README.md
```

---

## Build Release APK

```powershell
cd Source-Code
flutter clean
flutter pub get
flutter analyze
flutter test
flutter build apk --release
Copy-Item build\app\outputs\flutter-apk\app-release.apk ..\apk\LostPawFinder-1.0.0.apk
```
