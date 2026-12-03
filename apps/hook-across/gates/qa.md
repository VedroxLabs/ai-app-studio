---
gate: qa
app: hook-across
verdict: BLOCK
reviewer: qa
date: 2026-12-03
attempt: 1
---

# QA gate: Hook Across

## Verdict
**BLOCK** at fbebcbe (build, handoff 03).

The build is solid: format, analyze and all 156 builder tests are green. It also passes on CI, where the APK builds and survives the emulator smoke test on API 24 and API 34. The release manifest has only the 9 SDK-merged permissions, the same as yarn-runway. Detection, single-pass conversion, the diff view and the cold and warm share paths work. Every screen, sheet and dialog fits at 1.3× text with Roboto on 320 × 568 and 320 × 640 dp, with and without a 48 dp nav bar.

QA found 6 defects:
- **Conversion (D1–D3):** plural stitch abbreviations ("3 trs", "2 dcs") are silently left unconverted. "yarn over hook" becomes "yarn round hook hook". Millimetre sizes of safety eyes, buttons and needles get hook letters.
- **Storage at the spec limits (D4):** 100 saved 50k patterns put about 26 M characters into shared_preferences. That is a crash and cold-start risk on Android.
- **Ad policy (D5):** text shared in while Result is open triggers an interstitial the moment the user arrives from another app.
- **Large input (D6):** a 50k pattern that is a single line is laid out in full in the first frame.

**Test results:** with the QA tests, the suite is **188 passed, 8 failed**. All 8 failures are the defect acceptance tests below.

## Checklist results

### Automated (must be green)
- [x] `dart format --set-exit-if-changed lib test`: 42 files, 0 changed (QA tests included)
- [x] `flutter analyze`: No issues found (QA tests included)
- [ ] `flutter test` (clean worktree at fbebcbe, Flutter at /home/user/sdk/flutter):
  - Builder's suite: 156 of 156 passed, 0 skipped.
  - With the QA tests: **188 passed, 8 failed**. The 8 failures are D1 (3 tests), D2, D3, D4, D5 and D6.
- [x] `flutter build apk --debug`: success. app-ci run 47166568892 at fbebcbe, job "build (hook-across)": format 0 changed, analyze clean, "156 tests passed", `app-debug.apk` built. https://github.com/VedroxLabs/ai-app-studio/actions/runs/47166568892/job/144468280257
- [x] `app-ci` emulator smoke test (same run): launched, and still running after 20 s.
  - API 24 success (pid 4059): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47166568892/job/144471355064
  - API 34 success (pid 3516): https://github.com/VedroxLabs/ai-app-studio/actions/runs/47166568892/job/144471355129
