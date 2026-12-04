# SAN3A (صنعة) — Phase 2 Documentation (Part 1: Sections 1.1–1.4)

> **Verification Notice:** This document reflects the verified state of `D:\San3a\san3a` on branch `feature/phase-2-completion`. Where external inputs (student IDs, group number, official Phase 1 Figma frames, or running-app screenshots requiring the Flutter SDK) are not present in the repository, they are explicitly marked as pending rather than fabricated.

---

## 1.1 Phase 1 Updates

### App Summary
**SAN3A (صنعة)** is an on-demand home services mobile application connecting Egyptian customers with verified local craftsmen and technicians (plumbing, electrical, AC maintenance, carpentry, painting, cleaning, and appliance repair). Customers can browse service categories, search and filter technicians by specialty and distance, inspect technician profiles and estimated service costs, submit AI-assisted service requests, review inspection reports and price quotes, chat in real time (mocked), manage bookings, and save favorite providers and addresses.

### Phase 1 → Phase 2 Changelog

| Area | Phase 1 Baseline | Phase 2 Implementation | Justification / Impact |
|---|---|---|---|
| **Architecture & State** | Separate feature prototypes across team members | Unified Feature-First structure (`lib/features/`, `lib/core/`, `lib/data/`, `lib/state/`) using `ChangeNotifier` controllers + abstract repositories | Enables clean backend/API swap later without touching UI screens; removes `flutter_bloc`/external backend dependencies |
| **Additional Screens** | Home only had in-place search; bell showed a SnackBar; *Services* had no "See all" destination | Added dedicated `SearchScreen` (`/search`), `NotificationsScreen` (`/notifications`), and `CategoriesScreen` (`/categories`) | Closes Phase 1 navigation gaps and gives full browsing/filtering/notification management flows |
| **Service Details** | Unreachable route | Wired `ServiceDetailsScreen` (`/service/details`) from `TechnicianDetailsScreen` offered services | Ensures every screen in the router is reachable and leads to `CreateRequestScreen` |
| **Design System** | Scattered styling across prototypes | Centralized `AppColors`, `AppTypography`, `AppTheme.light`/`AppTheme.dark`, `AppSpacing`, `AppRadius`, `AppSizes`, `AppDurations` | Eliminates raw colors, font sizes, and spacing literals inside `lib/features/` |
| **UX & Polish** | Basic static screens | Added `Hero` logo transition, fade/slide route transitions, `AnimatedListItem` staggered animations, `StateView` / `AppLoadingWidget` / `AppEmptyWidget`, and Light/Dark `ThemeMode` toggle | Improves visual polish and handling of loading/empty states |
| **Mock Data Layer** | Ad-hoc lists | 12 domain model files, 7 local Dart mock datasets, 5 abstract repositories with `Mock*` implementations | Strictly complies with "no REST APIs / no Firebase / no database" Phase 2 rule |

---

## 1.2 Project Structure (`lib/`)

