# Roadmap — phases and honest status

Mapping of the original ten-phase plan to what this repository contains.

| Phase | Scope | Status |
| --- | --- | --- |
| 1 Foundation | Project, core architecture, database, window manager, gestures, state restoration | **Done** |
| 2 Main environment | Home, dock, categories, libraries, workspaces, customization system | **Done** (drag-reorder in editors is button-based; true drag-drop pending) |
| 3 Theme engine | Five styles, Theme Studio, persistence, perf-aware rendering | **Done** |
| 4 App Hub | Library, Discovery, External Apps, Shortcuts, Usage, Collections | **Done** |
| 5 Universal services | Search, Quick Add, Command Center, attachments, tags, notifications, templates, feed | **Done** (tag assignment UI minimal; smart collections schema present, filter editor pending) |
| 6 Core apps | Tasks, Calendar, Notes, Reminders, Projects, Goals, Habits, Focus, Finance, Files | **Done** |
| 7 Remaining ecosystem | All departments via shared engines | **Done** at functional depth (see per-app notes) |
| 8 Security & keyboard | Vault, TOTP, Autofill, IME | **Done** (autolock timer on background transition pending) |
| 9 Automation & insights | Local automation engine, analytics | **Done** (conditions editor UI simplified) |
| 10 Optimization & QA | Go optimization, profiling, accessibility, integrity | Compile, lint (0 errors) and 64 JVM unit tests verified on a real toolchain; device profiling must happen on hardware |

## Verified in this milestone

- First successful Android build: `assembleDebug` and R8-minified
  `assembleRelease` succeed; `testDebugUnitTest` (64 tests) and `lint`
  (0 errors) green; the static integrity checker passes over all 82 files.
- 181 compile-time defects fixed; two Room table collisions resolved; an
  API-34-only call on a minSdk-31 base (crash on Android 12/13) eliminated.

## Known gaps (explicit, no fake substitutes shipped)

- **Drag-and-drop reordering** — editors use move up/down buttons. True drag
  reorder should be added with `detectDragGesturesAfterLongPress` in
  HomeEditor/DockEditor/CategoryLibrary.
- **PDF page split / rotate UI** — rendering and image→PDF/merge exist; a page
  range picker is pending.
- **Scanner** — multi-page capture via ACTION_IMAGE_CAPTURE with contrast
  enhancement is specified in code comments but the camera-loop UI is pending;
  OCR already works from gallery images.
- **Live camera QR scanning** — decoding from images works; continuous
  camera scanning would add CameraX (kept out to control dependency risk).
- **Health Connect** — optional integration intentionally not wired yet.
- **Home screen launcher widgets (AppWidgets)** — in-app widget engine is
  complete; RemoteViews launcher widgets are pending.
- **Smart Collections filter editor** — schema and listing exist; visual filter
  builder pending.
- **Tag assignment UI** — tags infrastructure and search are wired; a global
  tag editor needs a dedicated screen.
- **FTS search** — current SQL LIKE search is fast at described dataset sizes;
  add FTS tables for very large libraries.
- **Migration example** — schema v1 is the first release; the migration policy
  (explicit `Migration` objects, tests against exported schemas) must be applied
  from the first schema change.
- **Autolock timer** — background-time-based vault lock uses the existing
  `autoLockMin` preference; wiring the lifecycle observer is pending.

## Suggested next milestones

1. Install + launch on real devices (Android 12–15) and first profiling pass
   (PERFORMANCE.md table); instrumented Room tests against the exported schema.
2. Drag-reorder + smart collection editor + tag manager screens.
3. Scanner camera loop + PDF page-range tools.
4. Launcher widgets for Upcoming/Habits/Budget.
5. FTS5 search integration behind a version-2 migration (first real Migration
   to establish the pattern).
