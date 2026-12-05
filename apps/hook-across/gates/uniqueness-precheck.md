---
gate: uniqueness-precheck
app: hook-across
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-02
attempt: 1
---

# Uniqueness-precheck gate: Hook Across

## Verdict
**PASS**: below every screening threshold. The differentiator (detect the dialect first, show the evidence, diff view, non-stitch terms, offline Android) is a real functional difference from the web converters, not a reskin.

## Checklist results
- [x] vs own portfolio < 0.30 (highest 0.073 vs round-repeat; shaping-steps 0.072)
- [x] vs store competitors < 0.40 (highest 0.327 vs FiberTools UK to US Crochet Converter; Crochet Translator (web) 0.312; CrochetConvert 0.232)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.43 vs Hooked: Crochet & Knitting)
- [x] Manual review vs web converters: FiberTools, Crochet Translator and CrochetConvert all do blind term replacement on pasted text, and the user has to know the source dialect. Hook Across first classifies the dialect from terms only one system uses, shows its evidence, refuses to guess when only shared terms ("dc", "ch") appear, highlights every swap with a tap-to-see-original diff, and converts hook sizes, yarn weights and tension/gauge. It is also an offline Android app with share-sheet intake. On Android the converters found sit inside subscription suites (Hooked, Crochets, PepperTools). This is a different and safer core loop, not a reskin of a web form.
- [x] Manual review vs own apps: no overlap in function. The saved list has no row tracker, which keeps it clear of shaping-steps.

## Evidence
- `python3 scripts/similarity_check.py apps/hook-across/concept.md --registry studio/registry/concepts.csv --competitors apps/hook-across/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-02)
- Web search for `"Hook Across" crochet app` and `site:play.google.com "Hook Across"` (2026-12-02): no app with this name found. Results were unrelated crochet apps (Hooked, Hooklings, HookPlan). Full store/trademark name check happens at the final uniqueness and legal gates.
- Web search for an offline Android US/UK converter with dialect detection (2026-12-02): none found. This agrees with the concept's gap claim.

## Notes
- The concept's competitor table describes FiberTools as "single-pass", and the differentiator also lists a "single-pass tokenizer". Spec and store copy must not present single-pass conversion as unique. The distinct features are detection with evidence, the ambiguity refusal and the diff view.
- Keep the "no row tracker" boundary at spec. Adding work-mode or counter features to the saved list would move it toward shaping-steps.
- Originality was self-scored 3/5. The final gate will score the core loop on detection and diff UX. If spec drops the detector or the diff view, the concept becomes a commodity converter and the final gate will BLOCK.
- The final gate must be run independently, with the icon hash compared once art exists.