```text
lib/
├── main.dart                     # App entry point (initializes San3aApp)
├── app.dart                      # MaterialApp, ThemeMode, AppRouter wiring
├── core/
│   ├── constants/
│   │   ├── app_assets.dart       # Asset path constants (assets/images/san3a_logo.png)
│   │   ├── app_constants.dart    # AppSpacing, AppRadius, AppSizes, AppDurations
│   │   └── app_strings.dart      # Centralized UI copy & labels
│   ├── routes/
│   │   ├── app_routes.dart       # Named route constants (19 routes)
│   │   └── app_router.dart       # Central onGenerateRoute with fade/slide & fallback
│   ├── theme/
│   │   ├── app_colors.dart       # Brand, semantic, light & dark color tokens
│   │   ├── app_typography.dart   # Centralized TextTheme scale
│   │   └── app_theme.dart        # Material 3 ThemeData (light & dark)
│   ├── utils/
│   │   ├── feedback_helper.dart  # SnackBar, dialog, and confirmation helpers
│   │   └── validators.dart       # Email, Egyptian phone, 14-digit National ID validators
│   └── widgets/
│       ├── app_app_bar.dart      # AppAppBar & BookingStatusChip
│       ├── app_button.dart       # AppButton & PrimaryButton
│       ├── app_cards.dart        # AppCard, ServiceCategoryCard, ProviderCard
│       ├── app_logo.dart         # Hero-enabled SAN3A logo widget
│       ├── app_text_field.dart   # Styled form input with validation
│       ├── auth_footer_link.dart # Auth screen footer navigation link
│       ├── responsive_body.dart  # Centered max-width scrollable container
│       ├── section_header.dart   # Section title + optional action link
│       ├── state_view.dart       # Empty/error state view with optional CTA
│       └── ux_states.dart        # AppLoadingWidget, AppEmptyWidget, AppErrorWidget, AnimatedListItem
├── data/
│   ├── models/                   # 12 domain models (AppUser, Technician, Booking, ChatThread, etc.)
│   ├── mock/                     # 7 local Dart mock datasets
│   └── repositories/             # 5 abstract repositories + Mock* implementations
├── state/                        # 7 ChangeNotifier controllers (Home, Search, Bookings, Chat, Notifications, Account, Theme)
└── features/                     # Feature-first UI screens & feature-local widgets
    ├── splash/                   # SplashScreen
    ├── onboarding/               # OnboardingScreen + page/indicator widgets
    ├── auth/                     # LoginScreen, RegisterScreen + auth widgets
    ├── shell/                    # MainShell (4-tab NavigationBar)
    ├── home/                     # HomeScreen + header, categories, offers, technicians, AI card
    ├── search/                   # SearchScreen
    ├── categories/               # CategoriesScreen
    ├── notifications/            # NotificationsScreen + NotificationTile
    ├── details/                  # TechnicianDetailsScreen, ServiceDetailsScreen, BookingDetailsScreen, InspectionReportScreen
    ├── bookings/                 # BookingsScreen, CreateRequestScreen
    ├── chat/                     # ChatListScreen, ChatRoomScreen
    └── account/                  # ProfileScreen, EditProfileScreen, SavedProvidersScreen, AddressesScreen, SettingsScreen
```

---

## 1.3 Screens Mapping (All 21 Screens)

> **Screenshot Status:** Running-app screenshots (`*_app.png`) and side-by-side comparisons (`*_comparison.png`) could **not** be captured in this environment because the Flutter SDK is not installed. Official Phase 1 Figma exports are also not stored in the repository (only 3 proposed reference PNGs exist under `docs/screenshots/ahmed/`).

| # | Screen Name | Route | Dart File | Entry Point | Design Image | App Screenshot |
|---|---|---|---|---|---|---|
| 1 | Splash | `/` (`AppRoutes.splash`) | `lib/features/splash/splash_screen.dart` | Initial route | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 2 | Onboarding | `/onboarding` | `lib/features/onboarding/onboarding_screen.dart` | Splash timer / button | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 3 | Login | `/login` | `lib/features/auth/login_screen.dart` | Onboarding / Logout | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 4 | Register | `/register` | `lib/features/auth/register_screen.dart` | Login footer link | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 5 | Home (Tab 1) | `/home` (`MainShell`) | `lib/features/home/home_screen.dart` | Login / Bottom Nav | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 6 | Bookings (Tab 2) | `MainShell` tab | `lib/features/bookings/bookings_screen.dart` | Bottom Nav | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 7 | Chat List (Tab 3) | `MainShell` tab | `lib/features/chat/chat_list_screen.dart` | Bottom Nav | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 8 | Profile (Tab 4) | `/profile` (`MainShell`) | `lib/features/account/profile_screen.dart` | Bottom Nav | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 9 | Search | `/search` | `lib/features/search/search_screen.dart` | Home header search | `docs/screenshots/ahmed/search_design.png` (proposed) | `[Pending SDK run]` |
| 10 | Categories | `/categories` | `lib/features/categories/categories_screen.dart` | Home *Services > See all* | `docs/screenshots/ahmed/categories_design.png` (proposed) | `[Pending SDK run]` |
| 11 | Notifications | `/notifications` | `lib/features/notifications/notifications_screen.dart` | Home header bell | `docs/screenshots/ahmed/notifications_design.png` (proposed) | `[Pending SDK run]` |
| 12 | Technician Details | `/technician` | `lib/features/details/technician_details_screen.dart` | Home / Search / Saved | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 13 | Service Details | `/service/details` | `lib/features/details/service_details_screen.dart` | Technician Details service item | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 14 | Create Request | `/request/create` | `lib/features/bookings/create_request_screen.dart` | Home AI card / Bookings FAB / Details | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 15 | Booking Details | `/booking/details` | `lib/features/details/booking_details_screen.dart` | Bookings list item | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 16 | Inspection Report | `/booking/inspection` | `lib/features/details/inspection_report_screen.dart` | Booking Details | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 17 | Chat Room | `/chat/room` | `lib/features/chat/chat_room_screen.dart` | Chat List / Technician Details | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 18 | Edit Profile | `/profile/edit` | `lib/features/account/edit_profile_screen.dart` | Profile menu | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 19 | Saved Providers | `/saved` | `lib/features/account/saved_providers_screen.dart` | Profile menu | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 20 | Addresses | `/addresses` | `lib/features/account/addresses_screen.dart` | Profile menu | `[Pending Phase 1 export]` | `[Pending SDK run]` |
| 21 | Settings | `/settings` | `lib/features/account/settings_screen.dart` | Profile menu | `[Pending Phase 1 export]` | `[Pending SDK run]` |

