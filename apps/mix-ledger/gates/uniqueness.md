---
gate: uniqueness
app: mix-ledger
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness gate (final, pre-ship): Mix Ledger

## Verdict
**PASS**: every hard check passes, all five pre-check binding conditions hold in the built app and in store/, and the score is **84/100** (80 needed). Mix Ledger tracks the life of a reused bath (format-equivalent roll count, user-set reuse rule, clip-test exhaustion). Every Android competitor is a development timer or a time/formula database. Store copy is at most 0.166 against our listings and 0.206 against competitors. The single clip-test stopwatch mention is acceptable (see B1).

**Scope (at commit c4c4eaa):**
- **mix-ledger:**
  - concept.md, research/competitors.csv, gates/uniqueness-precheck.md, gates/qa.md (header: attempt 1 PASS)
  - app/lib file tree; theme/ml_palette.dart, app/theme.dart, app/studio_app.dart (home), features/clip_test/clip_stopwatch.dart and clip_test_screen.dart, features/detail/batch_detail_screen.dart, features/engine/rules.dart; app/assets/formats.json
  - store/listing.md, store/icon-512.png, store/feature-graphic.png, store/screenshots (01 and 04 viewed; the rest checked against the listing's description of them)
- **Portfolio comparison:** the listings of shaping-steps, yarn-runway, float-rule, hook-across and round-repeat; concept.md of meterless, pinhole-bench, ghar-register, story-chair and host-folio (no listings yet); every store icon; every registry palette.
- **Not read:** gates/compliance.md and gates/legal.md (not present). The working tree has uncommitted meterless/pinhole-bench app changes; they were not used except for the committed meterless and pinhole-bench store icons (commit acea649).

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| B1: No development timer, no time database; only the clip-test stopwatch | **Holds**: <br>• `ClipStopwatch` is the only running clock (count-up, "never counts down"); the only `Timer` in app/lib is its tick in `clip_test_screen.dart`. <br>• No agitation, step, process or countdown code; grep for timer/agitat/database/countdown in app/lib finds only the stopwatch tick and the clip-test button's `Icons.timer_outlined`. <br>• "Next run: 6:38" is a computed time from the user's base time and rule, not a running timer. <br>• **Stopwatch mention in the listing: acceptable.** It appears once, inside the "Clip tests for fixer and blix" section, and says what it measures ("how long a film clip takes to clear"). B1 names exactly this as the allowed timing element. "Timer", "agitation", "process" and "database" do not appear in the title, descriptions, release notes, screenshots or feature graphic. The stopwatch is not in the title, short description or release notes and is not presented as a feature in its own right |
| B2: Batch card and reuse rule are home and core loop; calculator secondary | **Holds**: home is `BatchesScreen` (batch cards with rolls, status, Next time). The listing leads with the card, the rule and roll counting; the calculator is one bullet under "Also included" with no comparative wording. Feature graphic shows three batch cards; screenshot 01 is Batches, the calculator is shot 07 |
| B3: No brand-named kit presets or bundled rule numbers | **Holds**: `rules.dart` "nothing is preset"; formats.json holds only generic format equivalents (135-36, 135-24, 120, 4×5, 8×10). No brand, kit, film or process names in app/lib, assets or store copy (grep for common developer/film brands and C-41/E-6: no hits). Copy says "ships no presets and no rule numbers" |
| B4: No exposure, metering, reciprocity or pinhole features | **Holds**: grep of app/lib, assets and listing for exposure/meter/reciprocity/pinhole finds none outside internal screening notes |
| B5: Palette and graduate-with-tally icon as registered; no safelight red | **Holds**: palette #E6ECEF / #1D4E5F / #F2A93B in `ml_palette.dart` matches the registry. Icon is the graduate with tally marks and amber fill, pHash `e68e9b3189c66699` = registry. Dump uses muted red-brown #8C4A3E; no saturated red anywhere (code comments and screenshots confirm) |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**. <br>• Concept vs registry: highest 0.090 meterless, then 0.047 hook-across, 0.045 host-folio. <br>• Store copy (short + full) vs each listing: 0.166 hook-across, 0.164 float-rule, 0.150 round-repeat, 0.142 shaping-steps, 0.115 yarn-runway. <br>• Vs concept.md of apps without a listing: 0.154 meterless, 0.148 ghar-register, 0.126 host-folio, 0.095 story-chair, 0.087 pinhole-bench. <br>• All below the 0.30 review line |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**. <br>• Concept: highest 0.282 Chem Log (web/iOS), 0.224 Massive Dev Chart Timer. <br>• Store copy vs summary + keywords: highest 0.206 Chem Log, then 0.084 MDC. <br>• All below the 0.40 review line |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `e68e9b3189c66699`. Distances: 14 meterless, 24 hook-across, 28 shaping-steps, 32 pinhole-bench, 34 yarn-runway, 36 round-repeat, 38 float-rule. The nearest, meterless (black toothed dial, sun mark, red pointer on warm grey), shares only the pale ground and centred motif; the silhouettes (tapered graduate vs round gear dial) are unrelated |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**. <br>• No app named "Mix Ledger" found; search results were the Ledger crypto wallet (Finance, not Photography) and Mixin. <br>• Darkroom app search returned Analog.Lab, Latent, Darkroom Toolkit, Chem Log, NegLab, DarkroomFlow, Silver Lab and others; none close. <br>• Title "Mix Ledger: Darkroom Bath Log" vs competitors: highest 0.50 (Dev it – darkroom timer, shared word "darkroom") and 0.49 (Darkroom Toolkit). "Mix Ledger" alone: at most 0.36. Vs our registry names: at most 0.32 (Meterless). <br>• Avoids "Chem Log". Trademark clearance of "Ledger" belongs to the legal gate |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. Icon and feature graphic are our own SVG/Flutter renders; formats are generic names; no brand, kit or process names; no audio. Uniqueness does not clear the "Ledger" mark (legal-screen) |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `mix-ledger` present (status `approved`) with palette and icon hash |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 22 | Mix a bath, log runs by format as roll equivalents, get the next time from the user's own rule shape, clip-test the fixer against its fresh value, retire at Dump. None of our apps does this. Loses 3: Chem Log (web/iOS, membership) links rolls to a chemical and extends C-41 time per roll, and ColorDev Timer (iOS) tracks chemical usage; Mix Ledger is broader (any bath, rule shapes, formats, clip tests) and Android-native, but the idea of per-batch roll counting is not new |
| Content set | 20 | 16 | Content is small by nature: format-equivalent table, four rule shapes, status rules, our own copy. Nothing shared with other apps. Loses 4: little original content beyond the engine; format equivalents and the 2× clearing-time rule are common darkroom knowledge |
| Visual identity (palette, typography, icon silhouette) | 15 | 12 | Icon silhouette (graduate with tally marks) unique, pHash 14–38. Deep teal is ΔE ≥ 15.8 from every registry colour. Feature graphic layout (fanned app cards left, text right, no icon tile) is new in the portfolio. Loses 3: pale steel ground is ΔE 3.5 from pinhole-bench's pale sky and 4.6 from meterless' warm grey (all three film apps use a pale cool/neutral ground); amber is ΔE 8.9 from ghar-register's turmeric (ghar-register's own precheck requires it to move); Roboto, like all our apps |
| Screen flow / UX | 15 | 12 | Own screens: Batches (Active/Dumped), Batch detail with rule explanation and run log, Log-a-run sheet with format steppers, Clip test with stopwatch and history, rule editor, calculator, format settings. Loses 3: list-of-cards home with pinned add button and overflow settings is the shared utility skeleton |
| Name & store copy | 10 | 9 | Distinct name; copy original, ≤ 0.166 vs our listings, no market claims, no templated sections. Loses 1: "Darkroom" in the subtitle is the same search word competitor titles use |
| Audio / feel | 5 | 5 | No audio. Calm record-keeping tone; explains its arithmetic ("+2 % per roll after roll 8, linear") |
| Audience / positioning | 10 | 8 | Home film developers who reuse chemistry. Clear reason to pick it: batch life instead of another timer, offline, no account. Loses 2: third film-photography app in one batch (with pinhole-bench and meterless), so release spacing matters |
| **Total** | **100** | **84** | |

