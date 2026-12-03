---
gate: qa
app: hook-across
verdict: BLOCK
reviewer: qa
date: 2026-12-03
attempt: 2
---

# QA gate: Hook Across

## Verdict
**BLOCK** at e071aee (rework for attempt 1, handoff 04).

**Attempt-1 defects:** all six (D1–D6) are fixed, and their acceptance tests pass locally and on CI. The full suite of 214 passes on CI, and the APK builds and runs on API 24 and API 34. Adding `path_provider` changed no permissions: the release manifest still has the same 9 SDK-merged permissions.

**New defects:**
- **D7 (data loss, high):** a share from another app most likely opens a second MainActivity, with its own engine and its own in-memory index (`singleTop` with `taskAffinity=""`). Each instance writes its whole index on save, rename and delete, so a second instance drops patterns saved by the first. On the next cold start, the dropped pattern's body file is deleted as an orphan. The two-engine test reproduces this.
- **D8 (D3 residual, medium):** hook context leaks across a sentence and past a non-hook noun, so the same wrong text D3 was blocked for still appears:
  - "Hooks: 4 mm, 5 mm and 6 mm. Eyes: 9 mm." gives "Eyes: 9 mm (M/N-13)".
  - "…hook to attach 9 mm safety eyes" gives "9 mm (M/N-13) safety eyes".

