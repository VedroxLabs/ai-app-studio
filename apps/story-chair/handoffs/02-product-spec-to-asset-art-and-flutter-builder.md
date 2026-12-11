# Handoff 02: product-spec → asset-art + flutter-builder

- **App:** `story-chair` (Baithak Voice) · **Stage:** spec → art + build · **Date:** 2026-12-06

## Delivered
- `apps/story-chair/spec.md`: one-page build spec (15 acceptance criteria) binding U1–U6 and SC-0–SC-14.
- `studio/registry/concepts.csv`: `story-chair` name changed from "Story Chair" to "Baithak Voice" (pre-check condition 1); slug kept; note updated.

## Definition of done (met?)
- [x] Pre-check verdict PASS; compliance pre-build PASS; SC-0 exception line present in the decision log (matrix row 13).
- [x] Rename chosen from the pre-check list (first preference, pre-check ratio max 0.42 vs Talk to Koe).
- [ ] Store name search for "Baithak Voice": **not done** (product-spec had no web tool). Due at the uniqueness gate.
- [ ] `similarity_check.py` re-run under the new name: **not done** (no shell available to product-spec). Due before build starts or at the latest at the uniqueness gate.
- [x] Ads: banner on My Stories only, none in the first session, no interstitial/app-open/rewarded, nothing over recording UI, test IDs only.
- [x] Data: nothing collected by our code; only the pre-approved local recordings category.
- [x] Adult audience (18+, not Families); no kids positioning.

## Open issues / risks
- `similarity_check.py` reads the name from the `# Concept brief:` title in `concept.md`, which still says "Story Chair". The re-run must use "Baithak Voice" (call `similarity_check.compare` with the new name, or run on a scratch copy with the title changed). It must also cover registry rows added after the pre-check (Soup Count, Boiler Shift, Flyaway Ticket, Cable Harp); name ratio must be < 0.50 vs all of them and every name in `research/competitors.csv`.
- Store/web checks still due for the uniqueness and legal gates: Play search "Baithak Voice" and "Baithak" apps; confirm no film/song/show title and no trademark conflict. If it fails, fall back to Aangan Voice, then Daily Telling (precheck order); the spec changes only in name strings.
- Content cost: about 730 original prompts. They must be written fresh (not paraphrased from Storyworth/Remento/StoryCorps or grandparent-question lists) and Hindi needs a fluent review before listing.
- Plugin manifests (recorder, share, zip, notifications, TTS) can merge forbidden permissions (e.g. `WAKE_LOCK`, `MODIFY_AUDIO_SETTINGS`, `FOREGROUND_SERVICE`). Vet each before adding; any `tools:node="remove"` needs compliance sign-off (SC-1).
- `validate_repo.py` was not run by product-spec (no shell). Orchestrator should run it before any commit.
- Play reviewers may ask for a mic-use video: capture explanation → record → stop → send once the build exists.

## Asks of the receiver
1. **asset-art:** icon (grown-up armchair with a rising sound wave; no child's reading chair, children, toys or cartoon style), story card PNG template (question, date, optional first name; not shared with Ghar Register or Host Folio cards), feature graphic and screenshot direction with an older adult storyteller. Palette ivory #FFF8EC / maroon #6B1E2E / marigold #F2A900; fonts Noto Sans + Noto Sans Devanagari (OFL). Record everything in `apps/story-chair/ASSETS.md`. No "Story" in any title art.
2. **flutter-builder:** create the app with `python3 scripts/new_app.py` (ads build), display name "Baithak Voice". Implement `spec.md` screens 1–9 and acceptance criteria 1–15, starting through `StudioBootstrap` and showing ads only via `AdsService`/`ContentBanner`. No interstitial, app-open or rewarded code. Write the two question decks (≥ 300 each, target 365) to `assets/questions/`. Report the merged release manifest permissions in your handback. Return the build to product-spec for acceptance.
