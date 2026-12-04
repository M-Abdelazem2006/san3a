# SAN3A — Phase 2 Audit Report

| Field | Value |
|---|---|
| Project | SAN3A (صنعة) — On-Demand Home Services |
| Repository | `D:\San3a\san3a` (`https://github.com/M-Abdelazem2006/san3a.git`) |
| Audit type | Read-only compliance audit (no source, folder, asset, or Git changes) |
| Audit date | 2026-12-04 |
| Requirement source | `C:\Users\EL-YaMaMa\Downloads\phase 2.pdf` (4 pages, parsed) |
| Report file | `PHASE_2_AUDIT_REPORT.md` (only file created) |

> **Read-only notice.** No `lib/`, `test/`, `assets/`, `docs/`, `pubspec.yaml`, `README.md`, or Git history was modified. This report is the only artifact produced. Any fix below is a recommendation, not an applied change.

---

## A. Executive Summary

**Verdict: the project has a substantial, well-organized Flutter UI, but it is not submission-ready for Phase 2.** The implementation is far ahead of the documentation and Git workflow, and there is at least one high-confidence compile-blocking type error that prevents `flutter analyze`, `flutter test`, and `flutter run` from succeeding as committed.

**Headline findings**

1. **Build blocker (critical).** `lib/core/widgets/ux_states.dart:145` passes a `num` expression to `Duration(milliseconds:)`, which requires `int`:
   ```dart
   duration: Duration(milliseconds: 280 + (index * 70).clamp(0, 350)),
   ```
   `int.clamp(...)` returns `num` and `int.operator +` returns `num` (confirmed in the Dart 3.14 core docs). Dart has no implicit `num → int` downcast, so this is a compile-time error. The app cannot build until it is fixed (e.g. add `.toInt()`).
2. **Documentation does not match the code.** `docs/DESIGN_SYSTEM.md`, `docs/data_layer.md`, `docs/AHMED_INTEGRATION_NOTES.md`, and `docs/UX_POLISH_DOCUMENTATION.md` describe older paths, packages, and architectures that do not exist in the repository (details in Section E). This is the single largest Part 1 risk.
3. **Section 1.3 (screens mapping) is effectively absent.** Only three *proposed design reference* images exist. There are **no running-app screenshots** and **no side-by-side design-vs-app images** for any of the ~21 screens.
4. **Section 1.4 (team task distribution) is effectively absent.** No table of every member with name, ID, and owned screens/widgets/features. Only one name + ID exists in the docs (`Ahmed Abdelaal (241008632)`), plus a few first names in integration notes.
5. **Git/GitHub workflow fails the bonus criterion.** The repository has **one commit, one branch (`main`), one author** (`Mohamed <zam21893@gmail.com>`), no `.github/`, no feature branches, no PRs. `git ls-remote` shows only `refs/heads/main`. The GitHub web/API URL returns 404 (private or unavailable), so PR/contributor history is **NOT VERIFIABLE**.
6. **One screen is unreachable.** `AppRoutes.serviceDetails` has **0 external callers**; `ServiceDetailsScreen` is registered in the router but nothing navigates to it.
7. **The app is not directly runnable from the repo.** There are no `android/`, `ios/`, `web/`, or `.metadata` folders; `README.md` instructs `flutter create .` first. There is no `pubspec.lock` and no `.dart_tool/`, so dependencies were never resolved here.

**What is genuinely strong**

- Feature-first structure under `lib/features/` (42 files) with `core/`, `data/`, `state/` layers; ~8,008 Dart lines across 95 files.
- Centralized palette, typography, theme, spacing, radius, and size tokens; **0 raw `Color(0xFF...)` and 0 `fontSize:` literals inside `lib/features/`**.
- Central `onGenerateRoute` router with 19 routes, fade/slide transitions, typed arguments, and a graceful `_UnavailableScreen` fallback.
- Real mock data layer: 11 models, 7 mock datasets, 5 abstract repositories + `Mock*` implementations, `ListView.builder` / `GridView.builder`, form validation, SnackBars, dialogs, and state changes.
- Light/dark theme, splash widget, Hero logo animation, staggered list animations, empty/loading/error widgets.
- No `http`, `dio`, Firebase, SQLite, Hive, or `shared_preferences` anywhere — compliant with the "no APIs / no backend / mock data only" rule.

**Estimated grade**

| Scenario | Estimate |
|---|---|
| As submitted (build fails) | **~11 / 25** |
| One-line build fix only | **~16 / 25** |
| Build fix + P0/P1 remediation (docs, screenshots, Git, polish) | **~20 / 25** |

---

## B. Audit Scope, Sources & Method

### B.1 Official requirement source

The official Phase 2 brief was located and parsed:

- `C:\Users\EL-YaMaMa\Downloads\phase 2.pdf` — 4 pages, PDF 1.6, 201,968 bytes.
- Title: *Professional Training in Mobile Apps — Project Submission Phase 2*.
- Deliverable: *Flutter UI Implementation of the Phase 1 UI/UX Design (no APIs / no backend) & Updated Documentation*.
- Grading: **25 points = 20 base + 5 bonus**.

No copy of this PDF exists inside `D:\San3a\san3a`. A separate `Sanaa_App_SRS_v1.1.6.pdf` exists in Downloads but is the SRS, not the Phase 2 rubric, and was not used for scoring.

### B.2 Rubric extracted from the PDF

**Scope & rules**

- Continue from Phase 1: same app idea, system requirements, user flow, and UI/UX design. Any change must be justified in section 1.1.
- UI only: every screen of the design becomes a working Flutter app with full navigation.
- No APIs or backend: no REST APIs, `http`/`dio`, Firebase, or any remote/local database. All data must be mock data written in Dart.
- Runs clean: the app must build and run on an emulator or physical device without errors.

**Part 1 — Updated Documentation (4 points)**

