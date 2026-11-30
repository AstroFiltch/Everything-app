# Testing & QA

## Verified automated results (this toolchain, JDK 17 / Gradle 8.10.2 / SDK 35)

| Task | Result |
| --- | --- |
| `./gradlew assembleDebug` | **BUILD SUCCESSFUL** — APK ≈ 110 MB (debug, unminified, bundled ML Kit model) |
| `./gradlew assembleRelease` | **BUILD SUCCESSFUL** — R8-minified APK ≈ 48 MB (unsigned) |
| `./gradlew testDebugUnitTest` | **BUILD SUCCESSFUL** — 64 tests, 0 failures |
| `./gradlew lint` | **BUILD SUCCESSFUL** — 0 errors (remaining warnings are dependency-version suggestions) |
| `python3 tools/check_project.py` | 82 files, all symbol imports resolve, no placeholders |

The first real compilation surfaced 181 errors across 30 files (missing
imports, wrong constructor signatures, two Room table-name collisions, use of
nonexistent `rawQuery` APIs, an API-34-only call on a minSdk-31 base, wrong
Autofill framework signatures). All were fixed; none were suppressed.

## Unit test suite (`app/src/test`, 72 tests)

- **TotpTest** — RFC 6238 Appendix B SHA-1 vectors (59 s, 1111111109 s,
  1234567890 s, 2000000000 s, 20000000000 s), RFC 4648 base32 vectors, period
  stability, zero-padding, `secondsRemaining`, `otpauth://` parsing, invalid
  secrets.
- **FinanceCalcTest** — amortised payment (0 % and standard rate), loan-plan
  totals, compound interest with monthly/quarterly contributions (0 % =
  exact deposit sum), unit-price comparison, degenerate inputs. These tests
  caught a real bug: contributions were being divided by 12 regardless of the
  chosen deposit period.
- **RecurTest** — daily/weekly/monthly/yearly and `every:N:*` rules,
  month-end clamping (Jan 31 → Feb 28 in 2026), time-of-day preservation, ICS
  `FREQ=`/`INTERVAL=` token compatibility, labels.
- **IcsTest** — non-recurring window overlap, daily/interval expansion,
  export→import round-trips incl. RFC 5545 TEXT escaping. Caught a real bug:
  semicolons were not escaped and a literal `\n` pair corrupted through
  sequential replace; unescaping is now a single-pass scanner.
- **ExpressionTest / DiffEngineTest** — precedence, unary minus, functions,
  error paths; LCS add/delete/replacement and empty-input semantics.
- **UtilsTest** — `Money.parseToMinor/format` (BDT-first), date helpers,
  string helpers, password-strength ordering.
- **ThemeSettingsJsonTest** — JSON round-trip, corrupt/unknown enum fallback,
  Go-Lite preset configuration.
- **WindowManagerTest** — open/reuse, dismiss→suspend→restore with state,
  suspend trimming at 8 windows (state of dropped sessions freed), pinning
  survives `closeAll(includePinned=false)`, `takeState` consumption, and JSON
  persistence across a simulated process death (real temp-file-backed
  DataStore via `TestPrefs`, not a stub).

## Static integrity checker

`tools/check_project.py` (run from the repository root) validates, for every
Kotlin source file: balanced delimiters, package-matches-directory, every
internal `import com.zenith.os.…` resolves to a declared symbol, Room
entity/DAO references exist, AppRegistry screen calls resolve to composables,
and no leftover placeholder markers.

## Not yet automated (honest gaps)

- **Instrumented Room tests** (CRUD, foreign keys, migrations, transactions)
  require a device/emulator: `androidTest` source set is future work. The
  schema is exported to `app/schemas/` to make migration tests straightforward.
- **Compose UI tests** for Home/Dock/Theme Studio/each core app.
- **On-device verification**: install + launch on Android 12–15, gesture vs
  three-button navigation, TalkBack, font scaling, low-memory behaviour. The
  manual matrix below is the checklist for that session.

## Manual test matrix (run for every release build)

1. **Navigation model** — Open Notes → dismiss (left edge) → open Calendar →
   dismiss → restore (right edge) twice; verify each app returns to its previous
   screen, scroll position, selected record and search query. Kill the process,
   reopen: windows and their states must be restored.
2. **Persistence** — Create records in Tasks/Notes/Finance/Flashcards; force-stop
   the app; reopen; verify all data and the active theme/workspace.
3. **Theme engine** — Cycle all five styles and all five perf profiles; check
   Home, a category library, Notes editor, Vault and Finance dashboard; toggle
   light/dark/system; import/export theme JSON round-trip.
4. **Offline** — Airplane mode: exercise every core flow (quick add, tasks,
   flashcard review, finance, vault unlock, OCR, QR, backup/restore). The app
   holds no INTERNET permission, so offline operation is structural.
5. **Permissions** — Deny Contacts / media / notifications; verify graceful
   empty states and settings shortcuts rather than crashes.
6. **Process death** — `adb shell am kill com.zenith.os` mid-edit in a note;
   reopen; the debounce-autosaved content must be present.
7. **Large data** — 5k-row transaction set; verify list scroll smoothness and
   search latency.
8. **Low storage** — Fill device storage; inserts fail with messages and no
   corruption (Room transactions), never silent data loss.
9. **Accessibility** — TalkBack over Home, Tasks, Vault; font scale 1.3; all
   gestures disabled — verify button alternatives complete every flow.
10. **Vault** — wrong password rejected; biometric unlock; autofill into a
    simple login form; save flow; backup export excludes credentials.
11. **Keyboard** — enable in system settings; type in Notes (letters, number
    row, symbols, shift, long-press backspace); password-field behaviour.
12. **Android Go** — 1–2 GB RAM device: Home widgets render with the Low power
    profile, no OOM after opening and suspending 10+ windows.
