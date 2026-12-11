---
gate: qa
app: round-repeat
verdict: PASS
reviewer: qa
date: 2026-12-03
attempt: 1
---

# QA gate: Round Repeat

## Verdict
**PASS** at c8c4924. All 12 acceptance criteria pass, and the 11 builder deviations are acceptable.

**Test results:**
- **Local:** format reports 0 changed, analyze is clean, and the suite passes 166 tests (the builder's 130 plus 36 new QA tests), with none skipped.
- **CI:** app-ci run 47168843235 (dispatched with emulator and release_inspect) built the debug APK and passed the emulator smoke test on API 24 and API 34.
- **Release manifest:** it holds only SDK-merged permissions, the same 9 as hook-across and shaping-steps.
- **release-guard:** fails as expected, because the accounts and secrets do not exist yet.

**Solver:** the solver matches an independent brute-force reading of spec "Rules" on 5000 random stacks, the spec's worked cases word for word, and edge cases:
- coprime widths
- a single band
- 8 bands of widths 17–24
- duplicate widths
- the 24 / 600 target limits

**Layout:** every screen fits with Roboto metrics on 320 × 568, 320 × 640 and 360 × 640, at 1.0× and 1.3× text, with and without a 48 dp nav bar. That includes the Seam view with 8 breaking bands with long names, Fit with 5 nine-digit fixes, and the editor on a 24 × 20 band.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 45 files, 0 changed (QA tests included).
- [x] `flutter analyze`: No issues found (QA tests included).
- [x] `flutter test`: 166 passed, 0 failed, 0 skipped (Flutter 3.50.1 at /home/user/sdk/flutter).
  - The builder's 130 tests.
  - 36 new tests in `test/qa/`:
    - `qa_solver_test` (13)
    - `qa_small_screen_test` (14)
    - `qa_ads_export_persistence_test` (9)
- [x] `flutter build apk --debug`: success. app-ci run 47168843235 at c8c4924, job "build (round-repeat)": format 0 changed, analyze clean, "130 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47168843235/job/144476486505
- [x] `app-ci` emulator smoke test (same run): launched with monkey, and still running after 20 s.
  - API 24 success (pid 3919): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47168843235/job/144479960014
  - API 34 success (pid 3515): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47168843235/job/144479959981
- [x] release-manifest (same run, job 144476487018) succeeded. Its permissions are listed under AC6.
- n/a release-guard (job 144476486572) fails by design. It names:
  - `PRIVACY_POLICY_URL`, `ADMOB_APP_ID`, `ADMOB_BANNER_ID` and `ADMOB_INTERSTITIAL_ID`, which are not set
  - the release build, which is signed with the debug key

### Required tests exist
- [x] App boots to the home screen: app_test "boots to the empty state", and qa_small_screen_test "app text is laid out with Roboto".
- [x] Every screen in spec.md is reachable: app_test's AC10 walk and qa_small_screen_test's walk.
  - Designs, Band stack, Band editor, Fit, Seam view (plus its export sheet), Library and Settings.
- [x] Consent completes before `AdsService` initialises: ads_test "studio policy".
- [x] No ad on the first screen of the first session: ads_test "first session". qa_ads_export_persistence_test also checks that the first screen reserves no banner area and that `bannersCreated` is 0.
- [x] Interstitial frequency cap: ads_test, which covers a 60 s gap being refused and a 91 s gap being allowed.
- n/a Games tick / JSON level: this is not a game.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back button: every screen uses the default `MaterialPageRoute` pop.
  - Leaving the Seam view is the only break. `_openSeam` awaits the route, then calls `leftSeamView`.
  - QA tested: a dismissed export sheet, a failed share, and back from the Editor, Fit or Library never trigger an interstitial.
  - On-device feel is still pending (see Notes).
- [x] Text fits at 1.3×. There are no overflow errors on any screen, sheet or SnackBar with either Roboto or the test font. Landscape 640 × 320 at 1.3× also builds without errors.
- [x] Dark mode: app_test builds the core screens in dark mode with no errors.
- [x] Offline launch: content is in code, and the emulator launched with no network ("not connected" in the monkey stats). Corrupt storage starts empty (storage_test).
- [x] Settings has the privacy policy, privacy options (studio tiles), Open-source licences, units and Credits.
- [x] No placeholder or debug UI (`debugShowCheckedModeBanner: false`). The privacy URL placeholder is for compliance and release-guard to handle.

### Performance
- [x] perf_test passes locally:
  - solver with 8 bands ≤ 20 ms
  - raster at 600 × 160 ≤ 300 ms
  - export ≤ 2 s
  - stroke frame ≤ 16 ms
  - cold start < 3 s
- [x] qa_solver_test also times the worst case (8 bands, 17–24) at < 20 ms.
- [x] Code review:
  - The Seam image is rasterised once per design change (`identical` check), and pan and zoom redraw only that image.
  - The editor commits, and so saves, once per stroke end, not on every pointer move.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Solver fit case: 6, 8, 12 at T = 160 gives L = 24, then 168 and 144, both practical; 192 and 120 not listed | PASS | solver_test AC1; app_test AC1; qa_solver_test "AC1" |
| 2 | No-fit case: 7, 8 at T = 100 gives L = 56, with 56 and 112 not practical. Fixes ranked with "Seam filler on 8-st band: 98 sts, 2 left over" first, plus "Widen 7→8: 96 or 104 sts" and "Seam filler on 7-st band: 96 sts, 5 left over". Widen adds a column and Undo restores it | PASS | qa_solver_test checks the three labels through `Strings.fixLabel` exactly as the spec words them; solver_test AC2; app_test AC2 ×2 (stack Undo and SnackBar Undo) |
| 3 | Gauge: 56 cm at 22 sts gives T = 123, and 22.05 in gives the same T; the cell ratio is 28:22 (±1 %) | PASS | gauge_test; app_test AC3 in cm and in, and the Seam canvas ratio; qa_solver_test "AC3" |
| 4 | Seam view: at 96 sts the 7-st band is outlined and labelled "5 left over", with the start marker; at a count every band divides, no outline | PASS | app_test seam group (`outlinedBands == [1]`, label "Band 2: 5 sts left over", start marker); seam_test. See deviation 3 for the wording. |
| 5 | Editor: every tool works and is undoable; cells ≥ 24 dp at 320 dp; horizontal pan in Move mode | PASS | band_test; app_test editor group. qa_small_screen_test: a 24 × 20 band has cells ≥ 24 dp in both axes in all 12 configurations, and the tools, swatches and Undo are reachable. |
| 6 | Export: both PNG modes open the share sheet, the long side is ≤ 4096 px, the app adds no `uses-permission`, and the release manifest has only SDK-merged permissions | PASS | app_test AC6; perf_test. qa test: 600 × 160 at gauges 5/80, 60/5 and 22/28 keeps both modes ≤ 4096 px, and the full round keeps the gauge ratio. Release manifest (job 144476487018): AD_ID, INTERNET, FOREGROUND_SERVICE, `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, ACCESS_NETWORK_STATE, WAKE_LOCK and ACCESS_ADSERVICES_AD_ID/ATTRIBUTION/TOPICS. This is identical to hook-across (run 47166568892) and shaping-steps, so it comes from studio_core's ads stack. share_plus 13.3.1 adds no permission: its library manifest (pub cache) declares `ShareFileProvider` (`exported="false"`, `grantUriPermissions`, paths = `cache-path share_plus/` only) and the `SharePlusPendingIntent` receiver (`exported="false"`). These match the extra provider and receiver at lines 146 and 157 of the merged manifest. |
| 7 | Persistence and limits: designs survive a restart; every limit is enforced with inline errors | PASS | storage_test; app_test AC7 ×4. qa test: an editor stroke, an applied widen fix, the chosen count, the seam filler flag, rows per 10 cm and units = inches all survive a restart. Limits: 1–8 bands, 2–24 sts by 1–20 rows, 2–4 colours of 16, target 24–600 (qa_solver_test checks 23 and 601), circumference, gauge and 50 designs. |
| 8 | Boundaries: all user-facing text in `lib/strings.dart`; a banned-word test covers it and `assets/`; ≥ 30 motifs in code | PASS | strings_test (banned words in strings.dart and assets/, and no `Text('literal')`); motifs_test (37 motifs). QA grep of lib/, assets/ and store/ for float/tracker/increase/decrease finds only code identifiers (`floatingActionButtonTheme` and one comment), never UI text. See Notes 1. |
| 9 | Ads: none in the first session; no banner on the Editor or Seam view; interstitial only when leaving the Seam view after an export, ≥ 90 s apart; banner spacing ≥ 32 dp with a divider at every 10 dp of scroll | PASS | ads_test. qa test, first session: 3 exports 5 minutes apart, so well past 90 s → 0 interstitials and 0 banners (the app-level `isFirstSession` guard holds where the pacer alone would allow one). Returning user: a dismissed sheet and a failed share → 0 interstitials; a real export → exactly 1, only after leaving. qa sweep: 320 × 568, 48 dp nav bar, 1.0× and 1.3×, Roboto, checking every tappable (InkWell, ListTile, GestureDetector and buttons, not only buttons) on Designs, Band stack, Fit and Library (all widths and the 4-st filter). It finds ≥ 32 dp at every 10 dp step. |
| 10 | Layout: no overflow at 1.3× on 320 × 640; controls ≥ 48 dp; cells ≥ 24 dp; edge-to-edge | PASS | app_test AC10 (test font); ads_test edge-to-edge. qa_small_screen_test with Roboto: no overflow, controls ≥ 48 dp, the Seam round area ≥ 120 dp tall, and every legend row and both export tiles above the nav bar, in all 12 configurations. |
| 11 | Performance and tests: budgets met; ≥ 20 solver cases plus a 1000-case divisibility check; ≥ 10 gauge cases | PASS | perf_test; solver_test has 27 cases including the 1000-case check; gauge_test has 13. QA adds a 5000-case brute-force comparison. |
| 12 | Passes `checklists/qa-release.md` | PASS | This report |

## Deviations (builder handoff 03): QA assessment
1. **Strings in `lib/strings.dart`.** Acceptable: the spec names this path, and there is a single strings file.
2. **`lib/engine/` and `lib/data/`.** Acceptable: the spec asked for a pure-Dart solver and motifs in `lib/data/motifs.dart`.
3. **Label "Star band: 5 sts left over".** Acceptable: it is the screen-table wording, and it contains AC4's "5 … left over".
4. **Usable counts are 24–600.** Acceptable: the Seam view maximum is 600 wide. QA checked that an unusable result shows the inline note and disables "Use this count", that the Seam button is disabled when no count is usable, and that a fix with an unusable count leaves the chosen count empty.
5. **No zero-leftover seam fillers.** Acceptable: such a count is already a practical L-multiple, so it is not a fix.
6. **Tie-break order.** Acceptable: it reproduces AC2's order, and the brute-force check confirms fixes are sorted by distance.
7. **Filler bands are not outlined.** Acceptable: the spec's outline marks *breaking* bands, and a filler's leftover is intended and shown in the legend. product-spec may want to confirm this in the Acceptance table.
8. **Design-level Undo (50 steps) on the Band stack.** Acceptable and needed for AC2's "Undo restores the band". An editor visit counts as one step, which QA verified in app_test.
9. **`ContentBanner` from studio_core.** Acceptable: the app does not fork it.
10. **Full-width banner at 320 dp.** Acceptable: the sweep confirms a 320 × 50 area.
11. **`banner_bootstrap_test` folded into `ads_test`.** Acceptable: the cases are present and passing.

## Evidence
- **Worktree:** /home/user/qa-round-repeat at c8c4924 (detached). Flutter 3.50.1 at /home/user/sdk/flutter. Format, analyze and test results are as above.
- **CI run 47168843235:**
  - detect success
  - build success
  - release-manifest success
  - emulator-smoke API 24 and API 34 success
  - release-guard failure (expected)
  - https://github.com/VedroxLabs/ai-app-studio/actions/runs/47168843235
- **Merged-manifest artifact:** artifact 15756967880 could not be downloaded, because the proxy blocks the blob host. The permissions and component line numbers come from the job log. The share_plus component attributes come from `/root/.pub-cache/hosted/pub.dev/share_plus-13.3.1/android/src/main/AndroidManifest.xml` and `res/xml/flutter_share_file_paths.xml`.
- **QA tests (new, not committed), in `apps/round-repeat/app/test/qa/`:**
  - `qa_solver_test.dart` (13):
    - the spec's worked cases, including exact fix labels
    - coprime 5/7/9 and 7/11
    - a single band (extras, exact multiple, 17 at T = 24)
    - 8 bands of 17–24 (L = 205931880, 5 fixes, < 20 ms)
    - 8 identical bands
    - target limits and filler/widen limits
    - 5000 random stacks compared with an independent brute-force reading of the results rule, plus divisibility and nearest-multiple checks on every fix
  - `qa_small_screen_test.dart` (14): Roboto loaded from the SDK, and the test fails loudly if Roboto is missing.
    - It asserts that app text really uses Roboto.
    - It walks 3 sizes × 2 text scales × 2 nav bars over Designs, the Band stack, Fit (worst case, plus circumference mode), the Editor at 24 × 20, the Seam view with 8 breaking long-named bands, the export sheet plus a real export, the swatch sheet, Library (with a filter) and Settings.
    - It adds a landscape 640 × 320 smoke check.
  - `qa_ads_export_persistence_test.dart` (9):
    - first-session ad rule past 90 s
    - cancelled and failed exports are never a break
    - tappable-wide banner sweep at 1.0× and 1.3×
    - export size at extreme gauges ×3
    - file-name sanitising
    - full persistence after a restart

## Defects (required if not PASS)
None.

## Notes
1. **Product name outside strings.dart (observation, not a defect):** `AppConfig.appName` ("Round Repeat", the Designs app bar and the Settings tiles) lives in `lib/app/app_config.dart`. It is a fixed product name from the starter, and it has no banned words.
2. **All-filler designs:** a design whose bands are all seam fillers (possible through the band menu) solves with L = 1. Its count chip then reads "Every band fits N sts" although every band has leftovers, while the Fit screen explains it correctly. This is cosmetic; product-spec could word the chip differently in a later version.
3. **Seam view zoom-out:** `minScale` is 0.05, so at 600 sts and 22/28 gauge the whole round (about 9200 dp) zooms out to about 460 dp and does not fit a 320 dp screen at once. Panning covers it. This is a possible polish item.
4. **Still to check on a real device:** once a device or Firebase Test Lab is available, check:
   - back-button feel from the Editor and Seam view, and the interstitial after export (test unit)
   - pinch and pan at 600 sts
   - 4096 px PNG encode time on a low-end device (handoff ask 2)
   The emulator smoke test only covers launch plus 20 s.
5. **Over to compliance-gate:** the privacy policy URL is still the starter placeholder (release-guard flags it too). The share_plus FileProvider is non-exported and scoped to `cache/share_plus/`.
6. **Not committed:** QA committed nothing. The three `test/qa/` files and this report should be committed with the next round-repeat commit.
