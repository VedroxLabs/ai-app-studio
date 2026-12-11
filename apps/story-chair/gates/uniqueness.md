---
gate: uniqueness
app: story-chair
verdict: PASS
reviewer: uniqueness-auditor
date: 2026-12-06
attempt: 2
---

# Uniqueness gate (final, pre-ship): Roz Ek Sawal (slug story-chair)

> **Current verdict: PASS (attempt 2, 2026-12-06, app 544f1ed + store 280473c), 86/100.** It judges the new name Roz Ek Sawal / रोज़ एक सवाल. See "Attempt 2" at the end. The attempt 1 report below judged the withdrawn name "Baithak Voice" and is kept as history only.

# Attempt 1 (history): Baithak Voice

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

---

## Attempt 2 (2026-12-06): Roz Ek Sawal

### Verdict
**PASS, 86/100** (80 needed). Every hard check passes and pre-check conditions 1–6 still hold under the new name. "Roz Ek Sawal" / "रोज़ एक सवाल" is not used by any app, company or channel found in the searches. The store copy no longer shares any sentence with Ghar Register. The attempt 1 note "a 'Baithak' app appears" is now moot. Only the name, the store package and the identifiers changed. The core loop, decks, icon and palette are the same as in attempt 1, so those rows were re-checked rather than re-scored from scratch.

**Scope:** app commit 544f1ed (applicationId `com.vedroxlabs.roz_ek_sawal` in `build.gradle.kts`, launcher label `@string/app_name` = "Roz Ek Sawal" / values-hi "रोज़ एक सवाल", `Strings.appName`/`appTitle`, channels, tests) and store commit 280473c (`store/listing.md`, `feature-graphic.png`, the 8 regenerated screenshots, data-safety and policies). Viewed: feature-graphic.png, en/01-today.png, en/04-card.png, hi/06-mic-explain.png. Checked all 14 screenshots and the feature graphic are 24-bit RGB at the right sizes. Screenshots 02, 05 and 07 came out byte-identical when regenerated, so they never showed the name. Registry row `story-chair` (name Roz Ek Sawal, status `approved`). concept.md title. precheck Addendum 1.

### Pre-check conditions (re-checked)

| Condition | Result |
|---|---|
| 1. Name rule (Addendum 1: no Story/Tale/Kahani/Bolo/Memory/Yaad in title; distinctive word searched alone; no quiz/GK/exam wording; ratio < 0.50 vs registry + competitors.csv) | **Holds.** Titles are "Roz Ek Sawal: Daily Question" (en) and "रोज़ एक सवाल: आवाज़ में जवाब" (hi). Bare-name ratio max is 0.42 (Round Repeat) vs registry and 0.25 (SpeakDiary, HereAfter AI) vs competitors.csv. Full-title max is 0.47 (Storied). There are no quiz, GK or exam words in the titles, descriptions, captions or graphic. Searches are listed below |
| 2–3. No AI or transcription; no book, account or cloud | **Hold.** The rename touched no feature code. The copy keeps "nothing is turned into text and no computer voice speaks for you". "AI" is not used |
| 4. Original decks | **Holds.** Unchanged since attempt 1 (365 en + 365 hi) |
| 5. No kids positioning | **Holds.** The feature graphic shows an older woman with glasses and a walking stick in a wingback. No children, toys or bedtime wording. The audience is 18+ |
| 6. Three-tap loop first | **Holds.** Today screen in screenshot 01. The description opens with "Three taps" |
| No competitor names or "alternative" in upload text | **Holds.** Competitor names appear only in the internal screening table of listing.md |

### Hard checks

