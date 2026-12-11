---
gate: legal
app: story-chair
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-11
attempt: 4
---

# Legal gate: Roz Ek Sawal / रोज़ एक सवाल (`story-chair`) (attempt 4)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

## Attempt 4 (2026-12-11, delta re-check after c092ce2 and 330f3af)

Screened: HEAD c092ce2. Delta since attempt 3 (91cdc06): `app/lib/app/app_config.dart`,
`settings_screen.dart`, `main.dart`, `test/flows_test.dart` (c092ce2), and the shared packages
(330f3af, committed with Founder approval 2026-12-11), which closes the attempt 3 note about
uncommitted package edits. `pubspec.lock`, `app/assets/`, `ASSETS.md`, `store/`, both privacy
policies and the name are unchanged.

### Verdict
**BLOCK on Founder items only.** No new licence, credits or name issue, and no agent-fixable
finding. Still open and [HUMAN]: **H1-27 / F-39, H1-28 / F-40, H2-11 / F-37, H2-12 / F-38**.

### Checks
- Settings tiles now follow the in-app language through `StudioSettingsLabels.forLanguageCode(
  ctrl.lang.code)`. Hindi labels (गोपनीयता नीति, गोपनीयता विकल्प, the subtitle, ओपन-सोर्स लाइसेंस) are
  original studio text in `studio_base`. No third-party text or brand. They join the pending
  fluent Hindi review.
- The in-app credits text (Noto fonts, SIL OFL; questions, icon and art original) does not name the
  licences tile, so the label change creates no mismatch. The tile still opens `showLicensePage`.
  The licence page stays English, which is acceptable.
- G rating: `maxAdContentRating = AdContentRating.g` is passed to `StudioServices.production`.
  This is stricter than the PG default and matches the SC-10 wording in `store/listing.md` and
  the "general audiences" line in the privacy policy. Ads SDK and data are unchanged.
- Dependencies and assets: no change. Name: unchanged, no re-search needed.

### Re-screen (attempt 5)
After H1-27, H1-28, H2-11 and H2-12 are recorded, delta-check anything that changed. Not legal
advice; I am not a lawyer.

---

## Attempt 3 (2026-12-07, delta re-check for D1)

Screened: HEAD 91cdc06 (branch `claude/project-thread-o8otn6`). Delta since attempt 2 (280473c),
committed paths under `apps/story-chair`, `packages/` and `starter/`: `store/listing.md`
(ea04ff0), `spec.md`, `ASSETS.md`, `art/tools/make_art.py` (7499579), and the gate files
`gates/legal.md`, `gates/qa.md`, `gates/uniqueness.md`. **No change** to `app/` (code, `pubspec.lock`,
the 43 files under `app/assets/`), `store/feature-graphic.png`, the screenshots, either privacy
policy, `store/data-safety.md`, `packages/` or `starter/`. This matches QA attempt 3 (8360524).

### Verdict
**BLOCK on Founder items only.** D1 is closed. The remaining items are all **[HUMAN]**:
**H1-27 / F-39** (official trademark database search, including IP India 9/38/41 and
IN 6971951/6971952), **H1-28 / F-40** (written acceptance of the name), **H2-11 / F-37** and
**H2-12 / F-38** (privacy-policy US-state section). No agent-fixable finding is open.

| Area | Attempt 3 result |
|---|---|
| 1. Name and trademark | Unchanged from attempt 2: **open [HUMAN] H1-27, H1-28** (agent view: low risk) |
| 2. Assets and content | OK (`app/assets/` and shipped graphics unchanged; housekeeping done) |
| 3. Dependencies | OK (`pubspec.lock` unchanged since attempt 1) |
| 4. Notices and credits | OK (unchanged) |
| 5. Privacy policy and data safety | OK, except **open [HUMAN] H2-11, H2-12** (unchanged) |
| 6. Store copy | **OK, D1 closed** |
| 7. Open matters | OK (none) |

