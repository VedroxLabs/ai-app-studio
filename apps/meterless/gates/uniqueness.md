---
gate: uniqueness
app: meterless
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-06
attempt: 2
---

# Uniqueness gate (final, pre-ship): Meterless (`meterless`)

## Verdict
**PASS** (attempt 2, 2026-12-06). Every hard check passes, all six pre-check binding conditions now hold, and the score is **85/100** (80 needed).

**Attempt 1 (2026-12-06): BLOCK.** The full description contained `(the "Spot meter" button)`. That broke B1, which allows "meter" wording only in the in-app UI string, never in store copy. The ruling stands: the quoted "Spot meter" label may **not** appear in store text. It may stay as the in-app button label and in screenshot 06.

**Attempt 2 re-check:** growth-publisher's working-tree diff to `store/listing.md` touches only three things: the sentence (now "you can ask for a spot reading: watch an optional video ad …"), the character count (3,352) and the B1 copy note. A regex over the title, short description, full description and release notes for meter, calculator and "exposure tool" now finds "meter" only inside the brand "Meterless". The icon, feature graphic and screenshots are unchanged (not in `git status`), so every other result from attempt 1 carries over.

**Scope:** attempt 1 covered HEAD 5e66b2f: concept.md, spec.md, ASSETS.md, gates/uniqueness-precheck.md, gates/qa.md (PASS, attempt 2), research/competitors.csv, app/lib (strings, palette, engine, manifest), the app/assets file list, store/listing.md, store/icon-512.png, store/feature-graphic.png and store/screenshots/06-spot-meter.png (viewed; the other screenshots were checked against the listing's description of them), every registry row, all other listings, the concept.md of apps without a listing, and every store icon. Attempt 2 adds the uncommitted store/listing.md diff in the working tree.

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| B1: Stays a game; no real-camera mode, metering, camera permission or real exposure output; store copy free of "calculator", "meter", "exposure tool" | **Holds (attempt 2)**. The main manifest has no permission entries and no CAMERA, there is no camera plugin, and the copy says "It gives no settings for a real camera". "calculator" and "exposure tool" do not occur. "meter" now appears only in the brand "Meterless". The quoted label `the "Spot meter" button` was removed. In the UI, `Strings.spotMeter` is allowed by the spec. Attempt 1 failed this condition |
| B2: Latitude scoring and contact-sheet reveal are core | **Holds**: `exposure.dart` films and latitudes, Perfect/Keeper/Miss grades, develop render. These lead the copy, feature graphic and screenshots 02/03 |
| B3: Procedural vector scenes; no photos, stock or landmarks | **Holds**: `scenes.json` has 26 archetypes and `scene_style.dart` draws them. The only bitmaps are the launcher icons (ASSETS.md). The feature graphic and screenshot 06 are generic drawn streets |
| B4: Fictional or generic films and cameras; no brand look-alikes or silhouettes | **Holds**: Slide 100, Colour Neg 400, B&W 400, Fast B&W 1600; Box camera, Field camera, folder, fast glass. A grep of lib, assets, the manifest and the copy for 20 common film and camera brand names finds no hits. The icon is a generic knurled dial with no body or engraving |
| B5: No pinhole run or reciprocity in v1 | **Holds**: grep of lib/assets for pinhole/reciprocity finds nothing |
| B6: Apart from float-rule; own palette and icon | **Holds**: grep finds no grid, deduction or nonogram mode. `MtPalette` uses #ECEAE6 / #151515 / #D7263D as registered. The icon is an aperture dial with a sun glyph and no "f/16" text |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**. Concept vs registry: highest 0.122 pinhole-bench, then 0.064 mix-ledger. Store copy (short + full, attempt 2 text) vs listings: 0.243 mix-ledger, 0.224 pinhole-bench, 0.173 float-rule, ≤ 0.130 the rest. Vs concept.md without a listing: ≤ 0.146 (boiler-shift). Vs registry rows: ≤ 0.107. All are below the 0.30 review line |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**. Concept: highest 0.247 ShutterTools, then 0.230 Lightmeter. Store copy (attempt 2) vs summary + keywords: highest 0.143 Lightmeter, then 0.111 CameraSim. Both are below 0.40 |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: `a4cecb3039c766cc` (matches the registry). Distances: 14 mix-ledger, 16 hook-across, 24 yarn-runway, 28 shaping-steps, 32 pinhole-bench (round-repeat 32 and float-rule 34 per ASSETS.md) |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**. Web searches found no app named "Meterless" and no "Exposure by Eye", only "meter" utility and light-meter developers. Name ratios: "Meterless" ≤ 0.48 (ShutterTools); full title ≤ 0.40 vs competitors and ≤ 0.43 vs our names (Needle Hour). Trademark clearance is the legal gate's job |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. The icon is our own SVG. Scenes and the feature graphic are the game's own renders. The three SFX are generated by our own script. There are no brand names |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `meterless`, status `approved`, with palette and icon hash |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 22 | Read the light, set the dials, develop a contact sheet graded against the film's latitude. None of our apps does this and no Android game found does. Loses 3: CameraSim and Exposure Equivalence (iOS) cover the same aperture/shutter cause-and-effect without scoring |
| Content set | 20 | 17 | 50 hand-tuned rolls, 26 scene archetypes, 19 field notes, 4 films and 4 cameras, all our own. Loses 3: the base EV/Sunny-16 table is public and shared in spirit with pinhole-bench's light rows |
| Visual identity (palette, typography, icon silhouette) | 15 | 11 | The dial-with-sun icon is new and the full-bleed contact-strip feature graphic is a new layout. Loses 4: the icon is only 14 from mix-ledger (threshold 12). The warm grey ground is ΔE 3.0 from host-folio and 4.6 from mix-ledger. Ink is ΔE 5.3 from boiler-shift's soot. Roboto is used, as in all our apps |
| Screen flow / UX | 15 | 13 | Home → rolls → film card → Shoot → contact sheet → reason sheet, plus field notes and daily/free play. No other app of ours has this. Loses 2: the menu and list chrome is the shared game starter |
| Name & store copy | 10 | 8 | The copy is original (≤ 0.243 vs our apps) and B1-clean after attempt 2. Loses 2: the brand itself contains "meter", and the copy shares niche vocabulary (sunny-16, aperture, shutter) with tool listings |
| Audio / feel | 5 | 5 | Own three-SFX set, muted adult tone |
| Audience / positioning | 10 | 9 | Adult film hobbyists who want to shoot by eye. There is a clear reason to pick it (practice, not a calculator). Loses 1: it is the third film app in this batch |
| **Total** | **100** | **85** | Attempt 1 scored 84 and was blocked on B1 |

## Evidence
- `python3 scripts/similarity_check.py apps/meterless/concept.md --registry studio/registry/concepts.csv --competitors apps/meterless/research/competitors.csv` printed Verdict: PASS (exit 0) on 2026-12-06.
- `python3 scripts/similarity_check.py --icons apps/meterless/store/icon-512.png --json` printed PASS with hash `a4cecb3039c766cc` and the nearest distances listed above.
- Store copy: `similarity_check.features`/`cosine`/`name_ratio` applied to the extracted short + full description, compared with every other listing, the concept.md of apps without a listing, every registry row and each competitors.csv summary + keywords. The results match the listing's own screening table (±0.002).
- "meter" in shipped copy: in attempt 1 a regex over the full description and release notes found one hit, `(the "Spot meter" button)`. In attempt 2 the same regex over the title, short description, full description and release notes finds only the brand "Meterless". `git diff apps/meterless/store/listing.md` shows only the sentence, the character count and the B1 note changed.
- Palette: CIELAB ΔE of each colour against every registry palette (values quoted above).
- Greps of app/lib, app/assets and the manifest for brand names, pinhole/reciprocity, grid/deduction and camera permission.
- Web searches on 2026-12-06 (no logins): `"Meterless" app Google Play` and `"Meterless" OR "Exposure by Eye" android game photography exposure`. Neither found an app with this name. Results were meter utilities (Qmeter, UMeter, Utility Meter Tracker) and many light-meter tools (Light Meter Ultra, Lghtmtr, myLightMeter Pro, Exposure IQ, Exposure Meter and Learning on iOS, Lux Meter on F-Droid). This confirms that "meter" wording sits in a crowded tool space.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#ECEAE6;#151515;#D7263D` (UI only: #B01E31 small red text, #1E1D1B rebate), already in the row
- icon_hash: `a4cecb3039c766cc`, already in the row
- differentiator: already in the row

I have not changed the registry. Following the pinhole-bench and mix-ledger precedent, the orchestrator sets the row to `shipped-ready` once all four gates PASS. Compliance and legal are still missing.

## Notes
- PASS applies to the listing text in the working tree. It must be committed as reviewed. Any later change to the title, descriptions, icon, screenshots, feature graphic or core screens requires this gate again. Re-adding "Spot meter" or any other "meter" wording to store text is an automatic BLOCK.
- Icon distance 14 to mix-ledger is the smallest margin in the film batch. Any icon edit means this gate must run again.
- Release spacing: never on the same day as mix-ledger or pinhole-bench.
- Not a uniqueness item: the listing says "Everyone / PEGI 3" is the expected rating while the target audience is 16+. That fits the pilot (rating is about content, not audience), so no action is needed here.
