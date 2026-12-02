# Originality scorecard

Owner: **uniqueness-auditor**. Copy into `apps/<slug>/gates/uniqueness.md`.
**PASS requires every hard check to pass AND a total ≥ 80/100.** The auditor's veto is absolute
(handbook Part 8 §1).

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | |
| Icon perceptual hash distance vs our icons (if `imagehash` is available) | ≥ 12 (64-bit pHash) | |
| Name not identical/confusingly similar to a Play app in the same category | – | |
| No third-party IP in name, icon, art, audio or content | – | |
| Concept registered in `studio/registry/concepts.csv` | – | |

## Scored dimensions

Scale: 0 = copy or reskin, 50% = clearly variant, full marks = clearly distinct.

| Dimension | Max | What "distinct" means | Score | Note |
|---|---|---|---|---|
| Core loop / main function | 25 | Does something none of our apps do. Does it meaningfully better or differently than top competitors | | |
| Content set | 20 | Original items, ≥ quota, not shared with any other app of ours | | |
| Visual identity (palette, typography, icon silhouette) | 15 | Palette hex set and icon shape differ from all our apps | | |
| Screen flow / UX | 15 | Not the same screen sequence as another app of ours with swapped assets | | |
| Name & store copy | 10 | Distinct name, and description not templated from another listing | | |
| Audio / feel | 5 | Own SFX set or none, not reused wholesale | | |
| Audience / positioning | 10 | Clear target user and reason to pick this app | | |
| **Total** | **100** | | | |

## Registry update
On PASS, set this app's row in `studio/registry/concepts.csv` to `shipped-ready` and record
its palette, icon hash and one-line differentiator.
