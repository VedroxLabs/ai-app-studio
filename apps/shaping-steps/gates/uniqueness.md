---
gate: uniqueness
app: shaping-steps
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 2
---

# Uniqueness gate (final, pre-ship): Shaping Steps

## Verdict
**PASS**: every hard check passes, and the score is **89/100** (80 needed).

**Why attempt 2:** this is a re-run at head `2d79930` after three changes:
- The store title changed from "Shaping Steps: Knit Calculator" to "Shaping Steps: Knit Row Plans".
- The screenshots were regenerated after banner-spacing changes.
- yarn-runway now has a full listing, screenshots, feature graphic and icon.

Attempt 1 also passed, with 88/100.

**Scope:**
- **shaping-steps:** concept.md, spec.md, research/competitors.csv, store/listing.md (including the diff since attempt 1), ASSETS.md, store/icon-512.png, store/feature-graphic.png, and the regenerated screenshots (01, 06 viewed; 03 and 04 viewed in attempt 1, 04 unchanged).
- **yarn-runway:** store/listing.md, store/icon-512.png, store/feature-graphic.png, store/screenshots/01-projects.png, ASSETS.md, spec.md, theme.dart.
- **Registry:** studio/registry/concepts.csv.
- **Not read:** gates/compliance.md and gates/legal.md.

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: concept 0.174 (float-rule), 0.130 (yarn-runway). Store copy vs yarn-runway's listing: full description 0.175, short description 0.111, both combined 0.187 (same cosine function as the script) |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: concept highest 0.313 (Knitting Helper). Store description + short description vs the competitor summaries: highest 0.202 (My Row Counter) |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: store icon unchanged (pHash `be9dc164915a3d85`). Distance 34 vs yarn-runway's current store icon. float-rule still has no icon |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**: no app named "Shaping Steps" or a close variant was found. For the subtitle "Knit Row Plans", only iOS row counters such as "Knit Rows" and "KnitRow Pocket" came up. Those are generic descriptive words, and the brand part "Shaping Steps" carries the identity. Title name-ratio vs all checked titles is at most 0.45 (Knitting Counter: Row Tracker). Vs yarn-runway's title "Yarn Runway: Enough Yarn?" it is 0.33 |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: name, icon and feature graphic are original. The screenshots show only the app's own UI, with Material Icons that are credited in-app per ASSETS.md. Competitor and brand names appear only in the internal research notes in listing.md, never in the store copy or the app |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `shaping-steps` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 23 | Unchanged from attempt 1. You plan the shaping, then follow it with a tap-to-advance tracker. None of our apps do this: yarn-runway is a weigh, work a row, weigh again verdict loop, and float-rule is a puzzle game. Store apps are single-row calculators, Amidoria shows multi-row shaping only as notation, and row counters have no shaping maths. Each half exists somewhere on the store, so it loses 2 points |
| Content set | 20 | 18 | Unchanged. Three original calculators (over rows, across a row, buttonholes) with no code shared with yarn-runway. The algorithms are standard knitting methods, so it loses 2 points |
| Visual identity (palette, typography, icon silhouette) | 15 | 14 | Palettes are fully disjoint (oatmeal/teal/terracotta vs sky/charcoal/sunflower), and the icons are a stitch staircase vs a yarn-strand runway with a flag. The feature graphics differ: light oatmeal with the icon on the left vs dark charcoal with the icon tile on the right. Both apps use Roboto, the system default, so it loses 1 point |
| Screen flow / UX | 15 | 11 | The home screens now look clearly different side by side. Shaping Steps has flat cards with progress bars and a terracotta "New plan" FAB. Yarn Runway has a blue app bar, "Your runways" cards with verdict chips, and a full-width "New check" button. Both still use the shared starter skeleton (home list with delete and settings, then input, result, settings). Work mode has no counterpart in our portfolio. The skeleton costs 4 points, as in attempt 1 |
| Name & store copy | 10 | 9 | This went up from 8. The new subtitle "Knit Row Plans" describes what the app produces and no longer echoes the competitor titles "Knitting Calculator". The description is still written from the app's own strings, and its similarity to yarn-runway's listing is 0.175. The phrase "knitting and crochet calculator" in the first sentence is generic, so it loses 1 point |
| Audio / feel | 5 | 5 | No audio |
| Audience / positioning | 10 | 9 | Knitters and crocheters following pattern shaping, now declared 16+. It shares a niche with yarn-runway but does a different job, so it loses 1 point |
| **Total** | **100** | **89** | |

## Evidence
- `python3 scripts/similarity_check.py apps/shaping-steps/concept.md --registry studio/registry/concepts.csv --competitors apps/shaping-steps/research/competitors.csv` printed `Verdict: PASS` (exit 0). Own apps: 0.174 / 0.130. Store: 0.313 / 0.263 / 0.246 / 0.195 / 0.183.
- `python3 scripts/similarity_check.py --icons apps/shaping-steps/store/icon-512.png --json` printed `PASS`, hash `be9dc164915a3d85`, nearest `apps/yarn-runway/store/icon-512.png` at distance 34.
- I compared the store copy using `similarity_check.features` and `similarity_check.cosine` on the extracted descriptions of both listings and on the competitor summary + keywords. The figures are in the table above. Title name ratios came from `similarity_check.name_ratio`.
- Web searches on 2026-12-02 (no logins):
  - from attempt 1: `"Shaping Steps" app Google Play`, `site:play.google.com "Shaping Steps" OR "Shape Steps" OR "ShapeSteps" knitting`, `"ShapeStep" OR "Shape Step" OR "Step Shaping" app android`
  - new in attempt 2: `"Shaping Steps" knitting OR crochet app`, `"Knit Row Plans" OR "Row Plans" knitting app`
  - None found a same-name or confusable app.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#F3ECE2;#1F5C5B;#C4673F`
- icon_hash: `be9dc164915a3d85` (pHash, store/icon-512.png)
- differentiator: "Shaping calculator (over rows / across a row / buttonholes) that outputs a row-by-row plan followed in a tap-to-advance Work mode"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes for future gates
- float-rule has no icon or palette yet. Its final gate must compare against both this app and yarn-runway.
- Keep the plan not to release shaping-steps and yarn-runway on the same day (same niche).
- Re-run this gate if the title, icon or description changes again before upload.
