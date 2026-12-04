# Design vs. App screenshots (Ahmed)

| Screen | `*_design.png` | `*_app.png` | `*_comparison.png` |
|---|---|---|---|
| Search | included (proposed reference) | **to capture** | built from the two |
| Notifications | included (proposed reference) | **to capture** | built from the two |
| Categories | included (proposed reference) | **to capture** | built from the two |

## Status (read this first)

* `*_design.png` are **Proposed Design References**. The project report (chapter 5)
  only links the Figma file and contains no Search, Notifications or Categories frame,
  so these three were drawn by `tool/make_design_references.py`. They are not official
  Figma frames and each image says so in its footer. If the Figma file has official
  frames for these screens, export them over these files (same names).
* `*_app.png` are **not included**. They were not captured because the environment that
  produced this delivery had no Flutter SDK, so the app was never run there. No runtime
  screenshot has been faked.

## Capturing the app screenshots

1. `flutter run` on an emulator or phone (portrait, light theme).
2. Capture each screen as below and save it with the exact file name.

| File | How to reach the screen |
|---|---|
| `search_app.png` | Home, tap the search icon in the header, type `plumb` |
| `notifications_app.png` | Home, tap the bell icon in the header |
| `categories_app.png` | Home, tap **See all** next to *Services* |

3. `python3 tool/make_comparisons.py` builds the three `*_comparison.png` files.
