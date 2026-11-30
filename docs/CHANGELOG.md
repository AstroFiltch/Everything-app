# Changelog

All notable changes to ZenithOS. Format follows Keep a Changelog; versions are
pre-1.0 until the first tagged device-verified release.

## [1.1.0] — 2026-11-30 (development round 2)

### Performance

- Per-ABI APK splits: arm64 release 48.4 → 18.3 MB (universal kept); ML Kit
  OCR native pipelines are the root cause and were measured, not guessed.
- Lifecycle-aware flow collection (116 call sites): backgrounded queries stop.
- Compose: cached calendar recurrence expansion (was per-recomposition per
  day cell), single Room subscription in Notes (was per keystroke), remembered
  list transforms in hot screens, StatFs off the main thread, search debounce,
  theme sliders commit on drag end.

### Security

- Real biometric vault unlock via a second auth-bound Keystore key
  (schema v1→v2 migration adds `vault_meta.biometricEnc`).
- Real auto-lock: lifecycle-driven, interval configurable (0 = immediate).
- Autofill binds credentials to the exact calling package (substring matching
  removed — harvest risk); dataset presentation fixed.
- Masked secret fields; sensitive clipboard copies auto-clear after 30 s;
  constant-time master-password comparison; PBKDF2 600k for new vaults
  (per-vault iteration count, existing vaults unaffected).
- Backup restore: identifier whitelist, vault tables never restored,
  all-rows column union, version warning.

### Fixed

- Money transfers moved no balances (SQL + editor + validation fixed end to end).
- Expression evaluator silently returned wrong values for negative function
  arguments (pow(-8, 0.5) → 0.0); proper prefix-operator rewrite + comma
  argument separators; log/ln/pow domain guards.
- Cascade deletes: projects detach tasks; people cascade refs/interactions/
  dates; task deletes walk the full descendant tree.
- Search apostrophe queries unmatchable; stale-result overwrite via swallowed
  CancellationException.
- Automation: duplicate fires on extra worker runs; fail-open conditions.
- ICS: UTC/offset stamps parsed as local time; folded lines truncated.
- File compare OOM on large files (diff input capped).
- Dead code: task_deps DAO/table removed.
- CI: broken `ain]` branch trigger (CI never ran on main); missing release
  build; wrong artifact paths after splits.

### Added

- SIM (Self-Improvement Memory): structured append-only experiment memory with
  JSON schema, CI validation and preserved rejected experiments
  (`docs/development-progress/SIM/`).
- `docs/development-progress/` system: MASTER_PROGRESS, DEVELOPMENT_LOG,
  BUG_TRACKER, ARCHITECTURE_DECISIONS, TEST_RESULTS, APP_COMPLETENESS,
  ROADMAP, KNOWN_LIMITATIONS, SESSION_REPORTS.
- Secret scanning (`scripts/secret_scan.py`) and SIM validation
  (`scripts/validate_sim.py`) as CI gates.
- 8 regression tests (suite 64 → 72).
- 30 accessibility labels on icon-only buttons, dock semantics, Reminders
  empty state, Quick Actions actually clickable.

## [1.0.0] — 2026-11-30

### Verified

- First successful Android build of the codebase: `assembleDebug`,
  `assembleRelease` (R8), `testDebugUnitTest` (64 tests) and `lint` all green
  with JDK 17, AGP 8.7.3, Gradle 8.10.2, SDK 35.
- Gradle wrapper committed (Gradle 8.10.2); Room schema exported to
  `app/schemas/`.

### Fixed

- Room: `CategoryNavEntity` table renamed to `nav_categories` (collided with
  `FinCategoryEntity` on `categories`, which rejected the schema).
- Backup/Search engines: use the real `SupportSQLiteDatabase` API
  (`query`/`insert`) instead of nonexistent `rawQuery`/`insertWithOnConflict`.
- Autofill service: implemented against the actual framework API
  (`FillCallback`, per-window node traversal).
- Crash on Android 12/13: `LocalDate.ofInstant` requires API 34; replaced with
  API-26-safe conversions (minSdk 31).
- Implicit broadcasts/PendingIntents for playback controls now carry
  `setPackage()` (required on API 31+, receiver is non-exported).
- Window host renders each window's own app during open/close transitions.
- 181 compile errors fixed across 30 files (imports, signatures, Flow
  collection, entity constructors, generic inference).

### Security

- Data extraction rules: cloud backup and device transfer disabled; the vault
  data key is Keystore-bound and would be undecryptable after a restore.
- Reminders use unique WorkManager names (REPLACE) so the daily scan cannot
  stack duplicate notifications; cancelled reminders stop firing.
- Autofill save dialog masks the captured password field.
- Verified: no `INTERNET` permission anywhere (structurally offline), no
  logging in the IME, credentials AES-256-GCM encrypted with a Keystore-wrapped
  32-byte data key and a 310,000-iteration PBKDF2-SHA256 verifier.

### Performance

- Keyboard draw pass reuses `RectF` (no per-key allocation per frame).
- Suspended-window trimming now frees the state store of dropped sessions
  (bounded memory on Android Go devices).

### Correctness (caught by the new test suite)

- `FinanceCalc.compound`: contributions now deposit once per selected period
  (monthly/quarterly) instead of being divided across monthly interest steps.
- ICS export escapes semicolons per RFC 5545; import unescapes via a
  single-pass scanner so literal backslash sequences survive round-trips.

### Tests

- New JVM suite (64 tests): TOTP RFC vectors, finance math, recurrence/ICS,
  expression evaluator, diff engine, utils, theme JSON, and the window
  manager state machine with real DataStore persistence.
