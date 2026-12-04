# Additional Screens: Search, Notifications and Categories

**Project:** SAN3A (HIRAFY), On-Demand Home Services, Flutter Phase 2 (UI only, mock data)
**Author:** Ahmed Abdelaal (241008632)
**Scope:** additional screens, their navigation elements and their documentation

> **Verification status.** The Flutter SDK was not available while this work was
> produced, so the code has **not** been compiled, analysed or run, and the widget tests
> in `test/additional_screens_test.dart` have **not** been executed. Section 8 lists what
> must be run before submission. The Design vs. App screenshots are covered in Section 9.

## 1. Introduction

The SAN3A application is being built by a team of ten, each member owning one area (Home,
Details, Profile, theme, data layer, and so on). This document covers the area that
belongs to the author: the **additional screens that no other member owns**, the
navigation elements that open them, and their documentation.

The existing project already provides the Home screen (categories grid, offers,
technicians list, in-place search), the Technician Details screen, a bottom navigation
shell, a `HomeRepository` with mock data, and a light/dark theme. Inspection showed
three real gaps:

| Gap found in the existing app | Evidence |
|---|---|
| No dedicated search screen. Home only filters its own list. | `HomeHeader` search field calls `HomeController.search`. |
| No notifications screen. The bell only showed a SnackBar. | `home_screen.dart`: `showMessage(context, 'You have no new notifications')`. |
| No categories screen. Home shows a grid but has no "see all" destination. | `SectionHeader(title: 'Services')` had no action. |

All three were implemented. No other screen was built. Bookings, Chat and Profile tabs,
onboarding, login, cart and saved items were left untouched because they belong to other
members.

## 2. Additional Screens Overview

| # | Screen | Route | Purpose |
|---|---|---|---|
| 1 | Search | `/search` | Find technicians by name, profession or service |
| 2 | Notifications | `/notifications` | Read, mark and clear in-app notifications |
| 3 | Categories ("All services") | `/categories` | Browse all services and pick one for Home |

## 3. Individual Screen Documentation

### 3.1 Search

* **Purpose.** Full-screen search for technicians, with an optional service filter.
* **Main UI elements.** AppBar, search `TextField` with clear button, horizontally
  scrolling service chips, result count, result cards, "Find a technician" prompt,
  "No results found" empty state, loading and error states.
* **Flutter widgets.** `Scaffold`, `AppBar`, `TextField`, `ValueListenableBuilder`,
  `ListView.separated` (chips), `ChoiceChip`, `ListView.builder` (results),
  `ListenableBuilder`, and the shared `TechnicianCard` and `StateView`.
* **User interactions.** Typing filters live. A word matches when it appears in the
  technician name, profession or service category name, and every word must match
  (`plumb` finds both plumbers, `ac technician` finds the AC technician). Tapping a chip
  adds a service filter, tapping it again removes it. The clear button resets both.
  Results are sorted by distance, the same order Home uses.
* **Navigation.** Opened from Home. Tapping a result calls
  `Navigator.pushNamed(AppRoutes.technicianDetails, arguments: technician)`, so the
  existing Details screen is reused. Back from Details returns to Search with the query
  intact.
* **Data source.** `HomeRepository.fetchHome()` (mock). No second data source.
* **Files.** `lib/screens/search/search_screen.dart` (UI),
  `lib/state/technician_search_controller.dart` (state and matching).
* **Route.** `AdditionalRoutes.search` = `/search`.

### 3.2 Notifications

* **Purpose.** Show the user's notifications and their read state.
* **Main UI elements.** AppBar with *Mark all as read* and *Clear all* actions, *All* and
  *Unread (n)* filter chips, notification cards, empty state, "all caught up" state,
  loading and error states.
* **Flutter widgets.** `Scaffold`, `AppBar`, `IconButton`, `ChoiceChip`,
  `AnimatedSwitcher`, `ListView.builder`, `Card`, `InkWell`, `CircleAvatar`, `Semantics`,
  `AlertDialog`, `SnackBar` with `SnackBarAction`, and the shared `StateView`.
* **Read versus unread.** Unread cards are tinted, have a bold title and a dot. Read
  cards use the plain card style.
