# Spec: Hook Across (`hook-across`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-03 · Tier: simple (~1 day)
Concept: `concept.md` · Pre-check: `gates/uniqueness-precheck.md` (PASS)

## Goal
Convert a shared or pasted crochet pattern between US and UK terms offline. The app first detects the pattern's dialect and shows its evidence, refuses to guess when the evidence is missing, and shows every swap in a diff view.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Patterns (home) | Saved conversions | Cards (title, "UK → US" chip, date). Pinned "Paste pattern" bar. Glossary and Settings in the app bar. The empty state offers a "Try an example" pattern (original, bundled). | none in first session; banner afterwards |
| 2 | Detect | Intake and verdict | Text field (paste, or prefilled from Share). Verdict card with evidence chips ("Looks UK: htr ×6, miss ×3"). "Written in: US / UK" choice. Convert button. | **none** |
| 3 | Result (diff) | Converted text | Converted text with changed terms tinted mint **and** underlined. Ambiguous terms are left unchanged, tinted amber with a dotted underline. Tapping a term opens a sheet with the original term and the rule ("UK tr → US dc"). Summary line ("23 terms changed, 1 ambiguous"). "Changes" list sheet. Show-original toggle. Save, Copy, Share (text). | **none** (never over pattern text); interstitial allowed on leaving |
| 4 | Glossary | Side-by-side terms | About 60 rows (UK, US, short note in our own words) with a search field and filter chips (Stitches / Hooks / Yarn / Other). | banner |
| 5 | Settings | Studio tiles | Privacy policy, privacy options (UMP), licences, credits | none |

## Core loop
Share or paste the pattern → see the dialect verdict and evidence (or answer "US or UK?" when evidence is missing) → convert → check the tinted diff → save → reopen it from Patterns while crocheting.
**Out of scope (pre-check boundary):** no row tracker, counters, "mark row done", work mode or keep-screen-on. No OCR, no PDF import, no network.

## Rules (canonical)
- **Detection.** Count whole-word, case-insensitive hits on terms that only one system uses.
  - **US-only:** sc, single crochet, hdc, half double crochet, skip, yo, yarn over, gauge, bind off, stockinette.
  - **UK-only:** htr, half treble, miss, yrh, yarn round hook, tension, cast off, stocking stitch.
  - **Shared (never counted as evidence):** dc, tr, dtr, ch, ss, sl st, treble, double crochet. The concept listed tr and dtr as UK-only, but US patterns also use them (US treble and double treble), so they are shared.
- **Verdict:**
  - **US** or **UK** when only that side has hits.
  - **Mostly US/UK** when both sides have hits and one side has at least 3× the other. Conflicts are listed.
  - **Mixed** otherwise.
  - **Can't tell** when neither side has hits. The card says "Only shared terms found (dc ×12, ch ×8)".
  For Mixed and Can't tell, neither choice is preselected, and Convert stays disabled until the user picks US or UK. The app never guesses. If the user picks against a US or UK verdict, a confirm dialog appears first.
- **Conversion** is a single longest-match-first scan, so each source span converts at most once.
  - Numbers, punctuation, `* … *`, `[ … ] x3` and `( )` are left exactly as they are.
  - Case style is kept (tr→dc, Tr→Dc, TR→DC).
  - Decrease forms convert too (UK tr2tog → US dc2tog), as do post stitches (UK FPtr → US FPdc) and plural abbreviations (UK "3 trs" → US "3 dcs"; plurals also count as detection evidence, QA D1).
  - **Hook sizes:** to UK, "H-8"/"H/8" becomes "5 mm", and the paired forms "5 mm (H-8)" and "H-8 (5 mm)" both collapse to "5 mm". To US, a hook size "5 mm" becomes "5 mm (H-8)" unless a letter is already attached. A mm size counts as a hook size only in hook context: the word "hook"/"hooks" within 3 words in the same sentence ("5 mm hook", "Hook: 5 mm"), a line that holds only sizes ("5 mm" on its own), or a size listed next to one of those ("Hooks: 4 mm, 5 mm and 6 mm"; a list ends at a sentence end). A non-hook noun directly next to the size (safety eyes, eyes, buttons, beads, needles, knitting needles, noses, snaps, ribbon, elastic, wire, dowels, or an "Eyes:" label) always wins. Those mm sizes stay unchanged (QA D3/D8, coordinator rulings 2026-12-03). Bare letters only convert after "size " or before " hook". Old UK numbers ("size 8 hook", "no. 8 hook") become mm. A mm size with no US letter stays as it is.
  - **Yarn weights:** DK ↔ light worsted. Chunky ↔ bulky. Super chunky ↔ super bulky. US fingering → UK 4-ply. UK 4-ply → US is ambiguous. UK aran → "aran (worsted)". US worsted → UK is ambiguous.
  - **Other terms:** tension ↔ gauge, miss ↔ skip, yrh ↔ yo, cast off ↔ bind off, stocking ↔ stockinette (stitch). "Moss stitch" is deliberately left out: in crochet it names the same stitch in both dialects, so swapping it to the knitting term "seed stitch" would be wrong.
- The term table and glossary share one data file, `assets/terms.json` (id, uk[], us[], category, ambiguous flags, note). Content is original wording based on public facts.

