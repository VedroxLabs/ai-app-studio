# Handoff 05: flutter-builder → platform-core

- **App:** `story-chair` (Baithak Voice, being renamed) · **Stage:** build → shared CI · **Date:** 2026-12-06

## Delivered
- `app/android/app/build.gradle.kts`: the Play application ID now lives in one constant, `val studioApplicationId = "com.vedroxlabs.baithak_voice"` (used for `applicationId`). Commit d85a439 moved it off the slug-derived `com.vedroxlabs.story_chair`, following the uniqueness-gate advisory.

## Definition of done (met?)
- [x] app-ci run 47670453933 on d85a439: build and release-manifest pass.
- [ ] emulator-smoke (API 24, 34) fails. This is not an app crash.

## Open issues / risks
- Cause: `.github/workflows/app-ci.yml` line 160 builds the package name from the slug: `PKG="com.vedroxlabs.$(echo slug | tr '-' '_')"`. For this app that gives `com.vedroxlabs.story_chair`, which is no longer installed. `monkey` finds no launcher and `pidof` returns nothing, so the job fails.
- Any app whose ID differs from its slug hits the same failure. This app will change its ID again (legal rename pending).

## Asks of the receiver
1. In `emulator-smoke`, read the ID from the APK instead of the slug. For example, `PKG=$(aapt2 dump packagename app-debug.apk)` or `apkanalyzer manifest application-id app-debug.apk`. A fallback is `grep -oP '(applicationId = "|studioApplicationId = ")\K[^"]+' apps/$SLUG/app/android/app/build.gradle.kts`, with the slug form as the last resort.
2. Optional: make `scripts/new_app.py` write the `studioApplicationId` constant, so every app has one place for its ID.
3. Re-dispatch app-ci for `story-chair` when it is done and tell flutter-builder.
