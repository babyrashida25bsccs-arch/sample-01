# Changelog

All notable changes to **LostPawFinder** are documented in this file.

## [1.0.0] - 2026-12-31

### Added
- **Project Setup & Architecture:** Renamed package to `lost_paw_finder` (`com.lostpawfinder.app`) and documented architecture in `IMPLEMENTATION_PLAN.md`.
- **Branding & Theme:** Created `LostPawFinderLogo`, Material 3 light/dark `AppTheme`, `SplashScreen`, `OnboardingScreen`, and reusable UI components (`PrimaryButton`, `SecondaryButton`, `AppTextField`, `AppSearchField`, `AppCard`, `StatusBadge`, `AppBottomNav`).
- **Core Navigation & Screens:** Implemented 5-tab `IndexedStack` shell (`HomeScreen`, `ExploreScreen`, `ReportScreen`, `NotificationsScreen`, `ProfileScreen`) and `AppRoutes`.
- **Reporting & Media:** Added validated Missing/Found pet report forms, `ReportStore`, `MediaStorageService` (compression + 5 MB validation), `PhotoPickerSection`, and Android camera/gallery permissions.
- **Matching, Location & Alerts:** Implemented `MatchingService`, `MatchReviewScreen` (human-verified), `LocationService` (Haversine distance), `MapPreviewCard`, `NearbyAlertService`, and deep-linked `NotificationsScreen`.
- **Auth, Database, Messaging & Offline:** Added `AuthService` / `AuthScreens`, `DatabaseRepository`, `ReportChatScreen`, `OfflineSyncService`, `SyncStatusBanner`, `ModerationService`, and `PrivacySanitizer`.
- **Tests:** Added unit and widget tests in `Source-Code/test/widget_test.dart`.
