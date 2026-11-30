# Privacy

Zenith is local-first by construction. This document states exactly what data
exists, where it goes, and which permissions are used and why.

## Data flows

- **User records** (tasks, notes, transactions, health entries, records, vault
  ciphertext, …) live only in the local Room database `zenith.db` in app-private
  storage.
- **Preferences** (theme, dock, gestures, window state) live in a local
  DataStore file.
- **Backups** are written only where the user chooses, via the Storage Access
  Framework. The automatic weekly backup stays in the app's private
  `backups/` folder and never includes vault tables.
- **Network**: the app declares **no INTERNET permission**. Nothing can leave
  the device at the OS level. OCR runs on a bundled ML Kit model; QR/barcode
  decoding uses the bundled ZXing library.

## Permissions used

| Permission | Why | When requested |
| --- | --- | --- |
| POST_NOTIFICATIONS | reminders, bills, automation alerts | on first reminder flow (Android 13+) |
| READ_MEDIA_IMAGES / VIDEO / AUDIO | Photos, Video, Music screens | media screens only |
| READ_EXTERNAL_STORAGE (≤API 32) | same purpose on older devices | media screens only |
| MANAGE_EXTERNAL_STORAGE (optional) | whole-storage browsing in Files | explicit user action in Files; the app degrades to SAF-only without it |
| READ_CONTACTS | one-way import into Contacts | explicit import action |
| PACKAGE_USAGE_STATS | App Usage screen | special access via Android settings, with explanation |
| QUERY_ALL_PACKAGES | External App Manager inventory | manifest-declared; see SECURITY.md for the Play-policy note |
| FOREGROUND_SERVICE_MEDIA_PLAYBACK | music playback notification | when playback starts |
| BIND_INPUT_METHOD / BIND_AUTOFILL_SERVICE | keyboard / autofill services | user enables them in Android settings |

## Never happens (by code and by policy)

- No account, no login, no analytics SDK, no advertising.
- The keyboard never stores, logs or transmits typed text; it holds no network
  capability and no database of its own.
- No screenshots of user content are taken; no usage data is computed beyond
  what Android itself exposes (and only after explicit special access).
- No automatic deletion: cleanup paths (trash emptying, duplicate deletion)
  always require an explicit user confirmation.

## Accessibility notes

Adjustable text scale, reduced-motion and reduce-transparency switches in Theme
Studio, 48dp-class touch targets in shared components, content descriptions on
all icon buttons, visible alternatives to every gesture, and dark/light themes
with sufficient contrast (WCAG AA targets; verify per docs/TESTING.md).
