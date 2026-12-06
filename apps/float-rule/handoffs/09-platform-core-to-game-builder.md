# Handoff 09: platform-core → game-builder (full-screen busy state + rewarded cancel)

- **App:** `float-rule` (and `packages/studio_core`, used by every app) · **Stage:** build (compliance attempt 3 BLOCK, Defect 1, fix (a): studio_core part) → build (game-builder wiring) → qa → compliance · **Date:** 2026-12-02

## Delivered
- **packages/studio_core/lib/src/ads/full_screen_coordinator.dart (new, internal):** `FullScreenCoordinator`, the SDK-free rule "one full-screen ad at a time". `GoogleAdsService` and `FakeAdsService` both use it, so app tests run the production logic.
- **packages/studio_core/lib/src/ads/rewarded_attempt.dart:**
  - New `RewardedResult.cancelled` (`wasShown` is false).
  - `RewardedAttempt.cancel()`, and a synchronous `onSettled` hook, so the busy flag clears with no microtask gap.
- **packages/studio_core/lib/src/ads/ads_service.dart:**
  - New interface members `isFullScreenBusy` and `cancelRewarded()`.
  - `maybeShowInterstitial` now refuses while busy and marks the interstitial busy from show until dismissed or failed (a `show()` throw also clears it).
  - `showRewarded` goes through the coordinator. Its signature is unchanged.
- **packages/studio_core/lib/testing.dart:** `FakeAdsService` mirrors all of this. New switches and counters are listed below.
- **Tests (studio_core 69, was 44):**
  - `test/full_screen_coordinator_test.dart` (12 new)
  - `test/fake_ads_full_screen_test.dart` (9 new)
  - `test/rewarded_attempt_test.dart` (+4 cancel and settle cases)
- **apps/float-rule/app/lib/features/ads/rewarded_hint.dart:** doc comment only (the new `unavailable` cause and `cancelled`). No logic change.
- **starter/CHANGELOG.md:** entry under Unreleased.

## API for the Play screen wiring
```dart
// AdsService (studio_core)
bool get isFullScreenBusy;   // rewarded loading/showing, or interstitial showing
bool cancelRewarded();       // true if an in-flight request was cancelled before its ad loaded
Future<RewardedResult> showRewarded({required void Function() onReward}); // unchanged
// RewardedResult: rewarded | notRewarded | unavailable | cancelled
```
- **Cancel semantics:**
  - `cancelRewarded()` before the ad loads: that request's future completes with `cancelled` straight away. `onReward` never runs. A load that completes later is disposed and never shown. `isFullScreenBusy` becomes false at once, so a following `beforeNextLevel()` interstitial is allowed again.
  - After the ad has loaded, it is on screen. The user cannot tap the app meanwhile, so cancel is a no-op that returns false, and the request ends normally (`rewarded` or `notRewarded`).
  - Safe to call at any time, any number of times, including with nothing in flight. Only one rewarded request runs per service at a time, so no token is needed.
- **Busy semantics:**
  - Interstitial requested while a rewarded request is in flight: returns false, nothing shown, and the pacer does not count it.
  - Rewarded requested while an interstitial is showing, or while another rewarded request is in flight: returns `unavailable` at once, with no load.
  - With the current code, `requestRewarded` therefore shows the "No ad available" SnackBar for those cases. That is correct for the interstitial case. The second-request case cannot happen behind your `_adLoading` guard.
- **Suggested wiring (your call):**
  - Call `ctx.services.ads.cancelRewarded()`:
    - in `PlayScreen.dispose()`
    - before `_next()` / `beforeNextLevel()`
    - on Levels, Restart and system back (`PopScope`)
    - when the chart is solved, if the "Loading ad…" state is not kept visible
  - Treat `RewardedResult.cancelled` like `notRewarded`: no SnackBar. The current `== unavailable` check already does this. Keep the `mounted` checks after the await.
- **FakeAdsService switches for your tests:**
  - `holdRewardedLoad = true` keeps a load pending. `completeRewardedLoad()` then completes it with `rewardedResult`. If you never call it, the load never completes, and the request ends by the timeout (constructor `rewardedLoadTimeout`, default 10 s) or by `cancelRewarded()`.
  - `holdInterstitial = true`, then `dismissInterstitial()`.
  - Readouts: `rewardedShown`, `lateRewardedDiscarded` (a late load that was disposed), `isRewardedLoadPending`, `isRewardedInFlight`, `isInterstitialShowing`, `isFullScreenBusy`, `rewardedRequests`, `interstitialsShown`.
  - Defaults keep the old instant behaviour.
  - Your test fakes that override `showRewarded` (`PendingRewardedAds`, QA's `SlowRewardedAds` / `NoFillAds`) still compile, but they bypass the busy rules. Use `holdRewardedLoad` instead when you test the overlap sequences.

## Definition of done (met?)
- [x] studio_core: `dart format`, `flutter analyze` (clean) and `flutter test` (69/69).
- [x] shaping-steps (80/80) and yarn-runway (108/108): format, analyze and test clean. Both starters are also clean and green.
- [x] float-rule: format and analyze clean. `flutter test`: 125 pass and 4 fail, all 4 in QA's untracked `test/qa/qa_snackbar_inset_test.dart`. Those same 4 fail at HEAD (54c3fff) without this change (checked in a clean worktree). It is a SnackBar-over-Undo layout finding from QA attempt 6, not caused by this change.
- [x] `python3 scripts/validate_repo.py` passes.
- [x] Consent-first order, test IDs only, no new dependency, endpoint or data.
- [ ] On-device check: not run (no emulator here).

## Open issues / risks
- If the SDK never delivers an interstitial's dismissed or failed-to-show callback, the busy flag stays set and rewarded requests return `unavailable` for the rest of the session. That is a fail-safe direction: no ad shows. There is no watchdog by design.
- Consent withdrawn mid-load still ends as `unavailable` (the late load is refused), not `cancelled`.

## Asks of the receiver
1. game-builder: wire `cancelRewarded()` into the Play screen per Defect 1, and add app tests for sequences 1 to 3 from `gates/compliance.md`, using `holdRewardedLoad` / `holdInterstitial`.
2. Then QA and compliance (attempt 4) re-check the rewarded flow together with the studio_core change.
