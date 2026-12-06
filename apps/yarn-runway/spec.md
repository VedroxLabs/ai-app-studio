# Spec: Yarn Runway (`yarn-runway`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-02
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS)

## Goal
Tell a crafter, from two kitchen-scale readings, whether the yarn left will finish the piece and how many rows it covers.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Projects (home) | Saved runway checks | Project cards with last verdict chip (Makes it / Tight / Short), FAB "New check", example walkthrough on empty state | none on first session; banner afterwards |
| 2 | Runway check | Guided 3-step input | Step 1 weigh ball (g/oz), Step 2 work one row/round/stripe, Step 3 weigh again; rows still needed; optional "rows change by ±k sts every n rows" (shaping); safety margin slider (0–15 %) | banner |
| 3 | Verdict | Result | Big verdict ("Makes it with ~4 rows spare" / "Short by ~6 rows"), rows left vs needed bar, advice line (e.g. "Start the bind-off by row 52", "Bind-off uses ~2 rows' worth"), "Re-weigh later" | banner; interstitial allowed on leaving |
| 4 | Buy estimate | Swatch-weight project estimate | swatch size + weight, project area (W × H or pieces), output in grams and balls of a chosen size | banner |
| 5 | Settings | Studio tiles | privacy policy link, privacy options (UMP), units (g/oz, cm/in), licences, credits | none |

## Core loop
Weigh → work a row → weigh → verdict → keep knitting → re-weigh later to update the runway → finish (or switch plan early).

## Content set
Type: tools · Source: original maths. Row cost = Δweight / stitches per row; shaping adjusts per-row cost linearly; stripes take per-colour weights; bind-off estimated as 1.5 rows (setting). All results round down for "rows left" and show a ~ for estimates.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Projects, Runway check, Verdict, Buy estimate | – |
| Interstitial | leaving Verdict | ≥ 90 s, never in first session |
| Rewarded | none | – |

## Data
Collected by our code: **none**. Stored locally: projects, readings, unit settings.

## Visual direction (for asset-art)
Mood: reassuring, slightly playful "runway" metaphor. Palette idea: soft sky blue, charcoal, sunflower-yellow verdict highlights, red only for "Short". Icon: yarn strand forming a runway line to a finish flag (no ball-of-yarn cliché). Must differ from: shaping-steps, float-rule.

## Acceptance criteria
1. Verdict rule: rows left = floor((remaining g − bind-off g) / g per row), where bind-off g = 1.5 × g per row. Spare = rows left − rows needed. Spare ≥ 2 → "Makes it", 0–1 → "Tight", < 0 → "Short". Test case: ball 50 g → 47.6 g after one row (2.4 g/row), 18 rows needed, 0 % margin → rows left 18, verdict "Tight" (0 spare). With 20 rows needed instead → "Short by ~2 rows".
2. With shaping "+2 sts every 4 rows" the projected per-row cost increases and rows left is lower than without shaping.
3. Units: switching g ↔ oz and cm ↔ in gives the same verdict.
4. Invalid input (second weight ≥ first) shows an inline error.
5. Readings persist across restarts; re-weighing updates the verdict.
6. Unit tests cover runway, shaping, stripes and buy estimate (≥ 10 cases each).
7. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
