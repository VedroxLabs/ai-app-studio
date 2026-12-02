---
gate: uniqueness
app: shaping-steps
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness gate (final, pre-ship): Shaping Steps

## Verdict
**PASS**: every hard check passes, and the score is **88/100** (80 needed).

Scope: I reviewed concept.md, spec.md, research/competitors.csv, store/listing.md, store/icon-512.png,
store/screenshots/ (03-plan-result, 04-work-mode viewed), ASSETS.md, app/lib (theme, plan algorithms,
asset tree), studio/registry/concepts.csv, and yarn-runway's ASSETS.md, spec.md, theme.dart and
store/icon-512.png. I did not read gates/compliance.md or gates/legal.md.

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: highest 0.174 (float-rule), 0.130 (yarn-runway) |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: highest 0.313 (Knitting Helper); name similarity highest 0.43 |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `be9dc164915a3d85`; distance 34 vs yarn-runway (`b949c7b238cdc361`). float-rule has no icon yet |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**: no Play app named "Shaping Steps" or a close variant (Shape Steps, ShapeStep, Step Shaping) found in Lifestyle or any crafts listing. The only "step" names found are fitness pedometers (Health & Fitness), and "Knit Shapes" is a casual puzzle game. Neither is confusingly similar to this app |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: name and icon are original (ASSETS.md: hand-written SVG). App has no audio and no bundled fonts. Competitor and brand names (DROPS, Lion Brand, My Row Counter, Amidoria, StitchEven) appear only in internal keyword-research notes in listing.md, not in the store copy or the app |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `shaping-steps` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 23 | Plan, then follow the plan with a tap-to-advance tracker. None of our apps do this: yarn-runway is a weigh-and-verdict loop and float-rule is a puzzle game. Store calculators (Knitting Helper, Knitting Calculator, StitchEven) are single-row arithmetic. Amidoria does multi-row shaping but only in notation, and row counters have no shaping maths. The combination is distinct, but each half exists somewhere on the store, so it loses 2 points |
| Content set | 20 | 18 | Three original calculators (over rows, across a row, buttonholes) with their own code in `lib/features/plan/`. No file or algorithm is shared with yarn-runway, whose code tree is check, runway, verdict, buy and units. The methods (balanced remainder, two-interval) are standard knitting maths, so it loses 2 points |
| Visual identity (palette, typography, icon silhouette) | 15 | 14 | Palette #F3ECE2 / #1F5C5B / #C4673F is fully disjoint from yarn-runway's #A9D3EE / #2E3338 / #F2C230 (+ #C8423B). The icon is a staircase of V-stitches with a stepped line on oatmeal, while yarn-runway's is a strand-to-runway line with a checkered flag on sky blue. Both use the system font, which is the studio default, so it loses 1 point |
| Screen flow / UX | 15 | 11 | Home list + FAB, then input, result and Settings is the same starter skeleton yarn-runway uses (Projects, Runway check, Verdict, Settings). The screens contain different things, and Work mode (a full-card tap target with undo and keep-screen-on) has no equivalent in our portfolio. It is not a swapped-asset copy, but the shared skeleton costs 4 points |
| Name & store copy | 10 | 8 | "Shaping Steps" is distinct. The description is written from the app's own strings and is not templated from any competitor or from another listing of ours (yarn-runway has no listing yet). The title suffix "Knit Calculator" is a generic descriptor that sits next to the competitor titles "Knitting Calculator", so it loses 2 points. That is acceptable because the brand part is distinctive |
| Audio / feel | 5 | 5 | No audio. The calm, large-type "on the lap" feel matches the spec |
| Audience / positioning | 10 | 9 | Knitters and crocheters following pattern shaping instructions (sleeves, necklines, buttonbands), 13+. The reason to pick it is clear: you get a plan you can follow, not just a number. It shares an audience with yarn-runway (same niche), but the job is different, so it loses 1 point |
| **Total** | **100** | **88** | |

## Evidence
- `python3 scripts/similarity_check.py apps/shaping-steps/concept.md --registry studio/registry/concepts.csv --competitors apps/shaping-steps/research/competitors.csv` printed `Verdict: PASS` (exit 0). Own apps: 0.174 float-rule, 0.130 yarn-runway. Store: 0.313 Knitting Helper, 0.263 My Row Counter, 0.246 Knit Tools, 0.195 Amidoria, 0.183 StitchEven.
- `python3 scripts/similarity_check.py --icons apps/shaping-steps/store/icon-512.png --json` printed `PASS`, hash `be9dc164915a3d85`, nearest yarn-runway at distance 34. Supplementary: dHash distance 28, aHash distance 18.
- Web searches on 2026-12-02 (no logins): `"Shaping Steps" app Google Play`, `site:play.google.com "Shaping Steps" OR "Shape Steps" OR "ShapeSteps" knitting`, `"ShapeStep" OR "Shape Step" OR "Step Shaping" app android`, and a knitting shaping-calculator query. None found an app with this name or a confusable variant.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#F3ECE2;#1F5C5B;#C4673F`
- icon_hash: `be9dc164915a3d85` (pHash, store/icon-512.png)
- differentiator: "Shaping calculator (over rows / across a row / buttonholes) that outputs a row-by-row plan followed in a tap-to-advance Work mode"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes for future gates
- float-rule has no icon or palette yet. Its final gate must compare against this palette and pHash.
- Release plan already says shaping-steps and yarn-runway will not ship on the same day (same niche). Keep that.
- If the store title or icon changes before upload, re-run this gate.
