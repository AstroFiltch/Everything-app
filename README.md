# ZenithOS — Personal OS for Android

A native Android application that functions as an integrated personal digital
ecosystem: productivity, knowledge, finance, security, files, health, people,
media, home & life, records, utilities, development, system, customization,
automation and insights — all local-first, offline-first, in one install.

Built with **Kotlin + Jetpack Compose**, **Room**, **DataStore**, **WorkManager**,
Android **Keystore**, the **Input Method Framework** (built-in keyboard) and the
**Autofill Framework**. Targets Android 12 (API 31) and newer. No account, no
cloud, no tracking — the app does not even hold the `INTERNET` permission, so
nothing can leave the device.

> **Verification status.** This project compiles and is verified: `assembleDebug`,
> `assembleRelease` (R8-minified), `testDebugUnitTest` (72 tests, all passing) and
> `lint` (0 errors) all run green with JDK 17, AGP 8.7.3 and Gradle 8.10.2. See
> `docs/TESTING.md` for the exact commands and results, `docs/development-progress/`
> for the honest per-app completeness inventory, and `docs/ROADMAP.md` for what
> remains. Note: no emulator or device exists in the build environment — UI
> behavior below the unit-test layer is compiled and reviewed, not yet executed.

---

## Requirements

| Tool | Version |
| --- | --- |
| JDK | 17 (Temurin recommended) |
| Android SDK | Platform 35, Build-Tools 35.0.0 |
| Gradle | 8.10.2 (wrapper committed as base64 text; run `./scripts/bootstrap-wrapper.sh` once after cloning) |
| Android Studio | Ladybug or newer (optional; CLI works fine) |

Versions used (from `gradle/libs.versions.toml`): AGP 8.7.3, Kotlin 2.0.21,
KSP 2.0.21-1.0.27, Compose BOM 2024.12.01, Room 2.6.1, WorkManager 2.9.1,
DataStore 1.1.1, androidx.biometric 1.1.0, ML Kit text-recognition 16.0.1
(bundled offline model), ZXing core 3.5.3.

## Building

```bash
# Restore the committed Gradle wrapper jar (stored as base64 text; see below)
./scripts/bootstrap-wrapper.sh

# Point Gradle at your SDK (path is machine-specific and never committed)
echo "sdk.dir=/path/to/Android/Sdk" > local.properties

./gradlew assembleDebug          # debug APK  -> app/build/outputs/apk/debug/
./gradlew assembleRelease        # R8-minified release APK (unsigned)
```

`gradle.properties` is pre-tuned for constrained machines (~2 GB per-process
ceiling): a 2 GB Gradle daemon plus a separate 768 MB Kotlin compile daemon, so
R8 and lint always have room. On machines with more RAM you may raise
`org.gradle.jvmargs`. Do NOT use `kotlin.compiler.execution.strategy=in-process`
together with a large daemon heap — measured on a 2 GB-capped environment, the
daemon then crosses the process memory ceiling during R8 and gets killed.

### Android Studio setup

1. *File → Open* the repository root.
2. Let Gradle sync (the committed wrapper downloads Gradle 8.10.2 automatically).
3. Select a device/emulator on Android 12+ and press *Run*.

### Installing on a device

Builds produce per-ABI APKs plus a universal APK (the bundled ML Kit OCR
library is ~10 MB per ABI, so per-device APKs are roughly 60% smaller):

```bash
adb install app/build/outputs/apk/release/app-arm64-v8a-release-unsigned.apk
# or, for a debug build:
adb install app/build/outputs/apk/debug/app-arm64-v8a-debug.apk
# or the works-everywhere universal APK:
adb install app/build/outputs/apk/debug/app-universal-debug.apk
```

Unsigned release APKs need a debug signature for install; use the debug APK or
configure signing in `app/build.gradle.kts`.

## Running the tests

```bash
./gradlew testDebugUnitTest      # JVM unit tests (72 tests; see docs/TESTING.md)
./gradlew lint                   # Android lint (0 errors required)
python3 tools/check_project.py   # static integrity checker
python3 scripts/validate_sim.py  # SIM memory schema/policy validation
python3 scripts/secret_scan.py   # secret scanning gate
```

The unit suite covers the TOTP implementation against the RFC 6238 Appendix B
vectors, financial calculations, recurrence/ICS handling, the expression
evaluator, the line diff, the window-manager state machine and JSON
persistence round-trips. Database-level tests (Room) require an instrumented
device and are documented as future work in `docs/TESTING.md`.

## Feature overview

