---
gate: legal
app: ghar-register
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-11
attempt: 3
---

# Legal gate: Ghar Register (`ghar-register`) (attempt 3)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

## Attempt 3 (2026-12-11, delta re-check after 749c666 and 330f3af)

Screened: HEAD c092ce2. Delta since attempt 2 (HEAD 16eb952): `app/lib/app/app_config.dart`,
`settings_screen.dart`, `main.dart`, `app_hi.arb` and `app_localizations_hi.dart` (749c666), plus
`test/compliance_test.dart`, and the shared packages (330f3af, committed with Founder approval
2026-12-11). `pubspec.lock`, `app/assets/`, `ASSETS.md`, `store/` and the name are unchanged.

### Verdict
**BLOCK on Founder items only.** No new licence, credits or name issue, and no agent-fixable
finding. Still open and [HUMAN]: **H1-21, H1-22, H2-9, H2-10** (F-32, F-33, F-36, F-38).

| Check | Result |
|---|---|
| Name | Unchanged; no re-search needed. H1-21 and H1-22 still open |
| Assets | OK, no file changed |
| Dependencies | OK, `pubspec.lock` unchanged (no `dbus` re-check) |
| Notices | OK, see below |
| Privacy and data safety | OK. The G ad rating is stricter than the old PG default, so policy and data-safety stay true. H2-9, H2-10 still open |
| Store copy | OK, unchanged |

### Notices check
- The Hindi `creditsBody` now ends "पूरे लाइसेंस टेक्स्ट ओपन-सोर्स लाइसेंस में हैं।". The Hindi tile
  label from `StudioSettingsLabels.hindi` is "ओपन-सोर्स लाइसेंस", so the line matches the tile when the
  UI is Hindi. The English credits line still names "Open-source licences", the English tile.
  This closes the attempt 2 note about the English tile name.
- Credits still name Noto Sans Devanagari (OFL 1.1) and Material Icons (CC BY 4.0), so D1 stays
  closed. The tile still opens `showLicensePage`, and `registerStudioLicenses()` and
  `registerFontLicenses()` are still called in `main.dart`.
- Hindi tile labels (गोपनीयता नीति, गोपनीयता विकल्प, the subtitle, ओपन-सोर्स लाइसेंस) are original studio
  text in `studio_base`. No third-party text or brand. They join the pending fluent Hindi review.
- Only the tile text changes. The licence page itself stays English unless `flutter_localizations`
  is added. That is acceptable: the licence texts are English.
- G rating: `maxAdContentRating = AdContentRating.g` is passed to `StudioServices.production`. The
  ads SDK is unchanged (AdMob), no new data, no new SDK.

### Re-screen
Attempt 4 needs only the recorded outcomes of H1-21, H1-22, H2-9, H2-10, plus a delta check if
anything else changes. Not legal advice; I am not a lawyer.

---

## Attempt 2 (2026-12-06, delta re-check)

Screened: HEAD 16eb952 (branch `claude/project-thread-o8otn6`; the fix is in 3455717). Delta since
attempt 1 (7ccea06): `ASSETS.md` (one row), `creditsBody` in `app_en.arb` / `app_hi.arb` and the
three generated `app_localizations*.dart` files, and `test/compliance_test.dart`. `pubspec.lock`,
`app/assets/`, `store/` (listing and both policies) and data-safety are unchanged, so the `dbus`
kernel check does not need to run again. The working tree is clean for `apps/ghar-register`.

### Verdict
**BLOCK on Founder items only.** D1 is fixed. No new studio defect. The only open items are
**H1-21, H1-22, H2-9 and H2-10** (FOUNDER-INPUTS F-32, F-33, F-36, F-38), and none of them is
recorded yet in `studio/decisions/`.

| Area | Attempt 2 result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-21, H1-22** (unchanged; not re-searched, name unchanged) |
| 2. Assets and content | OK (ASSETS.md now also lists the Flutter SDK Material Icons font) |
| 3. Dependencies | OK (`pubspec.lock` unchanged) |
| 4. Notices and credits | **OK: D1 closed** |
| 5. Privacy policy (English + Hindi) and data safety | OK, except **open [HUMAN] H2-9, H2-10** (unchanged) |
| 6. Store copy | OK (unchanged) |
| 7. Open matters | OK (none) |

