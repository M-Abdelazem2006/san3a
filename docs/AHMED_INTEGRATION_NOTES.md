# Integration Notes: Additional Screens (Ahmed)

> **Historical Pre-Merge Note:** These notes document the pre-merge integration into `san3a_home` (which used `lib/screens/`, `lib/routes/`, `lib/models/`, `AppDimens`). In the unified Phase 2 codebase, these screens live under `lib/features/{search,notifications,categories}/`, routes are in `lib/core/routes/`, models are in `lib/data/models/`, and spacing/sizes are in `lib/core/constants/app_constants.dart`. See `docs/PHASE_2_DOCUMENTATION.md`.

Base: the Home project (`san3a_home`). Nothing was compiled or run (no Flutter SDK was
available), so run `flutter pub get`, `flutter analyze` and `flutter test` after merging.

## 1. New files

| File | Purpose |
|---|---|
| `lib/screens/search/search_screen.dart` | Search screen |
| `lib/screens/notifications/notifications_screen.dart` | Notifications screen |
| `lib/screens/notifications/widgets/notification_tile.dart` | Notification row |
| `lib/screens/categories/categories_screen.dart` | Categories screen |
| `lib/routes/additional_routes.dart` | Route names and `tryGenerate` for the three screens |
| `lib/state/technician_search_controller.dart` | Search state and matching |
| `lib/state/notifications_controller.dart` | Notifications state |
| `lib/data/notifications_repository.dart` | `NotificationsRepository` + in-memory mock |
| `lib/data/mock_notifications.dart` | Dummy notifications |
| `lib/models/app_notification.dart` | Notification model |
| `lib/models/category_selection.dart` | Return value of the Categories route |
| `test/additional_screens_test.dart` | Widget tests (not executed) |
| `docs/ahmed_additional_screens.md`, `docs/AHMED_INTEGRATION_NOTES.md` | Documentation |
| `docs/screenshots/ahmed/*`, `tool/make_*.py` | Design references and screenshot tooling |

## 2. Modified shared files (each is minimal)

| File | Owner area | Change | Reason |
|---|---|---|---|
| `lib/routes/app_routes.dart` | Navigation | Added optional param `notificationsRepository`; at the top of `onGenerateRoute`, a call to `AdditionalRoutes.tryGenerate` that returns early when it matches | Register the 3 routes without changing the existing routing |
| `lib/app.dart` | App | Added optional field `notificationsRepository` and passed it on | Lets tests and the team inject the notifications repository. Optional, defaults to null |
| `lib/screens/home/home_screen.dart` | Home | Bell opens `/notifications`; header gets `onOpenSearch`; *Services* header gets **See all**; new `_openSearch`, `_openNotifications`, `_openCategories` | Entry points and the category return value |
| `lib/screens/home/widgets/home_header.dart` | Home | New optional `onOpenSearch`; shows a search icon only when it is non-null | Entry point to Search |
| `lib/state/home_controller.dart` | Home | New `selectCategory(String?)` | Apply the category returned by Categories without touching existing filter logic |
| `README.md` | Docs | Added a "Additional screens" section | How to reach and test the screens |

No change was made to onboarding, Details, theme files, shared widgets, models of other
areas, `pubspec.yaml` or any dependency.

## 3. Routes

| Route | Arguments | Result |
|---|---|---|
| `/search` | none | none |
| `/notifications` | none | none |
| `/categories` | optional `String` (active category id) | `CategorySelection?` (`null` = back) |

Names are constants in `AdditionalRoutes`. If the team moves to `go_router`, port only
`AdditionalRoutes.tryGenerate`; keep the arguments and the `CategorySelection` result.

## 4. Navigation connections

Home bell to Notifications. Home search icon to Search. Home *Services > See all* to
Categories, which pops a `CategorySelection` that Home applies with
`HomeController.selectCategory`. Search result to the existing `AppRoutes.technicianDetails`.

## 5. Shared components reused

`HomeRepository` / `MockHomeRepository` / `HomeData`, `Technician`, `ServiceCategory`,
`TechnicianCard`, `CategoryTile`, `StateView`, `showMessage` (not used by the new screens,
which build their own SnackBars to add an Undo action), `AppTheme`, `AppColors`,
`AppDimens`, `AppRoutes.technicianDetails`.

## 6. Dependencies on other developers

* **Details (Ahmed Yasser):** Search relies on route `/technician` taking a `Technician`.
* **Home (Adham Ehab):** the three edits in Section 2. If Home is rewritten, keep the
  `onOpenSearch` and `onNotifications` hooks, the *See all* action and `selectCategory`.
* **Data layer (Omar):** not merged into this base. His `Technician` model differs from
  the one Home uses. No notifications model exists there. When merged, re-point
  `HomeRepository`-based access and decide which `Technician` wins.
* **Navigation review (3azzam):** three new routes plus one `CategorySelection` result.
* **Theme / widgets (Mohamed Abdallah):** only existing tokens are used. The new screens
  use `AppDimens` values with a little arithmetic (chip row height, grid extents).
* **UX polish (Youssef):** his `ux_states.dart` is not merged here, so the screens use
  the existing `StateView`. Swap if his widgets become the standard.

## 7. Remaining integration work

1. Run `flutter pub get`, `flutter analyze` and `flutter test`, and fix anything reported.
2. Capture `*_app.png` screenshots and run `tool/make_comparisons.py`.
3. Optional: show the unread count on the Home bell once Home and Notifications share
   state (for example via the team's chosen state management).
4. Optional: let notifications open the related technician or booking once Bookings exist.
5. The existing test `no overflow on a small phone with large text` should be re-run,
   because the Home header gained one icon.
