---
gate: uniqueness
app: hook-across
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-04
attempt: 1
---

# Uniqueness gate (final, pre-ship): Hook Across

## Verdict
**PASS**: every hard check passes, all pre-check conditions hold, and the score is **85/100** (80 needed). Hook Across shares no function with our other four apps, and its copy is at most 0.182 against their listings. Against the store and web converters, its lead features are detection with evidence, refusal to guess and the diff view, and the copy does not claim single-pass conversion as unique.

**Scope (at commit 754438a):**
- **hook-across:**
  - concept.md, research/competitors.csv, gates/uniqueness-precheck.md, gates/qa.md (header: attempt 3 PASS), ASSETS.md
  - app/lib file tree, app/lib/app/strings.dart, features/engine/detector.dart (`preselect`, `evidence`), features/detect/detect_screen.dart (`_canConvert`, confirm dialog), features/result/diff_text.dart, app/assets (terms.json, example_pattern.txt, icon/)
  - store/listing.md, store/icon-512.png, store/feature-graphic.png, store/screenshots (02 and 05 viewed)
- **Portfolio comparison:** the listings, icons and palettes of shaping-steps, yarn-runway, float-rule and round-repeat.
- **Not read:** gates/compliance.md (present, uncommitted, not reviewed) and gates/legal.md (not present).

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| Dialect detection with evidence | **Holds**: <br>• The detector counts whole-word hits on terms that only one system uses. <br>• `evidence` returns the winning side's hits, both sides for Mixed, and the shared terms for Can't tell. <br>• Listing: "Looks UK: htr ×6, miss ×3". Screenshot 01 shows the verdict card |
| Refusal to guess | **Holds**: <br>• `preselect` is null for Mixed and Can't tell. <br>• Convert is enabled only once a dialect is selected (`onPressed: _canConvert ? _convert : null`). <br>• Picking against a clear verdict opens a confirm dialog. <br>• Screenshot 05 shows "Can't tell — Only shared terms found (dc ×1, ch ×1, ss ×1)", no segment selected, Convert disabled, and "Hook Across will not guess" |
| Diff view | **Holds**: `diff_text.dart` tints and underlines changed terms, and tapping one shows the original and the rule. The screens also have the summary count, the Changes list and the Show original toggle. Ambiguous terms are amber with a dotted underline. Screenshot 02 shows "22 terms changed, 0 ambiguous" with tinted terms |
| No row tracker | **Holds**: the saved list only saves and reopens conversions. There is no counter, tracker, work mode, mark-done or wakelock code or wording. A grep of app/lib and the listing finds only `SingleChildScrollView` and the boundary note in the listing |
| Single-pass conversion not claimed as unique | **Holds**: "single", "one pass" and the scan method appear nowhere in the title, descriptions, release notes or feature graphic. There are no "only"/"first" market claims ("only one side uses" and "only where the text is about a hook" describe terms) and no comparative wording |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**. <br>• Concept vs registry: 0.073 round-repeat, 0.072 shaping-steps, 0.040 yarn-runway, 0.022 float-rule. <br>• Store copy (short + full description) vs each listing: 0.182 float-rule, 0.178 yarn-runway, 0.174 round-repeat, 0.169 shaping-steps. <br>• Short description: at most 0.056. <br>• All are below the 0.30 review line |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**. <br>• Concept: highest 0.327 (FiberTools UK to US Crochet Converter), then 0.312 (Crochet Translator, web). <br>• Store copy vs competitor summary + keywords: highest 0.253 (Crochet Translator), then 0.191 (FiberTools) and 0.165 (Crochets). <br>• All are below the 0.40 review line |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `b0e6c73838c76732`. Distances: 20 yarn-runway, 34 shaping-steps, 38 round-repeat, 42 float-rule. The nearest, yarn-runway (a charcoal yarn line and checkered flag on sky blue), looks nothing like this icon: a plum hook arching over "sc" and "dc" tags on lilac |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**. <br>• No app named "Hook Across" was found. Results were Hooked, Hooklings, HookPlan, row counters and beginner apps. <br>• Title ratio vs our titles: at most 0.31 (Shaping Steps). <br>• Vs competitors: at most 0.48 (FiberTools UK to US Crochet Converter, from the shared generic words "UK", "US" and "Crochet") and 0.46 (Hooked: Crochet & Knitting, from "Hook"). <br>• "Hooked" is a single generic craft word, and its app is a row-counter suite, so it is not confusable with the two-word "Hook Across" plus its subtitle. <br>• Trademark clearance belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. <br>• terms.json holds public term-mapping facts with our own notes. <br>• The example pattern "Lilac Ripple Coaster" is original. <br>• The icon lettering is drawn as SVG paths. <br>• There is no audio. <br>• The store copy names no competitors, platforms, publishers or pattern sites. <br>• The screenshots' arrow glyphs come from DejaVu Sans and are store graphics only (ASSETS.md) |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `hook-across` present (status `in-build`), already holding the palette and icon hash |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Paste or share text in. The app detects the dialect and shows its evidence, refuses to guess on shared-only or mixed text, converts, then shows a diff with tap-for-rule, a Changes list and amber ambiguous terms. None of our apps does this. It loses 4 points: <br>• US↔UK conversion itself is a commodity: FiberTools, Crochet Translator and CrochetConvert (web), and toggles inside Hooked, Crochets and Pattern Translator. <br>• Crochet Stego (iOS) does US/Japanese/Dutch term replacement. <br>• No competitor found detects the dialect with evidence or shows a diff |
| Content set | 20 | 17 | Original term table (detection lists, pairs, aliases, ambiguity notes), 60 glossary notes in our own wording, 21 hook sizes and an original example pattern. Nothing is shared with our other apps. It loses 3 points because the underlying mappings are public facts every converter and chart page carries |
| Visual identity (palette, typography, icon silhouette) | 15 | 13 | The palette is lilac #EEE8F4, plum #4A2545 and mint #6FC2A0 (UI amber #E0A33A). The nearest colour in our other apps is lilac vs shaping-steps' cream (ΔE 11.4); everything else is ΔE 14 or more, and amber vs yarn-runway's yellow is 18.4. The icon silhouette (hook-arch bridge with two tags) is unique, at pHash 20–42. It loses 2 points: <br>• The feature graphic repeats round-repeat's layout (dark ground, title and tagline left, icon on a light rounded tile right). The colours and content differ. <br>• Roboto, like all our apps |
| Screen flow / UX | 15 | 12 | Its own screens: Detect (text field, verdict card, US/UK segment, disabled Convert), Result (diff, Show original, Save/Copy/Share), Changes, Glossary (search and filters), plus share-sheet intake. It loses 3 points because the entry is the starter skeleton our utilities share (saved-items home list with settings) |
| Name & store copy | 10 | 9 | "Hook Across: US or UK Crochet?" puts the detection question in the title. The copy is original, leads with the three distinct features, and scores at most 0.182 against our listings. It loses 1 point because "US", "UK" and "Crochet" are the same search words the converter titles use |
| Audio / feel | 5 | 5 | No audio. The careful "shows its evidence / asks instead of guessing" tone runs through the verdict card, the confirm dialog and the amber notes |
| Audience / positioning | 10 | 8 | Crocheters following patterns from the other side of the Atlantic. The reason to pick it is clear: it checks before converting and shows every change, offline, with no subscription. It loses 2 points because it is our fifth app in the knitting/crochet niche |
| **Total** | **100** | **85** | |

