---
gate: uniqueness
app: pinhole-bench
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness gate (final, pre-ship): Needle Hour (`pinhole-bench`)

## Verdict
**PASS**: every hard check passes, all six pre-check binding conditions hold in the built app and in store/, and the score is **81/100** (80 needed). The margin is thin. Needle Hour starts with the hole: you design it or enter a measured one, get its f-number and coverage, and save it as a camera profile. Exposure and countdown are reached only from a profile. No Play or iOS competitor found runs that loop. The exposure half (meter transfer, reciprocity, timer) is shared with Pinhole Assist (iOS) and Lightmeter (Play), and the copy does not claim it as unique. Store copy is at most 0.195 against our apps and 0.265 against competitors.

**Scope (at commit abfe3e5):**
- **pinhole-bench:**
  - concept.md, research/competitors.csv (three iOS rows added by this gate, see Evidence), gates/uniqueness-precheck.md, gates/qa.md (exists; attempt 2 PASS per the listing header), handoffs/05
  - app/lib file tree; app/studio_app.dart (home), features/cameras/cameras_screen.dart (navigation), engine/exposure.dart (light rows), engine/content.dart, theme/nh_palette.dart; app/assets/formats.json; android AndroidManifest.xml (label, permissions); pubspec.yaml
  - store/listing.md, store/icon-512.png, store/feature-graphic.png, store/screenshots 01 and 05 viewed (the rest checked against the listing's description of them)
- **Portfolio comparison:** listings of shaping-steps, yarn-runway, float-rule, hook-across, round-repeat and mix-ledger; concept.md of meterless, ghar-register, story-chair and host-folio (no listings yet); every registry row; every store icon; every registry palette.
- **Not read:** gates/compliance.md and gates/legal.md (not present). The working tree has uncommitted meterless changes, which were not used.

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| B1: Renamed; "Pinhole" only as keyword, in descriptions or subtitle, never the first word of the title | **Holds**: title "Needle Hour: Pinhole Designer". The app label (`AndroidManifest.xml`), `AppConfig.appName` and the feature graphic say "Needle Hour". "Pinhole" appears only after the colon and in the descriptions. The registry row is already named Needle Hour. Slug and package `pinhole_bench` are internal and are not shown to users |
| B2: Designer is the entry point; exposure and countdown reached from a profile | **Holds**: `StudioApp` opens `CamerasScreen(openDesigner: cameras.isEmpty)`, which pushes `DesignerScreen` on the first frame. `ExposureScreen` is constructed in one place only: from a saved camera tile in `cameras_screen.dart`. It needs `required camera`. `CountdownScreen` is pushed only from `exposure_screen.dart`. Screenshots 01–04 are designer, coverage, measured hole and cameras. Exposure is shot 05 |
| B3: Copy does not claim meter transfer, reciprocity or timer as unique; lead with design, measured hole, coverage, solargraphy | **Holds**: the full description runs lead, then Design the hole, Measure the hole, Coverage, Solargraphy log. Only after those come "From a meter reading to a time" and "A countdown for each frame", described plainly. A grep for unique/only/first/best finds no claims. Release notes follow the same order |
| B4: No camera metering or camera permission; no built-in film reciprocity presets | **Holds**: the manifest permissions are POST_NOTIFICATIONS, RECEIVE_BOOT_COMPLETED and VIBRATE only. There is no camera plugin in pubspec. Films come only from the user (`AppStore.films`, saved by the editor). Assets are `formats.json` (generic sizes) and `drill_sizes.json`. A grep for common film and camera brand names in lib, assets and listing finds no hits. The copy says "No film data comes bundled" |
| B5: Apart from meterless: no score, guess, practice or game mode, no contact sheet, no "game"/"train" in copy; Sunny-16 list plain | **Holds**: grep of lib and the store copy for game/train/practice/score/guess/contact sheet finds hits only in the listing's internal notes. `lightRows` is six text rows behind "No meter? pick light" (screenshot 05). It has no images. The feature graphic is not the full-bleed strip kept for meterless |
| B6: Palette pale sky / graphite / sun yellow and the hole-casting-inverted-triangle icon as registered; no camera-body silhouette | **Holds**: `NhPalette` uses #E3EEF7 / #2E3440 / #F4C430, the same as the registry. The icon (viewed) is a graphite image plane with an inverted yellow image, a light cone and a plate with a ringed hole. pHash `b034ce9bcf61309e` matches the registry. There is no camera body in the icon, the feature graphic or the screenshots |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio (`similarity_check.py`) | < 0.45 | **PASS**. <br>• Concept vs registry: highest 0.128 meterless, then 0.054 mix-ledger. <br>• Store copy (short + full) vs each listing: highest 0.185 mix-ledger, then 0.151 hook-across, ≤ 0.129 the rest. <br>• Vs concept.md of apps without a listing: 0.195 meterless, ≤ 0.107 the rest. <br>• Vs other registry rows: ≤ 0.078. <br>• All are below the 0.30 review line |
| Text similarity vs store competitors (`similarity_check.py`) | < 0.60 | **PASS**. <br>• Concept (9 rows, including the new iOS rows): 0.444 Pinhole Exposure Meter and 0.412 Pinhole Camera Calculator (REVIEW band, unchanged from the pre-check and resolved there by manual review), then 0.385 Pinhole Assist, 0.358 Lightmeter, 0.347 PinholeMeter. <br>• Shipped store copy vs summary + keywords: highest 0.265 PinholeMeter, then 0.152 Pinhole Exposure Meter, 0.146 Pinhole Assist and PinholeCam. <br>• All copy scores are below the 0.40 review line |
| Icon perceptual hash distance vs our icons | ≥ 12 (64-bit pHash) | **PASS**: pHash `b034ce9bcf61309e`. Distances: 22 round-repeat, 30 hook-across, 32 meterless, 32 mix-ledger, 36 shaping-steps, 38 float-rule, 38 yarn-runway |
| Name not identical/confusingly similar to a Play app in the same category | – | **PASS**. <br>• Searches for `"Needle Hour" app` and a Play-targeted `"Needle Hour" OR "pinhole designer"` returned no app of that name. Results were Needle Music, sewing and needlepoint apps (other categories) and the known Pinhole apps. <br>• Name ratio "Needle Hour": ≤ 0.42 vs all nine competitors, ≤ 0.40 vs our names (Meterless). <br>• Full title: ≤ 0.47 vs competitors (Pinhole Exposure Meter), ≤ 0.31 vs our names. <br>• Clearing the trademark is the legal gate's job |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. The icon and feature graphic are our own SVG and Flutter renders. Formats are generic sizes. Rayleigh and Petzval are names of optical constants, not brands. There are no film, camera or manufacturer names and no audio |
| Concept registered in `studio/registry/concepts.csv` | – | **PASS**: row `pinhole-bench` is present (name Needle Hour, status `approved`) with its palette and icon hash |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Design or measure the hole, check coverage and vignetting, save as a camera, then convert a meter reading to that camera's time with your own reciprocity data and run frame countdowns. A solargraphy log sits on the side. None of our apps does this. Meterless is a game with no real-camera output. Loses 4: the exposure half (meter EV in, custom reciprocity, timer) is a smaller version of Pinhole Assist (iOS, $2.99), which can also "calculate" an aperture. Lightmeter (Play) has pinhole profiles behind Pro |
| Content set | 20 | 15 | Our own format table, drill sizes, six light rows, the formula sheet and our own copy. Nothing is shared with our other apps. Loses 5: there is little bundled content by design (B4), and the optics formulas and the Sunny-16 rule are public knowledge |
| Visual identity (palette, typography, icon silhouette) | 15 | 12 | The hole-casting-inverted-image silhouette is new; pHash distance is 22–38. Graphite is ΔE ≥ 14.5 and sun yellow ΔE ≥ 14.7 from every other registry colour. The centred motif plus wordmark feature graphic is a new layout in the portfolio. Loses 3: the pale sky ground is ΔE 3.5 from mix-ledger's pale steel and 6.2 from hook-across, and the app uses Roboto like all our apps |
| Screen flow / UX | 15 | 12 | Own sequence: first-run Designer (Design / Measured hole toggle), then Cameras, then Exposure from a profile, then a multi-frame Countdown, plus Films (curve editor with log-log preview) and Solargraphy cards. Loses 3: the card-list home, form screens and result card are the shared utility skeleton (as in mix-ledger) |
| Name & store copy | 10 | 8 | "Needle Hour" is distinct and the copy is original, ≤ 0.195 against our apps. Loses 2: the subtitle "Pinhole Designer" sits in a crowded "Pinhole ___" field (allowed by B1), and the copy shares much niche vocabulary with competitor listings |
| Audio / feel | 5 | 5 | No audio, only haptic cues. A plain, explanatory tone ("About the formulas", "bracket important frames") |
| Audience / positioning | 10 | 8 | Adult pinhole builders and solargraphers. The clear reason to pick it is that it designs the camera, not only the exposure, works offline and needs no camera permission. Loses 2: the niche is small, and it is the third film-photography app in this batch, so releases must be spaced |
| **Total** | **100** | **81** | |

## Evidence
- `research/competitors.csv`: this gate added three rows, using summaries taken from the App Store pages (fetched 2026-12-05):
  - **Pinhole Assist** (iOS, id466757473, $2.99): meters with the phone camera or takes an external EV or time reading, 300+ camera presets, 60+ reciprocity curves plus custom curves, filters, combos, a timer with a log.
  - **PinholeMeter** (iOS, id501893760, free): f-number + ISO, spot-meters with the phone camera, a countdown that stops if you leave the screen.
  - **PinholeCam** (iOS, id613960269, $0.99): a long-exposure simulation camera, not a calculator.
  - None of the three designs a hole, has a measured-hole mode, gives a coverage or vignetting warning or keeps a solargraphy log.
- `python3 scripts/similarity_check.py apps/pinhole-bench/concept.md --registry studio/registry/concepts.csv --competitors apps/pinhole-bench/research/competitors.csv` printed `Verdict: REVIEW` (exit 1). The reasons are the same two Play rows as in the pre-check. Own apps: highest 0.128. The script's name ratios use the concept's old working name "Pinhole Bench" (0.51–0.53). The shipped title was checked separately (table above).
- `python3 scripts/similarity_check.py --icons apps/pinhole-bench/store/icon-512.png --json` printed `PASS`, hash `b034ce9bcf61309e`. The full distance list comes from `imagehash.phash` against all seven other store icons.
- Store copy: `similarity_check.features`/`cosine` on the extracted short + full description, compared with six listings, four concept.md files, every registry row and each competitors.csv summary + keywords. Titles were compared with `name_ratio`. The figures agree with the listing's own screening table (±0.01). That table's iOS scores used scratch rows; the CSV rows now give PinholeMeter 0.265 rather than the ≤ 0.131 it estimated. That is still below 0.40.
- Palette: CIELAB ΔE of each colour against every registry palette, as quoted.
- Code and copy greps: camera permission and plugins, game/train/practice/score/guess/contact sheet, unique/only/first/best, and common film and camera brand names, across app/lib, app/assets, the manifest and store/listing.md.
- Web searches on 2026-12-05 (no logins): `"Needle Hour" app`, the Play-targeted name search, and searches for the PinholeMeter, PinholeCam and Pinhole Assist store pages.

## Registry data (to record when the row moves to `shipped-ready`)
- palette: `#E3EEF7;#2E3440;#F4C430` (UI only: surface #F6FAFD, onPrimary #FFFFFF). This is already in the row as "pale sky #E3EEF7 / graphite #2E3440 / sun yellow #F4C430".
- icon_hash: `b034ce9bcf61309e` (pHash of store/icon-512.png; matches the registry row)
- differentiator: "Designer-first: optimal or measured hole → f-number, angle, falloff and coverage/cut-off warnings → saved camera profile → meter transfer with the user's own reciprocity data → multi-frame countdown; solargraphy can log; no camera permission, no film presets, offline"

I have not changed the registry. The orchestrator must confirm all four gates PASS before the row is set to `shipped-ready`.

## Notes
- 81/100 leaves little margin. Any of these changes requires this gate again, and some would likely BLOCK it:
  - film reciprocity presets or a camera catalogue (B4; this would close the gap to Pinhole Assist)
  - camera metering
  - making the Designer optional on first run (B2)
  - moving meter, reciprocity or timer to the front of the copy (B3)
  - any change to the title, icon, description or core screens before upload
- Release spacing: never on the same day as mix-ledger (Soup Count) or meterless.
- Palette proximity: the film apps share pale grounds (ΔE 3.5 to mix-ledger). Do not add a fourth pale-blue or grey ground film app.
- The listing's screening table still lists the iOS rows as "scratch rows, not in the CSV". growth-publisher should update that line and PinholeMeter's figure (0.265) when it next edits the listing. This is not blocking.
- concept.md still uses the working name "Pinhole Bench". This is harmless, since it is internal.