* **User interactions.**
  * Tap an unread notification: it becomes read and a SnackBar offers **Undo**.
  * *Mark all as read*: marks everything and reports how many changed. The button is
    disabled when nothing is unread.
  * *Unread* filter: shows only unread items, or "You are all caught up".
  * *Clear all*: asks for confirmation in a dialog, then shows the empty state
    "No notifications yet".
* **Navigation.** Opened from the bell icon on Home. System or AppBar back returns to Home.
* **Data source.** `NotificationsRepository` with `MockNotificationsRepository`. The mock
  keeps its list in memory, so read state survives leaving and reopening the screen
  during one session. Data comes from `lib/data/mock_notifications.dart` (six
  notifications about requests, offers, bookings, inspection, payment and a promotion).
  There is no API, Firebase or push service.
* **Model.** `lib/models/app_notification.dart` follows the `notifications` entity of the
  report (type, title, body, is_read, created_at).
* **Files.** `lib/screens/notifications/notifications_screen.dart`,
  `lib/screens/notifications/widgets/notification_tile.dart`,
  `lib/state/notifications_controller.dart`, `lib/data/notifications_repository.dart`,
  `lib/data/mock_notifications.dart`, `lib/models/app_notification.dart`.
* **Route.** `AdditionalRoutes.notifications` = `/notifications`.

### 3.3 Categories

* **Purpose.** Show every service category and let the user choose one for Home.
* **Main UI elements.** AppBar titled "All services", intro text, grid of category tiles
  with a technician count under each, optional *Clear filter* action, loading and error
  states.
* **Flutter widgets.** `Scaffold`, `AppBar`, `TextButton`, `FutureBuilder`,
  `GridView.builder` with `SliverGridDelegateWithMaxCrossAxisExtent`, and the existing
  shared `CategoryTile`.
* **User interactions.** Tapping a tile returns that category. Tapping the category that
  is already active returns "no category", which clears the filter. *Clear filter*
  does the same.
* **Navigation and return value.** See Section 4.3. The screen never filters anything
  itself.
* **Data source.** `HomeRepository.fetchHome()` (categories and technicians, mock).
* **Files.** `lib/screens/categories/categories_screen.dart`,
  `lib/models/category_selection.dart`.
* **Route.** `AdditionalRoutes.categories` = `/categories`.

## 4. Navigation Elements

### 4.1 Opening the screens

| Screen | Entry point on Home | Code |
|---|---|---|
| Search | New search icon (`Icons.manage_search`) in the green header | `HomeHeader.onOpenSearch` then `Navigator.pushNamed(AdditionalRoutes.search)` |
| Notifications | Existing bell icon in the header | `HomeHeader.onNotifications` then `Navigator.pushNamed(AdditionalRoutes.notifications)` |
| Categories | New **See all** action next to the *Services* title | `SectionHeader.onAction` then `Navigator.pushNamed<CategorySelection>(AdditionalRoutes.categories)` |

All three are pushed on top of the shell, so the bottom navigation bar and the Home scroll
position are preserved underneath.

### 4.2 Back navigation

All screens use `AppBar` with the automatic back button, so system back and the AppBar
arrow both work. Search to Details uses the existing route, so Back from Details returns
to Search.

### 4.3 Returning values (Home integration contract)

The Categories route resolves with a `CategorySelection?`:

| Result | Meaning | Home does |
|---|---|---|
| `null` | User went back | nothing |
| `CategorySelection('plumbing')` | User picked a category | `HomeController.selectCategory('plumbing')` |
| `CategorySelection(null)` | User cleared the filter | `HomeController.selectCategory(null)` |

Home passes its active category id as the route argument so the grid highlights it.
`HomeController.selectCategory(String?)` is the only new method on Home's controller.

### 4.4 Tabs and drawer

The app has a bottom `NavigationBar` (Home, Bookings, Chat, Profile) and no drawer. None
of those entries is changed: the three screens are secondary pages reached from Home.
If a drawer is added later, it only needs `Navigator.pushNamed` with the route names
above.

## 5. Integration with Other Team Components

| Reused item | Owner area | Used by |
|---|---|---|
| `HomeRepository`, `MockHomeRepository`, `HomeData` | Home / data | Search, Categories |
| `Technician`, `ServiceCategory` models | Home / data | Search, Categories |
| `TechnicianCard`, `CategoryTile`, `StateView`, `showMessage` widgets | Shared widgets | all three |
| `AppTheme`, `AppColors`, `AppDimens` | Design system | all three (no hard-coded colors) |
| `AppRoutes.technicianDetails` and `TechnicianDetailsScreen` | Details | Search |
| `HomeController`, `HomeScreen`, `HomeHeader` | Home | integration points (Section 4.1, 4.3) |