### D1 check (credits)
- English `creditsBody`: "Hindi font: Noto Sans Devanagari by the Noto Project Authors, SIL Open
  Font License 1.1. Icons: Material Icons by Google (CC BY 4.0) and original studio drawings.
  Full licence texts are under Open-source licences." This names the author, the work and the
  licence, and it points to the full text. That is enough attribution for CC BY 4.0 together
  with `registerStudioLicenses()` on the licence page.
- Hindi `creditsBody`: "… आइकन: Google के Material Icons (CC BY 4.0) और स्टूडियो के अपने चित्र। पूरे
  लाइसेंस टेक्स्ट Open-source licences में हैं।" It carries the same facts and no longer claims all icons
  as studio work. Like every Hindi string, it is covered by the fluent review already pending for
  the ARB files (ASSETS.md row). It is not a gate item.
- The generated `app_localizations_en.dart` / `_hi.dart` match the ARBs.
- The new ASSETS.md row (Flutter SDK `MaterialIcons-Regular.otf` via `uses-material-design`,
  Google, CC BY 4.0, credited in Credits and under Open-source licences) is accurate.
- `flutter test test/compliance_test.dart` passes (14/14), including the new "credits (legal
  D1)" group: both ARBs name Material Icons, Google and CC BY 4.0, neither keeps the old "Icons
  and drawings: original" claim, and the Settings → Credits widget shows the credit.

### Notes (not defects)
- The working tree has uncommitted `platform-core` edits in `packages/studio_base` and
  `packages/studio_core` (localisable settings-tile labels, including a Hindi set; a configurable
  ad content rating that defaults to PG). They are not in HEAD, so they were not screened. Once
  committed, a delta check is needed if ghar-register adopts Hindi tile labels: the Hindi credits
  line points to the "Open-source licences" tile by its English name.
- Housekeeping from attempt 1 still stands: a one-line `dbus` (MPL-2.0, Linux only) note in
  ASSETS.md.

### Re-screen
Attempt 3 needs only the recorded outcomes of H1-21, H1-22, H2-9 and H2-10, plus a delta check
if store, assets, `pubspec.lock`, the name, the credits or the shared packages change.

---

# Attempt 1 (2026-12-06, kept for the record)

Screened: ed7eb2c, then delta-checked at HEAD 7ccea06 (branch `claude/project-thread-o8otn6`).
Between them: the Hisaab-card layout fix (code and test only) and 9ba4adb, which rewrote the
"Good to know" block of both descriptions as "In short" / "संक्षेप में". The new lines are
re-checked under section 6. `pubspec.lock`, assets, ASSETS.md, l10n and both policies are
unchanged. Inputs: `app/` (pubspec, `pubspec.lock`, `lib/`, `assets/`, `android/` res),
`ASSETS.md`, `store/listing.md`, `store/privacy-policy.md`, `store/privacy-policy.hi.md`,
`store/data-safety.md`, `store/feature-graphic.png`, `store/icon-512.png`, `concept.md`,
`gates/uniqueness-precheck.md`, `research/competitors.csv`.

## Verdict
**BLOCK.** There is one defect an agent can fix (D1, the in-app credits text). The rest are the
human items we hold for every app: the trademark databases the agent cannot search, a written
accept of the name, confirmation of the US-state privacy section, and a fluent review of the
Hindi policy. The BLOCK stays until D1 is fixed and **H1-21, H1-22, H2-9 and H2-10** are recorded
in `studio/decisions/`.

| Area | Result |
|---|---|
| 1. Name and trademark ("Ghar Register" / "Ghar Register: Doodh, Bai Bill" / "घर रजिस्टर: दूध, बाई का हिसाब") | **Open [HUMAN] H1-21, H1-22.** No "Ghar Register" app, mark or company found. Agent view: low risk. |
| 2. Assets and content (incl. Noto fonts, OFL) | OK |
| 3. Dependencies | OK (98 hosted packages are BSD, MIT or Apache-2.0; `dbus` (MPL-2.0) is Linux only and is confirmed absent from the Android AOT kernel) |
| 4. Notices and credits | **BLOCK D1** (the credits text says the icons are original, but the app uses Material Icons) |
| 5. Privacy policy (English + Hindi) and data safety | OK, except **open [HUMAN] H2-9** (US-state section, identical to approved text) and **H2-10** (Hindi policy, fluent review) |
| 6. Store copy | OK |
| 7. Open matters | OK (none) |

