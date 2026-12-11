---
gate: qa
app: mix-ledger
verdict: PASS
reviewer: qa
date: 2026-12-05
attempt: 1
---

# QA gate: Mix Ledger

## Verdict
**PASS** at d6bfafc (handoff 05).

**Test results:**
- **Local:** the suite is green, 112 tests: the builder's 91 plus 21 new QA cases in 3 files under `test/qa/`.
- **CI:** app-ci run 47532258343 passes:
  - the suite passes and the debug APK builds;
  - the app launches and is still running after 20 s on API 24 and API 34;
  - the merged release manifest has only the 9 SDK-merged permissions.

**Accepted deviations:**
- AC9 reminders are off for v1, with no notification permissions. The Orchestrator accepted this and logged it.
- The pinned full-width "Mix a batch" button replaces the FAB.

**Defects:** none found. Three low observations for a later version are listed in the Notes.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 49 files, 0 changed (46 builder files + 3 QA files).
- [x] `flutter analyze`: No issues found.
- [x] `flutter test`, clean worktree at d6bfafc, Flutter at /home/user/sdk/flutter:
  - **112 passed, 0 failed, 0 skipped**;
  - without the QA files: 91 passed, matching handoff 05;
  - `grep skip:` over `test/` finds nothing.
- [x] `flutter build apk --debug`: success. app-ci run 47532258343, job "build (mix-ledger)":
  - format 0 changed, analyze clean, "91 tests passed";
  - `app-debug.apk` built;
  - https://github.com/VedroxLabs/ai-app-studio/actions/runs/47532258343/job/145711895499
- [x] `app-ci` emulator smoke test, same run. The app launched through monkey and was still running after 20 s:
  - API 24: success (pid 4039). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47532258343/job/145713002220
  - API 34: success (pid 3315). https://github.com/VedroxLabs/ai-app-studio/actions/runs/47532258343/job/145713002276
