# Spec: Shaping Steps (`shaping-steps`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-02
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS)

## Goal
Turn a knitting or crochet shaping instruction into a row-by-row plan and let the user follow it on the needles.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Plans (home) | List saved plans, start a new one | Plan cards (name, progress "row 12 of 40"), FAB "New plan", empty state with example | none on first session; banner afterwards |
| 2 | New plan | Enter the instruction | Mode toggle: *Across a row* / *Over rows* / *Buttonholes*; fields: start sts, target sts (or no. of buttonholes + band sts), over N rows, shape at "each end / evenly / one edge", flat vs round, knit vs crochet wording | banner |
| 3 | Plan result | Show the computed plan | Summary line ("Dec 1 each end every 6th row ×6, then every 5th row ×1"), full numbered row list, sanity check (end count matches target), "Start working" | banner; interstitial allowed when leaving after save |
| 4 | Work mode | Follow the plan | Big card: current row no., instruction for this row ("plain" or "dec 1 each end"), next shaping row preview, tap anywhere to advance, undo, keep-screen-on toggle | **no ads** (accidental-tap risk) |
| 5 | Settings | Studio tiles | privacy policy link, privacy options (UMP), terminology US/UK, licences, credits | none |

## Core loop
New plan → result → work mode → advance rows over several sessions → plan complete (celebration) → new plan.

## Content set
Type: tools (3 calculators) · Count: n/a · Source: original algorithms · Stored at: local only.
Algorithms: (a) in-row even spacing using the balanced remainder method (e.g. "*K4, M1; rep 8 times, *K5, M1; rep 4 times"); (b) over-rows shaping using the standard two-interval method (every a-th row ×m, every (a+1)-th row ×n); (c) buttonhole spacing with equal edge margins. Every result passes an internal stitch-count check.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Plans, New plan, Plan result | – |
| Interstitial | leaving Plan result after saving; on plan completion | ≥ 90 s, never in first session, never in Work mode |
| Rewarded | none | – |

## Data
Collected by our code: **none**. Stored locally: plans and progress (`shared_preferences` or JSON file), settings.

## Visual direction (for asset-art)
Mood: calm, tactile, readable at arm's length on a lap. Palette idea: warm oatmeal background, deep teal primary, terracotta accent. Large type in Work mode. Icon: stepped diagonal edge of stitches. Must differ from: yarn-runway, float-rule.

## Acceptance criteria
1. In-row: 64 sts → 72 sts gives 8 increases with gaps that differ by at most 1, and the listed sequence sums to 64.
2. Over rows: 60 → 48 sts, dec at each end, over 40 rows yields 6 shaping rows, none after row 40, and final count 48.
3. Over rows with an impossible input (e.g. 30 decreases over 10 rows at each end) shows a clear error, not a plan.
4. Buttonholes: 7 holes on a 100-st band gives equal gaps ±1 and equal edge margins ±1.
5. Work mode survives an app restart on the same row; undo goes back one row.
6. Unit tests cover all three algorithms with ≥ 10 cases each.
7. No ad is shown in Work mode or on the first screen of the first session.
8. Input limits: stitches ≤ 2000, rows ≤ 2000, buttonholes ≤ 100, stitches per buttonhole ≤ 20. Over-limit input shows a clear error, and the largest allowed plan computes in < 200 ms (added after QA attempt 1).
9. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