| Section | Requirement | Points |
|---|---|---|
| 1.1 Phase 1 Updates | Short app summary + changelog of changes to requirements, screens, or design system after Phase 1 feedback | 1.0 |
| 1.2 Project Structure | Folder tree of `lib/` with a short explanation of each folder | 1.0 |
| 1.3 Screens Mapping | Name + side-by-side screenshot (design vs. running app) for **every** screen | 1.5 |
| 1.4 Team Task Distribution | Table of every member (name & ID) and the screens, widgets, and features each implemented | 0.5 |

**Part 2 — Flutter UI Implementation (16 points)**

| Section | Requirement | Points |
|---|---|---|
| 2.1 Screens Implementation | All Phase 1 screens built in Flutter and match the approved design (layout, spacing, colors, icons, images) | 6.0 |
| 2.2 Navigation & User Flow | Every screen-to-screen transition works (Navigator / named routes / `go_router`), including back navigation, bottom nav, tabs, or drawer | 3.0 |
| 2.3 Design System in Code | Palette and typography defined once in `ThemeData` / `ColorScheme` / `TextTheme` / constants; no hard-coded colors or font sizes scattered across screens | 2.0 |
| 2.4 Reusable Widgets | Repeated buttons, cards, text fields, list items, and app bars extracted into parameterized custom widgets | 2.0 |
| 2.5 Mock Data & Interactions | Dart models + local dummy lists; `ListView.builder` / `GridView.builder`; form validation; SnackBar/dialog/state feedback instead of API calls | 2.0 |
| 2.6 Assets & Responsiveness | Images, icons, fonts registered in `pubspec.yaml`; works on different screen sizes with no overflow errors | 1.0 |

**Bonus — Professionalism in Implementation (5 points)**

| Section | Requirement | Points |
|---|---|---|
| B.1 Clean Code & Architecture | Feature-first or layered structure, consistent naming, `const` constructors, small widgets, `flutter analyze` with zero warnings | 1.5 |
| B.2 Git & GitHub Workflow | One shared repo, meaningful commits from every member, feature branches/PRs, README with app description, screenshots, and how to run | 1.5 |
| B.3 UI Polish & UX Details | Smooth animations (Hero, `AnimatedContainer`, page transitions), splash screen + custom app icon, light/dark theme, empty/loading/error states | 1.0 |
| B.4 Ready for Backend | Simple state management (`setState`, Provider/Cubit) and a separate data/repository layer serving mock data, so APIs can be plugged in later | 1.0 |

### B.3 Method

- Recursive file tree inspection of the repository (excluding `.git` internals).
- Full read of `pubspec.yaml`, `analysis_options.yaml`, `.gitignore`, `README.md`, every `docs/` file, and all 95 `lib/` Dart files (screens, widgets, theme, routes, models, mock data, repositories, controllers).
- Full read of both test files.
- Static cross-referencing: route definitions vs. call sites, widget definitions vs. usages, tokens vs. literals, docs claims vs. filesystem/dependencies.
- Read-only Git inspection: `git log --all`, `git show-ref`, `git branch -a`, `git rev-list --count`, `git shortlog`, `git ls-remote origin`.
- Read-only GitHub inspection attempts: web page and REST API (`/repos`, `/branches`, `/pulls`, `/contributors`).
- PDF text extraction via a local Python script (zlib stream decompression) because no PDF library or Flutter SDK was installed.

**Explicit limits**

- Flutter and Dart SDKs are **not installed** on this machine (`flutter --version` and `dart --version` both fail with `CommandNotFoundException`; common install paths searched, none found). Therefore `flutter pub get`, `flutter analyze`, `flutter test`, and any build/run were **not executed**.
- The GitHub repository is not publicly readable (web/API 404), so remote PRs, contributors, and branch protections are **NOT VERIFIABLE**.
- Phase 1 design files/frames are not in the repository, so "match the approved design" (2.1) and side-by-side mapping (1.3) are **NOT VERIFIABLE** beyond the three proposed reference images.

---

## C. Verification Log

### C.1 Commands attempted

| Command | Result | Evidence |
|---|---|---|
| `flutter --version` | **FAILED** — `CommandNotFoundException` | Flutter not on `PATH` |
| `dart --version` | **FAILED** — `CommandNotFoundException` | Dart not on `PATH` |
| Recursive search for `flutter.bat` in user/program/`D:\` paths | **No result** | SDK not installed |
| `flutter pub get` | **NOT RUN** | No SDK |
| `flutter analyze` | **NOT RUN** | No SDK |
| `flutter test` | **NOT RUN** | No SDK |
| `flutter build` / `flutter run` | **NOT RUN** | No SDK + no platform folders |
| `git log --all`, `git show-ref`, `git branch -a` | **RUN (read-only)** | See C.3 |
| `git ls-remote origin` | **RUN (read-only)** | Only `HEAD` + `refs/heads/main` |
| GitHub web/API requests | **404** | Private/unavailable repo |
| PDF parse of `phase 2.pdf` | **RUN (local)** | 4 pages, rubric extracted |

### C.2 Static build-blocker analysis (high confidence)

`lib/core/widgets/ux_states.dart:145`:

```dart
duration: Duration(milliseconds: 280 + (index * 70).clamp(0, 350)),
```

Dart 3.14 core API confirms:

- `int.clamp(num lowerLimit, num upperLimit) → num` (inherited from `num`).
- `int.operator +(num other) → num` (inherited from `num`).
- `Duration({int milliseconds = 0, ...})` requires `int`.

There is no implicit `num → int` downcast in null-safe Dart 3. **Result: compile-time error**, so `flutter analyze` would report an error and `flutter test` / `flutter run` would fail to compile. This is the highest-priority defect.

Additional compatibility risk: the code uses `CardThemeData` (`app_theme.dart:95`) and `Color.withValues(...)` (`app_theme.dart:119`, `:167`), which require Flutter ≥ 3.27, while `pubspec.yaml:7` declares `sdk: '>=3.4.0 <4.0.0'` (Flutter 3.22-era). On the declared minimum SDK the project would not compile; on a current SDK it would. The `pubspec.yaml` constraint should be raised (e.g. `>=3.6.0 <4.0.0`) or the APIs back-ported.

### C.3 Git evidence

```
Commit:  299934617f8f8214341abe8d3d85a5824ee41e3b
Author:  Mohamed <zam21893@gmail.com>
Date:    2026-12-04 16:46:45 +0200
Subject: feat: integrate unified SAN3A Phase 2 Flutter UI

