# Handoff 08: game-builder → qa (QA attempt 5 rework)

- **App:** `float-rule` · **Stage:** build (QA rework 5) → qa · **Date:** 2026-12-02

## Delivered
- apps/float-rule/app/lib/features/play/play_screen.dart: the Play screen now allows only one rewarded request at a time.
  - **Flag:** a `ValueNotifier<bool> _adLoading` is set just before `requestRewarded` starts.
  - **Hint while loading:**
    - The button is disabled (`onPressed: null`).
    - Its icon becomes a small spinner and its label reads "Loading ad…".
    - `_hint()` also returns early as a second guard, and the code after the sheet re-checks the flag before starting a request.
  - **Clearing:** a `finally` block clears the flag on every result (rewarded, notRewarded, unavailable) and if the request throws.
  - **Leaving the screen:** `dispose()` disposes the notifier. A result that arrives afterwards is dropped, and no SnackBar is shown on a dead context.
- apps/float-rule/app/lib/features/play/play_screen.dart: the "No ad available right now, try again later" SnackBar is now floating, with an 88 dp bottom margin.
  - **Why:** the default SnackBar covered the Undo/Hint bar, so tapping Hint right after a failed load hit the SnackBar. QA's in-flight test caught this.
- apps/float-rule/app/lib/app/strings.dart: new `Strings.loadingAd` ("Loading ad…").
- apps/float-rule/app/test/app_test.dart: new tests.
  - **Each result** (rewarded, notRewarded, unavailable), one test per result:
    - While the request is pending, Hint is disabled and shows "Loading ad…".
    - After the result, Hint is enabled again and shows its normal label.
    - The hint is granted only for rewarded.
    - The SnackBar appears only for unavailable.
  - **Leaving Play while loading:** pressing back while an ad is loading, then completing the request, raises no exception.
- QA's test/qa/qa_rewarded_inflight_test.dart (untracked) passes unchanged.

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test tool`: 45 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: 116 passed, 0 failed, 0 skipped. This includes `test/qa/qa_rewarded_inflight_test.dart`.
- [x] `dart run tool/gen_levels.dart --verify`: OK. No level changes in this round.
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally. There are no native changes.

## Open issues / risks
- `qa_rewarded_inflight_test.dart` is untracked and should be committed with this fix.

## Asks of the receiver
1. QA: re-run the suite and the manual check of the rewarded flow (tap Hint repeatedly while an ad loads).