### D1: closed
- `store/listing.md` now says "365 questions" (English full description), "365 सवाल" (Hindi full
  description), "from 365 questions in nine topics" and "नौ विषयों के 365 सवालों में से" (release
  notes). `700` no longer appears anywhere in `store/`.
- The claim is true: `app/assets/questions/en.json` and `hi.json` each hold 365 questions with the
  same 365 ids, in 9 `deck` values. So "365 questions … in nine topics … each in both Hindi and
  English" is accurate. The copy note now matches.
- Character counts in the file are correct (counted the fenced blocks in Unicode code points):
  2,535 / 4,000 (en), 2,448 / 4,000 (hi), 325 / 500 and 317 / 500 (release notes).
- The rest of the copy diff is the count only. No new brand names, no "best"/"#1", no health,
  financial or legal claims.

### Housekeeping from attempt 2: done (7499579)
- `ASSETS.md`: title now "Roz Ek Sawal (`story-chair`, formerly Baithak Voice)"; the draft
  description uses the new name; the channel is `roz_ek_sawal/permissions`. Asset rows and licences
  unchanged.
- `art/tools/make_art.py`: `feature_graphic()` now writes `art/design/feature-graphic-draft.png`
  with the new name, so re-running it can no longer overwrite `store/feature-graphic.png`. The
  story-card reference text is the new name. It still writes `store/icon-512.png` (icon only, no
  name text; unchanged).
- `spec.md`: name, mic-explanation text and AC 13 now use "Roz Ek Sawal" / "रोज़ एक सवाल"; the
  old name appears only as "Formerly …". Not shipped.
- "बैठक" now appears in shipped files only as the ordinary verb form "बैठकर" in two questions
  (`hi.json`), not as a name.

### Note: uncommitted shared-package changes (not screened)
The working tree has **uncommitted** edits under `packages/studio_base` and `packages/studio_core`
(settings-tile labels, `ads_service.dart`, `bootstrap.dart`), apparently platform-core work in
progress. They are not on the branch and are not part of this screen. If they are committed,
story-chair depends on them by path, so the legal gate needs a delta check of the licence/credits
tiles and the ads code before ship.

### Human items (unchanged from attempt 2)
H1-27 (F-39), H1-28 (F-40), H2-11 (F-37), H2-12 (F-38). Details are in attempt 2 below and in
`studio/decisions/2026-12-02-founder-checklist-first-release.md`. None of these is a §6.4 one-way
door; no `/escalate`.

### Re-screen (attempt 4)
After the Founder closes H1-27/H1-28 and H2-11/H2-12, check the recorded results (and any
`research/` screenshots), then delta-check `app/`, `pubspec.lock`, assets, store and
`packages/`. If nothing else changed, the verdict can move to PASS.

---

## Attempt 2 (2026-12-06, full name screen + delta re-check after the rename)