Branches (local + remote): main only
Commit count: 1
Authors: Mohamed (1)
.github/: missing
```

`git ls-remote origin` returned only:

```
2999346...  HEAD
2999346...  refs/heads/main
```

So there are no remote feature branches and no remote commits beyond the single initial commit.

### C.4 Runtime/scaffolding evidence

| Item | Status |
|---|---|
| `android/`, `ios/`, `web/`, `windows/`, `macos/`, `linux/` | **MISSING** |
| `.metadata` | **MISSING** |
| `pubspec.lock` | **MISSING** |
| `.dart_tool/` | **MISSING** |
| `assets/images/san3a_logo.png` | **EXISTS** — 110,598 bytes, valid PNG signature, 450×450 |
| Other assets (`assets/icons/`, `assets/onboarding/`) | **MISSING** |
| Custom fonts | **NONE** (no `fonts:` block) |
| App icon / native splash config | **NONE** (no platform folders, no launcher/splash packages) |

---

## D. Compliance Matrix

> Status values: **PASS** = verified present and adequate; **PARTIAL** = present but incomplete or unverifiable; **FAIL** = absent or materially non-compliant; **NOT VERIFIABLE** = cannot be confirmed with available evidence.

| Requirement | Maximum Points | Status | Evidence | Missing Work | Priority |
|---|---:|---|---|---|---|
| **1.1 Phase 1 Updates** | 1.0 | **FAIL** | `README.md:1-3` describes the app, but there is no Phase 1 summary/changelog after feedback. `docs/ahmed_additional_screens.md:24-32` has a "gaps found" table, not a changelog. | Add a "1.1 Phase 1 Updates" section: app summary + explicit changelog of requirement/screen/design-system changes after Phase 1 feedback. | P0 |
| **1.2 Project Structure** | 1.0 | **PASS** | `README.md:21-32` gives an accurate `lib/` tree and explains `core/`, `data/`, `state/`, `features/`; matches the actual filesystem. | Align the stale `docs/DESIGN_SYSTEM.md` and `docs/data_layer.md` with the real structure. | P1 |
| **1.3 Screens Mapping** | 1.5 | **FAIL** | `docs/screenshots/ahmed/` has only 3 `*_design.png` (720×1520) proposed references. `docs/screenshots/ahmed/README.md:9-18` explicitly says `*_app.png` are "not included" and no comparison images exist. No mapping table for ~21 screens. | Capture a running-app screenshot for every screen; pair each with its Phase 1 design; add a name + side-by-side table. | P0 |
| **1.4 Team Task Distribution** | 0.5 | **FAIL** | No member table. Only `docs/ahmed_additional_screens.md:4` has `Ahmed Abdelaal (241008632)`; `docs/AHMED_INTEGRATION_NOTES.md:65-75` gives first names/areas only (Ahmed Yasser, Adham Ehab, Mohamed Abdallah, Omar, 3azzam, Youssef). No IDs, no per-member screen/widget/feature mapping. | Add a table: every member's full name, student ID, and the screens/widgets/features they implemented. | P0 |
| **2.1 Screens Implementation** | 6.0 | **PARTIAL** | ~21 screens across `lib/features/` (42 files, ~8,008 LOC); substantial UI. **Cannot verify match to approved Phase 1 design** (no Phase 1 design file). `ServiceDetailsScreen` is unreachable (0 callers). Build blocker prevents runtime verification. | Provide Phase 1 design; wire Service Details; fix `ux_states.dart:145`; run and visually compare every screen. | P0 |
| **2.2 Navigation & User Flow** | 3.0 | **PARTIAL** | `lib/core/routes/app_router.dart` central `onGenerateRoute` with 19 routes and fade/slide transitions; `lib/features/shell/main_shell.dart:30-84` has a 4-tab `NavigationBar` (Home/Bookings/Chat/Profile); back navigation via `AppBar`; typed args with `_UnavailableScreen` fallback. **But** `AppRoutes.serviceDetails` has 0 external references. | Add an entry point to Service Details; verify every transition and back path on a device. | P0 |
| **2.3 Design System in Code** | 2.0 | **PARTIAL** | `lib/core/theme/app_colors.dart` (single palette), `app_typography.dart` (single `TextTheme`), `app_theme.dart` (`ThemeData`/`ColorScheme`), `app_constants.dart` (spacing/radius/sizes). **0** raw `Color(0xFF...)` and **0** `fontSize:` in `lib/features/`; 158 `AppSpacing.*` uses. **But** 9 raw `EdgeInsets.*` literals, 3 `BorderRadius.circular(n)` literals, `home_header.dart:122` uses raw `TextField`, and `service_details_screen.dart:20-46` hardcodes 150/72/18/14/8. | Replace remaining literals with tokens; route all inputs through `AppTextField`. | P1 |
| **2.4 Reusable Widgets** | 2.0 | **PARTIAL** | `lib/core/widgets/` contains `AppButton`, `AppTextField`, `AppCard`, `StateView`, `AppEmptyWidget`, `SectionHeader`, `ResponsiveBody`, `AppLogo`, `AnimatedListItem`, `AuthFooterLink`. **But** `AppAppBar`, `AppErrorWidget`, `AppLoadingWidget`, `ServiceCategoryCard`, and `ProviderCard` have **0 external uses**; many screens use raw `FilledButton`, `TextFormField`, or `TextField` (`addresses_screen.dart:155-178`, `edit_profile_screen.dart:93-124`, `chat_room_screen.dart:115`). | Adopt the shared widgets everywhere; delete or use the dead ones. | P1 |
| **2.5 Mock Data & Interactions** | 2.0 | **PASS** | 11 models in `lib/data/models/`; 7 mock datasets in `lib/data/mock/`; 5 abstract repositories + `Mock*` impls in `lib/data/repositories/`; `ListView.builder` / `GridView.builder` in home, search, bookings, chat, notifications, categories; form validators; SnackBars, dialogs, and state changes throughout. No network/DB imports. | Add widget tests for the main flows. | P2 |
| **2.6 Assets & Responsiveness** | 1.0 | **PARTIAL** | `pubspec.yaml:19-22` registers only `assets/images/`; only `san3a_logo.png` exists. No custom fonts/icons. `ConstrainedBox(maxWidth)`, `SafeArea`, scroll views, `Expanded`/`Flexible` are used. **But** several hardcoded sizes and no runtime overflow verification (no SDK). | Register fonts/icons; test small and large screens; fix any overflow. | P1 |
| **B.1 Clean Code & Architecture** | 1.5 | **PARTIAL** | Feature-first `lib/features/` + `core/`/`data/`/`state/`; consistent naming; many `const` constructors; small widgets. **But** `ux_states.dart:145` is a compile error; dead shared widgets; docs describe a different codebase; `flutter analyze` not run. | Fix the type error; run `flutter analyze` to zero warnings; remove dead code; update docs. | P0 |
| **B.2 Git & GitHub Workflow** | 1.5 | **FAIL** | 1 commit, 1 branch (`main`), 1 author (`Mohamed`), no `.github/`, no PRs, no feature branches. `git ls-remote` shows only `main`. GitHub web/API 404. README has no screenshots and requires `flutter create .` before running. | Add meaningful per-member commits, feature branches and PRs, README screenshots, and a public repo link. | P0 |
| **B.3 UI Polish & UX Details** | 1.0 | **PARTIAL** | `AppLogo` uses `Hero`; router uses fade/slide page transitions; splash widget exists; light/dark `ThemeMode`; `AppEmptyWidget`/`StateView`/loading states; `AnimatedListItem` staggered animation; SnackBars/dialogs. **Missing** custom app icon and native splash (no platform folders/packages). | Add a launcher icon and native splash; use error/loading states consistently. | P1 |
| **B.4 Ready for Backend** | 1.0 | **PASS** | `lib/state/` has 7 `ChangeNotifier` controllers; `lib/data/repositories/` has abstract contracts + `Mock*` implementations; models are separate; UI mostly depends on repository abstractions. | Keep screens off direct mock imports; add an `Api*` implementation later. | P2 |

---

## E. Part 1 — Documentation Findings (1.1–1.4)

### 1.1 Phase 1 Updates — FAIL (0 / 1.0)

What exists:

- `README.md:1-3` gives a one-line description: *"Unified Flutter UI implementation for SAN3A using pure Dart mock data (no REST APIs, no backend, no database)."*
- `docs/ahmed_additional_screens.md:24-32` lists three gaps found in the pre-merge Home project.

What is missing:

- No short Phase 1 app summary (idea, target users, core flow, screens delivered in Phase 1).
- No changelog of changes to **requirements**, **screens**, or **design system** after Phase 1 feedback.
- No justification for architectural/design changes between Phase 1 and Phase 2.

**Action:** add a dedicated section with two parts: (a) 1-paragraph Phase 1 summary; (b) a dated changelog table (`Area | Phase 1 | Phase 2 | Why changed`).

### 1.2 Project Structure — PASS (1.0 / 1.0)

`README.md:21-32` accurately documents the real structure:

```
lib/
├── main.dart, app.dart
├── core/constants/   (spacing, radius, sizes, strings, assets)
├── core/theme/       (AppColors, AppTypography, AppTheme)
├── core/routes/      (AppRoutes, AppRouter)
├── core/utils/       (Validators, feedback helpers)
├── core/widgets/     (shared UI)
├── data/models/      (domain models)
├── data/mock/        (Dart mock datasets)
├── data/repositories/(abstract + Mock implementations)
├── state/            (ChangeNotifier controllers)
└── features/         (feature-first screens)
```

This matches the filesystem (95 Dart files: 42 feature, 20 core, 24 data, 7 state, plus `main.dart`/`app.dart`). Minor deduction risk only because two other docs contradict this tree (see E.5).

### 1.3 Screens Mapping — FAIL (0 / 1.5)

What exists:

- `docs/screenshots/ahmed/search_design.png`, `notifications_design.png`, `categories_design.png` — all 720×1520.
- `docs/screenshots/ahmed/README.md` labels them **"Proposed Design References"**, not official Figma frames.

What is missing:

- No `*_app.png` running-app screenshots. The README says: *"They were not captured because the environment that produced this delivery had no Flutter SDK... No runtime screenshot has been faked."*
- No `*_comparison.png` side-by-side images.
- No mapping table covering every screen.
- The referenced tooling (`tool/make_design_references.py`, `tool/make_comparisons.py`) does not exist — there is no `tool/` directory.

**Action:** after the build fix, run the app and capture every screen (light and dark, portrait), pair each with its Phase 1 design, and add a table:

| # | Screen | Route | Design image | App image | Side-by-side |
|---|---|---|---|---|---|

### 1.4 Team Task Distribution — FAIL (0 / 0.5)

What exists:

- `docs/ahmed_additional_screens.md:4`: **Ahmed Abdelaal (241008632)**.
- `docs/AHMED_INTEGRATION_NOTES.md:65-75`: area names only — Ahmed Yasser (Details), Adham Ehab (Home), Mohamed Abdallah (Theme/widgets), Omar (Data layer), 3azzam (Navigation review), Youssef (UX polish).
- The same doc says the app is built by *"a team of ten"* (`docs/ahmed_additional_screens.md:14`).

What is missing:

- No full-name + student-ID table for all ten members.
- No per-member list of screens, widgets, and features actually implemented.
- No mapping from the current merged code to individual owners.

**Action:** add the required table. Do not invent IDs — collect them from the team.

### 1.5 Documentation consistency audit (important risk)

The `docs/` folder largely describes a **different, pre-merge codebase**. A grader reading it will see contradictions.

| Document | Claim | Reality |
|---|---|---|
| `docs/DESIGN_SYSTEM.md:26-31` | Shared widgets live in `lib/shared/widgets/`; `StatusChip` is in `app_app_bar.dart` | Actual path is `lib/core/widgets/`; `StatusChip` is in `lib/features/details/widgets/detail_widgets.dart`; `app_app_bar.dart` contains `BookingStatusChip` |
| `docs/DESIGN_SYSTEM.md:44-47` | Depends on `google_fonts: ^6.2.1` and Cairo font | `pubspec.yaml` has only `flutter`, `cupertino_icons`, `flutter_lints`; no `google_fonts`, no Cairo |
| `docs/data_layer.md:5-23` | UI → **Cubit** (`lib/logic`) → Repository; `lib/data/app_repositories.dart`; `flutter_bloc` | Actual code uses `ChangeNotifier` in `lib/state/`; no `lib/logic/`, no `app_repositories.dart`, no `flutter_bloc` |
| `docs/data_layer.md:29-39` | Models: `ServiceType`, `Governorate`, `City`, `Customer`, `ServiceRequest`, `Inspection`, `Review`, `TechnicianRegistration`, `JobRecord` | Actual models are `AppUser`, `Technician`, `ServiceCategory`, `HomeService`, `Booking`, `InspectionReport`, `ChatThread`, `AppNotification`, `UserProfile`, `SavedProvider`, `SavedAddress` |
| `docs/UX_POLISH_DOCUMENTATION.md:5-7` | Uses `flutter_svg`, `flutter_screenutil`, `flutter_launcher_icons`, `flutter_native_splash`; `assets/icons/`, `assets/onboarding/` | None of these packages or folders exist |
| `docs/UX_POLISH_DOCUMENTATION.md:16` | Native splash screen + custom app icon configured | No platform folders, no launcher/splash config |
| `docs/AHMED_INTEGRATION_NOTES.md:10-23` | Files under `lib/screens/`, `lib/routes/`, `lib/models/`; `AdditionalRoutes`; `AppDimens` | Actual paths are `lib/features/`, `lib/core/routes/`, `lib/data/models/`; no `AdditionalRoutes`, no `AppDimens` |
| `docs/AHMED_INTEGRATION_NOTES.md:21` | `test/additional_screens_test.dart` | File does not exist (only `app_smoke_test.dart` and `validators_test.dart`) |
| `docs/ahmed_additional_screens.md:215-225` | Widget tests and screenshots "to capture" | Tests never executed; screenshots never captured |

**Action:** either rewrite the docs to match the merged code, or clearly mark them as historical Phase 1 integration notes and put the current architecture in `README.md` / a new `docs/ARCHITECTURE.md`.

---

## F. Part 2 & Bonus — Implementation Findings

### 2.1 Screens Implementation — PARTIAL (≈4.0 / 6.0)

**Screen inventory (21 screens):**

| # | Screen | Route | File | Reachable |
|---|---|---|---|---|
| 1 | Splash | `/` | `features/splash/splash_screen.dart` | Yes (initial route) |
| 2 | Onboarding | `/onboarding` | `features/onboarding/onboarding_screen.dart` | Yes (splash) |
| 3 | Login | `/login` | `features/auth/login_screen.dart` | Yes |
| 4 | Register | `/register` | `features/auth/register_screen.dart` | Yes |
| 5 | Home tab | `/home` | `features/home/home_screen.dart` | Yes (shell) |
| 6 | Bookings tab | — | `features/bookings/bookings_screen.dart` | Yes (shell) |
| 7 | Chat list tab | — | `features/chat/chat_list_screen.dart` | Yes (shell) |
| 8 | Profile tab | `/profile` | `features/account/profile_screen.dart` | Yes (shell) |
| 9 | Search | `/search` | `features/search/search_screen.dart` | Yes (home header) |
| 10 | Categories | `/categories` | `features/categories/categories_screen.dart` | Yes (home "See all") |
| 11 | Notifications | `/notifications` | `features/notifications/notifications_screen.dart` | Yes (home bell) |
| 12 | Technician details | `/technician` | `features/details/technician_details_screen.dart` | Yes (home/search/saved) |
| 13 | Service details | `/service/details` | `features/details/service_details_screen.dart` | **NO — 0 callers** |
| 14 | Create request | `/request/create` | `features/bookings/create_request_screen.dart` | Yes |
| 15 | Booking details | `/booking/details` | `features/details/booking_details_screen.dart` | Yes |
| 16 | Inspection report | `/booking/inspection` | `features/details/inspection_report_screen.dart` | Yes (booking details) |
| 17 | Chat room | `/chat/room` | `features/chat/chat_room_screen.dart` | Yes |
| 18 | Edit profile | `/profile/edit` | `features/account/edit_profile_screen.dart` | Yes |
| 19 | Saved providers | `/saved` | `features/account/saved_providers_screen.dart` | Yes |
| 20 | Addresses | `/addresses` | `features/account/addresses_screen.dart` | Yes |
| 21 | Settings | `/settings` | `features/account/settings_screen.dart` | Yes |

**Strengths**

- Every major Phase 1 area has a real screen with meaningful UI, not placeholders.
- Screens use `Theme.of(context)` colors/text styles, `Card`, `ListView`, `GridView`, `SafeArea`, and scroll views.
- Empty/loading/error states exist for bookings, chat, notifications, saved providers, and addresses.

**Gaps**

- **Design parity is unverifiable** — no Phase 1 design file/frames in the repo.
- **Service Details is orphaned** — it exists and is routed but nothing opens it.
- **Build blocker** — the app cannot run as committed, so "screens match the running design" cannot be demonstrated.
- Some screens are thin: `ServiceDetailsScreen` is largely static; `InspectionReportScreen` is mostly presentational.

### 2.2 Navigation & User Flow — PARTIAL (≈2.25 / 3.0)

**Strengths**

- `lib/core/routes/app_router.dart` implements a central `onGenerateRoute` with 19 named routes.
- Fade transitions (`_fade`) and slide transitions (`_slide`) are implemented.
- Typed arguments are read from `RouteSettings.arguments`; missing/invalid args fall back to `_UnavailableScreen` with a "Go back and select an item" message.
- `lib/features/shell/main_shell.dart:30-84` provides a 4-tab `NavigationBar` with badges for active bookings and unread messages.
- Back navigation works through standard `AppBar` back buttons and `Navigator.pop`.
- Auth flow: Splash → Onboarding → Login/Register → Home; logout returns to Login with `pushNamedAndRemoveUntil`.

**Gaps**

- `AppRoutes.serviceDetails` has **0 external call sites**; the screen is unreachable.
- `AppRoutes.profile` has 0 external call sites, but Profile is a tab, so this is acceptable.
- The router is not exercised by any test other than the smoke test.
- No deep-link or drawer support (not required by the design, but worth noting).

**Action:** add a "View service details" entry point (e.g. from category/service cards), then walk every route on a device and record the result.

### 2.3 Design System in Code — PARTIAL (≈1.6 / 2.0)

**Strengths**

- `AppColors` is the single palette source; `AppTypography` is the single `TextTheme` source; `AppTheme` builds light/dark `ThemeData` from explicit `ColorScheme`s.
- `AppSpacing`, `AppRadius`, `AppSizes`, `AppDurations` centralize tokens.
- **0** raw `Color(0xFF...)` and **0** `fontSize:` literals inside `lib/features/` — a strong result.
- 158 `AppSpacing.*` references across features.

**Gaps**

- 9 raw numeric `EdgeInsets.*` literals and 3 `BorderRadius.circular(n)` literals remain in features.
- `home_header.dart:122` uses a raw `TextField` instead of `AppTextField`.
- `service_details_screen.dart:20-46` hardcodes `150`, `72`, `18`, `14`, `8`, and `BorderRadius.circular(16)`.
- `chat_room_screen.dart:88` hardcodes `maxWidth: 320`.
- `bookings_screen.dart:100` hardcodes `EdgeInsets.fromLTRB(16, 8, 16, 88)`.
- `AppTypography` hardcodes the type scale centrally (acceptable, but it should be documented as the single source).

**Action:** replace the remaining literals with `AppSpacing`/`AppSizes`/`AppRadius`; route inputs through `AppTextField`.

### 2.4 Reusable Widgets — PARTIAL (≈1.4 / 2.0)

**Reusable widgets that exist**

`AppButton` (+ `PrimaryButton` wrapper), `AppTextField`, `AppCard`, `ServiceCategoryCard`, `ProviderCard`, `AppAppBar`, `StateView`, `AppEmptyWidget`, `AppErrorWidget`, `AppLoadingWidget`, `SectionHeader`, `ResponsiveBody`, `AuthFooterLink`, `AppLogo`, `AnimatedListItem`.

**Usage reality**

| Widget | External uses | Verdict |
|---|---:|---|
| `AppTextField` | 16 | Used |
| `StateView` | 11 | Used |
| `AppEmptyWidget` | 6 | Used |
| `AnimatedListItem` | 5 | Used |
| `SectionHeader` | 5 | Used |
| `AppCard` | 6 | Used |
| `AppButton` / `PrimaryButton` | 4 / 5 | Used |
| `ResponsiveBody` | 4 | Used |
| `AppLogo` | 4 | Used |
| `AppAppBar` | **0** | Dead |
| `AppErrorWidget` | **0** | Dead |
| `AppLoadingWidget` | **0** | Dead |
| `ServiceCategoryCard` | **0** | Dead |
| `ProviderCard` | **0** | Dead |

**Gaps**

- Many screens bypass the shared widgets: raw `FilledButton` (`addresses_screen.dart:178`, `edit_profile_screen.dart:124`), raw `TextFormField` (`addresses_screen.dart:155-170`, `edit_profile_screen.dart:93-115`), raw `TextField` (`chat_room_screen.dart:115`, `home_header.dart:122`).
- Five shared widgets are defined but unused, which weakens the "extracted into reusable widgets" claim.

**Action:** adopt `AppAppBar`, `AppErrorWidget`, `AppLoadingWidget`, `ServiceCategoryCard`, and `ProviderCard` in the relevant screens, or remove them to avoid dead code.

### 2.5 Mock Data & Interactions — PASS (≈1.9 / 2.0)

**Strengths**

- 11 Dart models: `AppUser`, `Technician`, `ServiceCategory`, `HomeService`, `Booking`, `InspectionReport`, `ChatThread`, `AppNotification`, `UserProfile`, `SavedProvider`, `SavedAddress`.
- 7 mock datasets under `lib/data/mock/`.
- 5 repository contracts + `Mock*` implementations under `lib/data/repositories/`, with artificial delays (Home 500 ms, Auth 700 ms, Notifications 400 ms) to simulate loading.
- Dynamic lists/grids via `ListView.builder` / `GridView.builder` in home, search, categories, bookings, chat, and notifications.
- Form validation via `Validators` (Egyptian mobile, 14-digit National ID, email, password strength) and inline `TextFormField` validators.
- Visual feedback via `showMessage` (SnackBar), `showDialog`, `showModalBottomSheet`, `showConfirmDialog`, and state changes.
- No `http`, `dio`, Firebase, SQLite, Hive, or `shared_preferences` imports anywhere.

**Minor gaps**

- No widget tests for the main flows (only a smoke test and validator unit tests).
- Some repositories are singletons, which makes test isolation harder.

### 2.6 Assets & Responsiveness — PARTIAL (≈0.5 / 1.0)

**Strengths**

- `pubspec.yaml` registers `assets/images/`.
- The logo asset is valid (PNG, 450×450, 110,598 bytes).
- Layouts use `SafeArea`, `SingleChildScrollView`, `ConstrainedBox(maxWidth: 720)`, `Expanded`, `Flexible`, `Wrap`, and `maxLines`/`TextOverflow.ellipsis`.
- `ResponsiveBody` provides a centered, scrollable, max-width body for auth/forms.

**Gaps**

- Only one asset; no `assets/icons/`, no `assets/onboarding/`, no custom fonts.
- No app icon or native splash configuration.
- Several fixed sizes remain (service details, chat bubble width, bookings padding).
- No overflow verification because the app was never run.
- No tablet/landscape-specific layout.

### B.1 Clean Code & Architecture — PARTIAL (≈0.75 / 1.5)

**Strengths**

- Feature-first structure: `lib/features/<feature>/` with local `widgets/`.
- Clear separation: `core/` (theme, routes, constants, utils, shared widgets), `data/` (models, mock, repositories), `state/` (controllers).
- Consistent naming (`*_screen.dart`, `*_controller.dart`, `*_repository.dart`, `*_card.dart`).
- Many `const` constructors and small focused widgets.
- `analysis_options.yaml` enables `flutter_lints` plus `prefer_const_constructors`, `prefer_const_literals_to_create_immutables`, and `prefer_final_locals`.

**Gaps**

- **Compile error** at `ux_states.dart:145` (see C.2).
- Dead shared widgets and some unused imports.
- Docs describe a different architecture.
- `flutter analyze` was never run, so the "zero warnings" claim is unverified.

### B.2 Git & GitHub Workflow — FAIL (≈0.25 / 1.5)

**Evidence**

- `git log --all` → exactly 1 commit.
- `git branch -a` → only `main` and `origin/main`.
- `git shortlog -sne --all` → only `Mohamed <zam21893@gmail.com>`.
- `git ls-remote origin` → only `HEAD` and `refs/heads/main`.
- No `.github/` directory, so no PR templates, Actions, or branch protection evidence.
- GitHub web/API requests return 404.
- `README.md` has no screenshots; "How to Run" requires `flutter create .` first.

**What the rubric wants**

- One shared repository ✔ (exists, but private/unreadable).
- Meaningful commits from every member ✘.
- Feature branches / pull requests ✘.
- README with app description, screenshots, how to run — partial (description + run steps, no screenshots).

### B.3 UI Polish & UX Details — PARTIAL (≈0.8 / 1.0)

**Strengths**

- `AppLogo` uses a `Hero` (`heroTag = 'san3a-logo'`) for Splash → Auth.
- Router uses fade and slide page transitions.
- Splash widget exists (`features/splash/splash_screen.dart`).
- Light/dark theme via `ThemeController` + `AppTheme.light`/`AppTheme.dark`; default is dark (`theme_controller.dart:9`); toggle in the Home header and Settings.
- Empty/loading/error widgets in `ux_states.dart`; `StateView` used widely.
- Staggered list entry animation via `AnimatedListItem`.
- SnackBars, dialogs, bottom sheets, and confirm dialogs.

**Gaps**

- No custom app icon (no platform folders, no `flutter_launcher_icons`).
- No native splash (no `flutter_native_splash`, no platform folders).
- `AppErrorWidget` and `AppLoadingWidget` are unused; error/loading handling is inconsistent.
- Theme toggle is reachable from Home and Settings, but not from a global app bar.

### B.4 Ready for Backend — PASS (≈1.0 / 1.0)

**Strengths**

- `lib/state/` has 7 `ChangeNotifier` controllers: `ThemeController`, `HomeController`, `TechnicianSearchController`, `NotificationsController`, `BookingsController`, `ChatController`, `AccountController`.
- `lib/data/repositories/` defines abstract contracts (`AuthRepository`, `HomeRepository`, `BookingsRepository`, `ChatRepository`, `NotificationsRepository`) with `Mock*` implementations.
- Models are separate from UI and mock data.
- Swapping in an `Api*Repository` would not require rewriting screens, provided screens keep depending on the abstractions.

**Minor gap**

- Some screens import `lib/data/mock/` or concrete `Mock*` classes directly; those imports should be routed through the repository/controller layer.

---

## G. Estimated Grade (/25)

### G.1 Point-by-point estimate

| Component | Max | As submitted (build fails) | Build fixed only | Full P0/P1 remediation |
|---|---:|---:|---:|---:|
| 1.1 Phase 1 Updates | 1.0 | 0.00 | 0.25 | 0.75 |
| 1.2 Project Structure | 1.0 | 1.00 | 1.00 | 1.00 |
| 1.3 Screens Mapping | 1.5 | 0.00 | 0.25 | 1.25 |
| 1.4 Team Task Distribution | 0.5 | 0.00 | 0.00 | 0.50 |
| **Part 1 subtotal** | **4.0** | **1.00** | **1.50** | **3.50** |
| 2.1 Screens Implementation | 6.0 | 2.00 | 4.00 | 5.25 |
| 2.2 Navigation & User Flow | 3.0 | 1.25 | 2.25 | 2.75 |
| 2.3 Design System in Code | 2.0 | 1.25 | 1.60 | 1.90 |
| 2.4 Reusable Widgets | 2.0 | 1.25 | 1.40 | 1.80 |
| 2.5 Mock Data & Interactions | 2.0 | 1.75 | 1.90 | 2.00 |
| 2.6 Assets & Responsiveness | 1.0 | 0.35 | 0.50 | 0.85 |
| **Part 2 subtotal** | **16.0** | **7.85** | **11.65** | **14.55** |
| **Base Grade** | **20.0** | **8.85** | **13.15** | **18.05** |
| B.1 Clean Code & Architecture | 1.5 | 0.40 | 0.75 | 1.30 |
| B.2 Git & GitHub Workflow | 1.5 | 0.25 | 0.25 | 1.20 |
| B.3 UI Polish & UX Details | 1.0 | 0.60 | 0.80 | 0.95 |
| B.4 Ready for Backend | 1.0 | 1.00 | 1.00 | 1.00 |
| **Bonus subtotal** | **5.0** | **2.25** | **2.80** | **4.45** |
| **TOTAL** | **25.0** | **11.10** | **15.95** | **22.50** |

### G.2 Interpretation

- **~11 / 25 as submitted.** The app does not compile, so the "Runs clean" rule fails and the strongest requirement (2.1, 6 points) cannot be demonstrated at runtime. Part 1 is also weak (1.0/4.0) because three of four documentation sections are missing.
- **~16 / 25 after the one-line build fix.** The code is then runnable and the implementation quality can be assessed; most of the remaining loss is documentation, screenshots, Git workflow, and polish.
- **~20–22.5 / 25 after the full P0/P1 plan.** This is the realistic ceiling without redesigning the UI: add the four documentation sections, capture screenshots, create meaningful Git history, wire Service Details, and finish the asset/icon/polish items.

> The estimates are conservative. If the grader only reads code and does not attempt to build, the "build fixed only" column (~16) is the closest match. If the grader runs `flutter test`/`flutter run` first, the "as submitted" column (~11) applies.

---

## H. Prioritized Action Plan & Submission Readiness

### P0 — Must fix before submission (blocking)

1. **Fix the compile blocker** in `lib/core/widgets/ux_states.dart:145`.
   - Minimal fix: `Duration(milliseconds: 280 + (index * 70).clamp(0, 350).toInt())`.
   - Then run `flutter analyze`, `flutter test`, and `flutter run`.
2. **Make the project runnable from a clean checkout.**
   - Run `flutter create . --project-name san3a` (or commit the generated platform folders).
   - Commit `pubspec.lock` after `flutter pub get`.
   - Raise the SDK constraint to match the APIs used (`>=3.6.0 <4.0.0`) or back-port `CardThemeData`/`withValues`.
3. **Add Section 1.1 (Phase 1 Updates).**
   - One-paragraph app summary + changelog table of requirement/screen/design-system changes after Phase 1 feedback.
4. **Add Section 1.3 (Screens Mapping).**
   - Run the app, capture every screen (light + dark, portrait), pair each with its Phase 1 design, and add a name + side-by-side table.
   - Do not use the three "proposed references" as if they were official Figma frames.
5. **Add Section 1.4 (Team Task Distribution).**
   - Table: full name, student ID, screens, widgets, features. Collect real IDs from the team.
6. **Fix the Git/GitHub workflow.**
   - Create feature branches per member, make meaningful commits, open PRs, and merge through PRs.
   - Make the repository public (or share access) and put the link in the report.
   - Add README screenshots and a "How to run" section that works without `flutter create`.
7. **Wire `ServiceDetailsScreen`.**
   - Add a navigation entry point (e.g. from a service/category card) and verify back navigation.

### P1 — High value, strongly recommended

8. **Reconcile the documentation with the code.**
   - Rewrite `docs/DESIGN_SYSTEM.md` to use `lib/core/widgets/`, the real palette, and the real typography (no `google_fonts`).
   - Rewrite `docs/data_layer.md` to describe `ChangeNotifier` + `lib/state/` + the real repositories/models.
   - Replace `docs/UX_POLISH_DOCUMENTATION.md` claims with what actually exists (or remove the false claims).
   - Mark `docs/AHMED_INTEGRATION_NOTES.md` and `docs/ahmed_additional_screens.md` as historical/pre-merge, and fix their paths.
9. **Finish the design system cleanup.**
   - Replace the 9 raw `EdgeInsets` and 3 `BorderRadius.circular(n)` literals with tokens.
   - Route `home_header.dart`, `chat_room_screen.dart`, `addresses_screen.dart`, and `edit_profile_screen.dart` inputs through `AppTextField`.
   - Replace the hardcoded sizes in `service_details_screen.dart` and `chat_room_screen.dart`.
10. **Adopt or remove dead shared widgets.**
    - Use `AppAppBar`, `AppErrorWidget`, `AppLoadingWidget`, `ServiceCategoryCard`, and `ProviderCard`, or delete them.
11. **Complete assets and polish.**
    - Add a launcher icon and native splash.
    - Register any icons/fonts you actually use.
    - Use loading/error states consistently.
    - Test small (320 dp) and large (tablet) widths for overflow.
12. **Add widget tests** for login → home, tabs, search, notifications, and one details flow.

### P2 — Nice to have

13. Add an `Api*Repository` example or a clear "how to swap mock for API" note.
14. Remove direct `lib/data/mock/` imports from screens.
15. Add a short screen recording (1–3 minutes) or APK, as the brief allows.
16. Add a `docs/ARCHITECTURE.md` with the current tree and data flow.

### Submission checklist (from the PDF)

- [ ] PDF named `Group[No]_Phase2.pdf`.
- [ ] All team member names and IDs included.
- [ ] All Part 1 sections (1.1–1.4) included.
- [ ] Public GitHub repository link in the PDF, or `Group[No]_Phase2.zip`.
- [ ] `flutter clean` run before zipping; `build/` excluded.
- [ ] Optional: 1–3 minute screen recording or APK.
- [ ] Every member can run the app and explain their screens/code (individual discussion).

### What this audit did **not** do

- Did not modify any source, asset, documentation, or Git file.
- Did not install Flutter/Dart or any package.
- Did not run `flutter pub get`, `flutter analyze`, `flutter test`, `flutter build`, or `flutter run`.
- Did not push, merge, delete branches, or change GitHub settings.
- Did not fabricate screenshots, team names, IDs, or contributions.
- Did not claim any test passed.

**Next step:** review this report and approve which P0/P1 items should be implemented. No code or documentation changes will be made until you explicitly approve them.