- [x] release-manifest (same run, job 144468280504): the log prints 9 permissions for the release APK. These are `AD_ID`, `INTERNET`, `FOREGROUND_SERVICE`, `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, `ACCESS_NETWORK_STATE`, `WAKE_LOCK`, `ACCESS_ADSERVICES_AD_ID`, `ACCESS_ADSERVICES_ATTRIBUTION` and `ACCESS_ADSERVICES_TOPICS`. The list is identical to yarn-runway's (compliance.md item 11). The app manifest has no `uses-permission`; it adds only the SEND `text/plain` intent filter.
- n/a release-guard fails by design (privacy policy URL, AdMob IDs and upload key are not set until accounts exist).

### Required tests exist
- [x] App boots to the home screen (app_test "boots to Patterns…").
- [x] Every screen in spec.md is reachable: the core loop and "every other screen" tests in app_test, plus QA's layout walk.
- [x] Consent completes before `AdsService` initialises (ad_policy_test, with fakes).
- [x] No ad widget on the first screen of the first session (ad_policy_test, and QA's share test: a first-session cold share creates 0 banners and shows 0 interstitials).
- [x] Interstitial frequency cap (ad_policy_test: 90 s pacer).
- n/a Games.

### Conversion on real-world snippets
These were checked with a probe script plus `test/qa/qa_conversion_realworld_test.dart` (18 cases: 13 pass, 5 fail).

| Case | Result |
|---|---|
| Mixed real UK line: `Ch 3 (counts as 1 Tr), *2 tr…, 1 dc, miss 1 st, tr2tog, FPtr…* x6; [dtr, ch 2] twice. (24 sts)` | PASS: exact US output; structure and case kept |
| Abbreviations inside words (scarf, disc, mission, dismiss, trim, yoke, chain, sts…) | PASS: untouched both ways |
| "Christmas stocking" / "Christmas Stocking" / "STOCKING" | PASS: kept; "stocking stitch" ↔ "stockinette stitch" |
| Post stitches and decreases (FPtr, BPtr2tog, htr3tog, dtr2tog; US FPsc, BPtr) | PASS |
| Change spans rebuild the output exactly, both directions, example plus hooks, yarn and tabs | PASS |
| Hook pairs "5 mm (H-8)", "US H/8 (5 mm)" to UK; "5mm", "4.00 mm", "3,5 mm" to US; 4.5 mm stays | PASS |
| Bare letters: "Row G", "Colour H", "Grade I", "I hook the loop" untouched; "size I hook" and "H hook" convert | PASS |
| Old UK "size 8 hook" to US gives 4 mm (G-6); in a US source it is flagged; "size 8" without "hook" stays | PASS |
| Yarn: DK / double knitting / chunky / super chunky / aran; 4-ply (UK) and worsted (US) flagged | PASS |
| UK key listing US terms gives Mostly UK with conflicts; shared-only text gives Can't tell with nothing preselected | PASS |
| Plural abbreviations "3 trs, 2 dcs, 4 htrs, 2 dtrs" | **FAIL (D1)**: unchanged and not flagged |
| US "yarn over hook" | **FAIL (D2)**: becomes "yarn round hook hook" |
| "9 mm safety eyes", "15 mm buttons", "6 mm beads", "4 mm knitting needles" to US | **FAIL (D3)**: e.g. "9 mm (M/N-13) safety eyes" |

### Ad policy
- [x] **First session:** no banner and no interstitial anywhere, including a cold share in a first session (builder's ad_policy_test and QA's share test).
- [x] **No banner on Detect, Result or Settings** (ad_policy_test, code review).
- [x] **Interstitial:** only through `AdBreaks.leftResult()`, which requires the session's 2nd or later conversion, not the first session, and the 90 s pacer (ad_policy_test).
- [ ] **Interstitial on share arrival:** fails. `_takeShared` calls `popUntil(isFirst)`. When it pops Result, `PopScope.onPopInvokedWithResult` fires `leftResult()`, so an interstitial shows as the user arrives from Chrome (D5).
- [x] **Banner sweep:** QA's sweep uses Roboto at 1.3× on 320 × 568 and 320 × 640, with nav bar 0 and 48. It moves in 10 dp steps and checks every tappable widget (InkWell cards, chips, the search field and switches, not only buttons) for ≥ 32 dp plus a divider and no overlap.
  - Screens swept: Patterns (3 long-title cards, and 100 cards), Glossary unfiltered and each of the 4 filters.
  - The reserved area is always 320 × 50. Everything passes.

### Share intent
- [x] **Cold start:** Detect opens prefilled. This holds in the first session too, with no ads. Shared text over 50,000 characters shows the inline error with no truncation and Convert disabled. Whitespace-only text leaves Convert disabled.
- [x] **Warm:** a share over an open Save dialog closes the dialog and leaves exactly one Detect. Two quick shares open one Detect with the latest text.
- [ ] **Warm with Result open:** fails (D5).
- [x] **Native code review:** the pending text is held until Dart takes it. `onNewIntent` uses `setIntent`. The share method calls `startActivity` inside try/catch. Dart swallows `MissingPluginException` and `PlatformException`.
- Device check still pending (handoff ask 3). See Notes 3 and 4.

### Persistence and large inputs
- [x] Limits are enforced: 50,000 characters (inline error, no truncation), a 60-character title that cannot be empty, and 100 saved patterns with a pick-one-to-delete dialog (builder's tests, plus the QA layout walk at 99 → 100 → limit dialog).
- [ ] **Footprint at the limits (D4):**
  - One realistic 50k pattern serialises to 260,365 characters (1,386 changes). A dense pattern reaches about 750 k.
  - 100 of them put **26,035,608 characters** into shared_preferences.
  - On Android, that store is one XML file. It is loaded whole at start-up and rewritten whole on every save, rename and delete.
- [ ] **Single-line 50k Result (D6):**
  - The whole 50,841-character line is built in the first frame, in 277–319 ms on this host with the test font (budget 300 ms).
  - A low-end phone with real text shaping will be several times slower.

### Crash / ANR review
- Corrupt storage loads as empty instead of crashing (storage_test). Inputs over 10k characters are detected and converted in `Isolate.run`.
- Remaining risks are D4 (OOM, slow start, long writes at the limits) and D6 (a long first frame).
- **Minor:** `store.open()` and `save()` run `jsonDecode`/`jsonEncode` of a pattern of up to about 750 k characters on the UI isolate. That takes about 10–20 ms on the host, so it is acceptable, but it becomes moot once D4 moves the bodies out.

### Small screens, 1.3× text, Roboto
- [x] `test/qa/qa_layout_roboto_test.dart` (13 cases, all pass) loads Roboto from the Flutter SDK, as float-rule's QA tests do, and fails loudly if Roboto is missing. Configurations: 320 × 568 and 320 × 640, at 1.3×, with nav bar 0 and 48 dp.
  - **Detect:** Can't tell with 9 shared chips, Mixed with 10 chips, Mostly US with conflicts, more than 50k characters, the confirm dialog, and the keyboard open.
  - **Result:** the header, the Changes sheet (every row ≥ 48 dp), the change-detail sheet, Show original, the title dialog with the keyboard open, and the limit dialog. The Save, Copy and Share buttons are ≥ 48 × 48 and sit above the nav bar.
  - **Patterns, Glossary and Settings:** Patterns with long titles, Glossary with every filter and with no results while the keyboard is open, Settings, and Credits.
  - **Results:** no overflow anywhere, and `androidTapTargetGuideline` passes on Patterns, Detect and Glossary.

### Manual / judgement
- [x] Every acceptance criterion checked (table below).
- [x] Back button: default pop on every screen. Leaving Result is the interstitial break, apart from D5.
- [x] Text fits at 1.3× (Roboto, above).
- [x] Dark mode: Detect and Result render (app_test). Diff styles have dark variants.
- [x] Offline launch: everything is bundled, and the emulator launched with no network ("0ms wifi").
- [x] Settings has the privacy policy, privacy options, licences and Credits.
- [x] No placeholder or debug UI.

## Deviations (handoff 03)
| # | Deviation | Ruling |
|---|---|---|
| 1 | Engine under `lib/features/engine/` | Accepted. Pure Dart, no Flutter imports. |
| 2 | AC1 "sc ×4, htr ×1" read as hit counts | Accepted. The literal string has 1 hit of each, which the spec's own 3× rule makes Mixed. |
| 3 | Old UK hook numbers convert only from a UK source; flagged in a US source | Accepted. Matches "never guess" (verified). |
| 4 | Bare "I" only after "size"; "size G" → "size 4 mm" | Accepted. "I hook the loop" stays (verified). |
| 5 | Bare "stocking" not converted | Accepted. "Christmas stocking" is safe in every case tested. |
| 6 | ss / sl st not swapped | Accepted. They are in the spec's shared list. |
| 7 | One-way aliases | Accepted. The round trip covers the paired forms. |
| 8 | `Isolate.run` instead of `compute` | Accepted. Same effect, and it keeps the engine Flutter-free. |
| 9 | Lazy rendering per line | Accepted, but it does not bound the first frame for one long line (D6). |
| 10 | Interstitial also when leaving a reopened saved pattern (after 2 conversions) | Accepted. Still subject to the 2-conversion rule and the 90 s pacer. |
| 11 | Full-width lists for a 320 dp banner | Accepted. The Roboto sweeps pass. |

## Acceptance criteria
| # | Criterion | Result | Evidence |
|---|---|---|---|
| 1 | Detection: sample Looks UK (htr ×6, miss ×3); Can't tell with shared list and Convert off; Mixed with nothing preselected; Mostly US with htr conflict | PASS | detector_test, app_test, QA detector cases (deviation 2 accepted) |
| 2 | No double conversion; round trip of the table; "5 mm" US→UK round trip | PASS | stitch_test, round_trip_test, QA span-integrity test |
| 3 | Structure and case kept | PASS | stitch_test, QA mixed-line test |
| 4 | Hooks, tension/gauge, DK, ambiguous 4-ply/worsted, lone "G" | PASS as written | hook_test, yarn_test, QA tests. Related real-world gap: D3 |
| 5 | Diff view: tint and underline, summary = changes, tap shows original and rule, Changes rows ≥ 48 dp | PASS | app_test, QA layout (rows ≥ 48 at 1.3× Roboto) |
| 6 | Share intake; release manifest has only SDK permissions | PASS | app_test, QA share tests, CI release-manifest log. Device check pending |
| 7 | Persistence, delete, limits with inline errors | **FAIL** | Works functionally, but at the limits storage is unsafe (D4) |
| 8 | Ads: none in first session; none on Detect/Result; interstitial only on leaving Result after 2nd conversion, ≥ 90 s; banner sweep | **FAIL** | D5. Everything else passes, including the Roboto sweeps |
| 9 | Layout at 1.3× on 320 × 640; ≥ 48 dp targets; edge-to-edge | PASS | app_test, ad_policy_test, QA Roboto layout (13 cases) |
| 10 | Performance budgets | **FAIL** | perf_test passes (multi-line); the one-line 50k first frame is unbounded (D6) |
| 11 | Unit test counts and 500 random round trips | PASS | detector 18, stitches 19, hooks 21, yarn 18, plus 500 + 500 random strings |
| 12 | Passes checklists/qa-release.md | **FAIL** | This report |

## Evidence
- **Local:** clean worktree at fbebcbe; Flutter at /home/user/sdk/flutter; format and analyze clean; 188 passed, 8 failed with the QA tests.
- **CI:** app-ci run 47166568892 at fbebcbe: https://github.com/VedroxLabs/ai-app-studio/actions/runs/47166568892
  - build and both emulator jobs succeeded;
  - release-manifest succeeded;
  - release-guard failed (expected).
- **QA test files (new, not committed), under `apps/hook-across/app/test/qa/`:**
  - `qa_conversion_realworld_test.dart`: 18 cases, 5 fail (D1 ×3, D2, D3).
  - `qa_storage_footprint_test.dart`: 2 cases, 1 fails (D4).
  - `qa_share_intake_test.dart`: 6 cases, 1 fails (D5).
  - `qa_large_input_test.dart`: 1 case, fails (D6).
  - `qa_layout_roboto_test.dart`: 13 cases, all pass.

## Defects (required if not PASS)
Addressed to **flutter-builder**.

1. **Plural stitch abbreviations are silently left unconverted (D1).**
   - **Problem:** the scanner requires a word boundary after a term, so "trs", "dcs", "htrs", "dtrs", "scs" and "hdcs" match nothing.
     - UK "work 3 trs in next st" stays "trs" in the US output, which reads as US treble, the wrong stitch.
     - The text is neither changed nor flagged, and the detector does not count it either ("4 htrs, miss 1" gives 1 UK hit, not 2).
     - A silent wrong stitch is the worst failure this app can have.
   - **Fix:** accept an optional trailing plural "s" on the stitch forms (and the 2tog/3tog forms if wanted) in both the converter and the detector, and carry the "s" into the replacement ("trs" → "dcs"). Keep "sts" and words such as "trims" and "scs…" inside longer words untouched.
   - **Acceptance:** the 3 D1 cases in `test/qa/qa_conversion_realworld_test.dart` pass:
     - UK→US "work 3 trs, 2 dcs, 4 htrs and 2 dtrs" → "work 3 dcs, 2 scs, 4 hdcs and 2 trs";
     - US→UK "work 3 scs, 2 dcs, 4 hdcs and 2 trs" → "work 3 dcs, 2 trs, 4 htrs and 2 dtrs";
     - "4 htrs, miss 1" counts 2 UK hits.
     - All other tests stay green, including the 500 + 500 random round trips.

2. **US "yarn over hook" becomes "yarn round hook hook" (D2).**
   - **Problem:** "yarn over" → "yarn round hook" ignores a following "hook".
   - **Fix:** add "yarn over hook" (and the case variants via the trie) as a US form or alias of the yrh row, mapping to "yarn round hook". Longest match handles the rest.
   - **Acceptance:** the D2 case passes:
     - "Yarn over hook and pull through" → "Yarn round hook and pull through";
     - "yarn over, insert hook" → "yarn round hook, insert hook".

3. **Millimetre sizes of non-hook items get hook letters, to US (D3).**
   - **Problem:** every bare mm size with a US letter is annotated. "9 mm safety eyes" becomes "9 mm (M/N-13) safety eyes", and "4 x 15 mm buttons" becomes "15 mm (P/Q) buttons". Safety eyes in mm appear in most amigurumi patterns. This follows the spec's literal rule but gives wrong text, so record it as a deviation.
   - **Fix:** do not annotate an mm size that is directly followed by a non-hook noun, or preceded by one with a colon. At least cover: safety eye(s), eye(s), button(s), bead(s), (knitting) needle(s). Stand-alone "5 mm", "5 mm hook" and "Hook: 5 mm" keep their letter (AC4 unchanged).
   - **Acceptance:** both D3 cases pass:
     - "9 mm safety eyes", "two 6 mm safety eyes", "Safety eyes: 12mm", "4 x 15 mm buttons", "6 mm beads" and "4 mm knitting needles" have 0 changes;
     - "5 mm hook", "Hook: 5 mm" and "5 mm" still gain "(H-8)".

4. **Saved patterns at the spec limits overload shared_preferences (D4).**
   - **Problem:** each pattern stores source, output, every change (and the note text on ambiguous changes) as one shared_preferences string. At 100 × 50k that is about 26 M characters, and up to about 75 M for dense patterns.
     - Android SharedPreferences is a single XML file. It is read whole into the Java heap at start-up and sent across the platform channel by `getAll`, and it is rewritten whole on every write.
     - Expect OOM or very slow cold starts (the spec budget is < 3 s) and multi-second writes on low-end phones.
     - "Decoded only when opened" does not help, because the plugin loads every key up front.
   - **Fix:** keep only the small index and the glossary filter in shared_preferences. Store each pattern body as a file in the app's private storage, using one of these:
     - `path_provider` (free; add an ASSETS.md dependency row);
     - `filesDir` from the existing `hook_across/share` channel.
     - Read a body only when it is opened, and delete the file on delete.
     - Optionally store only source + direction and recompute the deterministic conversion on open.
     - Keep the corrupt-data tolerance.
   - **Acceptance:** `test/qa/qa_storage_footprint_test.dart` "D4" passes:
     - 100 saved 50k patterns keep shared_preferences ≤ 1,000,000 characters;
     - after a restart, all 100 are listed, and the last opens with its full output and change list.
     - The builder's storage tests may be updated for the new layout, but their behaviour must not be weakened.

5. **A share that arrives while Result is open triggers an interstitial (D5).**
   - **Problem:** `PatternsScreen._takeShared` calls `popUntil(isFirst)`. Popping Result runs `PopScope.onPopInvokedWithResult` → `adBreaks.leftResult()`.
     - After 2 conversions in a non-first session, with the pacer clear, an interstitial appears right as the user arrives from Chrome or a PDF reader.
     - That is an app-entry interstitial, not a natural break.
   - **Fix:** do not treat a programmatic pop as leaving Result. One way is a flag on `AdBreaks` (for example `suppressNextBreak()`), set before `popUntil` in `_takeShared` and consumed in `leftResult()`. Another is to trigger the break only from user back / AppBar back.
   - **Acceptance:** `test/qa/qa_share_intake_test.dart` "D5" passes: 0 interstitials after a warm share pops Result. The builder's "interstitial only when leaving Result after the 2nd conversion, ≥ 90 s apart" test still passes.

6. **A 50k pattern in a single line is laid out in full in the first frame (D6).**
   - **Problem:** lazy rendering is per line, so text without line breaks becomes one `Text.rich` of about 50k characters with about 1,400 tap recognisers. Shared web or PDF text can look like this.
     - On the host it takes 277–319 ms with the test font, against a 300 ms budget.
     - On a low-end phone with real shaping it is a visible freeze.
   - **Fix:** split long lines into display chunks of at most about 1,000–2,000 characters, at a whitespace (preferably sentence) boundary, never inside a change span. Map spans per chunk the way `spansIn` already does per line.
   - **Acceptance:** `test/qa/qa_large_input_test.dart` "D6" passes: for one 50,000-character line, the first frame builds ≤ 5,000 characters of pattern text. The builder's perf_test stays green.

## Notes
1. **For product-spec:** D3 narrows the spec's rule that any "5 mm" gains a letter. Please confirm it, or amend the Conversion rules. AC4 is unchanged.
2. **Observations (not defects):**
   - **Keyboard over Convert:** on Detect the keyboard covers the pinned Convert bar (Scaffold `bottomNavigationBar`), so the user must close the keyboard first.
   - **"Miss" as a title:** the word "Miss" ("Miss Marple scarf") is converted to "Skip" and counted as UK evidence.
   - **Title case:** "Treble Crochet" → "Double crochet" keeps only the first capital.
   - **"Tension" as yarn handling:** UK "even tension on the yarn" becomes "gauge". This follows the spec's tension ↔ gauge rule.

   All four are visible in the diff, so the user can see them.
3. **Device check pending (handoff ask 3):**
   - Share from Chrome and from a PDF reader, on a cold start and while running.
   - Because of `taskAffinity=""` with `singleTop`, check whether a share from another task creates a second MainActivity/engine. If it does, two engines would hold separate shared_preferences caches, and a save in one could overwrite the other's index.
   - Check that the Share button opens the system sheet.
4. **Recents relaunch:** after process death, relaunching from Recents may re-deliver the original SEND intent (`FLAG_ACTIVITY_LAUNCHED_FROM_HISTORY` is not checked), which would reopen Detect with old text. This is low risk; check it on the device.
5. **Cold start < 3 s** has not been measured on a device. D4 is the main threat to it.
6. **Not committed:** QA committed nothing. The 5 files under `app/test/qa/` should go in with the fixes.
