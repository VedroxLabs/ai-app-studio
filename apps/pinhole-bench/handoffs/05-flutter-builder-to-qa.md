# Handoff 05: flutter-builder → qa

- **App:** `pinhole-bench` (store name **Needle Hour**) · **Stage:** build (rework, QA attempt 1) → qa · **Date:** 2026-12-05

## Delivered
- **One timing cap:** `lib/features/engine/time_format.dart` sets `maxExposureSeconds` to 30 days. Solargraphy (months) is logged on cards and is never timed.
  - `isTimeable()` checks a time against the cap.
  - `formatExposure` never throws. A non-finite time, or one over the cap, shows "–".
  - `formatRemaining` no longer shows "60.0" between 59.9 and 60 s.
- **D1 (major):**
  - `Reciprocity.correct` never returns NaN. An overflow becomes `infinity`, and `Corrected.isFinite` reports it.
  - Exposure shows "too long" in the result rows plus an inline "Too long to time: over 30 days…" line (key `too-long`). *Add to countdown* is disabled.
  - Table values are bounded to 1/4000 s … 10⁶ s (`TableError.outOfRange`) and the film editor shows an inline message.
- **D2 (minor):**
  - `CountdownController.start` does nothing for a frame that is non-finite or over the cap. This also covers stored data.
  - On Countdown, such frames show "too long" with *Start* disabled.
  - The T−10 s check compares seconds as doubles, so building a `Duration` from a huge time can no longer overflow.
- **Tests:**
  - `test/qa/qa_defects_test.dart`: QA's two reproductions, copied verbatim from gates/qa.md. Both pass.
  - `test/qa_fixes_test.dart`: 7 builder tests for the cap, formatting, NaN/infinity, table bounds, the 60.0 fix, the D1 UI and the D2 refusal.
  - `test/qa/qa_edge_values_test.dart`: QA's probe "frame can be added and started" encoded the old behaviour, which contradicts the D2 fix QA asked for. I changed it to assert "too long" and a disabled *Add*, with no exception. Please review this change.

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test`: 0 changed
- [x] `flutter analyze`: no issues
- [x] `flutter test`: 125 passed (QA's 116, plus 2 reproductions, plus 7 fix tests)
- [ ] app-ci re-run: not dispatched. Nothing is committed (orchestrator instruction).

## Open issues / risks
- The notification small icon is still `@mipmap/ic_launcher_foreground`. A monochrome drawable from asset-art would be cleaner. This is cosmetic.

## Asks of the receiver
1. Re-run the QA cases, both reproductions and app-ci.
2. Confirm the `qa_edge_values_test.dart` change.
