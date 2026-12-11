---
gate: uniqueness-precheck
app: meterless
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Meterless

## Verdict
**PASS**: below every screening threshold. Exposure judgement as a scored core loop has real differentiators: latitude-based scoring per film, a contact-sheet reveal with tone curve, camera-constraint runs and a seeded daily roll. No Android game does this. The only Android camera game (Pro Camera Simulator Game) trains framing, focus and depth of field, not reading light. The exposure apps are calculators or meters with no practice loop.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.117 vs pinhole-bench; mix-ledger 0.063; hook-across 0.040; float-rule 0.037; round-repeat 0.010)
- [x] vs store competitors < 0.40 (highest 0.247 vs ShutterTools; Lightmeter 0.230; CameraSim (iOS) 0.217; Pro Camera Simulator Game 0.196; Exposure Equivalence (iOS) 0.180)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.48 vs ShutterTools; own highest 0.42 vs Mix Ledger / Float Rule)
- [x] Manual review vs store:
  - Pro Camera Simulator Game has 30 fixed framing/DoF levels and no light reading.
  - CameraSim and Exposure Equivalence (iOS) are sandboxes or learning tools with no scoring, progression or latitude model.
  - ShutterTools, Exposure Calculator and the Sunny16 calculators give starting values with no feedback loop.
  - Lightmeter meters for the user.
  - The zonelightmeter "Sunny 16 trainer mode" is a documented feature of a meter project, not a game, and no Play listing was found.
  - None has the read → dial → develop → contact-sheet loop.
- [x] Manual review vs own apps and batch siblings: pinhole-bench shares the public EV table (0.128). Meterless is a scored game with fictional scenes and films and gives no exposure for real cameras. Pinhole-bench is a real-camera tool. Mix-ledger has no overlap. float-rule is our other game, a logic puzzle with deduction on a stitch grid. They share no mechanic (no grid, no deduction) and are in different categories (Casual vs Puzzle).

## Evidence
- `python3 scripts/similarity_check.py apps/meterless/concept.md --registry studio/registry/concepts.csv --competitors apps/meterless/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-05)
- Web search for `"Meterless" app android game OR photography` and `site:play.google.com "Meterless" OR "Mix Ledger"` (2026-12-05): no app with this name found. "Meterless" is a common hobby term ("shooting meterless"), so it is descriptive and has weak trademark distinctiveness. Full store/trademark name check happens at the final uniqueness and legal gates.
- Web search for `sunny 16 exposure guessing game android app practice` (2026-12-05): only calculators (Sunny16 exposure calculator, Exposure Equivalence on iOS, the Analog.Cafe Sunny 16 web calculator) and the zonelightmeter trainer-mode doc. No exposure-judging game found.

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **It stays a game.** There is no "real camera" mode, no live metering, no camera permission and no exposure output for real shooting. Store copy avoids "calculator", "meter" and "exposure tool" wording, as the concept already commits. This keeps it apart from pinhole-bench and every exposure tool.
  2. **Scoring against film latitude and the contact-sheet reveal are mandatory core features.** Without them it is a CameraSim-style sandbox (iOS) and the final gate will BLOCK.
  3. **Scenes are procedural vector layers.** No photo assets, no stock images, and no real-world landmark scenes.
  4. **Films and cameras are fictional or generic.** No real stock names or look-alike names (for example nothing that echoes well-known film brands), and no brand camera silhouettes in scenes, dials or icon.
  5. **No pinhole run or reciprocity mechanic in v1.** That is pinhole-bench's territory, and adding it would blur the two in store search.
  6. **Keep it apart from float-rule.** No grid or deduction puzzle mode, and its own palette (warm grey / ink / signal red) and icon (aperture dial with sun glyph; no "f/16" text-only icon).
- Not a uniqueness issue, noted for compliance: the rewarded "spot meter" and "re-shoot" hints must not become a currency. The 16+ adult positioning must hold in art style, as the concept states.
- The final gate must be run independently, with the icon hash compared once art exists.
