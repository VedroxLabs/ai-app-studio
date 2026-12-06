# Handoff 04: game-builder → qa

- **App:** `float-rule` · **Stage:** build (QA rework 1) → qa · **Date:** 2026-12-02

## Delivered
- **Defect 1, touch targets:**
  - apps/float-rule/app/lib/game/board_component.dart: a compact layout is used when the wide clue chips would make stitches smaller than 30 dp.
    - The clue column is a fixed 24 dp, with a 2 dp gap and 2 dp side margins.
    - Each clue shows only its number. A correct row shows a tick instead, so the state is a shape and not only a colour.
    - On a 320 dp phone, 12-stitch rows get 24.2 dp stitches.
  - apps/float-rule/app/tool/gen_levels.dart: L51–60 are now 12 stitches wide and 10–12 rows tall (previously 16 wide, 8–10 tall). I regenerated the levels.
    - Only level_051 to level_060.json changed. L1–50 are byte-identical.
    - `--verify` reports OK, and a second run reproduces the files byte for byte.
  - apps/float-rule/spec.md: the difficulty-curve line now says 12 sts for L41–60.
  - apps/float-rule/ASSETS.md: rows for level_051 to level_060 now carry the new motif names.
- **Defect 2, landscape:**
  - apps/float-rule/app/lib/app/orientation.dart: new `lockPortrait()` (`SystemChrome.setPreferredOrientations([portraitUp])`).
  - apps/float-rule/app/lib/main.dart: calls `lockPortrait()` before `runApp`.
  - apps/float-rule/app/android/app/src/main/AndroidManifest.xml: `android:screenOrientation="portrait"` on MainActivity.
- **Studio decision, no interstitial in the first session:**
  - apps/float-rule/app/lib/features/ads/ad_breaks.dart: `beforeNextLevel()` returns false while `services.session.isFirstSession` is true.
  - The flag is read on every call from studio_core's SessionTracker, not cached.
- **Rewarded hint failure:**
  - apps/float-rule/app/lib/features/ads/rewarded_hint.dart: new `requestRewarded()` returns `rewarded`, `closed` or `unavailable`.
  - It returns `unavailable` if ads are not ready, if `showRewarded` throws, or if no reward and no ad screen arrive within 10 s. Whether an ad screen appeared is read from the app lifecycle (the app leaves `resumed`).
  - A late reward is still granted.
  - On `unavailable`, play_screen.dart shows the SnackBar "No ad available right now, try again later".
- **Tests:**
  - test/qa/qa_landscape_test.dart is replaced by test/qa/qa_portrait_lock_test.dart. It checks:
    - the SystemChrome call
    - that `main()` locks the orientation before `runApp`
    - the manifest entry
    - that Play and Complete fit at 1.3× text on 960×600 and 1280×800 landscape, where Android 16 ignores the lock on screens ≥ 600 dp wide
  - New test/touch_target_test.dart: every level is ≥ 24 dp on 320×568 at 1.0× and 1.3× text, and taps map to the right stitch in the compact layout.
  - New test/rewarded_hint_test.dart: covers ads not ready, rewarded, timeout, and an ad shown then closed.
  - ads_policy_test: the first-session interstitial test now asserts "never in the first session", across 10 levels and 100 minutes.
  - app_test: a no-fill rewarded ad shows the SnackBar and grants no hint.
  - levels_test: pack 3 must be 12 stitches wide.
  - QA's qa_touch_target_test.dart and qa_startup_order_test.dart are unchanged and pass.

## Definition of done (met?)
- [x] `flutter pub get` OK
- [x] `dart format --set-exit-if-changed lib test tool`: 42 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 87 passed, 0 failed, 0 skipped. This includes test/qa/.
- [x] `dart run tool/gen_levels.dart --verify`: OK, 60 levels. Output is deterministic.
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally (no Android SDK here). app-ci must confirm it. The manifest attribute is the only native-side change.

## Open issues / risks
- **SnackBar timing:** with a slow network, a rewarded ad that loads after 10 s can appear after the SnackBar. The reward is still granted. studio_core's `showRewarded` has no failure callback.
  - **Proposed for platform-core:** add an `onUnavailable` or result value to `AdsService.showRewarded`. It would replace the lifecycle heuristic.
- **Compact clue chips:** they drop the small contrast swatch. The tutorial overlays still explain the number.
- **Lint warning:** a fixed `screenOrientation` triggers Android lint's LockedOrientationActivity warning on release lint, if lint is ever run. On Android 16+, large screens ignore the lock, and the 1.3× check above covers that case.
- **product-spec text:** the Acceptance notes in spec.md (lines on "pack 3 … 12/16 sts" and "16-stitch rows") predate this rework. product-spec should refresh them.
- **asset-art / uniqueness-auditor:** the L51–60 motifs and names changed. They are still built from the same original tiles in tool/motifs.dart.

## Asks of the receiver
1. Re-run qa-release, including a manual mis-tap check on a real 360 dp device when one is available.
2. Confirm the APK build and emulator smoke test on app-ci.