## 1. Name and trademark
### USPTO, WIPO Global Brand Database, EUIPO/TMview, IP India: **not searched by the agent**
Tried once each on 2026-12-06 for `ghar register`, no workaround attempted:
tmsearch.uspto.gov returned only a JavaScript shell ("Trademark search", no results),
branddb.wipo.int returned a captcha (ALTCHA) page, TMview returned a JavaScript shell, and IP
India's public search (tmrsearch.ipindia.gov.in) did not answer (no connection). India is the
main market, so the IP India search matters most. All four move to **[HUMAN] H1-21**. Partial
evidence from public mirrors (registerkaro.in for Indian filings; trademark.justia.com for US),
found by web search on 2026-12-06:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| GHAR REGISTER / घर रजिस्टर | no record found | n/a | none |
| GHAR GRIHASTI (device, IN 8003701) | pending (Vienna codification), filed 2026-09-17 | 30: food staples | different goods |
| Other "Ghar …" food, soap, textile and real-estate marks (GHAR E GULAAB, GHAR KA SWAAD, GHAR SHAGNA DA, GHAR FEELS LIKE HOME, SERENEARTH GHAR SOAPS and others) | various (IN) | food, cosmetics, real estate | different goods |
| GHAR (IN 8040710, 8045984), GHAR SETU (IN 8022921/8022922), HAR GHAR COMPUTER (IN 7997921), GHAR CARE (IN 8019473) | unknown | **not opened** (mirror refused the fetch) | **Human to open**, mainly to see whether any is in class 9/42 for software |
| GHAR LOANS (US sn 97775705) | unknown | **not opened** (mirror refused the fetch); the name suggests financial services | Human to open |

### Web and Google Play
Searched 2026-12-06: `"Ghar Register" app OR trademark OR brand`, `"Ghar Register" OR
"GharRegister" Google Play`, `"GHAR" trademark class 9 software registered India OR USPTO`,
`"household register" OR "home register" app ... "Ghar"`. The uniqueness pre-check
(2026-12-05) also searched `"Ghar Register" app android`.
- **No app, company or brand named "Ghar Register"** was found. Play has many Ghar-prefixed
  developers and apps (GharSe, MyGhar, 360Ghar, GharPar, Gharlo, Ghar Pe Diagnostics, Ghar Tak,
  Ghar Dekho), almost all property, rental, services or delivery. None is a household register,
  and none is "Ghar Register".
- "Ghar" (home) and "register" (a record book, everyday Hinglish) are ordinary words that
  describe the product. The mark is weak both ways: low risk of conflict, little protection
  for us. The pre-check's misreading risk ("ghar ki registry" = property registration) is
  handled by the required subtitle, and the listing has no government or property styling.
- The name is not a famous brand, celebrity, franchise or character in Hindi or English, and
  it does not combine a well-known mark.
- Google Play search itself is blocked for the fetch tool (robots), as for every app.

### Agent assessment
Two generic words, with no identical or close mark found. The only things left are the
unopened Indian GHAR filings. **Risk: low.** Under "any doubt → don't ship", the name stays
**BLOCK until H1-21 and H1-22 are recorded**, as for every app.

## 2. Assets and content
- Every file under `app/assets/` (54 files) has a row in `ASSETS.md`: 3 icon SVGs; 12 glyph SVGs
  plus their 1x/2.0x/3.0x PNG masks (rows combine the SVG and its PNGs); 2 font files;
  `OFL.txt`; `presets.json`. The 15 launcher mipmaps, `ic_launcher.xml`, `gr_palette.dart`, the
  ARB strings, the store icon, feature graphic, screenshots and the non-bundled design
  references are also listed. All except the fonts are "Original (studio)", with tool and
  author named. No AI-image tools and no third-party art. `art/assets/` and `app/assets/` are
  byte-identical (checked for the fonts). **OK**