| Area | Status |
| --- | --- |
| Internal window manager (open / dismiss / restore, per-window state, persistence across process death) | Implemented |
| Home dashboard (widgets, pages, favorites, recents, quick actions) | Implemented |
| Dock (bottom/top/left/right, labels, icon size, reorder, categories) | Implemented |
| Category libraries (grid/compact/list, search, sort) | Implemented |
| Workspaces (per-workspace dock + widgets) | Implemented |
| Theme engine (Normal / Frosted / Liquid / Material You / Custom + presets + import/export + perf profiles) | Implemented |
| Global Search, Quick Add, Command Center, Overview, Recents switcher | Implemented |
| Tasks (subtasks, priorities, recurrence, reminders), Calendar (ICS in/out), Notes (markdown, wiki links, versions), Journal, Projects (kanban), Goals, Habits, Focus, Time tracker, Routines, Planner, Idea Inbox | Implemented |
| Flashcards (SRS), Library, Offline Dictionary, Vocabulary, Courses, Concept maps | Implemented |
| Finance: dashboard, transactions (recurring), accounts, budgets, bills, subscriptions, debts, savings, investments, reports, net worth, calculators (BDT-first) | Implemented |
| Vault: AES-256-GCM + Keystore, PBKDF2-310k verifier, biometric gate, password generator; TOTP authenticator; secure notes | Implemented |
| Files: SAF browser, documents registry, PDF reader, PDF tools, OCR (bundled model), ZIP tools, duplicates, checksums, compare, storage analyzer | Implemented |
| Health: dashboard, workouts, water, sleep, nutrition, body metrics | Implemented |
| People: contacts (device import), CRM, important dates | Implemented |
| Media: music player (foreground service), audio/video libraries, photos, drawing pad, watchlists, wardrobe | Implemented |
| Home & life: shared list engine (shopping/grocery/wishlist/packing/gifts), pantry, recipes, meal planner, travel, routines | Implemented |
| Records engine: 20+ structured kinds (identity, education, certificates, insurance, vehicles, warranties, receipts, invoices, pets, plants, …) | Implemented |
| Utilities: calculator (scientific + history), unit converter, stopwatch, timers, world clock, color picker, password generator, QR tools | Implemented |
| Developer: toolkit (JSON, regex, base, UUID, hash, diff, epoch), snippets, code editor, API/git reference | Implemented |
| System: device info, Insights (computed from real data), Automation engine, Backup/Restore, Trash, Activity feed, Templates | Implemented |
| App Hub: App Library, Discovery (module enable/disable), External Apps, Shortcuts, Usage, Collections, Work Hub | Implemented |
| Built-in IME keyboard (number row, symbols, shift, haptics; zero network capability) | Implemented |
| Autofill service (fill + save flow) | Implemented |

Partially implemented (works, but with known gaps) and planned work are listed
honestly in `docs/ROADMAP.md` — e.g. drag-reorder in every list, live-camera QR
decode, Health Connect, launcher widgets, and instrumented database tests.

## Architecture overview

```
app/src/main/java/com/zenith/os/
├── core/
│   ├── db/        Room database (80 entities, DAOs, exported schema)
│   ├── prefs/     Single DataStore-backed preferences service
│   ├── di/        Explicit AppContainer (no DI framework, fast cold start)
│   ├── design/    Zt design system: theme engine, components, charts, markdown
│   ├── engines/   Search, Backup, Automation, FinanceCalc
│   ├── nav/       Internal window manager + window state store
│   ├── security/  CryptoManager (Keystore+AES-GCM+PBKDF2), VaultRepo
│   ├── services/  EventBus, ActivityLogger, NotificationHelper
│   ├── work/      WorkManager workers (daily scan, weekly backup, reminders)
│   └── util/      Totp, Recur/Ics, Expression, Diff, Money, Dates, Pass
├── shell/         ZtShell: window host, gestures, overlays, settings screens
├── home/          Home dashboard, dock, widgets, HomeRepo
├── apps/          AppRegistry (≈100 internal apps) + app packages
└── services/      IME keyboard, Autofill service, MusicService, SaveCredentialActivity
```

Data flows one way: UI (Compose) → repositories/engines → Room/DataStore.
The shell composes only the top window; suspended windows keep their saved UI
state (scroll position, drafts, filters) in the window state store, which is
persisted as JSON and restored after process death.

## Known limitations

- The release APK is unsigned; add your own keystore (never commit it).
- `MANAGE_EXTERNAL_STORAGE` and `QUERY_ALL_PACKAGES` are declared for the file
  manager and external-app inventory; Play Store policy would require justified
  review or replacement with SAF-only flows (SAF works everywhere already).
- Vault backups restored on another device cannot be decrypted (Keystore key
  is hardware-bound) — the restore flow warns about this.
- Instrumented (on-device) database and UI tests are not yet written.
- No emulator/device test was run in the CI environment; the APK install and
  launch are documented as the next verification step in `docs/ROADMAP.md`.

## Contributing

See `CONTRIBUTING.md`. CI runs build + tests + lint on every push
(`.github/workflows/android-ci.yml`).
