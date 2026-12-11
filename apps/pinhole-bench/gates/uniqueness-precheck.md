---
gate: uniqueness-precheck
app: pinhole-bench
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Pinhole Bench (working name; rename required)

## Verdict
**PASS with binding conditions, including a required rename.** The script returned REVIEW (store text 0.444 and 0.412). That is in the manual-review band and below the 0.60 BLOCK line. Manual review finds a real differentiator: the design → measured hole → coverage step feeds the exposure, and no Android app has that. The text score comes from shared niche vocabulary (pinhole, f-number, reciprocity, timer), not a copied loop. The name is the weak point. "Pinhole ___" is used by at least six apps across both stores. It is under the 0.85 name BLOCK, but the closest is 0.70 vs PinholeCam (iOS) and 0.58 vs Pinhole Calculator (Play). That would not stand out and risks the "confusingly similar" check at the final gate. The concept is approved, but it must ship under a new name.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.128 vs meterless; mix-ledger 0.053; shaping-steps 0.031; round-repeat 0.028; hook-across 0.014)
- [ ] vs store competitors < 0.40: **REVIEW** (0.444 vs Pinhole Exposure Meter; 0.412 vs Pinhole Camera Calculator; Lightmeter 0.358; Pinhole Calculator 0.335; Exposure Calculator 0.209). All are < 0.60, so it is not a BLOCK. Resolved by manual review below.
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.58 vs Pinhole Calculator; 0.70 vs PinholeCam on iOS, not in the CSV). Below the hard line, but the name is not distinct. See binding condition 1.
- [x] Manual review vs Play competitors:
  - Pinhole Exposure Meter meters with the phone camera, has three presets and no design step.
  - Pinhole Camera Calculator and Pinhole Calculator only compute the hole diameter and f-number, and carry nothing on to exposure or timing. Their listings could not be fetched, so their CSV summaries are thin, which lowers confidence in the 0.412 and 0.335 scores. At most they match the designer step alone.
  - Lightmeter has pinhole profiles and reciprocity behind Pro, and meters with the camera.
  - Exposure Assistant and Exposure Calculator are general reciprocity and long-exposure tools with no pinhole geometry.
  - None runs design → measured hole → coverage warning → meter transfer → custom reciprocity → countdown.
- [x] Manual review vs off-Android (policy is "ours or anyone's"): **Pinhole Assist** (iOS, $2.99) was not in the competitor CSV. It is the closest functional match found: EV or time input from any meter, custom reciprocity curves, saved "combos" and an exposure timer with a log. Re-running the check with it added gives 0.404 (REVIEW band). Pinhole Assist picks cameras from a 170+ catalogue. It has no hole-size design, no measured-hole mode, no format coverage or vignetting warning and no solargraphy log. So the difference rests on the **design/build half** of the loop. The meter-transfer, reciprocity and timer half is shared with Pinhole Assist and is not unique. This is a differentiated product, not a reskin, provided condition 2 holds.
- [x] Manual review vs own apps and batch siblings: meterless shares the public EV table (0.128), but it is a scored game with no real-camera output. Mix-ledger has no exposure maths. The craft apps have no overlap.

## Evidence
- `python3 scripts/similarity_check.py apps/pinhole-bench/concept.md --registry studio/registry/concepts.csv --competitors apps/pinhole-bench/research/competitors.csv` → Verdict: REVIEW, exit 1 (2026-12-05). Reasons: text 0.444 vs Pinhole Exposure Meter; 0.412 vs Pinhole Camera Calculator.
- Same check with a scratch copy of the CSV plus a Pinhole Assist row (summary taken from its App Store page) → REVIEW. Pinhole Assist 0.404; the others unchanged.
- Same check with the name swapped to "Needle Hour" in a scratch copy → REVIEW, top 0.432. This confirms the text score comes from the concept's vocabulary, not the name. The rename fixes name distinctness, not the text score.
- Web search for `"Pinhole Bench" app` and `site:play.google.com pinhole camera app` (2026-12-05): no app named "Pinhole Bench". There is a crowded "Pinhole" naming field: Pinhole Assist, PinholeMeter, PinholeCam, Silverlog Pinhole (iOS), and Pinhole Exposure Meter, Pinhole Camera Calculator, Pinhole Calculator (Play).
- Web search for rename candidates `"Shim & Second"`, `"Needle Hour"`, `"Needle & Negative"`, `"Brass Shim"` app (2026-12-05): no apps found. Name ratios against own and competitor names: Needle Hour 0.42, Needle & Negative 0.41, Shim & Second 0.46 (vs Shaping Steps).

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **Rename before the listing; required.** "Pinhole" may appear only as a keyword, in the short/full description and in the store subtitle, never as the first word of the title. Proposed names, in order of preference:
     - **Needle Hour**: needle-made hole, exposures measured in minutes or hours. Ratio 0.42.
     - **Needle & Negative**. Ratio 0.41.
     - **Shim & Second**: brass shim is the usual hole material. Ratio 0.46. Its "Sh… S…" shape is close to shaping-steps, so it is the third choice.
     product-spec picks one, updates the registry `name` column (the slug may stay `pinhole-bench`) and re-runs `similarity_check.py`. Avoid "-less", "Meter" and "Obscura" names (meterless sibling; crowded metering apps; existing Obscura camera apps).
  2. **The designer is the entry point of the core loop.** First run opens the camera designer or measured-hole flow and creates a profile. Exposure and countdown are reached from a profile. Spec must not make the designer optional or bury it behind the exposure screen. Without it the app is a Pinhole Assist / Pinhole Exposure Meter equivalent and the final gate will BLOCK.
  3. **Store copy must not claim meter transfer, custom reciprocity or the timer as unique.** Pinhole Assist, Lightmeter and Exposure Calculator have them. Lead with hole design, measured-hole f-number, format coverage/vignetting and the solargraphy log.
  4. **No camera-based metering** (it would also need a camera permission) and no built-in film reciprocity presets. Users enter datasheet values.
  5. **Keep it apart from meterless.** No scoring, guessing, practice or game mode, no contact-sheet view, and "game"/"train" do not appear in store copy. The Sunny-16 condition picker stays a plain fallback list, not illustrated scenes.
  6. Palette (pale sky / graphite / sun yellow) and the hole-casting-inverted-triangle icon stay as registered. No camera-body silhouette (crowded across the "Pinhole" apps).
- Ask of market-analyst (non-blocking): add Pinhole Assist (iOS), PinholeMeter (iOS) and PinholeCam (iOS) to research/competitors.csv so the final gate measures against them. The final gate will re-run the check with them included.
- The final gate must be run independently, with the icon hash compared once art exists.