- **Noto Sans Devanagari Regular + Bold:** SIL OFL 1.1. The sha256 hashes match ASSETS.md
  (`4e3c6663…2313`, `6a09c8d7…e5bc2`). The name tables read "Noto Sans Devanagari", Version 2.007,
  and carry the OFL licence string. The fonts are unmodified, and the bundled `OFL.txt`
  ("Copyright 2022 The Noto Project Authors") declares no Reserved Font Name. OFL allows
  bundling in a commercial, ad-supported app when the licence text goes with it: the text is
  bundled and registered with `LicenseRegistry` (`registerFontLicenses()` in `main.dart`).
  **OK**
- Store-only fonts (`test_store/make_store_fonts.py`): these are Roboto (Apache-2.0) and Noto
  Sans Devanagari (OFL) copies with glyphs added from DejaVu Sans and Roboto, written to the
  git-ignored `build/store_fonts/`. They are never bundled, and only rasterised screenshots
  leave the repo. Both licences allow the modification. The modified Noto copy is not
  distributed, so the OFL renaming rule does not come into play. **OK**
- Content: `presets.json` holds 12 generic service names with sample rates. They are
  hand-written and contain no brands (a grep for dairy, newspaper, payment and messenger brands
  in the ARBs, presets and listing found none). **OK**
- Icon, feature graphic and screenshots: a ruled page, a milk can and ticks. There is no ₹,
  emblem, seal or brand-like mark. The demo household "Sharma family" is a common surname, the
  vendors are labelled by service only, and no real person appears. **OK**

## 3. Dependencies
- `flutter pub deps --style=compact` was run on 2026-12-06 (Flutter 3.50.1, Dart 3.14.0). I
  classified each hosted package's LICENSE in the pub cache (pub.dev shows the same files).
  **98 hosted packages: 88 BSD (82 BSD-3, 6 BSD-2), 5 MIT** (`petitparser`, `synchronized`,
  `uuid`, `xml`, `yaml`), **4 Apache-2.0** (`clock`, `fake_async`, `google_mobile_ads`,
  `material_color_utilities`) **and 1 MPL-2.0 (`dbus` 0.8.1)**. There is no GPL, AGPL, LGPL or
  unknown licence. `studio_core` and `studio_base` are our own path packages, and the SDK
  packages are BSD-3.
