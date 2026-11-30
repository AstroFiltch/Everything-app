# Security design

## Vault

- **Key hierarchy.** A random 32-byte *data key* encrypts every credential and
  secure-note field with **AES-256-GCM** (fresh IV per encryption; blob format
  is `1 byte IV length | IV | ciphertext`). The data key is wrapped by an
  **AndroidKeyStore AES-256-GCM key** (`zenith_vault_key`) that never leaves the
  secure hardware. Locking the vault zeroes the in-memory data key.
- **Master password.** The password is an *authentication factor*, not the
  encryption key: setup stores `PBKDF2WithHmacSHA256(password, salt, 600_000)`
  as a verifier for new vaults (salt is random 16 bytes; the iteration count is
  stored per vault, so vaults created before this change keep their 310_000
  verifier and still verify correctly). A wrong password fails the verifier
  (constant-time comparison); the password is never stored, logged, or
  transmitted.
- **Biometric unlock (real, not a UI gate).** When enabled, the data key is
  additionally wrapped under a second, **auth-bound Keystore key**
  (`zenith_vault_bio_key`, `setUserAuthenticationRequired(true)` + a 30 s
  device-credential window) and stored in `vault_meta.biometricEnc` (schema
  v2). A successful `BiometricPrompt` opens that window; only then can the
  unwrap run. The master-password path is unchanged and always available.
- **Autolock (real, lifecycle-driven).** `MainActivity` forwards ON_STOP/ON_START
  to the vault: on return, the vault locks if the configured interval
  (`autoLockMin`, 0 = lock immediately) elapsed in the background. The interval
  is editable from the vault and shown in the subtitle.

## What we explicitly do NOT claim

- No cloud sync, no zero-knowledge server, no encrypted channel to anywhere —
  everything is on-device by design.
- The automatic weekly backup excludes the three vault tables; the restore path
  skips vault tables from any import file with a warning (the wrapping key is
  device-bound, so imported vault rows could never decrypt). The manual export
  also excludes vault data.
- **Autofill matches the calling app package by exact equality** against the
  stored URL/title of credentials saved from that app. There is deliberately no
  substring or web-domain matching: an offline app cannot verify web origins,
  and substring matching would let an attacker-chosen package harvest vault
  entries whose title merely contains it. Consequence: browser/website logins
  are not autofilled; open them from the vault manually.

## Hardening measures in place

- `android:allowBackup="false"` plus `dataExtractionRules` that exclude every
  domain from cloud backup and device-to-device transfer on Android 12+.
- The app does not request the `INTERNET` permission at all — there is no
  network channel to harden because none exists.
- Release builds run R8 with keep rules only for Room entities, ZXing and ML Kit.
- No sensitive values in logs: the codebase contains no logging of credential
  fields, and `BuildConfig.DEBUG` logging is not used at all.
- The IME stores nothing, performs no logging, and the app holds no network
  permission; password fields run in a mode with no character previews by
  design.
- Export/import validates the document (`app: "zenith*"`), a strict identifier
  whitelist on every table/column name, and schema-column intersection for the
  union of all rows, inside a single transaction; corrupt or hostile files are
  rejected before any write, and vault tables are never restored.
- Secret fields (master password, credential passwords, TOTP secrets) are
  masked in the UI; copied passwords are flagged sensitive on the clipboard
  and auto-clear after 30 seconds.

## Known limitations (stated, not hidden)

- Local encryption protects data at rest on a non-rooted device; on a rooted or
  compromised OS no application-level scheme can guarantee safety.
- `QUERY_ALL_PACKAGES` is required by the External App Manager to build the
  installed-app inventory; it is declared in the manifest and its purpose is
  documented in docs/PRIVACY.md. For a Play Store release, a restrictive
  `<queries>` allowlist should replace it (roadmap item).
