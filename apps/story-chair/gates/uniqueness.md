---
gate: uniqueness
app: story-chair
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-06
attempt: 1
---

# Uniqueness gate (final, pre-ship): Baithak Voice (slug story-chair)

## Verdict
**PASS**: every hard check passes, all six pre-check binding conditions hold in the built app and in store/, and the score is **85/100** (80 needed). The name search found two "Baithak" products (a private-beta web meeting recorder, Baithak Live, and an iOS voice-room social app, Baithak). I judge neither confusingly similar (reasons under Hard checks). The legal gate must still clear BAITHAK marks.

**Scope (at commit ed7eb2c):**
- concept.md, research/competitors.csv, gates/uniqueness-precheck.md, gates/qa.md (attempt 2 PASS)
- app/lib tree; app/studio_app.dart (`HomeGate`: Language → Setup → Today); theme/bv_palette.dart; AndroidManifest.xml and app_config/strings (label "Baithak Voice" / "बैठक वॉइस"); app/assets/questions/{en,hi}.json
- store/listing.md, store/icon-512.png, store/feature-graphic.png, screenshots/en/01-today.png and 04-card.png (viewed); other shots checked against the listing's description
- Portfolio: every other app's listing.md (or concept.md where no listing), every store icon, every registry palette

## Pre-check conditions (all must hold, or BLOCK)

| Condition | Result |
|---|---|
| 1. Rename; no Story/Tale/Kahani/Bedtime/Bolo/Memoir/Memory/Yaad in title; ratio < 0.50 | **Holds**. Titles "Baithak Voice: Daily Question" / "बैठक वॉइस: रोज़ एक सवाल"; app label, manifest, feature graphic and registry all say Baithak Voice. "Story" appears only in descriptions and the in-app "My Stories" label, as allowed. Name ratios: bare name max 0.42 (Talk to Koe) vs competitors, 0.38 (Ghar Register) vs registry; full title max 0.46 (Storied, SpeakDiary). All < 0.50 |
| 2. No AI, no transcription | **Holds**. No speech-to-text, ML, transcription or cloud AI packages or code (grep of lib, pubspec, manifest). Copy says it "does not turn speech into text and has no artificial voices"; "AI" is not used |
| 3. No book, no account, no cloud | **Holds**. No PDF/book, auth/login or Firebase; recordings are excluded from cloud backup; "Send all" zip only |
| 4. Original decks, ≥ 300 per language, not reused | **Holds**. 365 en + 365 hi, no duplicates. Checked against 20 well-known "questions for grandparents"/StoryCorps-style prompts: no verbatim or near-verbatim match (best SequenceMatcher ratios 0.52–0.74, all different questions on shared generic topics). Culturally grounded (radio, matchmaker, harvest festival, first written language). Decks exist only in this app |
| 5. No kids positioning | **Holds**. Icon: marigold armchair with voice bars on maroon, an adult wingback, not a children's reading chair. Feature graphic and screenshots: older woman with glasses and walking stick. No children, toys, cartoons or "bedtime"/"kids" wording; grandchildren not mentioned. Audience declared 18+ |
| 6. Three-tap home loop is the entry point | **Holds**. After first-run setup the app opens on Today (question, Listen, Speak, Another question); My Stories is a button below (screenshot 01) |
| Store copy: no Storyworth/Remento/StoryCorps references | **Holds**. Those names occur only in listing.md's internal gate notes and screening table, not in any upload text, and nowhere in app/lib, assets, manifest or art. No "alternative" keyword |

## Hard checks (any fail means BLOCK)

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | **PASS**. Concept vs registry: 0.068 ghar-register, 0.061 hook-across. Store copy vs other listings: 0.251 ghar-register, 0.179 float-rule, 0.176 hook-across, ≤ 0.136 the rest; vs concept.md of apps without a listing ≤ 0.111. All below 0.30 |
| Text similarity vs store competitors | < 0.60 | **PASS**. Concept: 0.217 Storied, 0.181 HereAfter AI, 0.178 Storyworth. Store copy: 0.161 Storied, 0.120 Corrido, 0.117 Storyworth, ≤ 0.100 the rest. All below 0.40 |
| Icon pHash distance vs our icons | ≥ 12 | **PASS**. `9b9934c666646733`; nearest 30 (round-repeat, yarn-runway), 40 ghar-register, 44 meterless |
| Name not confusingly similar to a Play app in the same category | – | **PASS**, with reasons. Searches 2026-12-06: `"Baithak Voice" app`, `"Baithak Live" app`, `Baithak app Google Play`, `"Baithak" voice chat app Android`. No app named Baithak Voice. Found: (a) **Baithak Live** (baithak.live): web meeting recorder for Indian business teams that transcribes Hindi/Hinglish meetings into minutes; private beta, pre-production, no Play app. (b) **Baithak** (iOS, ByteBeetle Technology, Social Networking, 13+): live group voice rooms and video chat; no Android listing found. (c) Unrelated uses: Sampark Foundation's school programme, podcasts, events. Judgement: "Baithak" is a common Hindi noun (sitting room) used by many unrelated products. Neither product is on Play or in Lifestyle. Our title carries "Daily Question". Function and user differ: one senior records a reply alone and sends it through the share sheet, with no transcription, rooms or live chat. A shared "Baithak + voice/recording" association remains (scored under Name below). Whether either owner holds an enforceable BAITHAK mark is legal-screen's question |
| No third-party IP in name, icon, art, audio or content | – | **PASS**. Own icon/art and decks; no competitor or messenger brands in upload copy; no audio assets. Legal clearance of "Baithak" belongs to legal-screen |
| Registered in `studio/registry/concepts.csv` | – | **PASS**. Row `story-chair`, name Baithak Voice, status `approved`, icon hash now recorded |

## Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Three-tap Speak → Stop → Send with read-aloud question and picture card, offline, no account or AI. Only our app with a microphone. Loses 4: "prompts for life stories, recorded for family" is Remento/Corrido/Storyworth's job, done here differently but not newly |
| Content set | 20 | 18 | 730 original bilingual prompts in nine culturally grounded decks, unique to this app. Loses 2: topics inevitably overlap generic life-story lists; Hindi still needs the fluent review |
| Visual identity | 15 | 12 | Deep maroon unique (nearest plum ΔE 25.3); armchair + voice-bar icon unique (pHash ≥ 30); centred-arch feature graphic is a new layout in the portfolio. Loses 3: **marigold #F2A900 is ΔE 13.8 from Soup Count's amber and 14.7 from Needle Hour's sun yellow** (asset-art flag; accepted at precheck, but below the ΔE 20 bar applied to Ghar Register's accent). Ivory ground ≈ΔE 4 from Ghar Register's cream |
| Screen flow / UX | 15 | 13 | Today → Recording → Saved → share sheet, mic-explain screen, My Stories shelf. Loses 2: settings/list patterns are the shared skeleton |
| Name & store copy | 10 | 7 | Name ruling met and copy original. Loses 3: "Baithak" + voice already used by Baithak Live and the iOS Baithak voice-room app; the "Good to know" block repeats Ghar Register's sentences word for word |
| Audio / feel | 5 | 5 | No SFX; the user's own voice is the product |
| Audience / positioning | 10 | 9 | Seniors (18+) in Hindi/English households, family members set it up. Loses 1: family-legacy job shared with paid competitors |
| **Total** | **100** | **85** | |

## Evidence
- `python3 scripts/similarity_check.py apps/story-chair/concept.md --registry studio/registry/concepts.csv --competitors apps/story-chair/research/competitors.csv` → `Verdict: PASS`, exit 0.
- `python3 scripts/similarity_check.py --icons apps/story-chair/store/icon-512.png --json` → PASS, hash `9b9934c666646733`; full distances via `imagehash.phash` against all 11 other store icons.
- Store copy: `features`/`cosine` on short + full English description vs each other listing / concept.md and competitors.csv summary + keywords; `name_ratio` on bare name and full title.
- Palette: CIE76 ΔE against every registry colour.
- Web: baithak-live.pages.dev (private beta meeting recorder), apps.apple.com/app/baithak/id6744517080 (voice rooms, iOS), Play searches above. No logins.

## Registry data
- palette: `#FFF8EC;#6B1E2E;#F2A900` (already in row)
- icon_hash: `9b9934c666646733` (recorded in the row by this gate)
- differentiator: "Senior-first three-tap voice answer to an original bilingual daily question, sent through any messenger; large type, read-aloud; no AI, transcription, account, book or cloud"

Status left at `approved`; the orchestrator moves it to `shipped-ready` once compliance and legal also PASS.

## Notes
- **legal-screen:** search BAITHAK word marks in classes 9/38/42 (ByteBeetle Technology; baithak.live). If either has a registered or pending mark covering voice or recording software, rename. Aangan Voice was the precheck's second choice. A rename sends the title row back to this gate.
- **Re-run trigger:** if a "Baithak" app appears on Play in Lifestyle, Communication or Social before upload, this gate must be run again.
- Advisory: the applicationId is `com.vedroxlabs.story_chair`. It is not in the title, but it shows in the Play URL and is permanent after first upload. I recommend changing it before the first upload, for example to `baithak_voice`.
- Advisory: vary the "Good to know" lines from Ghar Register's.
- Any speech-to-text, AI prompts, book export or account breaks conditions 2–3 and needs this gate again.