Screened: HEAD 280473c (branch `claude/project-thread-o8otn6`). App rename 544f1ed, store package
280473c. Delta since attempt 1 (7ccea06): `pubspec.yaml` name/description (`roz_ek_sawal`),
`namespace`/`applicationId` `com.vedroxlabs.roz_ek_sawal` (one gradle constant), Kotlin package
and method-channel names, a new launcher label resource (`values/strings.xml` "Roz Ek Sawal",
`values-hi/strings.xml` "रोज़ एक सवाल"), name strings in `strings.dart`, `app_config.dart`,
`language_screen.dart`, `send.dart` (zip file name), `bv_palette.dart` (comment), the store
listing, both privacy policies (name only), data-safety (name and the merged receiver-permission
ID), the feature graphic and 8 screenshots (01, 03, 04 and 06 in en and hi).
**Unchanged:** `pubspec.lock`, every file under `app/assets/` (43), `ASSETS.md`, `studio_core` /
`studio_base` pubspecs. The working tree is clean for `apps/story-chair` apart from
`gates/uniqueness.md` (another gate's file).

### Verdict
**BLOCK.** Not "Founder items only": **D1 from attempt 1 is still open** (agent-fixable).
1. **Name: no conflict found** for ROZ EK SAWAL / रोज़ एक सवाल in web and store searches. The
   official databases could not be read by the agent, so the name stays open as **[HUMAN] H1-27**
   (database search, including IP India classes 9/38/41) and **H1-28** (name acceptance).
   H1-23/H1-24 (Baithak) are **superseded**.
2. **D1 (BLOCK, agent-fixable: growth-publisher), still open.** The rename commit kept "More than
   700 questions" / "700 से ज़्यादा सवाल" in both full descriptions and both release notes
   (`store/listing.md` lines 52, 89, 280, 289). The app ships 365 questions, each in two
   languages. Fix as described in attempt 1, section 6.

| Area | Attempt 2 result |
|---|---|
| 1. Name and trademark ("Roz Ek Sawal: Daily Question" / "रोज़ एक सवाल: आवाज़ में जवाब") | **Open [HUMAN] H1-27, H1-28.** Web/store: nothing identical or confusingly similar. Agent view: low risk. |
| 2. Assets and content | OK (unchanged; new name text in graphics is studio-original) |
| 3. Dependencies | OK (`pubspec.lock` byte-identical to attempt 1) |
| 4. Notices and credits | OK (credits line now says "original to Roz Ek Sawal") |
| 5. Privacy policy (English + Hindi) and data safety | OK, except **open [HUMAN] H2-11, H2-12** (still apply under the new name) |
| 6. Store copy | **BLOCK D1** (unchanged "700"). Rename copy otherwise OK |
| 7. Open matters | OK (none) |

### 1. Name and trademark
**Official databases: not searched by the agent.** Tried once each on 2026-12-06 for
`roz ek sawal`, no workaround attempted: tmsearch.uspto.gov and tmdn.org/tmview returned only
JavaScript shells (no results in the HTML), branddb.wipo.int returned a 1.7 kB shell with no
results, and tmrsearch.ipindia.gov.in was refused by the session's egress proxy. All four move
to **[HUMAN] H1-27**. Per policy, the agent does not guess: this alone keeps the name open.

Web and store searches (2026-12-06):
`"Roz Ek Sawal"`; `"रोज़ एक सवाल"`; `"Ek Sawal" app OR show OR channel OR trademark`;
`play.google.com "Roz" app daily question Hindi`; `"Sawal" app Google Play voice OR family OR
daily question`; `"Roz Ek Sawaal" OR "Rozana Ek Sawal" OR "Roz Ka Ek Sawal" OR "Har Din Ek
Sawal"`; `"Ek Sawal" YouTube channel OR podcast OR show Hindi`; `"ROZ EK" OR "ROZ KA SAWAL" OR
"EK SAWAL" trademark India application`; `"ONE QUESTION A DAY" trademark registration`.

| Mark / name | Status | Goods | Relevance |
|---|---|---|---|
| ROZ EK SAWAL / रोज़ एक सवाल | no app, company, channel or mark found | n/a | none |
| **T.V. Today Network Ltd (Aaj Tak), IN 6971951 (class 38) and IN 6971952 (class 41)** | applications filed 2025-04-23, "Formalities Chk Pass" (registerkaro.in mirror, snapshot 2026-06-08) | broadcasting, online forums (38); entertainment, TV programming, education, electronic publication of videos (41) | **Unknown wording.** The mirror masks the word mark as "----" (it may be in Devanagari). A search for "Ek Sawal" returned it; the next numbers (6971953/54) are DANGAL, an Aaj Tak show. Probably a news-show title. **The Founder must open both in IP India (H1-27).** If either is SAWAL/EK SAWAL-based, that is a doubt and the name needs a decision. |
| ROZE, ROZE24, ROZEC, ROZDEN, ROZKADAI, ROZMILK, ROZIROTI (IN mirror) | various | food, cosmetics and others | different goods and different words |
| "Ek Sawal" (Amrita Pritam book; nazms by Niyaz Haidar and Iftikhar Arif on Rekhta); "Sawaal" (1982 Hindi film); "Aap Ke Sawal" podcast; "Seedha Sawal" (TV segment tag); BBC Sajha Sawal (Nepali programme) | literary/media titles | books, poems, film, podcast, TV | Different full phrases. "Sawal" (question) and "Ek Sawal" (a question) are ordinary Hindi/Urdu words. None is an app, and none uses "Roz Ek Sawal". |
| English "one question a day" apps (DailyQuestion iOS id1580603003, One Question a Day - Diary, DailyQ, TodayQuestion) and the "Daily GK Questions in Hindi" quiz app | live apps | journals / quiz | Share only the descriptive meaning, not the Hindi words. Our subtitle "Daily Question" is descriptive. QUESTION OF THE DAY (US sn 75586982) is an old filing; its status was not opened. |

- Google Play could not be searched in-store (no device or Play web search results for the
  exact phrase). The web searches above index Play and found no "Roz Ek Sawal" or "Ek Sawal" app.
  The uniqueness pre-check Addendum 1 ran similar searches on the same day with the same result.
- The name is not a famous brand, celebrity, franchise or character, in any language. It does not
  echo a film or song title (checked: "Sawaal" 1982 is a different word string).
- **Agent assessment.** "Roz Ek Sawal" means "one question every day" and describes the app, so
  any rights in it are narrow. That cuts both ways: low risk that we infringe, and little that we
  could protect. **Risk: low**, subject to H1-27 (especially IN 6971951/6971952). The agent is not
  a lawyer.
- The applicationId `com.vedroxlabs.roz_ek_sawal` follows the name. It is permanent after the first
  upload, so H1-27/H1-28 should be closed before any upload.

### 2. Assets and content
- `app/assets/` (43 files) and `ASSETS.md` are unchanged since attempt 1, so every file still has a
  row and the licences are the same (Original, and SIL OFL 1.1 for the four Noto files).
- New in the rename: two Android string resources (studio-original text) and redrawn store
  graphics. I viewed `store/feature-graphic.png` and screenshots en/06, en/07, hi/04 and hi/05: the
  only text is the new name, taglines and app screens, rendered with Noto (OFL) by
  `test_store/compose_store.py`; the art is the same original storyteller, chair and voice bars.
  No old name, no third-party marks. **OK**
- **Housekeeping (not blocking, owner asset-art / growth-publisher):**
  - `ASSETS.md` still has the "Baithak Voice" title, describes the asset-art feature-graphic draft
    with "बैठक वॉइस" / "Baithak Voice", and cites the `baithak_voice/permissions` channel (now
    `roz_ek_sawal/permissions`). Update these to the new name.
  - `art/tools/make_art.py` `feature_graphic()` still writes `store/feature-graphic.png` with
    "बैठक वॉइस" / "Baithak Voice". **Re-running it would overwrite the store graphic with the
    withdrawn name.** Point it at a draft path or update the text. `art/design/story-card.png` and
    `art/lib/theme/bv_palette.dart` also show the old name (reference only, not shipped).
  - `spec.md` lines 7, 19 and 60 still quote "Baithak Voice" (product-spec).

### 3. Dependencies
`pubspec.lock` is byte-identical to attempt 1 (`git diff 7ccea06 HEAD` is empty; 108 hosted
packages, `dbus` still transitive). `flutter` is not installed in this session, so
`flutter pub deps --style=compact` could not run again. The resolved set is fixed by the
unchanged lock file, so the attempt-1 classification (88 BSD, 15 MIT, 4 Apache-2.0, 1 MPL-2.0
`dbus`, Linux-only and absent from the Android AOT kernel) still applies. The root package was
renamed (`roz_ek_sawal`), which does not change any third-party package. **OK**

### 4. Notices and credits
`showLicensePage` is still reached from Settings → `StudioSettingsTiles` (`appName:
Strings.appName`, now "Roz Ek Sawal"). `registerFontLicenses()` is unchanged. The credits line
reads "Questions, icon and art are original to Roz Ek Sawal" / "… "रोज़ एक सवाल" के अपने हैं".
**OK**

### 5. Privacy policy and data safety
- Both policies changed only in the app name ("Roz Ek Sawal" / "रोज़ एक सवाल") and the Hindi
  phrase "हर दिन एक सवाल". AdMob / Google Mobile Ads SDK, the partner-sites link,
  `{{SUPPORT_EMAIL}}`, 18+ / not directed to children under 13 are all still present.
- `store/data-safety.md` changed only in the name and the merged permission
  `com.vedroxlabs.roz_ek_sawal.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`. It still matches the
  policy. **OK**
- The English US-state section is still **word-for-word identical** to float-rule's approved
  section (diffed today, 33 lines). **[HUMAN] H2-11** and **H2-12** still apply under the new name.

### 6. Store copy
- New name copy: "Roz Ek Sawal ("one question every day" in Hindi) asks one question a day…";
  in Hindi sentences the name is quoted and "हर दिन एक सवाल" is used for the plain phrase. No
  third-party brands, no "best"/"#1"/"most", no quiz/GK/exam wording, no health, financial or
  legal claims. **OK**
- **D1: still open (BLOCK).** See the verdict. Fix all four places, for example "365 questions,
  written for this app, in nine topics, each in Hindi and English" / "365 सवाल, इसी ऐप के लिए
  लिखे गए, नौ विषयों में, हर सवाल हिन्दी और अंग्रेज़ी में". Also update the matching copy note
  (line 121). Then re-run the uniqueness text score if required.

### 7. Open matters
No takedown, complaint, legal threat or regulator contact. **OK**

### Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-23, H1-24 (Baithak Voice): SUPERSEDED** by the rename. No action needed.
- **H1-27** (FOUNDER-INPUTS **F-39**): search USPTO, WIPO, TMview and **IP India (classes 9, 38,
  41)** for `roz ek sawal`, `रोज़ एक सवाल`, `ek sawal` / `एक सवाल` and `roz ek sawaal`. Open
  **IN 6971951 and IN 6971952** (T.V. Today Network, classes 38/41) and note their wording. Save
  screenshots to `apps/story-chair/research/`.
- **H1-28** (FOUNDER-INPUTS **F-40**): accept "Roz Ek Sawal" / "रोज़ एक सवाल" in writing, or order a
  rename. Agent view: low risk.
- **H2-11** (F-37) and **H2-12** (F-38): unchanged, now for Roz Ek Sawal.

None of these is a §6.4 one-way door; no `/escalate`.

### Re-screen (attempt 3)
After growth-publisher fixes D1: re-check the four "700" places and the copy note, and delta-check
`pubspec.lock`, assets and store. If only H1-27, H1-28, H2-11 and H2-12 remain, the verdict will be
"BLOCK on Founder items only".

---

# Attempt 1 (2026-12-06, Baithak Voice, kept for the record)

Screened: ed7eb2c, then delta-checked at HEAD 7ccea06 (branch `claude/project-thread-o8otn6`).
Between them: d85a439 renamed the Dart package and Android `namespace`/`applicationId` to
`baithak_voice` / `com.vedroxlabs.baithak_voice` (data-safety updated to match), and 9ba4adb
rewrote the "Good to know" block as "Before you start" / "शुरू करने से पहले" (re-checked under
section 6; "700" is still in the copy). `pubspec.lock`, assets, ASSETS.md and both policies
are unchanged. Inputs:
`app/` (pubspec, `pubspec.lock`, `lib/`, `assets/`, `android/` res), `ASSETS.md`,
`store/listing.md`, `store/privacy-policy.md`, `store/privacy-policy.hi.md`,
`store/data-safety.md`, store graphics, `concept.md`, `gates/uniqueness-precheck.md`,
`research/competitors.csv`.

## Verdict
**BLOCK.** There are two substantive findings:
1. **Name: a live app called "Baithak" exists in the same market** (Indian, Hindi/English, voice
   rooms). See section 1. The agent recommends a **rename** before any further store work.
2. **D1 (store copy, agent-fixable):** "More than 700 questions" overstates the content. The
   app ships 365 questions, each in two languages.

The usual human items also apply (H1-23, H1-24, H2-11, H2-12).

| Area | Result |
|---|---|
| 1. Name and trademark ("Baithak Voice" / "Baithak Voice: Daily Question" / "बैठक वॉइस: रोज़ एक सवाल") | **BLOCK. Open [HUMAN] H1-23, H1-24.** A live "Baithak" social voice-room app (India) was found. Agent view: moderate risk; **rename recommended**. |
| 2. Assets and content (Noto Sans + Noto Sans Devanagari, OFL; 730 question texts) | OK |
| 3. Dependencies | OK (108 hosted packages are BSD, MIT or Apache-2.0; `dbus` (MPL-2.0) is Linux only and is confirmed absent from the Android AOT kernel) |
| 4. Notices and credits | OK |
| 5. Privacy policy (English + Hindi) and data safety | OK, except **open [HUMAN] H2-11** (US-state section, identical to approved text) and **H2-12** (Hindi policy, fluent review) |
| 6. Store copy | **BLOCK D1** ("More than 700 questions") |
| 7. Open matters | OK (none) |

## 1. Name and trademark
### USPTO, WIPO Global Brand Database, EUIPO/TMview, IP India: **not searched by the agent**
Tried once each on 2026-12-06, no workaround attempted: USPTO and TMview returned only
JavaScript shells, WIPO returned a captcha page, and IP India's public search did not answer.
All four move to **[HUMAN] H1-23**. Evidence from web search and public mirrors (2026-12-06):

| Mark / name | Status | Goods | Relevance |
|---|---|---|---|
| BAITHAK VOICE | no record or app found | n/a | none |
| **"Baithak" app** (ByteBeetle Technology Private Limited, App Store id6744517080) | **live app**, v1.0 on 2025-07-03, latest 1.1.26; Social Networking, 13+ | Indian social app: Hindi and English chat rooms, **live voice rooms**, group chats, video calls | **High relevance.** The distinctive word is identical, the market is the same (Indian, Hindi/English) and the medium overlaps (voice). "Voice" in our name describes their feature too. The agent found no registered BAITHAK mark for this owner, and could not check IP India or Google Play. An Indian business can rely on passing off without a registration. |
| BAITHAK "Authentic Pakistani Cuisine" (UK00004255314, Z I Catering Ltd) | UK filing 2025-08-27 | classes 8/16/20/21/24/29/30/32/35/39/43: food and restaurant | different goods |
| MBA BAITHAK (device, IN 8009588) | pending, filed 2026-09-20 | 43: cafeterias | different goods |
| "The Baithak Cafe" (IndiaMART listing) | business | cafe | different goods |

### Web and Google Play
Searched 2026-12-06: `"Baithak Voice" app OR trademark`, `"Baithak" app Google Play audio OR
voice OR chat`, `"BAITHAK" trademark registered class 9 OR class 41 OR class 38`, `ByteBeetle
Technology Baithak app trademark`, `Baithak ByteBeetle Google Play "voice rooms" Hindi`,
`"Baithak" podcast OR audio stories OR "voice" India brand app android`. The uniqueness pre-check
(2026-12-05) searched only `"Baithak Voice"` and so did not surface the "Baithak" app.
- No app named "Baithak Voice". The "Baithak" social app above is the conflict.
- "Baithak" (a sitting room, a gathering) is an ordinary Hindi word. That narrows anyone's
  rights, but it is the dominant word in both names, and both target Hindi/English speakers
  with voice features.
- The name is not a famous brand, celebrity, franchise or character.

### Agent assessment
Our app is different (single-user recording, shared via the share sheet; theirs is live social
rooms). But a Hindi-speaking user searching Play for "Baithak" voice could reasonably connect
the two, and the other app was there first. **Risk: moderate.** Under "any doubt → don't ship"
this is a BLOCK. **Recommendation to the Orchestrator: order a rename now** (a two-way door
before launch). The new name should be re-checked by uniqueness and legal, including a search
of the bare distinctive word, not only the full title. If renamed, H1-23/H1-24 are superseded,
as was done for Mix Ledger.
- **The applicationId is now `com.vedroxlabs.baithak_voice`** (d85a439). Settle the name before
  any upload. The Play application ID cannot be changed after the first upload; if renamed,
  change the ID too (a neutral ID avoids baking a disputed name into it).

## 2. Assets and content
- Every file under `app/assets/` (43 files) has a row in `ASSETS.md`: 3 icon SVGs, 8 glyph SVGs
  plus their 1x/2.0x/3.0x PNG masks, 4 font files, 2 OFL texts, and `questions/en.json` and
  `questions/hi.json`. The mipmaps, `ic_notification.xml`, `bv_palette.dart` and the store
  graphics are also listed. All except the fonts are "Original (studio)". **OK**
- **Noto Sans Regular/Bold (v2.015) and Noto Sans Devanagari Regular/Bold (v2.007):** SIL OFL
  1.1. The sha256 hashes match ASSETS.md, and the fonts are unmodified with no Reserved Font
  Name. Both OFL texts are bundled and registered with `LicenseRegistry`
  (`registerFontLicenses()` in `main.dart`). **OK**
- Store-only fonts (`test_store/make_store_fonts.py`): these are Noto Sans copies with two
  DejaVu glyphs, written to the git-ignored `build/store_fonts/`. They are never bundled and not
  distributed. **OK**
- Questions: 365 ids in each language (the ids match, 9 decks). A sample read shows short,
  generic, original prompts ("Did you fly kites? Tell us about a kite day."). A grep for
  Storyworth, Remento, StoryCorps, film, music and brand names found none. Single short
  questions are not protectable expression, and ASSETS.md records that they were written fresh,
  not copied from published lists. **OK**
- Art: an original wingback-chair icon and an older-woman silhouette. No real person, no
  children. **OK**
- Housekeeping (not a gate item): the "Staging note" in ASSETS.md still says `app/` does not
  exist yet.

## 3. Dependencies
- `flutter pub deps --style=compact` was run on 2026-12-06 (Flutter 3.50.1, Dart 3.14.0), and
  each LICENSE was classified from the pub cache. **108 hosted packages: 88 BSD, 15 MIT**
  (`archive`, the audioplayers family, `flutter_tts`, `petitparser`, `posix`, `synchronized`,
  `uuid`, `xml`, `yaml`), **4 Apache-2.0** (`clock`, `fake_async`, `google_mobile_ads`,
  `material_color_utilities`) **and 1 MPL-2.0 (`dbus` 0.8.1)**. There is no GPL, AGPL, LGPL or
  unknown licence.
- **`dbus` (MPL-2.0)** comes in through `wakelock_plus`'s Linux plugin. I ran the same AOT
  `--tfa` kernel check as for ghar-register (entry `package:baithak_voice/main.dart`, the name in
  the working tree):
  - Android kernel: **0** `package:dbus/` references.
  - Linux kernel (control): 49 references.

  So it is not in the Android build. `audioplayers_linux` and `record_linux` (desktop) would
  need a new screen for a Linux build.
- Native Android: AndroidX, Kotlin and Play services ads (Apache-2.0 / Google terms). TTS and
  alarms use system APIs. **OK**

## 4. Notices and credits
Settings → `StudioSettingsTiles` → "Open-source licences" (`showLicensePage`) lists the Noto OFL
texts and the Material Icons CC BY 4.0 credit (`registerStudioLicenses()`). The Settings credits
line names both Noto fonts (OFL) and says "Questions, icon and art are original". `lib/` uses no
`Icons.*`, so that is accurate. Optional: add "Material Icons by Google (CC BY 4.0)" to the
credits line for consistency. **OK**

## 5. Privacy policy and data safety
- `store/privacy-policy.md` follows the template. It names Google AdMob / the Google Mobile Ads
  SDK, links the partner-sites policy and Google's Privacy Policy, and uses the
  `{{SUPPORT_EMAIL}}` / `{{Developer name}}` placeholders. It covers UMP, US states, DPDP and
  "not directed to children under 13" (18+). It has a full microphone section: recording only
  between Speak and Stop, no background recording, recordings stored locally, excluded from
  cloud backup, sent only via the share sheet, no transcription or voice analysis, and deletion
  routes. **OK**
- It matches `store/data-safety.md`: the same five SDK data types; voice recordings, name and
  user content "not collected" (share-sheet only); the same local data, backup rules and
  deletion routes; one banner at the end of My Stories, none in the first session, no
  interstitial or rewarded ads. **OK**
- **US-state section (English): word-for-word identical** to the approved float-rule text
  (diffed against cf907b2 and HEAD). **[HUMAN] H2-11.** Note for the reviewer: this is the first
  app that records audio. The approved sentence "The App does not collect or use sensitive
  personal information" relies on recordings never reaching us (they stay on the device, with
  no voice analysis). Please confirm that it still fits.