## Evidence
- `python3 scripts/similarity_check.py apps/hook-across/concept.md --registry studio/registry/concepts.csv --competitors apps/hook-across/research/competitors.csv` printed `Verdict: PASS` (exit 0).
  - Own apps: 0.073, 0.072, 0.040 and 0.022.
  - Store: 0.327 FiberTools, 0.312 Crochet Translator, 0.232 CrochetConvert, 0.221 Hooked (name 0.43), 0.212 Crochets.
- `python3 scripts/similarity_check.py --icons apps/hook-across/store/icon-512.png --json` printed `PASS`, hash `b0e6c73838c76732`, distances 20, 34, 38 and 42.
- Store copy: I used `similarity_check.features`/`cosine` on the extracted short and full descriptions against all four of our other listings and each competitors.csv summary + keywords. Titles were compared with `name_ratio`. The figures match the listing's own screening table.
- Code checks: `detector.dart` (`preselect` is null for mixed/cantTell; `evidence`), `detect_screen.dart` (`_canConvert`, confirm dialog), `diff_text.dart`, and `strings.dart` ("Looks US/UK", "Mixed", "Can't tell", "Show original"). I also grepped app/lib and listing.md for single/one pass/tracker/counter/work mode/mark row/keep screen/wakelock/only/first claims.
- Palette: CIELAB ΔE of each colour against all four other palettes, as quoted above.
- Web searches on 2026-12-04 (no logins): `"Hook Across" crochet app` and `crochet US UK terms converter app android detect pattern dialect`. I opened Crochet Stego (iOS, US/Japanese/Dutch term replacement, no US/UK detection). No same-name app was found, and no app that detects the dialect with evidence.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#EEE8F4;#4A2545;#6FC2A0` (UI-only amber `#E0A33A` for ambiguous terms, not in the icon; already in the row as "lilac #EEE8F4 / plum #4A2545 / mint #6FC2A0")
- icon_hash: `b0e6c73838c76732` (pHash, store/icon-512.png; matches the registry row)
- differentiator: "Detects US/UK crochet dialect from one-side-only terms and shows the evidence; refuses to guess on shared-only or mixed text; diff view with tap-for-rule and amber ambiguous terms; hook sizes, yarn weights, tension; offline share-sheet intake; no row tracker"

I have not changed the registry status. The orchestrator must confirm that all four gates PASS before the row is set to `shipped-ready`.

## Notes
- Feature graphics: hook-across and round-repeat now share one layout (dark ground, text left, icon tile right). The next app should use a different composition.
- Keep the no-tracker boundary. Adding counters or work mode to "Your patterns" would move this app toward shaping-steps and requires this gate again.
- Keep the copy free of "only/first/single-pass" market claims. If the legal gate changes the "patterns you own" sentence, re-measure the copy.
- Release plan: never ship on the same day as the other craft apps.
- Re-run this gate if the title, icon, description or core screens change before upload.
