## What does this PR change?

<!-- One or two sentences: the user-visible or engineering outcome. -->

## Type

- [ ] fix (bug / crash / build)
- [ ] feature (new capability or app module)
- [ ] perf
- [ ] security / privacy
- [ ] tests
- [ ] docs

## Checklist

- [ ] `./gradlew assembleDebug` compiles
- [ ] `./gradlew testDebugUnitTest` green
- [ ] `./gradlew lint` reports 0 errors
- [ ] No new permissions added (the app must stay offline-capable: no `INTERNET`)
- [ ] UI uses the shared `Zt*` design-system components
- [ ] Database changes include a Room migration + updated `app/schemas`
- [ ] User data is never deleted silently (Trash / explicit confirmation)
- [ ] No secrets, keystores or `local.properties` committed
