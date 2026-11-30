# Performance strategy

## Startup and memory

- Application onCreate does only: container construction (lazy everywhere),
  window-manager restore (async), data seed (async, once), worker scheduling
  (WorkManager dedupes with `KEEP`).
- Nothing eagerly initializes modules: DAOs and engines are `by lazy`, screens
  are composed only when their window is on top.
- The internal window manager's three states — **Active** (composed), **Suspended**
  (state kept, composable removed), **Restorable** (rebuilt from persisted JSON) —
  bound memory usage regardless of how many apps the user has opened.

## Lists and recomposition

- `LazyColumn`/`LazyVerticalGrid` everywhere; stable `key = { it.id }` on all
  item lists.
- Flow collection via `collectAsStateWithLifecycle` (116 call sites migrated in
  round 2): Room queries stop while the app is backgrounded instead of running
  for the whole composition lifetime.
- Hot screens cache derived lists in `remember` keyed on their actual inputs —
  the calendar precomputes day→event maps once per (month, events) instead of
  re-running recurrence expansion per recomposition per day cell; the Notes
  screen keeps one Room subscription keyed by the query state instead of
  re-subscribing on every keystroke.
- Charts are Canvas-drawn (no charting library), so Insights and dashboards add
  no dependency weight.
- Thumbnails are decoded once per item via `contentResolver.loadThumbnail` with
  small target sizes; the Storage widget reads disk stats on an IO dispatcher
  once, not on the main thread per recomposition.
- Global search is debounced 250 ms; theme sliders commit to DataStore on drag
  end, not per frame.

## Rendering profiles

`ThemeSettings.perf` selects one of five profiles consumed by the theme engine:

| Profile | Blur/gradient | Translucency | Motion |
| --- | --- | --- | --- |
| Full | enabled | glass alpha | full |
| Balanced (default) | moderate | glass alpha | full |
| Lightweight | static gradients | higher alpha (0.92) | reduced |
| Reduced motion | static | normal | 0 (instant transitions) |
| Low power | none | 0.92 | 0 |

The Frosted/Liquid styles draw soft radial-gradient fields behind surfaces
instead of per-surface RenderEffect blurs: visually close, dramatically cheaper
on low-end GPUs, and honest about what is implemented.

## Measurable targets (to be verified on hardware, never assumed)

| Metric | Target | How to measure |
| --- | --- | --- |
| Cold launch | < 2 s on a supported test device | `adb shell am start -W com.zenith.os/.MainActivity` |
| Warm launch | < 1 s | same, second run |
| Transitions | 60 FPS on 60 Hz devices | Compose layout inspector / `adb shell dumpsys gfxinfo com.zenith.os` |
| Typical global search | < 300 ms on ~10k records | `adb logcat` timing around `SearchEngine.search` |

## Measured APK sizes (2026-11-30, this toolchain)

The bundled ML Kit OCR pipeline ships ~10 MB of native code per ABI. Per-ABI
APK splits deliver one pipeline per device type; the universal APK stays for
mixed-device installs.

| Variant | Size |
| --- | --- |
| release arm64-v8a (primary device target) | **18.3 MB** (was 48.4 MB universal-only) |
| release armeabi-v7a | 14.1 MB |
| release x86 / x86_64 | 18.8 / 18.9 MB |
| release universal | 46.2 MB |
| debug universal | 106.2 MB (unminified Compose + icon library dex — dev-only) |

Remaining release weight is ML Kit OCR (kept deliberately: real offline
feature) + AndroidX/Compose runtime. Startup/frame/memory numbers in the table
above are TARGETS, not measurements — no profiling hardware was available in
the build environment; see docs/development-progress/KNOWN_LIMITATIONS.md.

The database uses indices on the hot query paths (`tasks.dueAt/status/parentId`,
`tasks.completedAt`, `events.startAt`, `txns.date`, `notes.updatedAt`,
`cards.dueAt`, `records.kind`, `records.expiresAt` (daily expiry scans),
`trash.deletedAt`, `people.nextTouchAt`, `list_items.kind/parentId` — see
`@Index` declarations). Search uses raw SQL `LIKE` over indexed columns with
`LIMIT`s; if datasets grow past tens of thousands of rows, add FTS4/FTS5
tables (roadmap).
