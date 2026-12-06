---
gate: legal
app: story-chair
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-06
attempt: 1
---

# Legal gate: Baithak Voice (`story-chair`) (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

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