- **`dbus` (MPL-2.0)** comes in through `flutter_local_notifications` →
  `flutter_local_notifications_linux`, the Linux desktop implementation. I used the pinhole-bench
  method: Flutter's frontend server in release AOT mode with type-flow tree-shaking (`--aot --tfa
  -Ddart.vm.product=true`, with the generated plugin registrant), once per target OS.
  - Android kernel: **0** `package:dbus/` references and 0 `dbus-0.8.1` references.
  - Linux kernel (control): 42 `package:dbus/` references.

  So `dbus` is not in the Android binary, and no human review is needed. A Linux desktop build
  would need a new screen.
- Native Android side: AndroidX, the Kotlin stdlib and Google Play services ads (Apache-2.0 /
  Google SDK terms) are the usual studio set. `sqflite`, `share_plus`, `path_provider` and
  `flutter_local_notifications` are BSD.
- `ASSETS.md` lists the direct dependencies with their licences. Housekeeping (not a gate item):
  add a one-line note there that `dbus` is MPL-2.0 and Linux only, as pinhole-bench did.

## 4. Notices and credits
- Open-source licences: Settings → `StudioSettingsTiles` → "Open-source licences"
  (`showLicensePage` in studio_base). `main.dart` calls `registerStudioLicenses()`, which adds the
  Material Icons CC BY 4.0 credit line and licence text, and `registerFontLicenses()`, which adds
  the Noto OFL text. **OK**
- **D1 (BLOCK, agent-fixable: flutter-builder).** Settings → Credits (`creditsBody` in
  `lib/l10n/app_en.arb` / `app_hi.arb`) says: *"Hindi font: Noto Sans Devanagari … Icons and
  drawings: original studio work."* / *"… आइकन और चित्र: स्टूडियो का अपना काम।"* But the app uses
  Material Icons in about 41 places in `lib/` (`Icons.*`), and the studio treats that font as
  CC BY 4.0. A credits screen that names the icons as our own work misstates authorship for a
  CC-BY asset. Fix: name Material Icons in both languages, for example "Icons: Material Icons by
  Google (CC BY 4.0) and original studio drawings. Full licence texts are under Open-source
  licences." Then regenerate l10n and re-run the settings tests. The Hindi line then needs the
  same fluent review as the other strings.

## 5. Privacy policy and data safety
- `store/privacy-policy.md` exists and follows the template. It names Google AdMob / the Google
  Mobile Ads SDK and links the partner-sites policy and Google's Privacy Policy. The contact is
  the `{{SUPPORT_EMAIL}}` placeholder (the Founder fills it in) and the developer is
  `{{Developer name}}`. It covers UMP consent (EEA/UK/CH), US-state sale/sharing (it does not
  claim "we do not sell"), India's DPDP Act among the rights, and "not directed to children
  under 13" (target audience 18+). It says plainly that this is not a payment app. **OK**
- It matches `store/data-safety.md`: the same five SDK data types (Collected and Shared,
  recipient Google), no collection by the developer, the local SQLite register (vendor labels
  may be people's names, with the GR-3 field limits), share-sheet-only transfer of the card and
  PDF with cache deletion, Auto Backup disclosed, the same deletion routes, a reminder that is
  off by default, a banner on Aaj and Vendors only, an opt-in rewarded ad behind an offer sheet,
  no interstitial, and no ads in the first session. The policy's "only one permission" means
  the runtime prompt. The manifest's other entries are install-time or SDK permissions, listed
  in data-safety. **OK**
- **US-state section (English): word-for-word identical** to the float-rule section the Founder
  approved on 2026-12-02. I diffed the extracted section against the float-rule file at the
  approval commit cf907b2 and at HEAD: no difference. **[HUMAN] H2-9** (a one-line confirmation,
  as for every app after the first).
- **Hindi policy (`privacy-policy.hi.md`):** 12 sections, the same structure as the English
  text. It says the English text governs. It keeps the same AdMob naming, links, placeholders
  and "not for children under 13" wording. On my reading it is a faithful translation, but I am
  not a fluent reviewer or a lawyer. Its US-state section is a **translation, not approved
  text**, and it is byte-identical to the Hindi section in `apps/story-chair/store/
  privacy-policy.hi.md`. **[HUMAN] H2-10:** a fluent Hindi review of the whole Hindi policy,
  with the Founder's (or counsel's) OK for the translated US-state section.

## 6. Store copy
- Titles (hi 29/30, en 30/30), short and full descriptions in both languages, release notes and
  screenshot captions: no third-party brands (no competitor, dairy, newspaper, messenger, bank
  or payment names), and no comparative claims. "#1", "best", "unique" and "most" do not occur.
  "first" occurs only in "first session", and "only" only as a factual limit.
- There are no health, financial or legal claims. Money is mentioned only in a disclaimer (now "No
  money moves through the app; it counts days and checks bills, nothing more."). "Bill check"
  compares the user's own numbers and is not financial advice. There is no government,
  property or "Sarkari" wording. **OK**

## 7. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-21:** search USPTO, WIPO, TMview **and IP India** for `ghar register`, `घर रजिस्टर`,
  `gharregister` and `doodh bai bill`. Scan live `GHAR` marks in classes 9/41/42 (in India
  first). Open the Indian filings GHAR 8040710 and 8045984, GHAR SETU 8022921/8022922, HAR GHAR
  COMPUTER 7997921 and GHAR CARE 8019473, and US GHAR LOANS sn 97775705. Save screenshots to
  `apps/ghar-register/research/`.
- **H1-22:** accept "Ghar Register" in writing (agent view: low risk) or order a rename.
- **H2-9:** confirm the English US-state section (identical to the approved float-rule text).
- **H2-10:** fluent Hindi review of `store/privacy-policy.hi.md`, including the translated
  US-state section.

Record each outcome as a line in `studio/decisions/log.md`. None of these is a §6.4 one-way
door, so no `/escalate` is needed.

## Re-screen
Attempt 2 checks the D1 fix and the recorded outcomes of H1-21, H1-22, H2-9 and H2-10. Everything
else only needs a delta check (store, assets, `pubspec.lock`, name). If `pubspec.lock` changes,
re-run the Android/Linux kernel check for `dbus`.