**Test results:** with the QA tests, the suite is **215 passed, 3 failed**. The 3 failures are the acceptance tests for D7 and D8.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 46 files, 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test` (clean worktree at e071aee, Flutter at /home/user/sdk/flutter):
  - Builder's suite, including QA's attempt-1 files: 214 of 214 passed, 0 skipped.
  - With the 2 new QA files: **215 passed, 3 failed** (D7 ×1, D8 ×2).
- [x] `flutter build apk --debug`: success. app-ci run 47170304996 at e071aee, job "build (hook-across)": format 0 changed, analyze clean, "214 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47170304996/job/144481603224
- [x] `app-ci` emulator smoke test (same run): launched, and still running after 20 s.
  - API 24 success (pid 4023): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47170304996/job/144484410338
  - API 34 success (pid 3089): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47170304996/job/144484410265
- [x] release-manifest (job 144481603219): `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`.
  - These are identical to attempt 1 and to yarn-runway. `path_provider_android` adds no permission.
- n/a release-guard fails by design (no accounts yet).

### Required tests exist
- [x] Boot, every screen reachable, consent before ads, no ad on the first screen of the first session, and the interstitial cap. All are present and pass (unchanged from attempt 1).

### Attempt-1 defects re-checked
| # | Fix | Result | Evidence |
|---|---|---|---|
| D1 | Plural "s" on the stitch forms in the scanner, converter and detector | PASS | QA D1 tests (3). Probe: "TRS" → "DCS", "FPtrs" → "FPdcs", "trs2tog" → "dcs2tog"; "sts", "trims", "dcss", "chs" untouched; US "sc's" → "dc's" |
| D2 | US alias "yarn over hook" | PASS | QA D2 test. "yarn over  hook" (double space) also works |
| D3 | mm sizes only in hook context | PASS for the attempt-1 cases | QA D3 tests. Residuals are D8 |
| D4 | Bodies in files (path_provider); prefs keep the index and filter | PASS | QA footprint test (prefs ≤ 1 M chars at 100 × 50k; the builder measured 10,708). Legacy migration and orphan clean-up are tested by the builder. Cross-instance behaviour is D7 |
| D5 | `AdBreaks.withoutBreak` around the share pop | PASS | QA D5 test. The builder's leave-Result interstitial test is still green |
| D6 | Display chunks ≤ 1,200 characters, cut after whitespace and never inside a span | PASS | QA D6 test (one 50k line builds ≤ 5,000 characters; the builder measured 1,198) |

### Second-MainActivity risk (`taskAffinity=""` with `singleTop`)
- **When a second instance appears:**
  - An app that shares (Chrome, a PDF reader) starts the target activity in its own task, unless it adds `FLAG_ACTIVITY_NEW_TASK`.
  - `singleTop` reuses an instance only when that instance is at the top of the target task.
  - So with Hook Across already open in its own task, a share normally creates a second MainActivity in the sender's task. That instance has a new FlutterEngine, a new shared_preferences Dart cache and a new `AppStore`, all in the same process.
  - `onNewIntent` (the "warm" path) only runs when the share lands in a task where Hook Across is already on top.
- **What goes wrong:** every `AppStore` mutation writes its own in-memory `_index` as the whole stored index.
  - `qa_second_instance_test` models two engines: a fresh shared_preferences cache over the same stored values, and the same body folder.
  - The scenario: A saves X; B (the share) saves Y; A saves Z; B renames Y. The next cold start lists only X and Y. **Z is lost**, and `_removeOrphanFiles` then deletes Z's body file.
- **Ruling:** a defect (D7). It is permanent loss of user data on a path the app advertises (Share → Hook Across). Device confirmation of the second instance is still pending, but under "any doubt → don't ship" the fix is required.

### Deviation rulings (handoff 04)
| # | Deviation | Ruling |
|---|---|---|
| 12 | A line holding only sizes counts as hook context; the 3-word window is lexical | Accepted, which keeps AC4 ("5 mm" → "5 mm (H-8)"). The window must not override an adjacent non-hook noun or cross a sentence end (D8). |
| 13 | Synchronous body file I/O on the UI isolate | Accepted. It runs once per open or save, and the encode/decode of a 260 k body measured 10–20 ms on the host. An fsync on slow storage may add a short pause. Not a defect; revisit if jank shows up on a device. |
| 1–11 | From attempt 1 | Unchanged, still accepted. |

### Ad policy, share, layout, persistence
- [x] **Ad policy:** no ads in the first session. No banner on Detect, Result or Settings. The interstitial only fires on a user leaving Result after the 2nd or later conversion, ≥ 90 s apart, and never on a share-driven pop. The Roboto banner sweeps pass (`qa_layout_roboto_test`, 13 cases).
- [x] **Share:** the cold path and the in-task warm path pass (`qa_share_intake_test`, 6 cases). The cross-task path is D7.
- [x] **Layout:** at 1.3× with Roboto on 320 × 568 and 320 × 640, with nav bar 0 and 48 dp and the keyboard open, there is no overflow and tap targets pass.
- [ ] **Persistence:** footprint fixed; concurrent instances fail (D7).

### Manual / judgement
- [x] Back button, 1.3× text, dark mode, offline launch, Settings tiles, and no placeholder or debug UI: unchanged from attempt 1, all pass.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Detection verdicts and evidence | PASS | detector_test, app_test, QA tests (plurals now count) |
| 2 | No double conversion; round trips | PASS | stitch_test, round_trip_test, qa_fixes_test (plural round trip) |
| 3 | Structure and case kept | PASS | stitch_test, QA mixed-line test |
| 4 | Hooks, tension/gauge, DK, ambiguous 4-ply/worsted, lone "G" | PASS as written | hook_test, qa_fixes_test, QA D3 tests. Residual real-world gap: D8 |
| 5 | Diff view | PASS | app_test, QA layout, chunk-integrity tests |
| 6 | Share intake; SDK-only permissions | PASS | QA share tests; CI permissions unchanged. Device check pending |
| 7 | Persistence, delete, limits | **FAIL** | Footprint fixed, but a second instance loses patterns (D7) |
| 8 | Ads | PASS | ad_policy_test, QA D5 and banner sweeps |
| 9 | Layout | PASS | QA Roboto layout (13 cases) |
| 10 | Performance budgets | PASS | perf_test; QA D6 |
| 11 | Unit test counts and random round trips | PASS | Unchanged, plus qa_fixes_test |
| 12 | Passes checklists/qa-release.md | **FAIL** | This report |

## Evidence
- **Local:** clean worktree at e071aee; format and analyze clean; 215 passed and 3 failed with the new QA files.
- **CI:** run 47170304996 at e071aee: https://github.com/VedroxLabs/ai-app-studio/actions/runs/47170304996
  - build succeeded with 214 tests passed;
  - emulator succeeded on API 24 and API 34;
  - release-manifest succeeded;
  - release-guard failed (expected).
- **QA test files:**
  - New in attempt 2, not committed:
    - `test/qa/qa_second_instance_test.dart` (1 case, fails: D7)
    - `test/qa/qa_mm_context_test.dart` (3 cases: 2 fail for D8, 1 passes as a guard)
  - Committed in e071aee and unchanged: `qa_conversion_realworld_test` (18), `qa_storage_footprint_test` (2), `qa_share_intake_test` (6), `qa_large_input_test` (1) and `qa_layout_roboto_test` (13). All pass.

## Defects (required if not PASS)
Addressed to **flutter-builder**.

7. **A second MainActivity instance loses saved patterns (D7).**
   - **Problem:** MainActivity is `singleTop` with `taskAffinity=""`, so a share from another app normally starts a second instance in the sender's task, with its own engine and its own `AppStore`. Each store writes its in-memory index over the stored one on save, rename and delete, which drops entries added by the other instance. `_removeOrphanFiles` then deletes their bodies at the next cold start.
   - **Fix:** either of these works.
     - **(a) Single instance (preferred):** make MainActivity single-instance (`android:launchMode="singleTask"`), so a share reaches the running instance through `onNewIntent`, which the app already handles. Check on a device that a share from Chrome reaches `onNewIntent` (the Recents and back-stack behaviour changes).
     - **(b) Merge before writing:** have `AppStore` re-read the stored index before every write (`SharedPreferences.reload()`, then merge by id, keeping deletions explicit) and refresh the Patterns list on resume.
   - **Acceptance:** `test/qa/qa_second_instance_test.dart` passes. The test accepts (a) by reading the manifest. Otherwise it runs a two-engine scenario: A saves X, B saves Y, A saves Z, B renames Y. After a cold start, X, "Y renamed" and Z are all listed and all open.

8. **mm hook context leaks past sentence ends and non-hook nouns (D8, D3 residual).**
   - **Problem:** `_mmInHookContext` lets a list of sizes run across ". " and lets the 3-word "hook" window override a non-hook noun right next to the size:
     - "Hooks: 4 mm, 5 mm and 6 mm. Eyes: 9 mm." gives "Eyes: 9 mm (M/N-13)."
     - "Use a 4 mm hook to attach 9 mm safety eyes." gives "9 mm (M/N-13) safety eyes".
     - "Hook 5mm; eyes 6mm" gives "eyes 6mm (J-10)".
   - **Fix:**
     - End a size run at a sentence end (". ", "! ", "? ", or a newline).
     - Veto hook context when a non-hook noun is directly adjacent: the size is followed by safety eye(s)/eye(s)/button(s)/bead(s)/(knitting) needle(s), or the size is preceded directly by such a word or by "Eyes:"-style labels.
   - **Acceptance:** both D8 cases in `test/qa/qa_mm_context_test.dart` pass. The guard case in the same file and all D3 / qa_fixes_test cases stay green.

## Notes
1. **Device check still pending:**
   - a real share from Chrome and from a PDF reader, on a cold start, with the app open in its own task, and after the D7 fix;
   - the Share button opens the system sheet;
   - SEND re-delivery when relaunched from Recents after process death.
2. **Observations carried over (not defects):**
   - the keyboard covers the pinned Convert bar;
   - "Miss" in a title converts to "Skip";
   - Title Case keeps only the first capital ("Yarn Over Hook" → "Yarn round hook");
   - "tension" in yarn handling converts to "gauge".
3. **Cold start < 3 s** has not been measured on a device. With D4 fixed, start-up reads only the index.
4. **Not committed:** QA committed nothing. The 2 new files under `app/test/qa/` should go in with the D7/D8 fix.