- **Hindi policy:** 13 sections, the same structure, and it says the English text governs. Its
  US-state section is a translation (byte-identical to ghar-register's), not approved text.
  **[HUMAN] H2-12:** a fluent Hindi review of the whole Hindi policy.

## 6. Store copy
- No third-party brands (no Storyworth, Remento, StoryCorps or messenger names; the copy says
  "the messaging apps already on your phone"), and no comparative claims. The new "Before you start" lines (no transcription, no computer voice,
  one banner, no purchases, offline use) make no legal claim. "best", "#1",
  "unique" and "most" do not occur. There are no health, therapy or memory-care claims (SC-13
  scan confirmed).
- **D1 (BLOCK, agent-fixable: growth-publisher).** The full description says "More than 700
  questions, written for this app, in nine topics … Each question is there in both Hindi and
  English", and the release notes say "from more than 700 questions in nine topics" (the Hindi
  says "700 से ज़्यादा सवाल"). The app has **365 distinct questions**, each in two languages
  (`questions_test`: 365 + 365, same ids). Counting translations as separate questions
  overstates the content, which is a misleading-metadata risk. Fix in all four places (en/hi
  description, en/hi release notes), for example "365 questions, written for this app, in nine
  topics, each in Hindi and English". Then re-run the uniqueness text score if required.

## 7. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-23:** search USPTO, WIPO, TMview and **IP India** for `baithak`, `baithak voice` and
  `बैठक`, and check whether ByteBeetle Technology Pvt Ltd (or anyone) has filed BAITHAK in
  classes 9/38/41/42/45. Look up the "Baithak" app on Google Play. Save screenshots to
  `apps/story-chair/research/`. *Superseded if the Orchestrator orders a rename.*
- **H1-24:** accept "Baithak Voice" in writing despite the "Baithak" voice-room app, or order a
  rename (the agent recommends a rename). *Superseded if renamed.*
- **H2-11:** confirm the English US-state section (identical to approved text), including the
  "sensitive personal information" sentence for a recording app.
- **H2-12:** fluent Hindi review of `store/privacy-policy.hi.md`, including the translated
  US-state section.

None of these is a §6.4 one-way door; no `/escalate`.

## Re-screen
Attempt 2: re-check the name (a new name gets a full name screen), the D1 fix, and H2-11/H2-12.
Delta-check `pubspec.lock` (re-run the `dbus` kernel check if it changes), assets and store.
