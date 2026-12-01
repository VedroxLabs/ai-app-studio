# Spec: {{App Name}} (`{{slug}}`)

Author: product-spec · Builder: flutter-builder | game-builder · Date: {{YYYY-MM-DD}}
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS)

## Goal
{{One sentence: the job this app does for the user.}}

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Home | | | none on first session |
| 2 | | | | banner |
| 3 | Settings | privacy policy link, privacy options, licences, credits | | none |

## Core loop
{{What the user does repeatedly. For games: input → feedback → reward → progression.}}

## Content set
Type: {{quiz items / levels / wallpapers / tools}} · Count: {{n}} (min quota: {{q}}) ·
Source: original | CC0 | generated · Stored at: `assets/...`

## Games only
- Difficulty curve: {{levels 1–10 tutorial, 11–30 …}}
- Reward economy: {{coins/stars, what rewarded ads give}}
- First 60 seconds: {{exact sequence}}

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | {{screens}} | – |
| Interstitial | {{natural break}} | ≥ 90 s, never first session's first screen |
| Rewarded (optional) | {{opt-in button}} | user-initiated |

## Data
Collected by our code: **none** (default) | {{list → needs compliance pre-approval}}
Stored locally: {{settings, scores}}

## Visual direction (for asset-art)
Mood: {{…}} · Palette idea: {{…}} · Must differ from: {{registry apps in same category}}

## Acceptance criteria
1. {{Testable statement}}
2. {{…}}
3. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
