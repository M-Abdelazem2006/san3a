# SAN3A — On-Demand Home Services (Phase 2 Flutter UI)

Unified Flutter UI implementation for **SAN3A (صنعة)** using pure Dart mock data (no REST APIs, no backend, no database).

## Phase 1 Updates Summary
- **Unified Feature-First Architecture:** Consolidated separate team prototypes into `lib/features/`, `lib/core/`, `lib/data/`, and `lib/state/` (`ChangeNotifier` + abstract repositories).
- **New Screens & Navigation:** Added dedicated `SearchScreen`, `NotificationsScreen`, and `CategoriesScreen`, and wired `ServiceDetailsScreen` from `TechnicianDetailsScreen`.
- **Design System & UX Polish:** Centralized `AppColors`, `AppTypography`, `AppTheme` (Light/Dark), `AppSpacing`, `AppRadius`, and `AppSizes` with zero raw hex colors or font-size literals in feature screens.
- **Full Phase 2 Documentation (Sections 1.1–1.4):** See [docs/PHASE_2_DOCUMENTATION.md](docs/PHASE_2_DOCUMENTATION.md).
- **Reports:** [PHASE_2_AUDIT_REPORT.md](PHASE_2_AUDIT_REPORT.md) | [HANDOVER_PROGRESS_REPORT.md](HANDOVER_PROGRESS_REPORT.md) | [FINAL_PHASE_2_COMPLETION_REPORT.md](FINAL_PHASE_2_COMPLETION_REPORT.md)

## Demo Credentials
- **Customer:** `customer@san3a.app` / `Customer123` (or tap **Customer Demo** on Login)
- **Service Provider:** `provider@san3a.app` / `Provider123` (or tap **Provider Demo** on Login)

## How to Run
Because this folder contains the clean `lib/`, `test/`, `assets/`, and `pubspec.yaml` sources, run the following on any machine with Flutter installed:

```bash
cd san3a
flutter create . --project-name san3a
flutter pub get
flutter analyze
flutter test
flutter run
```

## Project Structure (`lib/`)
- `lib/main.dart`, `lib/app.dart` — App entry point, Light/Dark `ThemeMode` wiring.
- `lib/core/constants/` — Spacing, radius, sizes, durations (`app_constants.dart`), `app_strings.dart`, `app_assets.dart`.
- `lib/core/theme/` — Centralized `AppColors`, `AppTypography`, `AppTheme.light`, `AppTheme.dark`.
- `lib/core/routes/` — `AppRoutes` constants & `AppRouter.onGenerateRoute` central route table.
- `lib/core/utils/` — Form `Validators` (email, Egyptian phone, 14-digit National ID) & SnackBar/Dialog `feedback_helper.dart`.
- `lib/core/widgets/` — Shared reusable UI components (`AppAppBar`, `AppButton`, `AppCard`, `AppTextField`, `AppLogo`, `StateView`, `ux_states.dart`).
- `lib/data/models/` — Domain models (`AppUser`, `Technician`, `ServiceCategory`, `HomeService`, `Booking`, `InspectionReport`, `ChatThread`, `AppNotification`, `UserProfile`, `SavedProvider`, `SavedAddress`).
- `lib/data/mock/` — Local Dart mock datasets.
- `lib/data/repositories/` — Abstract repository contracts + `Mock*Repository` implementations ready for future API swap.
- `lib/state/` — `ChangeNotifier` controllers (`ThemeController`, `HomeController`, `TechnicianSearchController`, `NotificationsController`, `BookingsController`, `ChatController`, `AccountController`).
- `lib/features/` — Feature screens (`splash`, `onboarding`, `auth`, `shell`, `home`, `search`, `categories`, `notifications`, `details`, `bookings`, `chat`, `account`).

## Complete Route Map (For Documentation Section 1.3)
| Route Constant | Path | Screen Class | Purpose |
|---|---|---|---|
| `AppRoutes.splash` | `/` | `SplashScreen` | Branded launch screen |
| `AppRoutes.onboarding` | `/onboarding` | `OnboardingScreen` | 3-slide feature walkthrough |
| `AppRoutes.login` | `/login` | `LoginScreen` | Login with demo quick-fill & validation |
| `AppRoutes.register` | `/register` | `RegisterScreen` | Customer/Provider signup + live ID/selfie camera check |
| `AppRoutes.home` | `/home` | `MainShell` | 4-tab shell (Home, Bookings, Chat, Profile) |
| `AppRoutes.search` | `/search` | `SearchScreen` | Live technician search & category chips |
| `AppRoutes.categories` | `/categories` | `CategoriesScreen` | Full service catalog grid |
| `AppRoutes.notifications` | `/notifications` | `NotificationsScreen` | All/Unread filter, mark read + Undo, clear all |
| `AppRoutes.technicianDetails` | `/technician` | `TechnicianDetailsScreen` | Technician profile, favorite toggle, chat, request inspection |
| `AppRoutes.serviceDetails` | `/service/details` | `ServiceDetailsScreen` | Service overview & cost estimate |
| `AppRoutes.createRequest` | `/request/create` | `CreateRequestScreen` | AI Diagnosis assistant, photo check & request form |
| `AppRoutes.bookingDetails` | `/booking/details` | `BookingDetailsScreen` | Request info, quote status & completed service rating |
| `AppRoutes.inspectionReport` | `/booking/inspection` | `InspectionReportScreen` | Inspection findings + Approve/Decline price dialog |
| `AppRoutes.chatRoom` | `/chat/room` | `ChatRoomScreen` | In-app messaging with technician |
| `AppRoutes.profile` | `/profile` | `ProfileScreen` | Account hub |
| `AppRoutes.editProfile` | `/profile/edit` | `EditProfileScreen` | Update user name, phone, email |
| `AppRoutes.savedProviders` | `/saved` | `SavedProvidersScreen` | Favorite craftsmen list with undo remove |
| `AppRoutes.addresses` | `/addresses` | `AddressesScreen` | Saved addresses list + add address modal |
| `AppRoutes.settings` | `/settings` | `SettingsScreen` | Dark mode, language picker, notification toggles, logout |