## Evidence
- `python3 scripts/similarity_check.py apps/mix-ledger/concept.md --registry studio/registry/concepts.csv --competitors apps/mix-ledger/research/competitors.csv` printed `Verdict: PASS` (exit 0). Own: 0.090 meterless, 0.047 hook-across, 0.045 host-folio, 0.042 float-rule, 0.042 ghar-register. Store: 0.282 Chem Log, 0.224 MDC, 0.206 ColorDev Timer, 0.180 Dev it, 0.143 Film Developer Pro.
- `python3 scripts/similarity_check.py --icons apps/mix-ledger/store/icon-512.png --json` printed `PASS`, hash `e68e9b3189c66699`; full distance list from `imagehash.phash` against all seven other store icons as quoted.
- Store copy: `similarity_check.features`/`cosine` on the extracted short + full description against all five other listings, five concept.md files and each competitors.csv summary + keywords; titles with `name_ratio`. Figures agree with the listing's own screening table (±0.005).
- Palette: CIELAB ΔE of each colour against every registry palette, as quoted.
- Code/copy greps: timer, agitat, database, preset, countdown, exposure, meter, reciprocity, pinhole, safelight, common film/developer brand names and C-41/E-6, across app/lib, app/assets and store/listing.md.
- Web searches on 2026-12-05 (no logins): `"Mix Ledger" app android` and a Play-targeted search for darkroom chemistry log / reuse / clip-test apps. No same-name app; no Android app that tracks per-batch rolls with user rules and clip-test exhaustion.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#E6ECEF;#1D4E5F;#F2A93B` (UI-only: surface #F7F9FA, ink #1B2328, Dump red-brown #8C4A3E; already in the row as "pale steel #E6ECEF / deep teal #1D4E5F / amber #F2A93B")
- icon_hash: `e68e9b3189c66699` (pHash, store/icon-512.png; matches the registry row)
- differentiator: "Batch life, not a timer: card per bath with format-equivalent roll count, next time from a user-set reuse rule shape, fixer/blix clip-test exhaustion vs fresh, status to Dump; secondary mix calculator; no presets, no database, no account, offline"

