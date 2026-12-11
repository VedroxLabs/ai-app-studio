---
gate: uniqueness
app: yarn-runway
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness gate (final, pre-ship): Yarn Runway

## Verdict
**PASS**: every hard check passes, and the score is **87/100** (80 needed).

**Scope:**
- **yarn-runway:** concept.md, spec.md, research/competitors.csv, gates/uniqueness-precheck.md, ASSETS.md, app/lib/app/theme.dart, the app/assets tree, store/listing.md, store/icon-512.png, store/feature-graphic.png, and store/screenshots (01, 02, 03 and 06 viewed).
- **Portfolio comparison:** shaping-steps (palette #F3ECE2;#1F5C5B;#C4673F, icon pHash be9dc164915a3d85, listing, screenshots, feature graphic) and float-rule's registry row.
- **Not read:** gates/compliance.md and gates/legal.md.

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**: concept 0.202 (shaping-steps), 0.105 (float-rule). Store copy vs shaping-steps' listing: full description 0.175, short + full 0.187 |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**: concept highest 0.290 (Yarn Amount Calculator, iOS). Store description + short description vs the competitor summaries: highest 0.327 (Yarn Amount Calculator), then 0.250 (StashBot) |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `b949c7b238cdc361`. Distance 34 vs shaping-steps (`be9dc164915a3d85`). float-rule has no icon yet |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**: searches for "Yarn Runway", "YarnRunway" and "Enough Yarn" found no app with this name or a close variant on Play or the App Store. "Runway" turns up only outside the craft/Lifestyle space: Runway ML (AI video), Runway (release management), Runway by SAP and Rent the Runway. None of these is a craft or Lifestyle utility, so there is no store confusion. Trademark clearance of the word "Runway" belongs to the legal gate. Title name-ratio vs checked titles is at most 0.43 (Yarn Amount Calculator, Yarn Yardage) and 0.19 vs "Shaping Steps: Knit Row Plans" |
| No third-party IP in name, icon, art, audio or content | – | **PASS**: the icon and feature graphic are original (ASSETS.md: hand-written SVG). App assets are only the three icon SVGs, with no audio. The screenshots show only the app's own UI and Material Icons. The listing names competitors only in its internal "Title choice" note, not in the store copy |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `yarn-runway` present (status `in-build`) |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 22 | Weigh the ball, work a row, weigh again, get a verdict, re-weigh later to update. It answers mid-project "will this ball reach the finish?" with a live runway, and allows for shaping, stripes, a safety margin and the bind-off. No app of ours does this: shaping-steps plans and tracks shaping, and float-rule is a puzzle game. Store yarn apps (StashBot, Yarn Amount Calculator, Yarn Yardage, Knitting Calculator) are buy-ahead estimators or unit converters. It loses 3 points: the weigh-a-row method is a known folk technique, and the secondary Buy estimate screen overlaps those estimators, although it uses a swatch-weight method rather than tables |
| Content set | 20 | 17 | Original maths: row cost from the weight difference, shaping-adjusted row length, per-colour stripes, and a bind-off allowance. No code is shared with shaping-steps (separate feature tree: check, runway, verdict, buy, units). The over-rows shaping input ("rows change by ±k sts every n rows") touches the same idea as shaping-steps, but here it only adjusts yarn cost and produces no plan. It loses 3 points for that small conceptual overlap and for the commodity Buy estimate |
| Visual identity (palette, typography, icon silhouette) | 15 | 14 | The palette #A9D3EE / #2E3338 / #F2C230 (UI-only #C8423B) shares no colour with shaping-steps' #F3ECE2 / #1F5C5B / #C4673F. The icon is a charcoal yarn strand becoming a runway line with a checkered flag on sky blue, vs shaping-steps' V-stitch staircase on oatmeal (pHash distance 34). The UI has a sky app bar, yellow verdict chips and charcoal CTAs. The feature graphic is dark charcoal with the icon tile on the right, vs light oatmeal with the icon on the left. Both use Roboto, the system default, so it loses 1 point |
| Screen flow / UX | 15 | 11 | The screens carry their own content: a 3-step numbered weigh wizard, a big verdict card with a runway bar, verdict chips on project cards, and the Buy estimate. It still uses the same starter skeleton as shaping-steps (home list with delete and settings, then input, result, settings, plus a bottom primary CTA), so it loses 4 points. That is the same deduction shaping-steps took |
| Name & store copy | 10 | 9 | "Yarn Runway" is distinct, and its description is original. It is 0.175 vs shaping-steps' listing and at most 0.327 vs competitors. The subtitle "Enough Yarn?" is a generic question phrase, so it loses 1 point |
| Audio / feel | 5 | 5 | No audio. The playful runway/finish-flag metaphor carries across the icon, verdict bar and CTAs |
| Audience / positioning | 10 | 9 | Knitters and crocheters partway through a project, worried about running out. The reason to pick it is clear: a measured answer instead of table guesses. It shares a niche with shaping-steps but does a different job, so it loses 1 point |
| **Total** | **100** | **87** | |

## Evidence
- `python3 scripts/similarity_check.py apps/yarn-runway/concept.md --registry studio/registry/concepts.csv --competitors apps/yarn-runway/research/competitors.csv` printed `Verdict: PASS` (exit 0).
  - Own apps: 0.202 shaping-steps, 0.105 float-rule.
  - Store: 0.290 Yarn Amount Calculator, 0.238 StashBot, 0.221 Knitting Calculator, 0.203 Yarn Yardage, 0.195 Amidoria. Name similarity highest was 0.61 (Yarn Yardage), below the 0.85 name threshold.
- `python3 scripts/similarity_check.py --icons apps/yarn-runway/store/icon-512.png --json` printed `PASS`, hash `b949c7b238cdc361`, nearest `apps/shaping-steps/store/icon-512.png` at distance 34.
- I compared the store copy using `similarity_check.features` and `similarity_check.cosine` on the extracted full and short descriptions vs shaping-steps' listing and vs each competitor's summary + keywords. The figures are in the table above. Title ratios came from `similarity_check.name_ratio`.
- Web searches on 2026-12-02 (no logins): `"Yarn Runway" app`, `site:play.google.com "Yarn Runway" OR "YarnRunway" OR "Enough Yarn"`, `"Enough Yarn" app android knitting will my yarn last calculator weigh`. None found a same-name or confusable app. The results were yarn-themed puzzle games (Knit Away, Yarn Scape), StashBot, Yarn Amount Calculator, Yarn Yardage and unrelated "Runway" products.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#A9D3EE;#2E3338;#F2C230` (UI-only verdict red `#C8423B`, not in the icon)
- icon_hash: `b949c7b238cdc361` (pHash, store/icon-512.png)
- differentiator: "Weigh-a-row yarn runway: weigh, work a row, re-weigh for a live Makes it/Tight/Short verdict with shaping, stripes, safety margin and bind-off allowance"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- Housekeeping, not a defect: the internal "Title choice" note in store/listing.md still says shaping-steps' title is "Knit Calculator". It is now "Knit Row Plans". This is not store copy.
- float-rule has no icon or palette yet. Its final gate must compare against both #F3ECE2;#1F5C5B;#C4673F / be9dc164915a3d85 and #A9D3EE;#2E3338;#F2C230 / b949c7b238cdc361.
- Keep the release plan's rule: never ship on the same day as shaping-steps (same niche).
- Re-run this gate if the title, icon or description changes before upload.
