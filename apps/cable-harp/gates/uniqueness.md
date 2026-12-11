---
gate: uniqueness
app: cable-harp
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-11
attempt: 1
---

# Uniqueness gate (final, pre-ship): Cable Harp (slug cable-harp)

## Verdict
**PASS, 86/100** (80 needed). Every hard check passes and the five precheck binding conditions hold in the build and store package. The loop (swing to compose a melody) is distinct from the store and from every app of ours.

Scope: app at 419177d (`app/lib`, assets), store package at 992c157 (`listing.md`, icon, feature graphic, 7 screenshots), `concept.md`, `ASSETS.md`, `research/characters.md`, `research/competitors.csv`, precheck conditions 1 to 5. Viewed: icon, feature graphic, screenshots 01 and 04, and the portfolio icons.

## Hard checks
| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | 0.081 (Boiler Shift) PASS |
| Text similarity vs store competitors | < 0.60 | 0.199 (Pixel Rope) PASS |
| Icon pHash vs our icons (imagehash, 14 apps) | >= 12 | nearest 24 (boiler-shift, float-rule, ghar-register), host-folio 26 PASS. Boiler Shift and Host Folio included. |
| Name not confusingly similar to a Play app | none | Web search `"Cable Harp" game Google Play` (2026-12-11): no same-name app, only harp instrument apps (name ratios <= 0.46) and an unrelated developer called Cabled. Listing title is "Cable Harp: Swing Melodies". PASS |
| No third-party IP | none | no bells, castle, trapeze, Human Harp or real bridge in listing or app (grepped); hero recoloured oatmeal PASS |
| Registered in concepts.csv | yes | approved, icon_hash `876b68763c931b4c` already set (no change needed) PASS |

Feature graphic pHash nearest shaping-steps 26, yarn-runway 26 (all >= 26). Screenshot pHash nearest 8 (boiler-shift): the low values are flat dark letterboxed play fields with an on-screen pause or D-pad, which is shared studio chrome. Content, palette, HUD and flow differ (viewed), so this is not a reskin.

## Scorecard
| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 22 | Cable length sets pitch, on-beat catches add harmony, the run composes a keepable melody. No competitor or sibling does this. Stickman Hook and Pixel Rope have no musical payoff; Magic Tiles and Geometry Dash follow a fixed track. |
| Content set | 20 | 17 | 30 hand-made spans plus Long Span, 175 generated WAVs, own scales. Nothing shared with another app. Spans share one generator, so not full marks. |
| Visual identity | 15 | 12 | Lime/silver/navy is unique (lime dE >= 38). Icon is a bridge bay, no character. Navy near Host Folio: see ruling. |
| Screen flow / UX | 15 | 12 | Title, bridge map, span, Melody card, Melodies list. Melody card and keep/share are unique. Shares the studio pause plus single-field chrome with Boiler Shift. |
| Name & store copy | 10 | 9 | Distinct name, music-first copy, no night-shift opening (condition 5), not templated from siblings. |
| Audio / feel | 5 | 5 | Own generated pluck, chord and loop sets, no reuse. |
| Audience / positioning | 10 | 9 | Casual music-makers and one-touch players; reason to pick it: your swing is the song. |
| **Total** | **100** | **86** | |

## Rulings
**Palette (navy near Host Folio).** Night navy #101A2E is dE 6 to 8 from Host Folio's navy. Accepted. Both are very dark generic grounds that Play icons use constantly, so the closeness carries no brand identity. The icons differ in every identifying property: Host Folio is a linen plate with gold monogram, fork and knife on a round halo; ours is a silver bridge bay with a plucked cable and one lime spark. Icon pHash is 26, and the apps sit in different categories (Food & Drink premium, Music game). The signature colours (cable silver, harness lime) are far from every other app. Oatmeal vs Shaping Steps #D7C7B8 (dE 15.5) and Host Folio gold (18.8) appears only on a 16 px sprite jumper, not on any icon or listing surface. Accepted.

**Character originality (research/characters.md).** Condition 1 holds: oatmeal jumper dominant, lime only on harness straps (green hues 5.37 % of opaque pixels), so he does not read as the green Hunchback hero. No bells, castle, trapeze, clown or circus props, no hunch, no line or web projectile. Not Ebba (Boiler Shift): no slate coat or copper, and neither icon shows a character. Stickman Hook and Pixel Rope use stick or abstract figures. "Halvard Nye" returned no game character (precheck search). Conditions 2 to 5 hold: no bell asset or word in listing or app, fictional bridge, "Human Harp" absent, melodies generated from our scales only.

**Sibling check.** Flyaway Ticket and Boiler Shift are other retro pixel games with a different loop, palette, icon composition and copy. The shared "90s retro" line is allowed, but the common pixel look was scored down in the visual and flow rows.

## Evidence
- `python3 scripts/similarity_check.py apps/cable-harp/concept.md --registry studio/registry/concepts.csv --competitors apps/cable-harp/research/competitors.csv`: PASS (2026-12-11).
- `python3 scripts/similarity_check.py --icons apps/cable-harp/store/icon-512.png`: PASS.
- Play name search for "Cable Harp": no same-name or near-name app.

## Notes
Sign-off holds only for the reviewed content. A later change to the name, icon, hero colour or core loop reopens this gate. Listing wording must keep avoiding "Human Harp" and the named classics.
