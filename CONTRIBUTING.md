# Contributing to ZenithOS

Thanks for helping build a local-first personal OS. A few rules keep the
project coherent.

## Ground rules (non-negotiable)

1. **Offline-first, always.** The app must never gain the `INTERNET`
   permission. Any feature that seems to need a network must work locally or
   offer a manual flow.
2. **No fake functionality.** Every control performs a real, persisted action.
   Restricted Android capabilities surface real settings shortcuts — never
   simulated switches.
3. **Never delete user data silently.** Deletions go to Trash; backups are
   append-friendly; disabling an app module never drops its tables.
4. **Privacy by construction.** No accounts, no telemetry, no identifiers.
   The keyboard never stores or transmits typed content. Credentials never
   appear in logs, notifications or exports in plaintext.
5. **One design system.** Compose screens from the `Zt*` components in
   `core/design` so all five visual styles keep working.

## Development workflow

```bash
./gradlew assembleDebug          # must compile
./gradlew testDebugUnitTest      # must stay green (64+ tests)
./gradlew lint                   # must report 0 errors
python3 tools/check_project.py   # static integrity checks
```

CI runs all four on every push. A PR that breaks any of them will not merge.

## Conventions

- **Kotlin/Compose.** Follow the existing style (official Kotlin code style is
  configured). Prefer `Zt*` design-system components over raw Material widgets.
- **Database changes**: bump the Room version and add an explicit `Migration`
  (destructive fallbacks are only allowed for downgrades). Update the exported
  schema (`app/schemas`) and add entity indexes for anything searched or
  filtered.
- **New internal apps**: register in `AppRegistry` with a real screen, a
  department, a dock category and a description. Disabling must be a
  shell-level filter, never a data deletion.
- **Money** is stored in minor units (poisha) as `Long`; currency default is
  BDT. Use `Money.format/parseToMinor`, never floating point for amounts.
- **Dates/times** are epoch millis in `Long`; use `Time`/`Dates` helpers.
- **Commits**: meaningful, imperative-mood subjects (`fix:`, `perf:`,
  `security:`, `test:`, `docs:`, `chore:`) — see `docs/CHANGELOG.md` for tone.
- **Never commit**: `local.properties`, keystores/signing config, `.env`,
  private user data, build outputs.

## Reporting issues

Open an issue with: device/Android version, repro steps, expected vs actual,
and logs **scrubbed of any personal data**. For security-sensitive findings
(vault, autofill, IME), use the security contact in `docs/SECURITY.md` rather
than a public issue.