---

## 1.4 Team Task Distribution

> **Honesty & Verification Note:** Only the team members, IDs, and areas explicitly recorded in the repository (`docs/ahmed_additional_screens.md`, `docs/AHMED_INTEGRATION_NOTES.md`, and Git commit history) are listed below. Missing student IDs and remaining member names are marked `[TBD — Collect from team]` so nothing is fabricated.

| # | Member Name | Student ID | Verified Screens / Widgets / Features Implemented | Source Evidence |
|---|---|---|---|---|
| 1 | **Ahmed Abdelaal** | `241008632` | `SearchScreen`, `NotificationsScreen`, `CategoriesScreen`, `TechnicianSearchController`, `NotificationsController`, `NotificationsRepository` | `docs/ahmed_additional_screens.md:4` |
| 2 | **Mohamed** (`M-Abdelazem2006`) | `[TBD]` | Unified Phase 2 repository integration (`2999346`), core app assembly | `git log` (`2999346`) |
| 3 | **Ramez Ahmed Saeed** | `[TBD]` | Phase 2 remediation commit (`c25452f`): compile fix, design token cleanup, Service Details wiring, unit & navigation tests | `git log` (`c25452f`) |
| 4 | **Adham Ehab** | `[TBD]` | Home screen (`HomeScreen`, `HomeHeader`, `CategoryGrid`, `OfferList`, `TechnicianList`, `HomeController`) | `docs/AHMED_INTEGRATION_NOTES.md:66` |
| 5 | **Ahmed Yasser** | `[TBD]` | Details module (`TechnicianDetailsScreen`, `ServiceDetailsScreen`, `BookingDetailsScreen`, `InspectionReportScreen`) | `docs/AHMED_INTEGRATION_NOTES.md:65` |
| 6 | **Mohamed Abdallah** | `[TBD]` | Theme & shared widgets (`AppColors`, `AppTypography`, `AppTheme`, `lib/core/widgets/`) | `docs/AHMED_INTEGRATION_NOTES.md:72` |
| 7 | **Omar** | `[TBD]` | Data layer (`lib/data/models/`, `lib/data/mock/`, `lib/data/repositories/`) | `docs/AHMED_INTEGRATION_NOTES.md:68` |
| 8 | **3azzam** | `[TBD]` | Navigation & routing review (`AppRoutes`, `AppRouter`, `MainShell`) | `docs/AHMED_INTEGRATION_NOTES.md:71` |
| 9 | **Youssef** | `[TBD]` | UX polish & state feedback (`ux_states.dart`, `AnimatedListItem`, `StateView`) | `docs/AHMED_INTEGRATION_NOTES.md:74` |
| 10 | **[Member 10 — TBD]** | `[TBD]` | Auth / Bookings / Chat / Account screens (to be confirmed with team) | `docs/ahmed_additional_screens.md:14` ("team of ten") |