**Dependencies and honest limits**

* The base project is the Home project (`san3a_home`). The separate **data layer**
  (`data_layer.zip`, Cubit based, different `Technician` model) and the **UX polish
  files** (`SAN3A_UI_UX_Polish_Files.zip`, different theme folder) are not merged into it
  yet. They were not used, to avoid a second architecture. When the team merges them,
  `NotificationsRepository` and the search/categories data access are the two places to
  re-point.
* The data layer has no notifications model. `AppNotification` is therefore new and sized
  to the report's `notifications` entity.
* Search and Categories call `fetchHome()` again instead of receiving Home's data. This is
  correct but loads the data twice, and is acceptable with a mock.
* The Home bell shows a plain badge dot. It does not show the unread count because Home
  and Notifications do not share state yet.

## 6. File Structure

| Screen | Dart File | Route | Main Widgets | Description |
|---|---|---|---|---|
| Search | `lib/screens/search/search_screen.dart` | `/search` | `TextField`, `ChoiceChip`, `ListView.builder`, `TechnicianCard` | Live search with service filter |
| Notifications | `lib/screens/notifications/notifications_screen.dart` | `/notifications` | `ChoiceChip`, `ListView.builder`, `AlertDialog`, `SnackBar` | Read/unread list, mark all, clear all |
| Notifications tile | `lib/screens/notifications/widgets/notification_tile.dart` | n/a | `Card`, `InkWell`, `CircleAvatar` | One notification row |
| Categories | `lib/screens/categories/categories_screen.dart` | `/categories` | `GridView.builder`, `CategoryTile`, `FutureBuilder` | All services, returns a selection |

Supporting files: `lib/routes/additional_routes.dart`,
`lib/state/technician_search_controller.dart`, `lib/state/notifications_controller.dart`,
`lib/data/notifications_repository.dart`, `lib/data/mock_notifications.dart`,
`lib/models/app_notification.dart`, `lib/models/category_selection.dart`.

## 7. Conclusion

The three missing secondary screens of the SAN3A customer app were added: a search with
service filtering, a notifications centre with read/unread handling, and a categories
screen that drives Home's existing filter through a small, documented return value. The
work reuses the existing repository, models, widgets and theme, adds no dependency, and
changes shared files only at the four integration points listed in
`AHMED_INTEGRATION_NOTES.md`. It also supports the report's functional requirement of
status tracking and notifications and its `notifications` entity.

## 8. Testing

| Check | Status |
|---|---|
| `flutter analyze` | **Not run** (no SDK available) |
| `flutter test` (includes `test/additional_screens_test.dart`) | **Not run** |
| Manual run on emulator or device | **Not done** |

`test/additional_screens_test.dart` contains four widget tests written to cover:
opening Search from Home, search results, navigation to Details and back, the no-results
state, notification read/unread, Mark all as read, the Unread filter, Clear all, and
category selection returning to Home with the filter applied. They are written but
unverified, so a compile error or a failing expectation is possible. Run
`flutter analyze` and `flutter test` first and fix anything they report.

Manual checklist: open each screen from Home; back from each; type in Search and open a
result; search `zzzz`; tap a notification and Undo; Mark all as read; Clear all; pick a
category and confirm Home filters; open Categories again and confirm the tile is
highlighted; repeat in dark theme and at a small width.

## 9. Design vs. App Screenshots

Stored in `docs/screenshots/ahmed/`.

| Screen | Design | App | Comparison |
|---|---|---|---|
| Search | `search_design.png` (included) | `search_app.png` (not captured) | built by `tool/make_comparisons.py` |
| Notifications | `notifications_design.png` (included) | `notifications_app.png` (not captured) | same |
| Categories | `categories_design.png` (included) | `categories_app.png` (not captured) | same |

The report only links the Figma file and has no frames for these screens, so the design
images are labelled **Proposed Design References** and are not official designs. The app
screenshots must be captured from a running build; see
`docs/screenshots/ahmed/README.md`.