## Content set
Type: tool + glossary · Count: ≥ 60 glossary rows, ≥ 15 hook sizes, plus 1 example pattern · Source: original (no pattern text from third parties) · Stored at: `assets/terms.json`, `assets/example_pattern.txt`

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Patterns (after first session) and Glossary only. Never on Detect or Result. | – |
| Interstitial | Leaving Result, only after the session's 2nd or later conversion | ≥ 90 s, never in the first session (studio_core `InterstitialPacer` + `SessionTracker`) |
| Rewarded | none | – |
All ads go through `studio_core` with test IDs. Banners keep a ≥ 32 dp gap plus a divider to the nearest tappable element at every scroll position, and the slot reserves the full 320 × 50 area. Use the yarn-runway `ContentBanner` pattern (`MediaQuery.removePadding` + `BannerSlot(inline: true)`).

## Data
Collected by our code: **none**. No new permissions. Share intake is an `ACTION_SEND` `text/plain` intent filter. Export goes through the share sheet as text, and Copy writes to the clipboard. Stored locally: saved patterns (original, converted, direction, evidence) and the glossary filter. Pattern bodies are files in the app's private storage; shared_preferences holds only the small index and the filter (QA D4). Pattern text never leaves the device except through the user's own Share action.

## Limits & performance
- **Input:** 1–50,000 characters. Longer input shows an inline error ("Max 50,000 characters, split the pattern") and is not truncated. Empty or whitespace-only input disables Convert.
- **Saved list:** at most 100 patterns. Title defaults to the first line, up to 60 characters, and can be edited. At the limit, Save prompts the user to delete one.
- **Speed:**
  - Detect + convert of 50,000 characters takes ≤ 150 ms median on the CI runner.
  - Inputs over 10,000 characters are processed off the UI isolate (`compute`).
  - Scaling is linear: 10× input costs ≤ 15× time.
  - Result renders lazily per paragraph, with its first frame ≤ 300 ms for a 50k pattern.
  - Cold start is under 3 s.

## Visual direction (for asset-art)
- **Mood:** calm, clear, "translator" feel.
- **Palette:** pale lilac #EEE8F4 background, deep plum #4A2545 primary, mint #6FC2A0 for changed terms, amber for ambiguous terms.
- **Icon:** a crochet hook drawn as a bridge arc between small "sc" and "dc" tags. No flags and no frogs.
- **Must differ from:** shaping-steps, yarn-runway, float-rule, round-repeat.

## Acceptance criteria
1. **Detection.** The bundled UK sample shows "Looks UK" with evidence "htr ×6, miss ×3". "ch 4, 12 dc in ring, ss to join" shows "Can't tell", lists "dc ×1, ch ×1, ss ×1", and keeps Convert disabled until US or UK is chosen. "sc 2, htr 2" shows "Mixed" with nothing preselected. "sc ×4, htr ×1" shows "Mostly US" with htr listed as a conflict.
2. **No double conversion.** UK→US "dtr, tr, dc, htr" becomes "tr, dc, sc, hdc", and US→UK "tr, dc, sc, hdc" becomes "dtr, tr, dc, htr". A round trip of every unambiguous Stitches/Other table entry returns the original text. "5 mm" (to US) and back (to UK) returns "5 mm".
3. **Structure is kept.** UK→US "*2 tr, miss 1* x3 [dc in next st] (6 sts)" becomes "*2 dc, skip 1* x3 [sc in next st] (6 sts)". Case is kept: "Tr" → "Dc".
4. **Non-stitch terms.** "H-8 hook" → "5 mm hook" (to UK). "5 mm" → "5 mm (H-8)" (to US). "size 8 hook" (old UK) → mm. "tension" ↔ "gauge". "DK" ↔ "light worsted". UK "4-ply" and US "worsted" stay unchanged and are flagged ambiguous. A lone "G" not next to "size"/"hook" is untouched.
5. **Diff view.** Every changed term is tinted and underlined, and the summary count equals the number of changes. Tapping a term shows its original and the rule. The Changes sheet lists every change in rows ≥ 48 dp.
6. **Share intake.** Sharing `text/plain` from another app opens Detect prefilled. The release manifest has no `uses-permission` added by the app; only SDK-merged permissions appear, as in yarn-runway.
7. **Persistence.** Saved patterns, with their diff and evidence, survive a restart. Delete works. The limits in "Limits & performance" are enforced, with inline errors.
8. **Ads.** No ad on any screen in the first session. No banner on Detect or Result. An interstitial is possible only when leaving Result after the session's 2nd or later conversion, ≥ 90 s apart. Banner spacing is ≥ 32 dp plus a divider at every 10 dp of scroll (sweep test).
9. **Layout.** At 1.3× text on a 320 × 640 dp screen, no screen overflows. Every tappable control except inline diff terms is ≥ 48 dp; those inline terms are mirrored in the Changes sheet. Edge-to-edge: lists and pinned bars end above the navigation bar, and the banner slot sees 0 dp system inset.
10. **Performance budgets** in "Limits & performance" are met by a perf test (`test/perf_test.dart`, median plus scaling).
11. **Unit tests.** ≥ 15 cases each for the detector, stitch conversion, hook sizes and yarn weights, plus 500 random round-trip strings built from unambiguous Stitches/Other terms, numbers and brackets.
12. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
