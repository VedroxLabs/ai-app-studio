# Handoff 05: flutter-builder → qa (rework for QA attempt 2)

- **App:** `hook-across` · **Stage:** build (rework) → qa · **Date:** 2026-12-03
- **Input:** gates/qa.md attempt 2 (BLOCK, D7 and D8) and the coordinator's ruling to apply both D7 fixes (a) and (b).

## Delivered
- **D7(a), single instance.**
  - `AndroidManifest.xml`: MainActivity `android:launchMode` changed from `singleTop` to `singleTask`. `taskAffinity=""` is kept (Flutter's anti-hijacking default). No permission is added.
  - A share while the app runs now reaches the existing instance through `onNewIntent`. That path already existed: `MainActivity.onNewIntent` → `setIntent` → hold the pending text → `sharedTextReady` → Dart `takePendingText` → Patterns pops to root with no ad break and opens Detect. It is covered by app_test "shared text while running" and qa_share_intake_test (warm paths and D5).
  - `MainActivity.sharedText()` now ignores intents with `FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY`. A relaunch from Recents after process death no longer reopens Detect with stale shared text (QA attempt 1 note 4).
- **D7(b), merge before writing** (`lib/features/storage/app_store.dart`):
  - Every write (save, rename, delete) first calls `SharedPreferences.reload()` and re-reads the stored index. It then applies its one explicit change to that list and writes it back.
  - What that guarantees:
    - patterns added by another instance are kept;
    - a delete made elsewhere is not undone;
    - renaming a pattern deleted elsewhere does not bring it back;
    - the 100 limit counts the merged list.
  - A corrupt stored index never replaces the in-memory list.
  - `AppStore.refresh()` re-reads the index. Patterns calls it on app resume (`AppLifecycleListener`).
  - **Orphan cleanup** re-reads the stored index first, so it never deletes a file the index references. It also skips files younger than 10 minutes (`AppStore.orphanGrace`), so a body another instance has written but not yet indexed is safe.
- **D8, mm context** (`Converter._mmInHookContext`):
  - The "hook"/"hooks" 3-word window is clipped to the sentence. A sentence end is ".", "!" or "?" followed by whitespace or the end of the text; a decimal point is not one.
  - A size run cannot link across a sentence end.
  - A non-hook noun directly next to the size vetoes hook context, and vetoed sizes are never pulled in by a run. "Directly next to" means:
    - the word right after, with only spaces between;
    - or the word right before, with only spaces and an optional label colon between.
  - The nouns: safety, eye(s), button(s), bead(s), needle(s), knitting, nose(s), snap(s), ribbon, elastic, wire, dowel(s).
  - spec.md "Hook sizes" rule text is updated.
- **Tests:**
  - New `test/second_instance_test.dart` (7 tests):
    - the manifest is singleTask, has the SEND `text/plain` filter and no `uses-permission`;
    - QA's two-engine scenario (A saves X, B saves Y, A saves Z, B renames Y; cold start lists all 3 and every body opens);
    - a delete in one instance is not undone by the other's write;
    - a rename of a pattern deleted elsewhere does not bring it back;
    - the limit counts the other instance's patterns;
    - `refresh()` picks up the other instance's save;
    - a cold start never removes a referenced body, even an old one.
    - These exercise fix (b) directly, because QA's `qa_second_instance_test` returns early once fix (a) is in the manifest.
  - `test/engine/qa_fixes_test.dart`: 2 D8 tests added. The former "known limit" case ("hook the 6 mm safety eyes in") now expects no letter, which is the D8 behaviour.
  - `test/storage_test.dart`: the orphan test now checks that an old stray file is removed and a fresh one is kept.
  - QA's 7 files under `test/qa/`, including `qa_second_instance_test.dart` and `qa_mm_context_test.dart`, are unchanged and pass.

## Definition of done (met?)
- [x] `dart format --set-exit-if-changed lib test`: 47 files, 0 changed
- [x] `flutter analyze`: No issues found
- [x] `flutter test`: **227 passed, 0 failed, 0 skipped**
- [x] `python3 scripts/validate_repo.py`: passed
- [ ] `flutter build apk --debug`: not run locally (no Android SDK). Native changes are the manifest launch mode and one flag check in MainActivity.kt. Please confirm on `app-ci`, including the release-manifest permission list.

## Deviations from the spec (new)
14. **Launch mode `singleTask`** (D7a). Back-stack and Recents behaviour change: the app always lives in its own task, and a share from Chrome switches to it instead of opening a copy inside Chrome's task.

## Open issues / risks
- **Device check needed (QA note 1):**
  - a share from Chrome and from a PDF reader with Hook Across already open in its own task: it should land in the existing instance via `onNewIntent`, and pressing back from Detect should return to Patterns;
  - cold start;
  - the Share button;
  - a relaunch from Recents after process death.
  - On `singleTask` with `taskAffinity=""`: Android routes to an existing instance of a singleTask activity. If a device still shows a second instance, fix (b) keeps the data safe anyway.
- Carried-over observations (not defects): the keyboard covers Convert; "Miss" in a title becomes "Skip"; Title Case; "tension" in yarn handling.
- Nothing is committed. QA's `test/qa/` files (7) go in with this rework.

## Asks of the receiver
1. Re-run QA (attempt 3) against D7 and D8.
2. On `app-ci`, confirm the APK, the emulator smoke test and the release-manifest permissions.
3. Do the device checks above, or record them as pending.
