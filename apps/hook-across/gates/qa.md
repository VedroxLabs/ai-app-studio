---
gate: qa
app: hook-across
verdict: PASS
reviewer: qa
date: 2026-12-03
attempt: 3
---

# QA gate: Hook Across

## Verdict
**PASS** at 2c905a0 (rework for attempt 2, handoff 05).

Both attempt-2 defects are fixed:
- **D7 (second MainActivity):** MainActivity is now `singleTask`, so a share reaches the running instance through `onNewIntent`. The store also re-reads and merges the stored index before every write, and orphan cleanup is safe.
- **D8 (mm hook context):** sentence ends and an adjacent non-hook noun now stop hook context.

**Earlier defects:** D1–D6 from attempt 1 stay fixed.

**Test results:**
- **Local:** the suite is green, 227 tests, including all 7 QA files (44 QA cases).
- **CI:** the suite passes, the APK builds, and the app survives the emulator smoke test on API 24 and API 34. The merged release manifest has the same 9 SDK-merged permissions as attempts 1 and 2.

**Device checks:** these remain pending and are listed in the Notes. They do not block, because the store-merge fix keeps data safe even if a device still creates a second instance.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 47 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test` (clean worktree at 2c905a0, Flutter at /home/user/sdk/flutter): **227 passed, 0 failed, 0 skipped**, all 44 QA cases under `test/qa/` included.
- [x] `flutter build apk --debug`: success. app-ci run 47200290668 at 2c905a0, job "build (hook-across)": format 0 changed, analyze clean, "227 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47200290668/job/144589897495
- [x] `app-ci` emulator smoke test (same run): launched, and still running after 20 s.
  - API 24 success (pid 4046): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47200290668/job/144592813011
  - API 34 success (pid 3983): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47200290668/job/144592813531
- [x] release-manifest (job 144589897689) lists 9 permissions:
  - `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`
  - `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`
  - `ACCESS_NETWORK_STATE`, `WAKE_LOCK`
  - `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION`, `ACCESS_ADSERVICES_TOPICS`

  This is identical to attempts 1 and 2 and to yarn-runway. The launch-mode change adds no permission.
- n/a release-guard fails by design: privacy policy URL, AdMob IDs and upload key are unset until accounts exist (job 144589897675).

### Required tests exist
- [x] All present and passing: boot, every screen reachable, consent before ads, no ad on the first screen of the first session, and the interstitial cap.

### Defects re-checked
| # | Defect | Result | Evidence |
|---|---|---|---|
| D1 | Plural stitch abbreviations | PASS | qa_conversion_realworld_test (3 D1 cases), qa_fixes_test |
| D2 | "yarn over hook" | PASS | qa_conversion_realworld_test |
| D3 | mm sizes of non-hook items | PASS | qa_conversion_realworld_test (2 D3 cases) |
| D4 | Bodies out of shared_preferences | PASS | qa_storage_footprint_test (≤ 1 M chars at 100 × 50k) |
| D5 | No interstitial on a share-driven pop | PASS | qa_share_intake_test |
| D6 | Long single line chunked | PASS | qa_large_input_test |
| D7 | Second instance loses patterns | PASS | Details below |
| D8 | mm context leaks | PASS | qa_mm_context_test (3/3), qa_fixes_test. Probes below |

**D7 detail:**
- `qa_second_instance_test` passes through the manifest branch (`singleTask`).
- Fix (b) is exercised directly by the builder's `second_instance_test` (7 tests):
  - QA's two-engine scenario X/Y/Z/rename: all 3 listed and all open;
  - a delete is not undone and a deleted pattern is not resurrected by a rename;
  - the limit counts the merged list;
  - `refresh()` picks up the other instance's save;
  - cold-start cleanup never removes a referenced body.
- Code review of `app_store.dart`:
  - each write reloads, applies one change and writes;
  - a corrupt stored index never replaces memory;
  - orphan cleanup re-reads the index and keeps files younger than 10 minutes.
- Patterns refreshes on resume.

**D8 probes, to US:**
- "Hook: 3.5 mm. Gauge: 20 sts." gets the letter.
- "Hook size 5 mm. Safety eyes 12 mm, nose 9 mm." converts only the hook.
- "with 4 mm hook. 6 mm needles" converts only the hook.
- "Hook: 5 mm! Eyes 9 mm" converts only the hook.
- Abbreviations with a full stop do not break context: "e.g. 5 mm hook" and "approx. 5 mm hook" convert.
- "Hook: 5 mm (H-8) or 5.5 mm" gives "… or 5.5 mm (I-9)".
- The materials list with a size-only line converts as before.

### Deviation 14: launch mode `singleTask` (the app always runs in its own task)
**Ruling: accepted.**

**Why:**
- One activity means one engine and one store per process. That removes the root cause of D7, and the warm share path (`onNewIntent`) was already built and tested.
- `singleTask` with Flutter's `taskAffinity=""` still finds the existing instance: Android matches an existing task by its root activity as well as by affinity.
- Keeping `taskAffinity=""` keeps Flutter's protection against task hijacking.
- Fix (b) keeps data safe even if some OEM build still creates a second instance.

**User-visible effect:**
- A share from Chrome switches to Hook Across's own task instead of opening a copy inside Chrome.
- Back from Detect returns to Patterns, and back from Patterns leaves the app.
- This is normal behaviour for a share-target tool and is not covered by any spec rule.

**Recents:** the new `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY` check stops a relaunch from Recents (after process death) from reopening Detect with stale shared text. This closes attempt-1 note 4 in code.

### Deviation rulings (all)
| # | Ruling |
|---|---|
| 1–11 (handoff 03) | Accepted (attempt 1) |
| 12 size-only line counts as hook context | Accepted (attempt 2); now bounded by D8's sentence and noun rules |
| 13 synchronous body file I/O | Accepted (attempt 2) |
| 14 `singleTask` | Accepted (above) |

### Ad policy, share, layout, persistence, performance
- [x] **Ads:**
  - no ads in the first session;
  - no banner on Detect, Result or Settings;
  - the interstitial fires only on a user leaving Result after the 2nd or later conversion, ≥ 90 s apart, and never on a share-driven pop;
  - the Roboto banner sweeps pass on Patterns and on Glossary with every filter.
- [x] **Share:** the cold path and the warm path pass (app_test, qa_share_intake_test). A second instance is now prevented, with the store merge as a safety net.
- [x] **Layout:** at 1.3× with Roboto on 320 × 568 and 320 × 640, with nav bar 0 and 48 dp and the keyboard open, there is no overflow and tap targets pass (`qa_layout_roboto_test`, 13 cases).
- [x] **Persistence:**
  - limits are enforced;
  - shared_preferences holds only the index and the filter;
  - bodies are in files;
  - writes from two instances merge;
  - legacy bodies are migrated.
- [x] **Performance:** perf_test budgets are met; a single 50k line builds about 1,200 characters in the first frame.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back button: default pop everywhere. Leaving Result is the interstitial break, except for share-driven pops.
- [x] Text fits at 1.3× (Roboto).
- [x] Dark mode: Detect and Result render.
- [x] Offline launch: the emulator launched with no network.
- [x] Settings has the privacy policy, privacy options, licences and Credits.
- [x] No placeholder or debug UI.

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Detection verdicts and evidence | PASS | detector_test, app_test, QA tests (deviation 2 accepted) |
| 2 | No double conversion; round trips | PASS | stitch_test, round_trip_test, qa_fixes_test |
| 3 | Structure and case kept | PASS | stitch_test, QA mixed-line test |
| 4 | Hooks, tension/gauge, DK, ambiguous 4-ply/worsted, lone "G" | PASS | hook_test, qa_fixes_test, QA D3/D8 tests |
| 5 | Diff view | PASS | app_test, QA layout, chunk-integrity tests |
| 6 | Share intake; SDK-only permissions | PASS | app_test, qa_share_intake_test, CI release-manifest (9, unchanged) |
| 7 | Persistence, delete, limits | PASS | storage_test, second_instance_test, QA footprint and second-instance tests |
| 8 | Ads | PASS | ad_policy_test, qa_share_intake_test (D5), QA Roboto sweeps |
| 9 | Layout | PASS | app_test, ad_policy_test, qa_layout_roboto_test |
| 10 | Performance budgets | PASS | perf_test, qa_large_input_test |
| 11 | Unit test counts and random round trips | PASS | detector 18, stitches 19, hooks 21, yarn 18, plus 500 + 500 random strings |
| 12 | Passes checklists/qa-release.md | PASS | This report |

## Evidence
- **Local:** clean worktree at 2c905a0; format and analyze clean; +227 tests.
- **CI:** run 47200290668 at 2c905a0: https://github.com/VedroxLabs/ai-app-studio/actions/runs/47200290668
  - build succeeded with 227 tests passed;
  - emulator API 24 and API 34 succeeded;
  - release-manifest succeeded with 9 permissions;
  - release-guard failed (expected).
- **QA test files**, all committed in 2c905a0 and unchanged; none added in this attempt:
  - `qa_conversion_realworld_test` (18)
  - `qa_storage_footprint_test` (2)
  - `qa_share_intake_test` (6)
  - `qa_large_input_test` (1)
  - `qa_layout_roboto_test` (13)
  - `qa_second_instance_test` (1)
  - `qa_mm_context_test` (3)

## Defects (required if not PASS)
None.

## Notes
1. **Device checks still pending** (no device; Firebase Test Lab once the Founder creates Firebase):
   - a share from Chrome and from a PDF reader on a cold start, and with Hook Across already open in its own task. Expect `onNewIntent`, no second instance, and back from Detect returning to Patterns;
   - the Share button opens the system sheet;
   - a relaunch from Recents after process death does not reopen Detect;
   - cold start under 3 s.
2. **For compliance-gate:**
   - the manifest change is launch mode only;
   - the share intake is still an intent filter with no permission;
   - pattern bodies are now in the app's private documents folder (`path_provider`, no permission) and never leave the device except through the user's own Share.
3. **Observations carried over (not defects):**
   - the keyboard covers the pinned Convert bar;
   - "Miss" in a title converts to "Skip";
   - Title Case keeps only the first capital;
   - "tension" in yarn handling converts to "gauge".

   Each is visible in the diff.
4. **Not committed:** QA committed nothing. Only this report changed.
