---
gate: uniqueness-precheck
app: host-folio
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-05
attempt: 1
---

# Uniqueness-precheck gate: Host Folio

## Verdict
**PASS with binding conditions.** Below every screening threshold (own 0.036, store 0.258). One claim in the concept is wrong and must not reach the listing. It says none of the competitors has the served-before memory. In fact **The Host** (iOS) records what each guest was served, their dietary needs and how often each guest has hosted you. **Menu Memory** (iOS) exists to "remember what you have served guests". Neither listing mentions a proactive warning while building a menu, a seating "together last time" hint, or guest-visible cards. So the real differentiators are:
- the active served-before and avoids guard at menu-build time;
- monogrammed menu, place and thank-you cards;
- the signed Founding Table edition seal;
- Android availability and a buy-once price against The Host's subscription.

The guest-history record on its own is not new.

## Checklist results
- [x] vs own portfolio < 0.30 (all 10 rows checked: story-chair 0.036; hook-across 0.032; pinhole-bench/Needle Hour 0.029; ghar-register 0.025; meterless 0.023; mix-ledger 0.019; round-repeat 0.016; float-rule 0.012; shaping-steps 0.011; yarn-runway 0.003)
- [x] vs store competitors < 0.40 (highest 0.258 vs The Host - Seating plan & more; Menu Memory 0.197; Party Planner & Guest List (Fiesta) 0.179; Event Planner - Guests Todo 0.149; Cookbash 0.099)
- [x] Name similarity < 0.85 vs every own and listed store app (highest 0.40 vs our own Float Rule; store highest 0.30 vs The Host)
- [x] Manual review vs store:
  - The Host (iOS): guest history, what was served, dietary needs, hosted-by counts, seating and a paper seating template. Free up to 20 guests, then a yearly subscription. The listing mentions no repeat-dish warning and no menu or place cards. Closest overall.
  - Menu Memory (iOS, $1.99): who came, when, what was served, filters and recipe descriptions. No seating, no cards, no warning described.
  - Fiesta and Event Planner (Android): generic events (invitations, RSVP, to-dos, budget, vendors) with no history across dinners.
  - Cookbash: group menu from chef recipes with guest surveys and shopping lists.
  - BigNight (iOS, dated): menus by course and recipes.

  The guard, the cards and the seal are genuine additions. On Android nothing comparable exists.
- [x] Manual review vs own apps and batch siblings: no shared function. Ghar Register and Story Chair share only the "render a card image and share it" pattern. See condition 6.
- [x] Scarcity mechanic (handoff ask 3): acceptable for uniqueness, with wording limits. See conditions 4 and 5. A fixed run of 300 is honest only if the key signs exactly 300 Founding codes, numbered 1 to 300, and never more. Offline codes can be copied, so the app cannot promise that one number belongs to one person. The listing must not imply it can.

## Evidence
- `python3 scripts/similarity_check.py apps/host-folio/concept.md --registry studio/registry/concepts.csv --competitors apps/host-folio/research/competitors.csv` → Verdict: PASS, exit 0 (2026-12-05)
- All registry rows were compared by calling `similarity_check.compare` directly. The figures are above.
- App Store page for Menu Memory (apps.apple.com id6463244957, 2026-12-05): $1.99; records who came, when and what was served; filters; recipe descriptions. No seating, cards or repeat warning described.
- App Store page for The Host (apps.apple.com id6475051888, 2026-12-05): guest history, what each guest was served, dietary requirements, hosted-by counts, paper seating template, 20-guest free cap, then a yearly subscription. No repeat warning or menu or place cards described.
- Web search for `"Host Folio" app` (2026-12-05): no app with this name. Results were developer "folio" hosting tools, Folio Reader and "Host App". In hotel software, "guest folio" is a billing term, which is a search-noise risk, not confusion with a specific app.
- Palette check (CIE76 ΔE): antique gold #B08D57 is more than 20 from every registry accent. Midnight navy #1B2340 is ΔE 14.5 from Needle Hour's graphite #2E3440, the closest primary. Linen is ΔE 3.0 from Meterless's warm grey and 3.7 from Story Chair's ivory. That is acceptable, because the gold and navy carry the identity and pale backgrounds are close across the whole portfolio.

## Notes
- **Binding conditions for spec/build (all must hold, or the final gate will BLOCK):**
  1. **The served-before guard is the core loop.** Building a menu for a chosen guest list must flag:
     - dishes already served to any of those guests (with the date);
     - dishes that conflict with their "avoids" notes.

     Seating, by contrast, shows "seated together last time" hints. Guest cards and history support the guard. They are not the headline.
  2. **The store copy is corrected.** It must not claim to be "the only app that remembers what you served" or anything like it (The Host and Menu Memory do that). Lead with the guard, the cards and buy-once with no ads. "First on Android" or "only on Android" claims need a fresh store check at the final gate, or must be dropped.
  3. **No event-planner or recipe-app features.** No invitations, RSVP, to-dos, budget or vendors (Fiesta, Event Planner). No recipe database, chef recipes, shopping lists or video steps (Cookbash, BigNight). Dishes are names plus the host's own notes.
  4. **The edition run is truly capped.** The signing tool must refuse to issue Founding numbers outside 1–300 or to issue any number twice. Each Founding code carries exactly two "Guest of No. N" codes, so at most 600 Guest codes exist. That cap is stated wherever the 300 figure appears. The issuance log (number and date only, no recipient data in the repo) is kept by the Founder with the key, so the cap can be audited.
  5. **The scarcity wording is honest.**
     - The listing may say "a numbered run of 300 Founding Table codes, issued by invitation".
     - It must not say "only N left", "selling out" or "verified one-of-a-kind", or show any live counter (v1 has no server).
     - It must not suggest the code can be bought or is needed for any feature. The app is fully functional without it, and codes are never sold, in the app or outside it.
     - The seal is described as decorative status on cards, not as ownership, membership or a collectible with value.
  6. **The cards are our own design.** Monogram crests are generated from geometric primitives and the user's initials. No real family coats of arms, royal, hotel or club crests, and no heraldic copying. Menu and place card layouts must not share a template with Ghar Register's Hisaab card or Story Chair's story card. Shared PDF and image rendering code is fine; shared layouts are not.
  7. **No ads module in the build** (no fork of studio_core, via the platform-core opt-out), no IAP and no INTERNET permission. Buy-once and ad-free is part of the positioning against The Host and the Android planners.
- For the legal and compliance gates (not uniqueness issues): "Founding Table" should get a quick trademark search. Handing out codes is contact outside the repo and needs a Founder decision (rule 7). The signing key stays off the repo. The paid listing needs F-16.
- The final gate must be run independently, with the icon hash compared once art exists. The monogram plate with a numbered seal must not resemble the round register or record-button silhouettes of the batch siblings.
