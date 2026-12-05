# Handoff 10: game-builder → qa + compliance-gate

- **App:** `float-rule` · **Stage:** build (compliance attempt 3 Defect 1, fix (b); QA attempt 6 Defect 1) → qa → compliance · **Date:** 2026-12-02

## Delivered
- **apps/float-rule/app/lib/features/play/play_screen.dart: rewarded load is modal.**
  - **Overlay:** while `_adLoading` is true, a full-route overlay sits above the whole Scaffold, AppBar included. It is a `ModalBarrier` (not dismissible) plus a card with a spinner, "Loading ad…" and **Cancel** (`Key('cancel-ad')`). The board, Undo, Hint, Restart, help and the AppBar back button cannot be tapped. The card scrolls if the text is large.
  - **Back:** `PopScope(canPop: !loading)` turns system back during a load into Cancel. The player stays on Play, and the request ends as `cancelled`.
  - **`cancelRewarded()` call sites:**
    - Cancel
    - back while loading
    - `dispose()`, which covers every way of leaving the screen, including programmatic pops
    - Levels
    - Restart
    - the chart being solved (`_onSolved`)
    - the start of `_next()`, before `beforeNextLevel()` and the interstitial
  - **Results:** `cancelled` shows no message, the same as `notRewarded`. Only `unavailable` shows the SnackBar. The `mounted` checks after the await are kept, and the flag still clears in `finally`.
- **apps/float-rule/app/lib/features/play/play_screen.dart: SnackBar inset.**
  - The floating "No ad available" SnackBar's bottom margin is now measured. It is the distance from the top of the Undo/Hint bar (a `GlobalKey` on `_Controls`) to the bottom of the screen, plus 8 dp. That covers any nav-bar inset and text scale.
  - The fallback, used if the bar is not laid out yet, is 88 dp plus `MediaQuery.paddingOf(context).bottom`.
- **apps/float-rule/app/lib/app/strings.dart:** new `Strings.cancel`.
- **apps/float-rule/app/test/rewarded_modal_test.dart (new):** six tests, all using `FakeAdsService.holdRewardedLoad` / `holdInterstitial`.

  | Test | What it checks |
  |---|---|
  | modal | Board taps, Restart and Hint are blocked while loading. Still exactly 1 request. |
  | Cancel | The overlay closes, nothing is busy and there is no SnackBar. A late load is discarded (`rewardedShown` 0, `lateRewardedDiscarded` 1), with no hint. |
  | Sequence 1 | Watch ad → chart solved: the request is cancelled at solve → Next: the interstitial shows (1) and Level 7 opens → the late load is discarded, `rewardedShown` 0. |
  | Sequence 2 | Menu → Pack → L6 → Watch ad → system back: cancelled, still on L6. Watch ad again → route popped: `dispose` cancels, Pack is visible. The late load is discarded and `rewardedShown` is 0. |
  | Sequence 3 | Interstitial held on screen → Watch ad: `unavailable` at once, no loading overlay, SnackBar shown, no hint, `rewardedShown` 0. |
  | Restart | Restart after Cancel is harmless. |

- **apps/float-rule/app/test/app_test.dart:** removed the attempt-5 `PendingRewardedAds` tests (they overrode `showRewarded`, which bypasses studio_core's busy rules). `rewarded_modal_test.dart` replaces them. The no-fill SnackBar test remains.
- **QA's untracked tests:**
  - `test/qa/qa_snackbar_inset_test.dart` passes all 12 cases.
  - `test/qa/qa_rewarded_inflight_test.dart` still passes.

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test tool`: 47 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 130 passed, 0 failed, 0 skipped. This includes `test/qa/`.
- [x] `dart run tool/gen_levels.dart --verify`: OK. No level changes.
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug` and on-device check: not run here. There are no native changes.

## Open issues / risks
- **Uncommitted test files:** `test/qa/qa_snackbar_inset_test.dart` (QA) and `test/rewarded_modal_test.dart` are untracked and should be committed with this change.
- **Cancel after load:** once the rewarded ad has loaded it is on screen, so cancel is a no-op by design (studio_core handoff 09). The player cannot reach Next, Levels or back during that time.

## Asks of the receiver
1. QA: re-run the suite. Manually check the loading overlay at 1.3× text, and back during a load.
2. compliance-gate (attempt 4): re-check C22 and C23 against sequences 1–3 above and studio_core handoff 09.
