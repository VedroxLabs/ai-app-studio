# Handoff 07: platform-core → qa (rewarded result signal)

- **App:** `float-rule` (plus `packages/studio_core`, which every app uses) · **Stage:** build (QA finding: rewarded lifecycle heuristic) → qa, then compliance · **Date:** 2026-12-02

## Delivered
- **packages/studio_core/lib/src/ads/rewarded_attempt.dart (new):**
  - `RewardedResult { rewarded, notRewarded, unavailable }`, with `wasShown`. Exported from `studio_core.dart`.
  - Internal `RewardedAttempt` state machine, driven by the SDK load and full-screen callbacks:
    - load failure, load timeout (10 s default), ads disabled before load, or a show failure → `unavailable`
    - dismissed after the reward → `rewarded`
    - dismissed without the reward → `notRewarded`
  - An ad that loads after the timeout, or after consent was withdrawn, is disposed and never shown.
  - Once an ad has loaded there is no timeout.
  - `onReward` runs at most once. The result completes exactly once.
- **packages/studio_core/lib/src/ads/ads_service.dart:**
  - `AdsService.showRewarded` now returns `Future<RewardedResult>`. The future completes when the ad closes, or as soon as no ad can show.
  - `GoogleAdsService` wires `RewardedAdLoadCallback`, `FullScreenContentCallback` and `show()` errors into `RewardedAttempt`.
  - New optional `GoogleAdsService(rewardedLoadTimeout:)`.
- **packages/studio_core/lib/testing.dart:** `FakeAdsService` gains `rewardedResult` (default `rewarded`, the old behaviour) and `rewardedRequests`.
- **packages/studio_core/test/rewarded_attempt_test.dart (new, 11 tests):** covers every path above, including a late load after timeout and consent withdrawn mid-load. `consent_withdrawal_test.dart` now also asserts `unavailable`.
- **apps/float-rule/app/lib/features/ads/rewarded_hint.dart:**
  - `requestRewarded` is now a thin wrapper that returns `RewardedResult`. It never throws.
  - Removed: `AppLifecycleListener`, the 10 s timer, the 500 ms post-resume delay and the app-local `RewardedOutcome` enum.
- **apps/float-rule/app/lib/features/play/play_screen.dart:** a one-token change, `RewardedOutcome.unavailable` → `RewardedResult.unavailable`. The SnackBar is shown only for `unavailable`, as before.
- **apps/float-rule/app/test/rewarded_hint_test.dart:** rewritten for the new API. Covers:
  - not ready
  - rewarded
  - no fill
  - closed early
  - a lifecycle change, as from the notification shade, which no longer affects the outcome
  - an unexpected error
- **apps/float-rule/app/test/app_test.dart:**
  - The no-fill test now expects the SnackBar at once (no 10 s wait).
  - New test: closed early gives no hint and no SnackBar.
- **starter/CHANGELOG.md:** entry under Unreleased.

## Definition of done (met?)
- [x] `dart format`, `flutter analyze` (clean) and `flutter test` (green) for studio_core (44), float-rule (111), shaping-steps (80) and yarn-runway (108). Both starters are also clean and green.
- [x] `python3 scripts/validate_repo.py` passes.
- [x] Consent-first order unchanged. Only test ad unit IDs. No new dependency, network endpoint or data.
- [ ] On-device check with the test rewarded unit: not run. There is no device or emulator in this environment.

## Open issues / risks
- **API change:** subclasses that override `showRewarded` returning `Future<void>` no longer compile. The only ones in the repo were float-rule test fakes, now updated. shaping-steps and yarn-runway do not use rewarded ads.
- **Callback order:** if the SDK reported the reward *after* dismissal, the reward is still granted but the result would read `notRewarded`. On Android the reward arrives first. float-rule only branches on `unavailable`, so this edge case cannot cause a wrong SnackBar.
- **Re-gating:** `rewarded_hint.dart` is ad-gating code, so float-rule's QA and compliance gates (both at earlier commits) need a fresh attempt for this change.

## Asks of the receiver
1. QA: re-verify the rewarded-hint flow, including QA finding `gates/qa.md` line 109 (lifecycle heuristic). If a device is available, test with the notification shade pulled during the request, and with airplane mode (expect the SnackBar at once, or after the 10 s load timeout, with no late ad).
2. Orchestrator: route float-rule to compliance-gate for a delta check of `rewarded_hint.dart` after QA.