| Check | Threshold | Result |
|---|---|---|
| Text similarity vs own portfolio | < 0.45 | **PASS.** `similarity_check.py` on concept.md gives max 0.068 (ghar-register) and 0.061 (hook-across). The **new English store copy** (short + full) vs every other app's English listing or concept.md gives 0.239 ghar-register, 0.167 float-rule, 0.159 hook-across, 0.144 boiler-shift, and ≤ 0.120 for the rest. All are below the 0.30 review line. There are **0 shared sentences** with Ghar Register in English or Hindi (the attempt 1 "Good to know" repeat is gone; the block is now "Before you start" with new wording) |
| Text similarity vs store competitors | < 0.60 | **PASS.** Concept gives 0.216 Storied, 0.180 HereAfter AI, 0.177 Storyworth. Store copy vs competitors.csv gives 0.156 Storied and ≤ 0.121 for the rest. Store copy vs daily-question and family-question apps found in the searches (from listing summaries) gives 0.297 Tell Me Your Story: Connect, 0.253 DailyQ, 0.242 TodayQuestion, 0.233 One Question a Day. All are below 0.40 |
| Icon pHash vs our icons | ≥ 12 | **PASS.** The icon is unchanged (`9b9934c666646733`, last changed in 53421a3). Distance to the nearest icons is 30 (round-repeat, yarn-runway), then 32 (float-rule, host-folio), and ≥ 34 for the rest. `--icons` gives PASS |
| Feature graphic vs our feature graphics (pHash) | advisory | The new graphic hashes to `a69bc0ccd3cfd888`. Its nearest distance is 28 (ghar-register, host-folio, round-repeat, shaping-steps). It keeps the centred-arch layout, which is unique in the portfolio |
| Name not confusingly similar to a Play app | – | **PASS.** Searches on 2026-12-06 were `"Roz Ek Sawal" app`, `"रोज़ एक सवाल" OR "रोज एक सवाल" ऐप`, `"Ek Sawal" OR "Roz Ka Sawal" OR "Aaj Ka Sawal" app Google Play` and `"Daily Question" app Google Play voice answer family`. Plus Addendum 1's searches. No app uses "Roz Ek Sawal", "Ek Sawal" or "रोज़ एक सवाल". Nearest results: **Roz** (Product Hunt; a local routine tracker; bare ratio 0.40), **Al-Roznama** (iOS/Play Lifestyle; Islamic daily companion; 0.45), **Rozana** (Windows; 0.56), and the "Aap Ke Sawal" podcast (0.67, a different phrase and medium). All differ in words, script and function. The descriptor "Daily Question" is shared with generic iOS apps: **The Daily Question** (Trivia, typed answers; full-title ratio 0.70) and **DailyQuestion** (Entertainment, iPhone only; 0.63). Neither is on Play. Neither has voice or family features. Both titles have nothing before the descriptor, while ours leads with the Hindi brand. Ratios are below 0.85. I judge them not confusingly similar (scored under Name below) |
| No third-party IP | – | **PASS.** Own icon and art. No messenger or competitor brand in the upload copy or images. The trademark search for ROZ EK SAWAL (classes 9, 38, 41) belongs to legal-screen. Legal is still BLOCK at attempt 1 on the old name and must re-run |
| Registered | – | **PASS.** Row `story-chair`, name "Roz Ek Sawal", status `approved`, icon_hash set. This gate appended its attempt 2 result to the notes |

### Scored dimensions

| Dimension | Max | Score | Note |
|---|---|---|---|
| Core loop / main function | 25 | 21 | Unchanged from attempt 1 |
| Content set | 20 | 18 | Unchanged |
| Visual identity | 15 | 12 | Icon and palette unchanged. The marigold ΔE 13.8/14.7 vs Soup Count and Needle Hour still costs 3. The new feature graphic is ≥ 28 pHash from every other one and keeps the unique centred-arch layout |
| Screen flow / UX | 15 | 13 | Unchanged |
| Name & store copy | 10 | 8 | +1 vs attempt 1. The Hindi brand is unused and adult. The Ghar Register sentence repeats are gone. Loses 2: the descriptor "Daily Question" is a generic phrase used by iOS question and trivia apps (The Daily Question 0.70). "Sawal" and the card label "आज का सवाल" carry a light quiz association that the copy has to keep countering |
| Audio / feel | 5 | 5 | Unchanged |
| Audience / positioning | 10 | 9 | Unchanged |
| **Total** | **100** | **86** | |

### Evidence
- `python3 scripts/similarity_check.py apps/story-chair/concept.md --registry studio/registry/concepts.csv --competitors apps/story-chair/research/competitors.csv` gives `Verdict: PASS`, exit 0. The script reads the name from the concept title line ("Roz Ek Sawal (slug story-chair; formerly …)"), so name ratios were also measured directly with `name_ratio` on the bare name and the full en title.
- `python3 scripts/similarity_check.py --icons apps/story-chair/store/icon-512.png` gives PASS. The pairwise distances above come from `imagehash.phash`, and so do the feature-graphic distances.
- Store copy: `features`/`cosine` on the en short + full description (2,619 chars) vs each other listing's en short + full description, or concept.md where no listing exists. Sentence-overlap check vs ghar-register in en and hi.
- Web (no logins): producthunt.com/p/roz, apps.apple.com id1358495907 (Al-Roznama), id6757355772 (AawajApp, unrelated), id6739447441 (The Daily Question), id1580603003 (DailyQuestion).

### Notes and follow-ups (non-blocking)
- **legal-screen:** re-run the legal gate for ROZ EK SAWAL / रोज़ एक सवाल in classes 9, 38 and 41. `gate_status` stays NO-SHIP until then.
- **asset-art (regression hazard):** `art/tools/make_art.py` still draws "Baithak Voice" / "बैठक वॉइस". If its `__main__` is run, `feature_graphic()` **overwrites `store/feature-graphic.png`** with the withdrawn name, and `art/design/story-card.png` (a reference, not shipped) shows "Baithak Voice". Update the strings, or stop it writing to `store/`. Any re-run that changes store images or the icon sends them back to this gate.
- **Paperwork:** `ASSETS.md` (title, `baithak_voice/permissions`) and the `spec.md` body (name ruling, mic-explain text, item 13) still say Baithak Voice. The shipped strings are correct. Update the docs so later gates do not judge the wrong name.
- Advisory: if the Play search on a device (once the Console exists) shows "Daily Question" titles crowding Lifestyle, a descriptor with the voice angle, such as "Roz Ek Sawal: Answer by Voice", separates it further. Re-run this gate on any title change.
- Re-run trigger: an app named "Roz Ek Sawal", "Ek Sawal" or "रोज़ एक सवाल" appears on Play before upload.
