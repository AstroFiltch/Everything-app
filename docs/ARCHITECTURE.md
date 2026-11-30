# Architecture

## Layers

```
UI (Compose screens)          shell/ home/ apps/
  ↓ uses
Design system                 core/design  (theme engine, components, charts, markdown)
  ↓ uses
Navigation & window manager   core/nav     (WindowManager, WindowStateStore)
  ↓ uses
Engines (shared services)     core/engines (search, automation, backup, finance calc)
Repositories & services       home/HomeRepo, core/security/VaultRepo, core/services
  ↓ uses
Data                          core/db (Room, 70+ entities) + DataStore preferences
```

Dependency injection is a single explicit `AppContainer` created in
`ZenithApp.onCreate` and exposed to Compose via `LocalContainer`. No runtime
reflection or annotation processing at startup — this keeps cold start light,
which matters on Go-class devices. Screens obtain DAOs directly from
`container.db` for simple read/write flows and use repositories where
cross-cutting behavior exists (vault, home, activity logging).

## Shared data model

One Room database (`zenith.db`, version 1, schema exported to `app/schemas/`)
holds every department's records. Highlights of the shared model:

- `tasks` — single table powers Tasks, project cards (projectId), reminders
  scheduling and the Idea Inbox; `parentId` gives nested subtasks; `recurrence`
  holds rules understood by `core/util/Recur.kt` (accepts both friendly tokens
  and ICS `FREQ=` forms).
- `notes` — Notes, Personal Wiki, Writing Studio, Meeting Notes, Formulas,
  Stories and Drafts are one engine with folders (`folders.system` presets) plus
  `private` and `trashed` flags; backlinks are computed from `[[links]]`.
- `list_items` — the List Engine: shopping, grocery, packing, wishlist, gifts,
  checklists and any custom list (kind + parentId = named list + entries).
- `records` — the structured record engine. `RecordSchemas` (in
  `apps/records/RecordsScreen.kt`) declares per-kind typed fields (TEXT, NUMBER,
  DATE, AMOUNT, BOOL) stored as a JSON object in `fields`, with optional expiry
  (`expiresAt`) and amount columns consumed by shared features (expiry alerts in
  the daily worker, money formatting, search).
- `media_items` — movie/TV/anime/game trackers and wardrobe/outfits.
- `tag`/`tag_refs`, `favorites`, `attachments`, `activity`, `templates`,
  `collections`, `trash`, `automations`, `shortcuts` — ecosystem-wide services.

Money is always stored as **minor units** (Long) plus an ISO currency string;
BDT is the default currency. Dates are epoch millis (local-time helpers in
`core/util/Utils.kt`).

### Referential integrity

Foreign keys are intentionally enforced at the repository layer instead of via
Room `ForeignKey` constraints, for two reasons documented here:

1. Restore/import and seed operations can insert in any order without
   constraint ordering traps.
2. "Disabling an application must never silently delete shared records": the
   shell-level module toggle only filters `AppRegistry` entries; nothing deletes
   data. Deletion paths go through `TrashEntity` or explicit confirm dialogs,
   and cascade helpers (e.g. deleting a habit clears its entries) live next to
   the DAOs they guard.

Database migrations: the schema is exported (`app/schemas/`, now including
`2.json`); schema changes MUST ship as explicit `Migration` objects in
`core/db/Migrations.kt` (never destructive fallbacks — the current
`fallbackToDestructiveMigrationOnDowngrade` is only for downgrade paths). The
first real migration shipped in round 2: v1→v2 adds `vault_meta.biometricEnc`,
four hot-path indices and drops the unreachable `task_deps` table. Each future
migration follows the same pattern: additive SQL, exported-schema diff reviewed
in the commit, data-preserving by construction.

## Internal window manager

`core/nav/WindowManager.kt` implements the product's navigation model:

- `open` — the active stack (top = currently visible). Each `WindowSession`
  has a stable `windowId`.
- `suspended` — dismissed windows: not composed (resources released), state
  retained in `stateStores` (a persisted map of key/value strings per window).
- Restorable — when the suspended list is trimmed or the process dies, sessions
  are rebuilt from the persisted JSON (`Keys.WINDOWS`); apps re-apply their UI
  state from `WindowStateStore` on recomposition.
- Edge gestures (left = dismiss, right = restore) are implemented in
  `shell/Shell.kt` as narrow strips with configurable sensitivity; they never
  intercept system back (Android back dismisses the top window through a
  `BackHandler` only when no inner screen consumes the event).
- Global gestures: pull-down on Home/library opens Global Search; pull-up opens
  the Overview. Both have visible button alternatives and can be disabled in
  the Gesture editor.

Each app persists its own selection/tab/query/focus state through
`rememberWindowState()`; scroll positions use `rememberWindowList(key)`.

## Engines

| Engine | Implementation |
| --- | --- |
| List Engine | `list_items` + `apps/homelife/ListEngineScreen` |
| Calendar Engine | `core/util/Recur.kt` (recurrence expansion + ICS subset) |
| Search Engine | `core/engines/SearchEngine.kt` (indexed SQL across 11 tables) |
| Attachment Engine | `attachments` table + records/documents fileUri usage |
| Notification Engine | `core/services/NotificationHelper.kt` + channels |
| Financial Engine | `core/engines/FinanceCalc.kt` + DAO aggregates |
| Media Engine | MediaStore queries + `services/MusicService` |
| Security Engine | `core/security` (CryptoManager + VaultRepo) |
| Widget Engine | `home/Widgets.kt` catalog + `HomeWidgetEntity` |
| Automation Engine | `core/engines/AutomationEngine.kt` + event bus |
| Theme Engine | `core/design/Theme.kt` (5 styles, presets, persistence) |
| Backup Engine | `core/engines/BackupEngine.kt` (table-agnostic JSON) |
| Import/Export Engine | BackupEngine + ICS export/import + clipboard exports |

## Background work

WorkManager only: `DailyScanWorker` (reminders → notifications, bills,
subscriptions, expiry records, recurring transaction materialisation, scheduled
automation triggers) and `WeeklyBackupWorker` (private automatic backups, 6
generations retained — user-created data is never auto-deleted anywhere).

## Keyboard and autofill

`services/ZenithImeService.kt` is a genuine `InputMethodService` with a
custom-drawn `KeyboardView` (permanent number row, shift cycling, two symbol
pages, long-press backspace repeat, haptics). It uses only
`InputConnection.commitText/deleteSurroundingText/sendKeyEvent`, keeps no typed
buffers, and has no network permission.

`services/ZenithAutofillService.kt` fills matching credentials (title/URL match
against the calling package) when the vault is unlocked and offers a save flow
through the translucent `SaveCredentialActivity`. Both are declared with their
system bindings in the manifest.
