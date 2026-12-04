# UI/UX Polish, Responsiveness & Configuration Documentation

> **Phase 2 Integration Notice:** In the unified Phase 2 repository, `assets/images/san3a_logo.png` is registered in `pubspec.yaml` via `lib/core/constants/app_assets.dart`, and the project intentionally avoids extra third-party dependencies (`flutter_svg`, `flutter_screenutil`, `flutter_launcher_icons`, `flutter_native_splash` are not in `pubspec.yaml`). Native platform folders (`android/`, `ios/`) are generated via `flutter create . --project-name san3a` when a Flutter SDK is available.

## 1. `pubspec.yaml` Configuration & Asset Management
To ensure a clean, scalable, and error-free project structure for the **SAN3A (HIRAFY)** mobile application, all static resources and UI packages were centrally configured in `pubspec.yaml`:
* **Directory Organization:** Assets were categorized into dedicated subdirectories (`assets/images/`, `assets/icons/`, and `assets/onboarding/`) and registered at the directory level to avoid manual path-entry errors.
* **Centralized Asset Mapping (`AppAssets`):** A dedicated constants class (`lib/core/utils/app_assets.dart`) was implemented to reference all vector icons (SVG) and high-resolution illustrations (PNG), ensuring compile-time safety across both Customer and Craftsman modules.
* **Key UI Packages:** Integrated `flutter_svg` for crisp vector rendering of service category icons, `flutter_screenutil` for adaptive sizing, `flutter_launcher_icons` for branded app icons, and `flutter_native_splash` for a seamless startup transition.

## 2. Screen Responsiveness & Overflow Prevention
To guarantee consistent rendering across various mobile screen dimensions and prevent `RenderFlex overflow` exceptions:
* **Scrollable Viewports:** All form-heavy screens (such as *Sign Up*, *Booking Details*, and *Identity Verification*) are wrapped inside `SingleChildScrollView` combined with `SafeArea` to handle virtual keyboard appearance smoothly without clipping UI elements.
* **Flexible Layouts:** Replaced fixed pixel widths/heights in horizontal rows and cards (such as *Craftsman Profiles*, *Active Requests*, and *Category Grids*) with `Expanded`, `Flexible`, and `GridView.builder` / `ListView.builder` widgets.
* **Text Overflow Handling:** Applied `maxLines` and `TextOverflow.ellipsis` on dynamic user strings (addresses, problem descriptions, and reviews) to maintain card alignment.

## 3. UX Polish Elements
* **Splash Screen & Branding:** Configured a native splash screen matching the primary Emerald Dark background (`#064E3B`) paired with the **SAN3A** house-and-wrench emblem, eliminating white screen flashes on cold app launches.
* **Light & Dark Theme Architecture:** Built a unified `AppTheme` system (`lib/core/theme/app_theme.dart`) supporting both the signature **Emerald Dark Mode** (`#064E3B` / `#022C22` with `#10B981` accents) and **Category Light Mode** (`#F8FAFC` surfaces with `#1E293B` typography), relying on `Theme.of(context)` rather than hardcoded colors.
* **Micro-Interactions & Animations:** Added smooth screen transitions, `AnimatedContainer` state changes (for role selection, online/offline toggles, and date/time chips), and staggered entry animations (`AnimatedListItem`) for service and request cards.
* **Comprehensive UX States:** Standardized reusable widgets (`AppLoadingWidget`, `AppEmptyWidget`, and `AppErrorWidget` in `lib/core/widgets/ux_states.dart`) across all data-driven screens to provide clear visual feedback during network requests, empty lists, or connectivity errors with one-tap retry actions.