I have not changed the registry. The orchestrator must confirm all four gates PASS before the row is set to `shipped-ready`.

## Notes
- Keep the stopwatch as a clip-test measuring tool only. Any countdown, step or agitation timer, or a time list, breaks B1 and requires this gate again.
- Do not add brand presets or bundled rule numbers (B3), including in a later "kit library" feature.
- Palette proximity: the three film apps share pale grounds. When ghar-register reaches art, it must move its turmeric accent (its own precheck condition; ΔE 8.9 to our amber today).
- Release spacing: never on the same day as pinhole-bench or meterless.
- Re-run this gate if the title, icon, description or core screens change before upload (including a rename from the legal "Ledger" check).

## Rename (2026-12-05)
- **New name:** Soup Count. **Store title:** "Soup Count: Film Bath Life" (26 chars). Slug stays `mix-ledger`. Reason: legal gate found live class 9 LEDGER marks with an enforcing owner; the Orchestrator chose a rename without "Ledger".
- **Meaning:** "soup" is common darkroom slang for developing chemistry ("souping" film); "count" matches the core loop (rolls counted per batch) and the graduate-with-tally icon.
- **Candidates considered:**
  - Soup Count (picked).
  - Spent Bath: name_ratio fine, but "bath" alone reads as bathroom; web results were bath-product marks.
  - Bath Tally: max 0.435 vs our names; "Tally" is a crowded counter-app word (Tally, Baby Tally, Tally Counter) and the TALLY software mark; rejected.
  - Fixer Life: many live FIXER marks (several in software); rejected.
  - Batch Life, Second Pour, Pour Count, Bathwise, Rolls Per Bath: name_ratio >= 0.50 against at least one registry name or competitor; rejected.
- **name_ratio (`scripts/similarity_check.name_ratio`) for "Soup Count":** highest 0.381 against our registry names (Story Chair; also checked Needle Hour, Baithak Voice, Aangan Voice). Against all competitors.csv names in the repo, the highest is 0.417 (CrochetConvert). Against mix-ledger competitors it is below that.
- **Title "Soup Count: Film Bath Life":** highest 0.359 against our names (Baithak Voice) and 0.436 against any competitor (Latent: Film Developing Timer). All below 0.50.
- **Avoid list:** no Ledger, Log, Chem Log, Dev, Darkroom-first, brand names, or words from our other app names (Steps, Runway, Rule, Hook, Repeat, Needle, Hour, Meterless, Ghar, Register, Story, Chair, Host, Folio).
- **Web and store search (2026-12-05, no logins):** `"Soup Count" app` returned only soup recipe and nutrition apps. `"Soup Count" trademark OR play.google.com OR film developing` returned no app or mark with this name (nearest was SOUPFACE, which is unrelated). No darkroom or photography app uses "Soup" in its title. A food-app reader might misread the name. The title subtitle "Film Bath Life" removes that ambiguity, and it is a different category (Photography vs Food & Drink), so there is no confusing similarity.
- **Legal:** clearing the word mark for SOUP COUNT belongs to legal-screen, which must re-run its name check. I found no conflicting mark.
- **Effect on score:** the "Name & store copy" row stays 9/10. "Darkroom" is no longer in the title, but the name is slangy; net unchanged. Total stays **84/100**.
- **Verdict:** **PASS stands** for the name. This holds only if store/listing.md, the app label and any in-app/feature-graphic text are updated to "Soup Count" / "Soup Count: Film Bath Life" with no other copy changes. The growth-publisher must re-run the copy similarity, and this gate must re-check the title row before upload. Icon, palette, screens and core loop are unchanged.
