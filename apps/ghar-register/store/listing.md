# Store listing: Ghar Register (`ghar-register`)

Author: growth-publisher · Date: 2026-12-06 · Gates: QA PASS (2026-12-06, attempt 2, at 1c151f4); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py ghar-register` to report all four gates PASS (today: QA PASS,
compliance/uniqueness/legal MISSING), a public privacy-policy URL (Hindi and English, GR-10),
a support email, a fluent Hindi review of every Hindi text below, in the screenshots and in
the policy, and human review of the US-state privacy section of `store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title), **hi-IN (default listing)** | घर रजिस्टर: दूध, बाई का हिसाब | 29 / 30 chars |
| App name (title), en-IN / en-US | Ghar Register: Doodh, Bai Bill | 30 / 30 chars |
| Short description, hi | दूध, अख़बार, बाई का रोज़ का हिसाब। महीने के आख़िर में वेंडर का बिल मिलाएँ। | 74 / 80 chars |
| Short description, en | Check the milk, paper and help bills against your own daily register. | 69 / 80 chars |
| Category | App → House & Home (GR-2) | |
| Financial features declaration | "My app doesn't provide any financial features" (GR-2) | |
| Tags | House & Home; Productivity; Calendar/planner (pick the closest matches from Play Console's fixed tag list at upload; no Finance tags) | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source texts: `store/privacy-policy.md` (English) and `store/privacy-policy.hi.md` (Hindi, GR-10). The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (QA release-guard lists the placeholder) | public |
| Target audience | **18+** (GR-10: adult heads of household). Not in the Families programme. No characters, mascots or child-directed wording | |
| Contains ads | Yes (Google AdMob: a banner on Aaj and Vendors after the first session; one opt-in rewarded ad behind an offer sheet to make the year PDF; no interstitial; nothing in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: the pre-check (name ruling) **requires** a Hindi/English descriptive subtitle
that names doorstep services, because "ghar ki registry" reads as property registration. Both
titles name milk (दूध / Doodh) and the household help (बाई / Bai) plus the bill (हिसाब / Bill).
"Ghar Register: Doodh, Bai ka Hisaab", the pre-check's example, is 35 characters, so the
English title shortens it to "Doodh, Bai Bill" and the Hindi title keeps "दूध, बाई का हिसाब".
No property, government, "Sarkari", registry or seal wording. No superlatives, no "free",
"app" or "khata".

Language plan: **hi-IN is the default listing** (Hindi-first, mass-market India), with **en-IN**
and **en-US** translations (en-US uses the English text unchanged).

## Full description, Hindi (default; ≤ 4000 chars)

Character count: 2,241 of 4,000 (Unicode code points). **Needs the fluent Hindi review before upload.**

```
महीने के आख़िर में दूधवाला, अख़बार वाला या बाई जितना माँगे, घर रजिस्टर उसे आपके रजिस्टर से मिलाता है। रकम लिखिए, और फ़र्क़ के साथ वे दिन देखिए जिनसे फ़र्क़ आया: कब दूध नहीं आया, कब छुट्टी थी, कब रेट बदला।

हिसाब मिलाएँ
वेंडर चुनें, उसकी माँगी रकम लिखें। ऐप रजिस्टर का जोड़, फ़र्क़ और हर बदले हुए दिन का ₹ असर दिखाता है। अगर वेंडर ने हर दिन रोज़ जैसा गिना है, या पूरे महीने एक ही रेट लगाया है, तो ऐप यह भी बता देता है। हिसाब निपटाकर एक हिसाब कार्ड बनाएँ और फ़ोन के शेयर मेन्यू से वेंडर या परिवार को भेजें। "Paid ✓" लेबल सिर्फ़ आपके लिए एक निशान है।

बाहर जा रहे हैं?
तारीख़ें चुनें, वेंडर पर टिक करें, एक बार "मार्क करें" दबाएँ: उन सब दिनों में वे वेंडर छुट्टी पर गिने जाएँगे। ग़लती हो तो "वापस लें"।

रोज़ का दिन अपने आप भरा
"आज" स्क्रीन पर हर वेंडर पहले से रोज़ जैसा भरा रहता है। आम दिन कुछ नहीं दबाना पड़ता; ऐप न खोलें तब भी वह दिन रोज़ जैसा गिना जाता है। बदलाव हो तो एक टैप: − / +, "नहीं आया" या "छुट्टी"। पिछले 7 दिन ऊपर की पट्टी से ठीक करें।

हर सेवा का अपना हिसाब
12 तैयार सेवाएँ: दूध, अख़बार, बाई, खाना, प्रेस, पानी कैन, दही, टिफ़िन, ड्राइवर, गार्ड, कचरा और अन्य। हर सेवा तीन में से एक तरह गिनी जाती है:
• मात्रा रोज़ (जैसे 1 लीटर दूध)
• गिनती (जैसे अख़बार, पानी की कैन)
• हाज़िरी (जैसे बाई, खाना बनाने वाले), महीने की रकम और छुट्टी के माफ़ दिनों के साथ
महीने के बीच रेट बदले तो उस तारीख़ से नया रेट, बिल दोनों हिस्सों में बँट जाता है।

महीना एक नज़र में
हर वेंडर का पूरा महीना, हर दिन के निशान के साथ। किसी भी दिन पर टैप करके बदलें।

साल का PDF
साल के हर वेंडर का एक पेज: हर महीने का रजिस्टर और निपटारा। सेटिंग में एक छोटा विज्ञापन देखकर बनाएँ; विज्ञापन से पहले ऐप बताता है कि क्या मिलेगा, "अभी नहीं" भी चुन सकते हैं।

हिन्दी और अंग्रेज़ी
पूरा ऐप हिन्दी और अंग्रेज़ी में। चाहें तो अंक १२३ में दिखाएँ। बड़े बटन, बड़े अक्षरों में भी ठीक।

जानने की बातें
• कोई अकाउंट नहीं, कोई लॉगिन नहीं। आपका रजिस्टर हमारे पास कभी नहीं आता।
• बिना इंटरनेट के चलता है। विज्ञापनों के लिए इंटरनेट चाहिए।
• रोज़ याद दिलाने वाली सूचना तभी चालू होती है जब आप चालू करें।
• यह पैसे भेजने या लेने का ऐप नहीं है; यह सिर्फ़ गिनती और हिसाब मिलाने के लिए है।
• मुफ़्त, विज्ञापनों के साथ। पहली बार इस्तेमाल में कोई विज्ञापन नहीं। उसके बाद "आज" और "वेंडर" स्क्रीन पर नीचे एक बैनर दिख सकता है। साल का PDF बनाने के लिए विज्ञापन सिर्फ़ आपके चुनने पर। कुछ ख़रीदना नहीं।
```

## Full description, English (≤ 4000 chars)

Character count: 2,472 of 4,000.

```
At month end, Ghar Register checks what the milkman, the paper man or your household help asks for against your own register. Type the amount and see the difference, with the days that explain it: when the milk didn't come, when there was a leave, when the rate changed.

Check the bill
Pick a vendor and type the amount they ask. The app shows the register total, the difference and the ₹ effect of every changed day. It also tells you when the vendor counted every day as usual, or used one rate for the whole month. Settle the month, make a Hisaab card and send it to the vendor or the family with your phone's share menu. The "Paid ✓" label is only a note for you.

Going away?
Pick the dates, tick the vendors, tap Mark once: every one of those days is a leave for them. Made a mistake? Tap Undo.

Every usual day is already filled in
On the Aaj screen each vendor is pre-filled with the usual entry. A normal day needs no taps, and a day you never open the app still counts as usual. When something changes, it is one tap: − / +, Didn't come or Leave. Fix the last 7 days from the strip at the top.

Each service, its own way
12 ready services: milk, newspaper, household help, cook, ironing, water can, curd, tiffin, driver, guard, garbage and other. Each one is counted in one of three ways:
• quantity per day (for example 1 L of milk)
• count (for example newspapers, water cans)
• presence (for example household help or a cook), with a monthly amount and free leave days
If the rate changes mid-month, the new rate applies from that date and the bill splits in two.

The month at a glance
Each vendor's whole month, with the mark for every day. Tap any day to change it.

Year PDF
One page per vendor for the year: each month's register and what was settled. Make it in Settings by watching a short ad; before the ad, the app says what you get, and you can choose Not now.

Hindi and English
The whole app is in Hindi and English, with the option to show numbers as १२३. Big buttons, and it works with large text.

Good to know
• No account, no login. We never receive your register.
• Works offline. Ads need a connection.
• The daily reminder is on only if you turn it on.
• This is not an app for sending or receiving money; it only counts and checks the bill.
• Free, with ads. No ads in your first session. After that, a banner can appear at the bottom of the Aaj and Vendors screens. The ad for the year PDF plays only when you choose it. Nothing to buy.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/l10n/app_{hi,en}.arb`, `assets/presets.json`, `lib/app/strings.dart`, the
  spec and `gates/qa.md` (attempts 1 and 2). Every claim maps to shipped, tested behaviour:
  - Hisaab check (register total, vendor amount, difference, every non-usual and rate-change
    day with ₹ effect, both hints): AC5, `app_flow_test` "shows the difference and the days
    that explain it", `qa_bill_arithmetic_test`; screenshot 02;
  - settle → Hisaab card → share through the system chooser, cache file removed, "Paid ✓" a
    label only: AC6, GR-2, GR-7, `app_flow_test` "settle, share the card…"; screenshot 03;
  - range marking in one action with undo: AC3, U2, `app_flow_test` "Away marks a range…";
    screenshot 04;
  - zero-tap day, unopened days count as usual, one-tap exceptions, 7-day strip: AC1, AC2,
    U1; screenshot 01;
  - 12 presets and three shapes, free leave days, mid-month rate split: spec screen 2,
    `presets.json`, AC4; screenshots 06, 07;
  - Month grid: spec screen 6; screenshot 05;
  - year PDF behind the rewarded offer sheet with Not now: GR-6, QA D1/D2 fixes
    (`rewarded_offer.dart`, `qa_rewarded_test`). The copy does not promise an ad every time:
    QA notes the PDF is made without an ad in the first session or when consent blocks ads;
  - Hindi/English, Hindi numerals, large text: AC11, QA 2.0× sweeps;
  - privacy line is the exact GR-8 wording "No account, no login. We never receive your
    register." / "कोई अकाउंट नहीं, कोई लॉगिन नहीं। आपका रजिस्टर हमारे पास कभी नहीं आता।"
    (`privacyLine`). No "data never leaves your phone" claim (Auto Backup is on, GR-8);
  - reminder off by default: GR-9, QA; offline: QA "no network code of our own";
  - ads: banner on Aaj and Vendors only, none in the first session, no interstitial: AC9,
    `ads_test`, `qa_flow_test`.
- **Leads with the bill check and range marking**, not "track milk and maid" (pre-check
  condition 1). The zero-tap day comes third.
- **GR-2 / scope word scan** (titles, short and full descriptions in both languages, release
  notes, screenshot captions): no "payment app", "UPI", "wallet", "khata", "finance",
  "salary", "loan", "EMI", "udhaar", "dues", "advance", "balance", "payroll". The one money
  sentence is a disclaimer ("not an app for sending or receiving money"). No
  government/property/registry wording.
- **No third-party names:** no competitor app names (Doorbell, YesBill, Milk Diary, MilkBook,
  DudhHisaab, AttendAssist) and no messenger brands. "PDF" is a generic format name.
- **No unverifiable superlatives:** "best", "#1", "first" (except "first session"), "only"
  (except factual limits: "only a note", "only if you turn it on", "only counts", "only when
  you choose it"), "unique", "most" do not occur in the English copy.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full English description; full English title for name ratios), measured 2026-12-06.
Thresholds: 0.30 own portfolio, 0.40 store, name 0.85.

| Compared with | Text cosine | Name ratio |
|---|---|---|
| story-chair listing (Baithak Voice, batch sibling, also Hindi/English) | 0.253 | 0.37 |
| hook-across / float-rule / mix-ledger / meterless listings | ≤ 0.185 | ≤ 0.36 |
| round-repeat / pinhole-bench / shaping-steps / yarn-runway listings | ≤ 0.148 | ≤ 0.37 |
| boiler-shift / host-folio / cable-harp / flyaway-ticket concept.md | ≤ 0.146 | ≤ 0.25 |
| Registry rows of other apps (all fields) | ≤ 0.068 (story-chair) | ≤ 0.30 (host-folio) |
| Milk Diary & Daily Grocery / AttendAssist | ≤ 0.098 | ≤ 0.38 (AttendAssist) |
| YesBill / Doorbell / DudhHisaab / Milk Diary Pro / MilkBook | ≤ 0.078 | ≤ 0.35 |

Competitor rows are one-line summaries in `research/competitors.csv`, so treat those scores as
indicative.

## Keywords

Primary: **doodh hisaab** ·
Secondary: **milk bill check**, **maid attendance** (descriptive; the copy says "household
help"), **doodh wala hisaab**, **monthly household register**, **बाई का हिसाब**

Research (2026-12-06, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings). Substitutes: `research/competitors.csv` (Milk Diary, MilkBook, Milk Diary
  Pro, DudhHisaab, AttendAssist, Doorbell, YesBill titles and keywords), the registry keywords
  and the pre-check's web searches (2026-12-05).
- Seller-side apps own "milk diary", "milk book", "dairy khata" and "milk business". We avoid
  those and "khata" (GR-2) and target the household side: "hisaab", "bill check", "doodh",
  "bai". Hindi and Hinglish variants are both searched; the hi-IN title carries "दूध, बाई का
  हिसाब" and the en title "Doodh, Bai Bill".
- Recheck with Play search on a device once the Play Console account exists and adjust
  description wording (not the titles) if a phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, ASSETS.md; pHash `b1cfce3031c331ce`, nearest
  own icon meterless at 14, minimum 12: PASS).
- Feature graphic 1024×500: `store/feature-graphic.png`, asset-art's final graphic, used
  unchanged: cream ruled page, large milk can and tick column at left, "घर रजिस्टर" / "Ghar
  Register" in ink blue at right, "दूध, अख़बार, बाई · रोज़ का हिसाब" and "Bill check ✓". Light
  ground, so not the dark-ground / text-left / icon-right layout; no icon tile, phone frame,
  ₹, emblem or government styling. Baithak Voice's graphic was redrawn on the same day so the
  two Hindi/English batch siblings no longer share the bilingual art-left layout.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), two localized sets:
  `store/screenshots/hi/` (hi-IN, default) and `store/screenshots/en/` (en-IN, en-US). Each is a
  real app screen in a rounded ink-blue frame on a ruled register page with a green tick and a
  two-line caption (drawn with asset-art's `ruled`, `tick` and `mtext` helpers). Captions (hi /
  en; Hindi needs the fluent review):
  1. `01-aaj.png`: Aaj on 31 Dec, 7-day strip, Doodh 1 L (usual), Akhbaar "Didn't come",
     Bai present. "रोज़ का दिन अपने आप भरा / बस बदलाव पर एक टैप" · "Every usual day is filled in /
     One tap only when it changes".
  2. `02-hisaab-check.png`: Doodh December: register ₹1,966, vendor asks ₹2028, difference
     +₹62, hint "Vendor counted every day as usual", days 5 and 6 didn't come, 10 Dec rate
     ₹64 → ₹66, 20 Dec changed to 2 L. "वेंडर का बिल मिलाएँ / फ़र्क़ और उसके दिन देखें" · "Check
     the vendor's bill / See the difference and its days".
  3. `03-hisaab-card.png`: the settled Doodh card (bilingual header, day grid, Register /
     Vendor asked / Difference, "Paid ✓" label on), Share, Done. "हिसाब कार्ड शेयर करें /
     हिन्दी और अंग्रेज़ी में" · "Share the Hisaab card / In Hindi and English".
  4. `04-away.png`: Away sheet, 1–7 Jan, Doodh, Bai, Paani can ticked, Akhbaar unticked, Mark.
     "बाहर जा रहे हैं? / सारे दिन एक बार में छुट्टी" · "Going away? / Mark every day off at once".
  5. `05-month.png`: Bai, December 2026: leaves 12–13 and 24–26, register ₹2,710, "Usual
     days 26 · Changed days 5". "पूरा महीना एक नज़र में / छुट्टी, नहीं आया, बदलाव" · "The whole
     month at a glance / Leave, didn't come, changes".
  6. `06-vendors.png`: four vendors with shape, rate and free leaves. "हर सेवा का अपना हिसाब /
     मात्रा, गिनती या हाज़िरी" · "Each service, its own way / Quantity, count or presence".
  7. `07-add-vendors.png`: the 12 preset tiles. "दूध, अख़बार, बाई और 9 और / टैप करके जोड़ें" ·
     "Milk, paper, help and 9 more / Tap to add".
- Data in the shots: demo household "Sharma family / शर्मा परिवार" with four vendors labelled
  by service only (no person names, phone numbers or other GR-3 fields), rates ₹64→₹66/L,
  ₹6/copy, ₹3000/month, ₹35/can; "today" fixed at 31 Dec 2026. No brand, messenger, bank or
  payment names.
- How they are made (regenerate from `apps/ghar-register/app`):
  1. `python3 test_store/make_store_fonts.py` (once; needs fontTools). Writes to
     `build/store_fonts/` (git-ignored, never shipped): Roboto copies with "✓" and "→" from
     DejaVu Sans, and Noto Sans Devanagari copies with Roboto's Latin glyphs merged in. The
     second is needed because the Hisaab card paints with only `fontFamilyFallback:
     [NotoSansDevanagari]`; on a phone its Latin letters come from the system fallback font,
     which flutter-tester lacks.
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 40 s). It pumps the real `StudioApp` on an in-memory register
     with the fakes from `test/helpers.dart` (no share, no reminder, ads service never
     initialised, so no banner slot) and writes raw captures to `build/store_raw/{hi,en}/`.
  3. `python3 test_store/compose_store.py` frames them.
  The harness sits outside `test/`, so the QA suite is unchanged; `flutter analyze test_store`
  is clean and `dart format` reports 0 changed. No file under `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar, no banner, as in a first
  session). Upload all 7 per language.
- Cosmetic notes for `flutter-builder` (not gate items): on the Hisaab card the rotated "Paid ✓"
  label overlaps the "+₹ 62" difference figure (screenshot 03); the card's weekday header is
  English-only ("Mo Tu …") in the Hindi card.

## Content rating (IARC questionnaire answers)
Category: App (not a game), House & Home.
Violence: none · Fear: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none · Crude humour: none · User interaction: none (no chat, accounts, feeds or
uploads; the card and PDF leave only through the system share sheet) · Shares location: no ·
Digital purchases: no · Contains ads: yes (max ad content rating **G** required by GR-4;
studio_core is still PG, platform-core request 03 pending). Expected result: Everyone / PEGI 3
/ equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md` and
`store/privacy-policy.hi.md`.

## Release notes (v1.0.0)
```
पहला संस्करण।
• वेंडर का महीने का बिल अपने रजिस्टर से मिलाएँ: फ़र्क़ और उसके दिन।
• बाहर जा रहे हैं? सारे दिन एक बार में छुट्टी।
• रोज़ का दिन अपने आप भरा; बदलाव पर एक टैप।
• हिसाब कार्ड शेयर करें, साल का PDF। हिन्दी और अंग्रेज़ी, बिना इंटरनेट।
```
244 of 500 characters.

```
Initial release.
• Check each vendor's month-end bill against your register: the difference and its days.
• Going away? Mark every day off at once.
• Every usual day is filled in; one tap when something changes.
• Share a Hisaab card, make a year PDF. Hindi and English, works offline.
```
285 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting in Hindi and English (#5), AdMob (#2: banner and rewarded units and the
US-states message in Privacy & messaging) and support email (#7), plus all ship gates PASS.
Release in a week with ≤ 3 releases and **not on the same day as story-chair** (Baithak
Voice, the other Hindi/English app of this batch), per the release spacing rule.

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Compliance: this Data
   safety draft, the 11-permission release manifest, GR-2 Financial features declaration,
   max ad content rating G. Uniqueness: icon hash and this listing's text vs YesBill and
   Doorbell (pre-check conditions 1–6). Legal: trademark search for "Ghar Register".
2. Fluent Hindi review: hi-IN title, short and full description, release notes, screenshot
   captions, `privacy-policy.hi.md` and the in-app strings (QA notes).
3. Public privacy-policy URL (Hindi and English): in this table, in the release build's
   `PRIVACY_POLICY_URL`, and in Play Console.
4. Support email and developer name in both policies.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md` (word for word the float-rule section approved 2026-12-02; checked with
   a diff) and of its Hindi translation.
6. Real AdMob app, banner and rewarded unit IDs injected in release CI (QA release-guard).
7. QA D4 (AC10, non-blocking): per-ABI download size via `bundletool get-size total`; device
   cold start and 60 fps once Firebase Test Lab exists.
