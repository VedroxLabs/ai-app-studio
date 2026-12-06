---
gate: uniqueness
app: boiler-shift
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-06
attempt: 1
---

# Uniqueness gate (final, pre-ship): Boiler Shift

## Verdict
**PASS**: every hard check passes, all seven pre-check binding conditions and the characters.md rules hold in the built app and in store/, and the score is **83/100** (80 needed). The loop is several rising gauges plus traversal, where each bleed fires a jet that reshapes the route. The 1984 boiler game and Under Pressure have no body to move, and the platformers have no upkeep targets. Store copy is at most 0.223 against our listings and 0.094 against competitors.

**Scope (at commit dcd5cdf; boiler-shift app and store committed in 2b6f23d and earlier):**
- concept.md, spec.md, research/characters.md, research/competitors.csv, gates/uniqueness-precheck.md, gates/qa.md (attempt 3 PASS), ASSETS.md
- app/lib tree; app/assets/levels/*.json (31 rooms), palette.json, images/ebba.png; tests `copy_and_assets_test.dart`, `rooms_test.dart`, `crank_render_test.dart`, `sim_test.dart` (read, not run: no Flutter SDK in this session; QA ran them at attempt 3)
- store/listing.md, icon-512.png, feature-graphic.png and screenshot 01 (viewed); the other shots were checked against the listing's description of them
- Portfolio: every other listing or concept.md, every store icon, every registry palette

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| C1. Rename from "Ida"; not a known game/mascot name; "Fenwick" not in title or icon | **Holds**. Hero is **Ebba Fenwick** (strings, credits). The copy test asserts no `\bIda\b` in lib/assets, and that "Fenwick" is not in the manifest label or app_config. The title is "Boiler Shift: Retro Arcade"; the icon has no text. Web searches 2026-12-06: `"Ebba Fenwick"` gave only real people named Ebba (Swedish nobility and politicians) and Fenwick name pages, with no fictional character. `Ebba video game character protagonist` found no protagonist named Ebba. The nearest hit was the CRPG *Esoteric Ebb*, a title word, not a character name, with no shared look or role. The Orchestrator's earlier check found only a minor Assassin's Creed wiki NPC. The required casts (Monument Valley, TF2, Overwatch, Fallout, BioShock) are clear per characters.md. The open item in characters.md is closed by this gate. |
| C2. No hammer; wrench never swings; no Gordon Freeman read | **Holds**. No hammer asset. Tests `no hammer asset, no striking animation in the atlas` and `no hammer, swing or strike frames in any sheet` exist and passed in QA attempt 3. The spec's crank frames keep the wrench on the nut. The copy says "Her copper wrench only turns valves". Look: long slate coat, grey bob, round spectacles, orange gauntlets. No orange suit, crowbar or goatee. There is no fix-by-tapping. |
| C3. No falling-object hazards, no oil-drip, no enemies from tubes, no POW block; jets from vents/valves only | **Holds**. Hazards are horizontal valve jets, upward floor vents, drifting soot and a sparking fuse box. The `sim_test` "AC 3: no hazard in any room ever moves downward" passed in QA. There are no enemies and no green or warp tube mouths (screenshot 01, feature graphic). |
| C4. Original, asymmetric rooms; ≥ 3 off-axis gauges; no sloped girders, top-centre goal or symmetric four-tier floors | **Holds**, checked independently on the 31 level files. Tile set is flat only (`= H T B o v < >`), with no slope tiles. Max left-right mirror Jaccard is 0.46 (shift_03; the limit is 0.60). Max pairwise match, mirror included, is 0.40 (the limit is 0.80). Every room has at least 3 gauges and none is on the centre axis. There is no goal object; a shift ends by the whistle timer. |
| C5. Copy bans | **Holds**. A case-insensitive word grep of store/*.md, app/lib, assets/*.json and the level files found none of: plumber, pipe(s), Mario, Kong, barrel(s), girder(s), Donkey, Jumpman, Pauline, Luigi, Wreck-It/Fix-It, Popeye, Pac-Man, Galaga, Nintendo, hammer, Rosie, riveter, TF2, Team Fortress, Monument, Ida. There is no "like [game]". The copy says valves, gauges and catwalks. I could not see the Orchestrator's extra list of four movement/genre words. A grep for the usual candidates (runner, surfer, dash, flappy, temple, subway) found none. |
| C6. Icon and feature graphic lead with copper and soot; teal only on gauge faces; no shared sibling copy template | **Holds**. Icon: copper bezel and copper wrench on a soot riveted plate; teal is only the dial arc. Feature graphic: a full-bleed soot room with a copper nameplate. Cable Harp and Flyaway Ticket have no listing yet, so no shared template exists. The growth-publisher rewrote the ad paragraph away from the studio boilerplate (0.265 → 0.223 vs Meterless). |
| C7. Character rules (no hat, no red/blue pairing, faceless hazards); no face on icon | **Holds**. Ebba is hatless and grey/slate/orange. Alarm red appears only on gauge red zones. Hazards are steam, soot and sparks with no faces. The icon has no character. |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | **PASS**. Concept vs registry: 0.074 cable-harp, 0.047 ghar-register. Store copy vs listings: 0.223 meterless, 0.212 float-rule, 0.165 ghar-register, ≤ 0.157 the rest; vs sibling concept.md files 0.158 cable-harp, 0.135 flyaway-ticket. All below 0.30 |
| Text similarity vs store competitors | < 0.60 | **PASS**. Concept: 0.174 Novotrade 1984, 0.131 Animal Bar, 0.121 Under Pressure. Store copy: ≤ 0.094 (Leap Day). All below 0.40 |
| Icon pHash distance vs our icons | ≥ 12 | **PASS**. `cecb3834c39196ce`: 16 float-rule, 16 host-folio, 28 ghar-register/meterless/mix-ledger/round-repeat, 32–42 the rest. The two at 16 share only a dark ground and a centred motif. Float Rule is a knit grid and Host Folio a monogram, not a round gauge |
| Name not confusingly similar to a Play app in the same category | – | **PASS**. `"Boiler Shift" game` (2026-12-06): itch.io forum posts, Blue Prince's "Boiler Room", Under Pressure, the Novotrade review and an AMAZE Berlin festival entry "Boiler Klub" (not a Play app). No same-name title. Title vs competitors max 0.46 (Cooking Fever); bare name vs registry max 0.36 (Cable Harp) |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. Original sprites, tiles, 5×7 font, procedural chiptune and SFX (ASSETS.md). No game, studio or character names in the copy. Trademark and character-mark search is legal-screen's |
| Registered in `studio/registry/concepts.csv` | – | **PASS**. Row `boiler-shift` (status `approved`). Icon hash now recorded |

## Palette flags
- **Copper #C26A2E is ΔE 9.3 from Shaping Steps' icon terracotta #C4673F** (asset-art flag; I reproduced the figure). Ruling: **accepted, not a fail.** Shaping Steps has no registered palette. The two icons share nothing else: cream ground with flat stitch V's vs a soot ground with a pixel gauge, pHash 32. They are also in different categories (Lifestyle vs Arcade). The precheck set no ΔE threshold for this app. Visual score is reduced. asset-art should add Shaping Steps' icon colours to its registry palette so future checks catch this.
- Other near pairs for the record: soot is ΔE 5.3 from Meterless ink (generic black); alarm red #C9302C is 10.3 from Meterless signal red (gauge zone only); gauge teal is 13.0 from Flyaway Ticket's sky teal (gauge faces only, per C6).
- **Note only (no action on this app):** Host Folio's midnight navy #1B2340 is ΔE 7.8 from Cable Harp's night navy #101A2E and 6.8 from Flyaway Ticket's dusk violet #2B2140. Cable Harp vs Flyaway Ticket is 12.1. Those three apps' own final gates should check that their grounds don't read as one family next to each other in the store.

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Multi-gauge upkeep plus traversal where each bleed reshapes the route; none of our apps or listed competitors does both. Loses 4: boiler-upkeep and single-screen ladder climbing are each old genres |
| Content set | 20 | 17 | 30 rooms plus Overtime, own tiles, font, 16-colour sprites; rooms asymmetric and mutually distinct (≤ 0.40). Loses 3: rooms 2–30 are tool-generated from one rule set |
| Visual identity | 15 | 11 | Copper-and-soot gauge icon unique in silhouette; full-bleed room feature graphic is new in the portfolio. Loses 4: copper ΔE 9.3 from Shaping Steps' terracotta; soot near Meterless ink; three retro siblings share dark grounds |
| Screen flow / UX | 15 | 12 | Title → Shift select → Shift → Results is the standard arcade flow; gutter controls and steam-hop routing are its own. Loses 3: flow is shared with the retro siblings |
| Name & store copy | 10 | 9 | Distinct name; copy specific to the mechanics, bans met, ad paragraph de-templated. Loses 1: "Retro Arcade" subtitle is a generic genre phrase |
| Audio / feel | 5 | 5 | Own procedural chiptune; pressure-rising whistle steps |
| Audience / positioning | 10 | 8 | 16+ arcade nostalgia, adult protagonist. Loses 2: one of three 90s-retro games in the same batch, so release spacing matters |
| **Total** | **100** | **83** | |

## Evidence
- `python3 scripts/similarity_check.py apps/boiler-shift/concept.md --registry studio/registry/concepts.csv --competitors apps/boiler-shift/research/competitors.csv` → `Verdict: PASS`, exit 0.
- `python3 scripts/similarity_check.py --icons apps/boiler-shift/store/icon-512.png --json` → PASS, hash `cecb3834c39196ce`; full distances via `imagehash.phash`.
- Store copy: `features`/`cosine` of short + full description vs every listing / concept.md and the competitors.csv rows; `name_ratio` on title and bare name.
- Rooms: tile-set Jaccard mirror and pairwise match recomputed in Python from `assets/levels/*.json`, the same definition as `room_rules.dart`.
- Palette: CIE76 ΔE as quoted.
- Web searches 2026-12-06, no logins: `"Ebba Fenwick"`, `Ebba video game character protagonist`, `"Boiler Shift" game`.

## Registry data
- palette: `#16161D;#C26A2E;#3FA7A0` (already in the row)
- icon_hash: `cecb3834c39196ce` (recorded by this gate)
- differentiator: "Single-screen upkeep-under-pressure: 3–7 rising gauges, each bleed fires a jet that blocks or opens the route, steam hops from vents; 30 asymmetric hand-tuned rooms plus Overtime; no enemies, no falling hazards, wrench only turns valves"

Status left at `approved`; the orchestrator sets `shipped-ready` once compliance and legal PASS.

## Notes
- legal-screen: run the character and word-mark search for EBBA FENWICK and BOILER SHIFT (class 9/41). Fallback hero name: Wenna (needs the same check).
- Release on a different day from Cable Harp and Flyaway Ticket. Their listings must not reuse this copy's structure (C6).
- Re-run this gate if the title, icon, hero name, room generator rules or core mechanics change.
