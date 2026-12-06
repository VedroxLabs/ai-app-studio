# Store listing: Roz Ek Sawal (`story-chair`)

Author: growth-publisher · Date: 2026-12-06 · Gates: QA PASS (2026-12-06, attempt 2, at c9373da); uniqueness PASS (attempt 1, judged the withdrawn name, so it must re-check the new name and this copy); legal BLOCK on the old name (H1-24, superseded by the rename; re-run needed); compliance missing. Renamed to Roz Ek Sawal 2026-12-06 (app commit 544f1ed, applicationId `com.vedroxlabs.roz_ek_sawal`)

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py story-chair` to report all four gates PASS (today: NO-SHIP), a public privacy-policy URL (English and Hindi, SC-12),
a support email, a fluent Hindi review of every Hindi text below and in the policy, and human
review of the US-state privacy section of `store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title), en-IN / en-US | Roz Ek Sawal: Daily Question | 28 / 30 chars |
| App name (title), hi-IN | रोज़ एक सवाल: आवाज़ में जवाब | 28 / 30 chars |
| Short description, en | One question a day. Answer in your own voice and send it to your family. | 72 / 80 chars |
| Short description, hi | हर दिन एक सवाल। अपनी आवाज़ में जवाब दें और परिवार को भेजें। | 59 / 80 chars |
| Category | App → Lifestyle (registry category) | |
| Tags | Family; Lifestyle; Audio recording (pick the closest matches from Play Console's fixed tag list at upload) | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source texts: `store/privacy-policy.md` (English) and `store/privacy-policy.hi.md` (Hindi, SC-12). The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to a placeholder; QA release-guard lists it) | public |
| Target audience | **18+ only** (Orchestrator instruction 2026-12-06: seniors 18+). Not in the Families programme. Adult storyteller, older-adult art, no children, toys, bedtime or "for kids" wording anywhere. Note for compliance: SC-14 in `gates/compliance-prebuild.md` says "16–17 and 18+"; 18+ only is the narrower declaration | |
| Contains ads | Yes (Google AdMob: one banner at the end of the My Stories list, never in the first session; no interstitial, app-open or rewarded ads) | |
| In-app purchases | No | |
| Website | none | |

Title choice (renamed 2026-12-06 from the withdrawn first name, per
`gates/uniqueness-precheck.md` Addendum 1): brand first, then what the app does in plain
words. The en title keeps the primary keyword as the plain-English meaning of the Hindi name;
the hi-IN title adds "आवाज़ में जवाब" (answer by voice) so it does not repeat the name. In
Hindi sentences the name is always in quotes ("रोज़ एक सवाल"), and the plain phrase "हर दिन
एक सवाल" is used for "a question a day" so the name never reads as an ordinary phrase. No
"quiz", "GK" or "exam" wording anywhere (Addendum 1). Binding pre-check rule
U1: "Story" never appears in either title (it occurs only in the descriptions and as the in-app
"My Stories" label). No "Memory", "Yaad", "Kahani", "Memoir", "Bedtime", "Tale" or "Bolo" in the
titles. No competitor names, no "alternative" wording, no superlatives, no "free" or "app"
filler.

Language plan: the listing is published as **en-IN** (default) with **hi-IN** and **en-US**
translations. en-US uses the English text unchanged (no British/US variant words except
"favourite", which does not occur in the copy).

## Full description, English (≤ 4000 chars)

Character count: 2,545 of 4,000.

```
Roz Ek Sawal ("one question every day" in Hindi) asks one question a day, and you answer it by speaking. No typing, no account, no sign-in. Your family hears the answer in your own voice.

Three taps
Tap Speak, tell your answer in your own way, tap Stop. Then tap Send and choose where it goes: your family group, one person, or anyone you like, through the messaging apps already on your phone. Nothing is ever sent unless you tap Send.

A question a day, in Hindi or English
More than 700 questions, written for this app, in nine topics: childhood home, school days, work life, weddings and customs, festivals, food and kitchen, music and radio days, places and journeys, and lessons for the family. Each question is there in both Hindi and English. Family members can add their own questions too, and those come first. Not today's question? Tap Another question.

Made for easy reading
• Very large text and big buttons, at least 64 dp tall
• Strong contrast: deep maroon on warm ivory
• Listen reads the question aloud with your phone's voice
• Every button has a word on it, not only a picture

A picture card with each answer
Each recording can go with a picture card showing the question, the date and the storyteller's first name, so the family knows what the answer is about. You can switch the card off in Settings.

My Stories
Every answer is kept on your phone, newest first. Play it again, send it again, or delete it. Send all puts every recording in one file to share with the family.

Your recordings, on your phone
Recordings stay on your phone until you choose to send them. The microphone works only while you are recording an answer, and the app tells you before it asks for the microphone. If you leave the app, a call comes in or the screen turns off, the recording stops and is saved. Recordings are not copied to cloud backup, so use Send all to keep a copy with your family. Delete one story or all recordings at any time.

A family member can set it up
The first screen asks for the language. Then a family member can add the storyteller's first name, choose topics, add questions and set a daily reminder. Everything is optional and the reminder is off unless you turn it on.

Before you start
• Your recording is the answer: nothing is turned into text and no computer voice speaks for you.
• Costs nothing. A single banner may show at the bottom of the My Stories list, never during your first session. No pop-up or video ads, no purchases.
• Questions, recording and playback need no internet; only the banner does.
```

## Full description, Hindi (≤ 4000 chars)

Character count: 2,459 of 4,000 (Unicode code points). **Needs the fluent Hindi review before upload.**

```
"रोज़ एक सवाल" आपसे हर दिन एक सवाल पूछता है, और आप बोलकर जवाब देते हैं। न टाइप करना, न खाता, न साइन-इन। आपका परिवार जवाब आपकी अपनी आवाज़ में सुनता है।

तीन बार छूना
"बोलें" दबाएँ, अपने ढंग से जवाब दें, "रोकें" दबाएँ। फिर "भेजें" दबाएँ और चुनें कि कहाँ भेजना है: परिवार का ग्रुप, कोई एक व्यक्ति, या जिसे भी आप चाहें, आपके फ़ोन में पहले से मौजूद मैसेज ऐप से। जब तक आप "भेजें" न दबाएँ, कुछ भी नहीं भेजा जाता।

हर दिन एक सवाल, हिन्दी या अंग्रेज़ी में
700 से ज़्यादा सवाल, इसी ऐप के लिए लिखे गए, नौ विषयों में: बचपन का घर, स्कूल के दिन, काम-काज, शादियाँ और रीति-रिवाज, त्योहार, खाना और रसोई, संगीत और रेडियो के दिन, जगहें और यात्राएँ, और परिवार के लिए सीख। हर सवाल हिन्दी और अंग्रेज़ी दोनों में है। परिवार के लोग अपने सवाल भी जोड़ सकते हैं, और वे पहले आते हैं। आज का सवाल पसंद नहीं? "दूसरा सवाल" दबाएँ।

आसानी से पढ़ने के लिए
• बहुत बड़े अक्षर और बड़े बटन
• साफ़ रंग: गर्म हाथीदाँत रंग पर गहरा मैरून
• "सुनें" दबाने पर फ़ोन की आवाज़ सवाल पढ़कर सुनाती है
• हर बटन पर शब्द लिखा है, सिर्फ़ चित्र नहीं

हर जवाब के साथ तस्वीर वाला कार्ड
हर रिकॉर्डिंग के साथ एक तस्वीर वाला कार्ड जा सकता है, जिसमें सवाल, तारीख़ और कहने वाले का पहला नाम होता है, ताकि परिवार को पता चले कि जवाब किस बारे में है। सेटिंग में कार्ड बंद किया जा सकता है।

मेरी कहानियाँ
हर जवाब आपके फ़ोन में रहता है, सबसे नया सबसे ऊपर। फिर से चलाएँ, फिर से भेजें या मिटाएँ। "सब भेजें" सारी रिकॉर्डिंग एक फ़ाइल में परिवार को भेज देता है।

आपकी रिकॉर्डिंग, आपके फ़ोन में
रिकॉर्डिंग आपके फ़ोन में ही रहती हैं, जब तक आप उन्हें ख़ुद न भेजें। माइक्रोफ़ोन सिर्फ़ तभी चलता है जब आप जवाब रिकॉर्ड कर रहे हों, और माइक्रोफ़ोन की अनुमति माँगने से पहले ऐप आपको बताता है। अगर आप ऐप से बाहर जाएँ, कॉल आए या स्क्रीन बंद हो जाए, तो रिकॉर्डिंग रुककर सहेज ली जाती है। रिकॉर्डिंग क्लाउड बैकअप में नहीं जातीं, इसलिए परिवार के पास कॉपी रखने के लिए "सब भेजें" का इस्तेमाल करें। कोई एक कहानी या सारी रिकॉर्डिंग कभी भी मिटाई जा सकती हैं।

परिवार का कोई सदस्य तैयार कर सकता है
पहली स्क्रीन पर भाषा चुनें। फिर परिवार का कोई सदस्य कहने वाले का पहला नाम, विषय, अपने सवाल और रोज़ की सूचना का समय चुन सकता है। सब कुछ अपनी मर्ज़ी से है, और सूचना तभी चालू होती है जब आप उसे चालू करें।

शुरू करने से पहले
• आपकी रिकॉर्डिंग ही जवाब है: कुछ भी लिखाई में नहीं बदलता, और कोई मशीनी आवाज़ आपकी जगह नहीं बोलती।
• कोई ख़र्च नहीं। "मेरी कहानियाँ" सूची के नीचे सिर्फ़ एक बैनर आ सकता है, पहली बार इस्तेमाल में कभी नहीं। बीच में खुलने वाले या वीडियो विज्ञापन नहीं, कोई ख़रीदारी नहीं।
• सवाल, रिकॉर्डिंग और सुनना बिना इंटरनेट के; इंटरनेट सिर्फ़ बैनर के लिए।
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `assets/questions/{en,hi}.json`, the spec, ASSETS.md and
  `gates/qa.md` (attempts 1 and 2). Every claim maps to shipped, tested behaviour:
  - three taps Speak → Stop → Send to the system share sheet, no send without a tap: AC1,
    SC-6, `flows_test` "three taps" and "nothing is shared without a Send tap"; screenshots
    01–03;
  - "More than 700 questions … nine topics … both Hindi and English": 365 + 365 with the
    same ids (`questions_test`), the nine deck names are `Strings.deckName`; own questions
    first (`question.dart` queue rules); Another question: Today screen;
  - large text, ≥ 64 dp buttons, contrast, Listen via system TTS, glyph + label: AC2,
    `layout_test`, theme tokens, ASSETS.md "always paired with a text label". "AAA" is not
    claimed in the copy; "Strong contrast" only;
  - picture card with question, date, optional first name, switchable: `CardData`,
    `includeCard` setting, `flows_test` "picture card can be switched off"; screenshot 04;
  - My Stories newest first, play, re-send, delete, Send all zip: AC6, AC8, `store_test`,
    `flows_test` My Stories group; screenshot 05;
  - the privacy claim is the exact SC-13 sentence "Recordings stay on your phone until you
    choose to send them." (also `Strings.privacyLine`); mic explanation before the dialog:
    SC-2, screenshot 06; auto stop and save on leaving, calls, screen-off: SC-3, AC4,
    `qa_mic_start_race_test`; cloud-backup exclusion: SC-7, `data_extraction_rules.xml`,
    `backup_rules.xml`; deletion: SC-8;
  - setup by a family member, all optional, reminder off by default: spec screen 2, SC-9;
    screenshot 07;
  - offline: QA "no network calls in app code"; ads: SC-10, `my_stories_screen.dart`
    (`ContentBanner` after the backup note), no banner in the first session (`flows_test`
    "first session: no banner on My Stories"). The copy says "at the end of the My Stories
    list" because QA notes the banner is inline, not anchored;
  - "does not turn speech into text and has no artificial voices": U2 (no transcription, no
    AI, no voice cloning). The word "AI" is not used (SC-13).
- **SC-13 word scan** (title, short and full descriptions in both languages, release notes,
  screenshot captions, feature graphic): no dementia, Alzheimer, memory loss, memory care,
  cognitive, brain, therapy, AI, secure, encrypted, WhatsApp or any messenger brand, bedtime,
  kids. "Memory/memories", "Yaad" and "Kahani" in titles: none. Messaging is described as
  "the messaging apps already on your phone" (SC-13 F53). No health or wellbeing benefit
  claim.
- **Uniqueness pre-check conditions:** "Story" only in descriptions ("My Stories", "Delete
  one story"), never in a title (U1). No Storyworth, Remento, StoryCorps or other competitor
  names and no "alternative" keyword (legal note). No book, account or cloud claims (U3). No
  children, toys, cartoon art or bedtime wording; grandchildren are not mentioned at all
  (U5). The three-tap loop leads the description (U6).
- **No unverifiable superlatives:** "best", "#1", "first" (except "The first screen"), "only"
  (except factual limits: "only while you are recording", "not only a picture"), "unique",
  "most" do not occur in the English copy.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full English description; full English title for name ratios), measured
2026-12-06. Name ratios re-measured for "Roz Ek Sawal: Daily Question" after the rename: max
0.47 (Storied: Family History), then 0.33 (Flyaway Ticket), 0.30 (Round Repeat), 0.29 (Ghar
Register, SpeakDiary); the table's text cosines are pre-rename (the copy changed only in the
name). Thresholds: 0.30 own portfolio, 0.40 store, name 0.85.

| Compared with | Text cosine | Name ratio |
|---|---|---|
| float-rule / hook-across listings | 0.179 / 0.176 | 0.25 / 0.34 |
| ghar-register listing (batch sibling, also Hindi/English) | 0.253 (re-measured after its listing was written) | 0.24 |
| meterless / shaping-steps / mix-ledger / round-repeat / pinhole-bench / yarn-runway listings | ≤ 0.136 | ≤ 0.31 |
| boiler-shift / host-folio / cable-harp / flyaway-ticket concept.md | ≤ 0.111 | ≤ 0.31 |
| Registry rows of other apps (all fields) | ≤ 0.070 (ghar-register) | ≤ 0.34 (boiler-shift) |
| Storied: Family History | 0.161 | 0.46 |
| Corrido / Storyworth / HereAfter AI | ≤ 0.120 | ≤ 0.11 |
| Talk to Koe / SpeakDiary / Remento | ≤ 0.082 | ≤ 0.46 (SpeakDiary) |

`python3 scripts/similarity_check.py` on a listing.md scores 0.000 because it parses
concept-brief fields; the table applies the same functions to the listing text directly (as
for meterless). Competitor rows are one-line summaries, so treat those scores as indicative.

## Keywords

Primary: **daily question** ·
Secondary: **life story questions**, **family voice recording**, **Hindi questions for
parents**, **record your voice**, **family history** (descriptive only; no genealogy features)

Research (2026-12-06, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings: the suggest endpoint returns nothing through the egress proxy). Substitutes:
  `research/competitors.csv`, the registry keywords (`senior grandparents life stories daily
  question voice recording family share hindi`) and the pre-check's web searches (2026-12-05).
- Competitor titles crowd "Story…", "family history", "voice diary" and "AI". We stay out of
  "Story" in the title (U1) and out of "diary"/"journal" (Koe, SpeakDiary). "Grandparents" is
  avoided as a keyword because store searches with it return children's bedtime-story apps
  (pre-check name ruling 1).
- Hindi users search in both scripts; the hi-IN title is the Devanagari name "रोज़ एक सवाल"
  and the en titles carry the Latin "Roz Ek Sawal". Recheck with Play
  search on a device once the Play Console account exists and adjust description wording (not
  the titles) if a phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB; pHash
  `9b9934c666646733`, distance ≥ 30 to every own icon).
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB), redrawn 2026-12-06 for the
  Roz Ek Sawal name (same layout as the previous draft) by
  `app/test_store/compose_store.py` from the asset-art references (palette, storyteller
  silhouette, voice bars and text renderer imported from `art/tools/make_art.py`). Warm ivory
  ground; in the centre a deep-maroon arch (a sitting-room doorway, as on the story card) with
  the older woman seated in the marigold wingback under ivory voice bars; the name "रोज़ एक /
  सवाल" and "हर दिन एक सवाल, / अपनी आवाज़ में जवाब" to the left, "Roz Ek / Sawal" and "One
  question a day, / in your own voice" to the
  right, a marigold voice-bar strip under each. **Not** the dark-ground / text-left /
  icon-right layout (hook-across, round-repeat, yarn-runway), and not the art-left / text-right
  split used by ghar-register, mix-ledger, shaping-steps, float-rule, host-folio and the
  asset-art first draft (which mirrored Ghar Register's bilingual art-left layout closely). No
  children, no "Story" in the graphic.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), two localized sets:
  `store/screenshots/en/` (en-IN, en-US) and `store/screenshots/hi/` (hi-IN). Each is a real
  app screen in a rounded maroon frame under a maroon caption band with the storyteller
  silhouette, following `art/design/screenshot-direction.png`. Captions (en / hi; Hindi needs
  the fluent review):
  1. `01-today.png`: Today, "When did your family first get a radio, and where was it kept?",
     Listen, Speak, Another question, My Stories. "A question a day, in your own voice" /
     "हर दिन एक सवाल, अपनी आवाज़ में".
  2. `02-recording.png`: "● Recording" banner, question, "Time: 02:14", Stop. "Tap Speak and
     tell it your way" / ""बोलें" दबाएँ और अपने ढंग से बताएँ".
  3. `03-saved.png`: "Saved ✓", Play, Send, Record again, Done. "Send it to the family group" /
     "परिवार के ग्रुप में भेजें".
  4. `04-card.png`: the picture card as sent (bilingual question, voice bars, "— Kamla · 7
     December 2026"). "A picture card goes with each answer" / "हर जवाब के साथ एक तस्वीर वाला
     कार्ड".
  5. `05-my-stories.png`: My Stories with Send all and four earlier answers (shipped deck
     questions), no ad slot. "Every answer stays on your phone" / "हर जवाब आपके फ़ोन में ही
     रहता है".
  6. `06-mic-explain.png`: "Before you speak" explanation, privacy line, Continue / Not now.
     "The microphone works only while you record" / "माइक्रोफ़ोन सिर्फ़ रिकॉर्डिंग के समय चलता
     है". Also usable for the Play microphone-permission review.
  7. `07-setup.png`: Getting ready, first name "Kamla", question topics. "A family member can
     set it up" / "परिवार का कोई सदस्य इसे तैयार कर सकता है".
- Data in the shots: shipped deck questions only (q016 today; q026, q032, q008, q001
  answered); the storyteller name "Kamla" and the dates (3–7 Dec 2026) are demo data. No real
  person, no messenger brand, no children.
- How they are made (regenerate from `apps/story-chair/app`):
  1. `python3 test_store/make_store_fonts.py` (once; needs fontTools). The bundled Noto Sans
     lacks "●" and "✓"; a phone draws them from its fallback fonts, so this writes Noto Sans
     copies with those two glyphs from DejaVu Sans to `build/store_fonts/` (git-ignored,
     never shipped).
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 15 s). It pumps the real `StudioApp` with the fakes from
     `test/helpers.dart` (no microphone, recorder, share sheet or ads SDK is touched; the ads
     service is never initialised, so no ad slot appears) and writes raw captures to
     `build/store_raw/{en,hi}/`. The card is painted by the app's own `paintStoryCard`.
  3. `python3 test_store/compose_store.py` frames the captures and draws the feature graphic.
  The harness sits outside `test/`, so the QA suite is unchanged; `flutter analyze test_store`
  is clean and `dart format` reports 0 changed. No file under `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Play allows 2–8 phone
  screenshots per language; upload all 7.
- Cosmetic notes for `flutter-builder` (not gate items): the "Saved" tick glyph renders black
  (`GlyphIcon` without a colour on the Saved screen) while every other glyph is maroon; the
  Recording screen leaves the lower half empty on a 1080×1920 phone.

## Content rating (IARC questionnaire answers)
Category: App (not a game), Lifestyle.
Violence: none · Fear: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none · Crude humour: none · User interaction: **no** in-app interaction between users
(no chat, accounts, feeds or uploads; recordings leave only through the system share sheet to
apps the user picks, which is not in-app sharing with other users of this app) ·
Shares location: no · Digital purchases: no · Contains ads: yes (max ad content rating **G**
required by SC-10; studio_core is still PG, platform-core request 03 pending). Compliance-gate
to confirm the "user interaction" answer for a voice-recording app. Expected result: Everyone /
PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md` and
`store/privacy-policy.hi.md`.

## Release notes (v1.0.0)
```
Initial release.
• One question a day in Hindi or English, from more than 700 questions in nine topics.
• Speak, Stop, Send: answer in your own voice and share it with your family.
• A picture card with each answer; My Stories keeps every answer on your phone.
• Large text, big buttons, Listen reads the question aloud. Works offline.
```
335 of 500 characters (Hindi: 328 of 500).

```
पहला संस्करण।
• हर दिन एक सवाल, हिन्दी या अंग्रेज़ी में, नौ विषयों के 700 से ज़्यादा सवालों में से।
• बोलें, रोकें, भेजें: अपनी आवाज़ में जवाब दें और परिवार को भेजें।
• हर जवाब के साथ तस्वीर वाला कार्ड; "मेरी कहानियाँ" हर जवाब आपके फ़ोन में रखता है।
• बड़े अक्षर, बड़े बटन, "सुनें" सवाल पढ़कर सुनाता है। बिना इंटरनेट के चलता है।
```

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting in English and Hindi (#5), AdMob (#2, banner unit and the US-states
message in Privacy & messaging) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as ghar-register** (the other Hindi/English
app of this batch), per the release spacing rule.

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Compliance: this Data
   safety draft, the 12-permission release manifest, SC-14 audience (18+ declared), max ad
   content rating G. Uniqueness: icon hash, this listing's text and the new feature graphic.
   Legal: trademark search for "Roz Ek Sawal" / "रोज़ एक सवाल" (classes 9, 38, 41; uniqueness-precheck Addendum 1).
2. Fluent Hindi review: hi-IN title, short and full description, release notes, screenshot
   captions, feature graphic text, `privacy-policy.hi.md`, and the in-app Hindi decks (ASSETS.md).
3. Public privacy-policy URL (English and Hindi): in this table, in the release build's
   `PRIVACY_POLICY_URL`, and in Play Console.
4. Support email and developer name in both policies.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md` (word for word the float-rule section approved 2026-12-02; checked with
   a diff) and of its Hindi translation.
6. Real AdMob app and banner unit IDs injected in release CI (QA release-guard).
7. QA's owed device checks (mic path and its screen capture for the Play microphone
   declaration, call and screen-off stop, reminder after reboot, Devanagari on device and in
   the notification).
