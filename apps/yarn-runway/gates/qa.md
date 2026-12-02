---
gate: qa
app: yarn-runway
verdict: FAIL
reviewer: qa
date: 2026-12-02
attempt: 3
---

# QA gate: Yarn Runway

## Verdict
**FAIL**: at rework 2 (3241b0a, CI head 46265fe), the floating "New check" button covers the in-content banner on Projects at certain scroll positions, a regression from moving the banner into the scrolling list. Everything else passes, including the APK build and all acceptance criteria.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 30 files, 0 changed
- [x] `flutter analyze`: No issues found
- [!] `flutter test`: 99 passed, 1 failed, 0 skipped. All 99 builder tests and earlier QA tests pass. The new QA test `test/qa/qa_banner_scroll_test.dart` "Projects: banner never overlaps the FAB while scrolling" fails (defect 1)
- [x] `flutter build apk --debug`: success. The PR run for 3241b0a (46810066565) was cancelled by the next push. The PR run for head 46265fe, which changes only `apps/yarn-runway/ASSETS.md` for this app, passed format, analyze, test and build apk: https://github.com/VedroxLabs/ai-app-studio/actions/runs/46810173048/job/143218217910
- [x] `app-ci` emulator smoke test on API 24 and API 34: no new dispatch. Rework 2 is Dart UI only: no native code, permissions, dependencies or start-up order changes. The attempt-2 smoke run at 5c1f23c still stands (API 24 https://github.com/VedroxLabs/ai-app-studio/actions/runs/46806476355/job/143207867318 · API 34 https://github.com/VedroxLabs/ai-app-studio/actions/runs/46806476355/job/143207867299). Re-dispatch once after the defect 1 fix

### Required tests exist
- [x] App boots to the home screen (app_test)
- [x] Every screen in spec.md is reachable (app_test)
- [x] Consent completes before AdsService initialises (studio_policy_test)
- [x] No ad widget on the first screen of the first session:
  - app_test
  - QA `qa_startup_order_test.dart` (4 cases, fake and production session tracker, real start-up order) still passes with `ContentBanner`
- [x] Interstitial frequency cap respected (studio_policy_test, app_test)
- n/a Games tick/level test: this is a tools app

### Manual / judgement
- [x] Every acceptance criterion checked (see the table below)
- [x] Back button: unchanged from attempt 2; tested
- [x] 1.3x font: tested, including "Verdict on a small phone at 1.3x text" in the new accidental-click group
- [x] Dark mode: tested
- [x] Offline launch: unchanged; content is local
- [x] Settings has the privacy policy, privacy options and licences. `registerStudioLicenses()` is in main.dart, and the Credits text now includes the Material Icons CC BY 4.0 line (tested)
- [x] No placeholder text or debug UI. The empty-state copy was fixed ("Weigh the ball, work one row, weigh it again…")
- [!] **Ad placement:** the banner must never be covered by app UI. It is covered on Projects (defect 1)

### Performance
- [x] Unchanged from attempt 2: bounded inputs and memoised results. QA perf tests pass
- [x] Banner requests are lazy: a slot is requested only when its list item is first built. `AutomaticKeepAliveClientMixin` keeps it alive afterwards, so scrolling does not re-request

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Verdict rule; 50→47.6 g, 18 rows → 18 left, Tight; 20 rows → "Short by ~2 rows" | PASS | runway_test, app_test AC1 |
| 2 | Shaping "+2 sts every 4 rows" lowers rows left | PASS | shaping_test, app_test AC2 |
| 3 | g ↔ oz and cm ↔ in give the same verdict | PASS | unit and widget tests |
| 4 | Second weight ≥ first → inline error | PASS | app_test AC4 |
| 5 | Readings persist; re-weigh updates the verdict | PASS | storage_test, app_test AC5 |
| 6 | ≥ 10 unit tests each area | PASS | 15 / 14 / 12 / 12 |
| 7 | App passes checklists/qa-release.md | FAIL | defect 1 |

## Evidence
- Flutter 3.50.1 in apps/yarn-runway/app: `dart format` 0 changed; `flutter analyze` clean; `flutter test` +99 −1; `validate_repo.py` passed in this attempt's first run
- Review of `lib/features/ads/content_banner.dart`:
  - It keeps 32 dp, a divider, the banner, a divider and 32 dp, in a fixed tree, so `BannerSlot` is not re-created when readiness flips
  - The slot is hidden until ads are ready, and in the first session on Projects
  - Fine for the Check, Verdict and Buy screens, which have no floating UI
- **Test limitation:** the builder's accidental-click group measures `BannerSlot`, which in tests is always 0 × 0 because the fake banner never loads. The structural gaps (32 dp and a divider on both sides) still hold for a real 50 dp banner, but these tests only cover the end-of-scroll position
- **Defect 1 geometry** (360 × 690 dp phone; 12 saved projects; extended FAB at x 149–344, y 618–674; a real banner is 320 × 50 at x 20–340):
  - At the end of the list the banner bottom sits at y 569 (690 − 88 clearance − 32 − 1).
  - Scrolling back up by about 50–155 dp moves the banner into the FAB's band.
  - The FAB then covers the right half of the ad. A user who stops scrolling there sees a FAB over the ad, and a tap on "New check" sits directly on top of the ad.
  - The QA test models the real 320 × 50 banner from the slot's top edge and sweeps the scroll position back from the end. It finds overlaps over the first 100 dp of the sweep (that is 0–100 dp from the test end, about 50–150 dp from the real end).

## Defects (required if not PASS)
1. **FAB covers the banner on Projects while the list is scrolled**: `projects_screen.dart` puts `ContentBanner` inside the `ListView`, while "New check" is a `FloatingActionButton.extended` floating over the list. `fabClearance` (88 dp) only protects the end-of-scroll position. For about 50–150 dp of scroll back from the end, the FAB overlaps the ad. That breaks the "ads not overlapped by app UI / accidental clicks" rule and is a regression from attempt 2, where the banner sat in `bottomNavigationBar` under the FAB → Remove the floating element over scrolling ad content on Projects. Options:
   - (a) Replace the FAB with a pinned bottom action (Divider plus a padded `FilledButton` "New check" in `bottomNavigationBar`, the same pattern as Runway check), keeping the banner at the end of the list.
   - (b) Put "New check" as the first item in the list or in the app bar.

   Then make `test/qa/qa_banner_scroll_test.dart` pass without weakening it. The test may be adapted to the new button type, but it must still sweep scroll positions and model a 320 × 50 banner. Also extend the accidental-click group to sweep scroll positions, not only the end. → owner: flutter-builder

## Notes
- For compliance-gate:
  - On Runway check and Verdict, the in-content banner can scroll partly under the edge of the pinned action bar. The bar has a divider and 8 dp of padding before the button, so mid-scroll the visible part of the ad can be about 9 dp from "See verdict" or "Re-weigh". This is the standard inline-ad-over-pinned-bar pattern, and at rest at the end of the list the gap is ≥ 32 dp with a divider. QA does not treat it as a defect, but compliance should rule on it.
  - The policy URL still defaults to `https://example.com/privacy`.
- Behaviour, non-blocking: `ContentBanner` sits in an unkeyed `ListView` child list after the project cards, so adding or deleting a project moves it to a new index and re-requests the banner. This happens only on user action and is infrequent. Give it a `ValueKey` to keep the slot if desired.
- First session on Projects: the banner area stays as 66 dp of blank space (transparent dividers). Acceptable.
- Nothing was committed by QA. QA test files: `app/test/qa/qa_perf_test.dart`, `qa_startup_order_test.dart` and `qa_banner_scroll_test.dart` (new, red until defect 1 is fixed).