- [x] release-manifest (job 145711895492) lists 9 permissions:
  - `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`
  - `com.vedroxlabs.mix_ledger.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  - `ACCESS_NETWORK_STATE`, `WAKE_LOCK`
  - `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`

  This is the same set as hook-across and yarn-runway. The app adds no permission of its own: no `POST_NOTIFICATIONS`, no `RECEIVE_BOOT_COMPLETED`, no exact-alarm, camera, microphone, location or storage permission. The source manifest declares none.
- n/a release-guard (job 145711895479) fails by design:
  - `PRIVACY_POLICY_URL` is unset (falls back to example.com);
  - the AdMob IDs are unset (Google test IDs);
  - the release build is signed with the debug key.

  All three stay this way until the Founder creates the accounts.

### Required tests exist
- [x] App boots to the home screen: `app_test` "cold start opens Batches with 'Mix your first batch'".
- [x] Every screen in `spec.md` is reachable: `app_test` "every screen in the spec is reachable". All 7 screens are also walked in `qa_layout_roboto_test`.
- [x] Consent completes before `AdsService` initialises: `ad_policy_test` "consent completes before the ads SDK initialises" and "ads never initialise without consent".
- [x] No ad on the first screen of the first session: `ad_policy_test` "first session: no banner and no interstitial anywhere, even after saves and 10 minutes".
- [x] Interstitial frequency cap: `ad_policy_test` "interstitials respect the 90 s cap", plus the widget test for leaving Detail ≥ 90 s apart.
- n/a Games: not a game.

### Ad placement behaviour
- [x] **First session:** no banner and no interstitial anywhere, even after a saved run, a saved clip test and 15 minutes. `AdBreaks.leftDetail` adds the "never in the first session" rule on top of the shared pacer.
- [x] **Banners:** on Batches (end of list) and Calculator only.
  - None on Editor, Detail, Log a run, Clip test or Settings (`ad_policy_test`).
  - Both banners go through `ContentBanner` with `hideInFirstSession: true`.
- [x] **Interstitial:** shown only when the user leaves Detail after a run or clip test was saved in that visit, and ≥ 90 s apart.
  - Not shown while on Detail, not when leaving Clip test, and not after an edit (`ad_policy_test`).
  - Not shown after backing out of Log a run or the editor without saving (QA `qa_edge_test`).
- [x] **Banner sweep:**
  - The builder's sweeps pass on Batches (with the Dumped section expanded), on the empty state and on Calculator.
  - QA re-ran both sweeps with Roboto metrics at 320 × 568 and 320 × 640, with nav bar 0 and 48 dp. The tappable set is wider than the builder's: InkResponse, buttons, EditableText, chips and switches.
  - At every 10 dp of scroll, the banner never overlaps a tappable and is always ≥ 32 dp from it with a divider in between. The pinned "Mix a batch" bar sits below its own divider with `actionBarTopPadding`.

### Crash and edge risks probed (`test/qa/qa_edge_test.dart`, 12 cases, all pass)
- [x] **Corrupt `ledger.json`:** the app boots to the empty state, keeps `ledger.json.bad`, and shows no exception.
- [x] **Partly malformed ledger:**
  - a batch with a bad id is dropped and the others load;
  - a run with a bad field is skipped;
  - `clips` given as a string is ignored;
  - a percent rule with no numbers falls back to the base time;
  - no crash.
- [x] **Deleting a run** recomputes the count and the next time (6:38 back to 6:30; "0.0 / 16 rolls").
- [x] **Boundaries:**
  - Rule A and Rule B with n = 0 apply from roll 1;
  - comma decimals are accepted ("7,5" capacity; "2,5" % gives 6:40).
- [x] **Label:** a label of only spaces gives "Required", 41 characters gives "Max 40 characters", and exactly 40 saves.
- [x] **Delete batch from Detail:** returns to Batches with no exception, despite the brief empty Scaffold.
- [x] **Clip stopwatch:** leaving Clip test while it runs cancels the ticker and raises no setState-after-dispose.
- [x] **Code review** (engine, store, every screen):
  - integer fixed-point maths everywhere except the calculator (doubles, shown to 0.1 ml);
  - temp file plus rename on write;
  - double-tap guards on Save in the editor and the sheet;
  - limits enforced in both UI and store (`BatchLimitReached`).

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] **Back button:** default pop everywhere.
  - Back from the Log a run sheet closes it without saving.
  - Back from the editor discards edits. There is no unsaved-changes prompt, which the spec does not ask for.
  - Leaving Detail is the only ad break.
- [x] **Text fits at 1.3×:**
  - builder: `layout_test`, test font, 320 × 640;
  - QA: `qa_layout_roboto_test`, 8 cases.

  The QA cases cover:
  - Roboto at 320 × 568 and 320 × 640, nav bar 0 and 48 dp;
  - every screen at maximum-length content;
  - the keyboard open on the editor, Log a run, Clip test and Calculator;
  - the Dump and Delete dialogs.

  There is no overflow, and `androidTapTargetGuideline` passes on every screen.
- n/a **Dark mode:** light theme only (handoff 05). The spec does not ask for dark mode.
- [x] **Offline launch:**
  - all content is local (JSON ledger, bundled `formats.json`);
  - the UI starts before consent/bootstrap;
  - both emulator smoke runs launched;
  - the ad slots stay empty when ads are not ready.
- [x] **Settings:** has the privacy policy, privacy options (UMP), open-source licences (Material Icons CC BY 4.0 registered) and Credits (`app_test`, `ad_policy_test`).
- [x] **No placeholder or debug UI:**
  - `debugShowCheckedModeBanner: false`;
  - the only `debugPrint` calls are in the store's error paths;
  - the privacy URL placeholder (example.com) is a release-guard and compliance item, not UI.

### Performance
- [x] **200 batches:** `perf_test` (builder) passes. The Batches list is a lazy `ListView.builder`.
- [!] **Spec maxima: 200 batches × 500 runs = 100,000 runs** (`qa_storage_scale_test`, observation 1):
  - the ledger is 11.5 MB;
  - on the host it takes 1.5 s to load and 1.0 s to save;
  - this is far outside realistic use and not a defect for v1.
- Cold start under 3 s on a low-end emulator profile: the smoke test does not time it. This is pending a device run (Notes).

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Ledger is home; empty state; calculator only in overflow | PASS | app_test (3 cases) |
| 2 | No timer or database [B1] | PASS | scope_guard_test (only running clock is `ClipStopwatch`; no time list bundled); code review: the stopwatch only counts up |
| 3 | Rules A/B/C/D | PASS | engine `rules_test` + `ledger_flow_test`: 6:30 → 6:38 (u = 8, 8.5) → 7:01 (u = 11); B 5:45; C = base; D "replenish 30 ml". QA: n = 0 and run deletion |
| 4 | Format counting and frozen equivalents | PASS | `formats_test`, `ledger_flow_test`: 3.0, then 2.8 after 4×5 → 0.2; the logged run stays 3.0 |
| 5 | Status thresholds and capacity warning | PASS | `status_test`, `ledger_flow_test`: 12 In use, 13 Near limit, 16 Dump, warning before saving past 16; shelf life 48 Near limit, 60 Dump |
| 6 | Clip test | PASS | `clip_test`, `ledger_flow_test`: 1:00, 3× → 1:30, "1.8× fresh", 60 s Exhausted → Dump; stopwatch ±0.1 s over 120 s on a fake clock |
| 7 | Calculator | PASS | `calculator_test`: 50.0 + 450.0, 60.0 + 240.0, 250.0 + 0.0 |
| 8 | No presets; string scan [B3, B4] | PASS | scope_guard_test (empty numeric fields; brand, exposure and pinhole scan of strings and assets) |
| 9 | Reminders and permissions | PASS (reminder half waived by the Orchestrator for v1) | Permissions: the CI merged manifest adds nothing beyond the SDK entries. Reminders: switched off (`AppConfig.dumpRemindersEnabled = false`, no scheduler in `main`). The logic is tested against a fake scheduler in `reminders_test` (asks once, 09:00 at mixed date + shelf life, cancelled on Dump and Delete) |
| 10 | Persistence and limits | PASS | `persistence_test` (restart, delete, every range and limit inline); QA corrupt and malformed ledger, label limits, comma decimals |
| 11 | Ads | PASS | `ad_policy_test`; QA Roboto banner sweeps (4 configs) and no-save back-outs |
| 12 | Layout | PASS | `layout_test` (portrait lock in code and manifest, 1.3× at 320 × 640, insets, disposal line); QA Roboto 320 × 568 and 320 × 640 with nav bar and keyboard |
| 13 | Visual [B5] | PASS (palette); feature graphic pending | ASSETS.md lists #E6ECEF / #1D4E5F / #F2A93B, Dump #8C4A3E, no safelight red; `visual_test`. The feature graphic is not rendered yet. It belongs to growth-publisher at listing, and the brief in ASSETS.md follows the required composition |
| 14 | Passes checklists/qa-release.md | PASS | This report |

**Deviations ruled:**
- Pinned bottom "Mix a batch" button instead of a FAB: **accepted**, by the Orchestrator and by QA. A FAB would float over the end-of-list banner.
- Engine in `lib/features/engine/`: **accepted**.
- Builder-chosen ranges: **accepted**. All of them give inline errors.
- Live capacity warning in the sheet: **accepted**. It shows before Save; exactly reaching capacity gives no warning.
- One-shot means Dump after its first run: **accepted**.
- Clip multipliers 2×, 2.5× and 3×: **accepted**.

## Evidence
- **Local:** clean worktree `/tmp/claude-0/qa-mix-ledger` at d6bfafc.
  - Baseline: format 46 files / 0 changed, analyze clean, +91 passed.
  - With the QA files: format 49 / 0, analyze clean, +112 passed, 0 skipped.
- **CI:** run 47532258343 at d6bfafc (workflow_dispatch): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47532258343
  - build: success, 91 tests;
  - emulator-smoke API 24 and API 34: success;
  - release-manifest: success, 9 permissions;
  - release-guard: failure, expected.
- **New QA test files** in `apps/mix-ledger/app/test/qa/`, not committed:
  - `qa_edge_test.dart` (12)
  - `qa_layout_roboto_test.dart` (8)
  - `qa_storage_scale_test.dart` (1)

## Defects (required if not PASS)
None.

## Notes
1. **Observations (low, not blocking; for a later version or a builder chore):**
   1. **Synchronous ledger I/O at extreme size.**
      - `LedgerStore` reads and writes the whole JSON on the UI isolate after every save.
      - At the spec maxima (100,000 runs, 11.5 MB) a save takes about 1 s on the host, and longer on a low-end phone.
      - Realistic use (for example 200 batches × 20 runs, about 0.5 MB) costs tens of ms.
      - Options: lower `maxRunsPerBatch`, or encode and write off the UI thread.
   2. **A batch whose type changes from Fixer/Blix to Developer keeps its clip tests.**
      - `fixerExhausted` ignores the type, so an exhausted history keeps a developer batch at Dump.
      - The clip-test screen is hidden for developers, so the user cannot see why.
      - Rare. Fix: gate exhaustion on `takesClipTests`.
   3. **The card's one-decimal rounding can show "16.0 / 16 rolls" while the status is Near limit** (used 15.96, for example 3 × 135-24 equivalents). Show two decimals near capacity, or round down.
2. **Device checks pending** (no device; Firebase Test Lab once the Founder creates Firebase):
   - cold start under 3 s on a low-end profile;
   - the stopwatch across screen-off and backgrounding;
   - the date picker at 1.3×.
3. **For compliance-gate:**
   - no added permissions (CI manifest above);
   - data is the app-private `ledger.json` plus settings in shared_preferences;
   - reminders are compiled in but unreachable (`dumpRemindersEnabled = false`, no scheduler passed in `main.dart`).

   Turning them on later needs the pre-approval described in handoff 04.
4. **Not committed:** QA committed nothing. This report and the 3 QA test files were copied into the main working tree.
