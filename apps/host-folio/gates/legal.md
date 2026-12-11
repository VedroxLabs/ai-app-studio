---
gate: legal
app: host-folio
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-11
attempt: 2
---

# Legal gate: Host Folio (`host-folio`) (attempt 2)

> **Not legal advice; the legal-screen is not a lawyer.**

## Attempt 2 (delta): verdict **BLOCK on Founder items only**
D1 is **closed**. Checked at HEAD (fixes cc0579c, 1903856):
- `Strings.credits` now ends "... Material Icons by Google (CC BY 4.0). Crests, seals and card layouts are original to Host Folio." A widget test (`app_test.dart`, "Credits shows the Material Icons credit (legal D1)") covers it.
- `ASSETS.md` has the Material Icons font row (Google, CC BY 4.0, credited in Credits), the feature-graphic row now matches the test_store "CL" monogram render, and 8 screenshot rows exist (8 files in `store/screenshots/`). All are original studio renders.
- New icon (viewed `store/icon-512.png`): plate, "HF" monogram, fork, knife and a plain flat gold disc. No rosette, text or number, as the ASSETS.md "Icon silhouette" line says. No new third-party element, so no new legal issue. (Older ASSETS.md lines about the Founding seal rosette refer to the in-app seal asset, not the icon.)
- Since attempt 1 the only app-code change is `strings.dart`; `pubspec.lock` and the store copy are unchanged, so sections 1, 3, 5 and 6 stand. Uncommitted `studio_base`/`studio_core` edits are still not screened.

Remaining, all Founder/counsel: **H1-29 (F-41), H1-30 (F-42), H2-14 (F-43), H2-15 (F-44)**. PASS once these are recorded in `studio/decisions/`. The attempt 1 text below is kept for the record; its D1 items are now resolved.

---

# Attempt 1 (record)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: branch `claude/project-thread-o8otn6` at HEAD 992c157. The app code is 8ea8068 (no
change to `apps/host-folio/app/lib`, `assets/`, `pubspec.*` or `android/` since then; the only
later app-tree change is the store-screenshot harness under `app/test_store/`). The store package
is 801c77b (`store/listing.md`, `privacy-policy.md`, `data-safety.md`, feature graphic, 8
screenshots), and it is unchanged at HEAD. Title "Host Folio: Dinner Party Notes", paid US$12.99 /
₹999, no ads, no IAP, applicationId `com.vedroxlabs.host_folio`. The working tree has
uncommitted `platform-core` edits in `packages/studio_base` and `packages/studio_core`. Those
edits are not in HEAD, so they were not screened. `apps/host-folio` itself is clean.

## Verdict
**BLOCK.** There is one agent-fixable defect, D1 (Material Icons credit and ASSETS.md provenance
rows). The rest are human items: the trademark databases the agent cannot search, a written
accept of the name (an identical-sounding live **HOSTFOLIO** registration exists, though for
different services), review of the studio's first no-ads, no-collection privacy policy, and an
encryption-export confirmation. The verdict becomes "BLOCK on Founder items only" once D1 is
fixed. It becomes PASS once **H1-29, H1-30, H2-14 and H2-15** (F-41 to F-44) are also recorded in
`studio/decisions/`.

| Area | Result |
|---|---|
| 1. Name and trademark ("Host Folio", "Host Folio: Dinner Party Notes", "Founding Table") | **Open [HUMAN] H1-29, H1-30.** Live US HOSTFOLIO reg. 5855988 is in class 36 (vacation-rental services), not 9/28/41. No Host Folio app was found. Agent view: low to moderate. |
| 2. Assets and content | OK for `app/assets/` (all files listed, licences clear). **D1:** ASSETS.md has no row for the Material Icons font and a stale feature-graphic row. |
| 3. Dependencies | OK (105 hosted packages: BSD, MIT or Apache-2.0 only) |
| 4. Notices and credits | Licence page OK. **D1:** the in-app Credits text does not name Material Icons. |
| 5. Privacy policy and data safety | Consistent with each other and with the build. **Open [HUMAN] H2-14** (first no-ads policy variant; issuance-record sentence) and **H2-15** (encryption export) |
| 6. Store copy | OK |
| 7. Open matters | OK (none) |

## 1. Name and trademark
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
Tried once each on 2026-12-11 for `host folio`, with no workaround. tmsearch.uspto.gov returned
only its JavaScript shell (title "Trademark search", no result rows). branddb.wipo.int returned
an ALTCHA captcha page. TMview returned a 531-byte JavaScript shell. Google Play search is
refused by the proxy (HTTP 403 for play.google.com). All of these move to **[HUMAN] H1-29**.

Partial evidence from public mirrors of USPTO data (markinton.com, trademarkdir.com,
gleanmark.com, trademark.justia.com via web search), 2026-12-11:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| **HOSTFOLIO** (Hostfolio LLC, Nashville TN; sn 88288598, **reg. 5855988**) | **Live.** Registered 2019-09-10; Section 8 accepted 2025-09-30 | **36**: vacation-home rental services (also via pay-per-click online advertising) | **Identical in sound and spelling apart from the space.** Different class and services. The company is active as a Nashville vacation-rental manager (findrentals.com listings). No Hostfolio app was found on Play or the App Store. "Host" in their mark means a rental host. Ours means a dinner host. |
| HOMEFOLIO (Handily, Inc., sn 99524378) | Pending, published 2026-11-17 | 42: SaaS for property records | Different word and goods |
| EVENTFOLIO (Eventfolio Inc, sn 85616362), HOLDFOLIO, HOUSEFOLIOS, WEBFOLIO, SITEFOLIO, EYEFOLIO | not opened | event, property, web and other software | Many live "-FOLIO" compounds coexist, so "folio" alone carries little weight. **Human to scan** live FOLIO marks in class 9/42, especially EVENTFOLIO (event software). |
| FOUNDERS TABLE (Chop't Creative Salad Company, sn 88724546) | Pending, allowed (NOA 2025-11-04, SOU extension 2026-05-04) | 35: restaurant business management and franchising | "Founding Table" is close in wording. Different goods. It is used only as a seal label inside the app and once in the listing, not as a product name. |
| THE FOUNDER'S TABLE (sn 98444890) | New application, 2024-03-12 (status at that date) | 41: business masterclasses, podcasts | Close in wording. Class 41, but education and podcasts, not software or dining. Human to open for current status. |

### Web and store searches (2026-12-11)
Queries: `"Host Folio" app`, `"HostFolio" OR "Host Folio" trademark software`,
`Hostfolio Nashville vacation rental`, `"Hostfolio" app Google Play OR App Store`,
`"Host Folio" dinner OR hosting OR hospitality`, `play.google.com "Host Folio" OR "HostFolio"`,
`"HOST FOLIO" OR "HOSTFOLIO" trademark class 9 OR class 42 OR EUIPO OR UK`,
`"Founding Table" trademark OR brand OR app`,
`"Founding Table" app OR software OR club OR membership`. The uniqueness pre-check
(2026-12-05) also searched `"Host Folio" app`.
- No app, game or software called "Host Folio" or "HostFolio" was found on Play, the App Store
  or the web. The results were rental-host tools (Hostfully, Hostex, HostBook, Host Tools,
  Hostify), developer "folio" hosting tools and Folio Reader. In hotel software, "guest folio"
  is a billing term. That is search noise, not a mark.
- The nearest product in our niche is **"The Host - Seating plan & more"** (iOS, dinner hosting,
  `research/competitors.csv`). It shares only the ordinary word "host". Name ratio 0.43
  (listing). No mark for it was found.
- No app, club or brand called "Founding Table" was found. The results were "Founders Club"
  (an iOS networking app) and the two FOUNDER('S) TABLE filings above.
- Neither name is a famous brand, celebrity, franchise or character, and neither combines a
  well-known mark. "Host" and "folio" (a book of records) are ordinary English words that
  describe the product.

### Agent assessment
"Host Folio" is two descriptive words. The one identical mark found, HOSTFOLIO reg. 5855988,
covers vacation-rental services in class 36, not apps, games or entertainment (classes
9/28/41). Both trade on "host", though in different senses. A rental-management company that
moves into host software could see our name as close. **Risk: low to moderate** (not a
lawyer). "Founding Table" is a decorative seal label. **Risk: low.** Under "any doubt → don't
ship", both stay **BLOCK until H1-29 and H1-30 are recorded**. A rename is cheap now. After the
first upload, `com.vedroxlabs.host_folio` can no longer change.

## 2. Assets and content
- All **60 files under `app/assets/`** have a row in `ASSETS.md`:
  - 4 icon SVGs (not bundled);
  - 10 crest SVGs plus `crests.json`;
  - 3 seal SVGs plus `seals.json`;
  - `layouts.json` and 4 ornament SVGs;
  - 7 glyph SVGs with their 1x/2.0x/3.0x PNGs (the rows combine each SVG with its PNGs);
  - `sample_table.json`;
  - 5 font files and 2 OFL texts.

  The 20 launcher mipmaps, `ic_launcher.xml`, `hf_palette.dart` and the store icon are listed
  too. Every art file is "Original (studio)": hand-written SVG geometry from
  `art/tools/make_art.py`, rendered with cairosvg and Pillow, author asset-art. No AI image tool
  and no third-party art was used. **OK**
- **Fonts:** Cormorant Garamond (Medium, SemiBold, Medium Italic) and Inter (Regular,
  SemiBold), all SIL OFL 1.1, cut as static instances from the official google/fonts variable
  fonts.
  - The sha256 prefixes match ASSETS.md (`d5a2d709…`, `c32f9e13…`, `2885c7d9…`, `d57b0259…`,
    `43685268…`).
  - `app/assets/fonts/*` are byte-identical to `art/assets/fonts/*`.
  - Both bundled OFL texts ("Copyright 2015 the Cormorant Project Authors", "Copyright 2020 The
    Inter Project Authors") declare no Reserved Font Name. OFL therefore allows the
    instancing (a modification) with the names kept. It also allows bundling in a paid app and
    embedding subsets in the PDFs users export.
  - `registerFontLicences()` in `main.dart` registers both texts on the licence page.

  **OK**
- **Content:**
  - `sample_table.json` holds fictional guests with initial-only surnames, ordinary dishes and
    no alcohol, brands or real people.
  - The crests are pure geometry, with no arms, crowns, royal or club marks.
  - The seals say "FOUNDING TABLE", "No.", "of 300", "Guest of" and "REVIEW COPY".
  - The UI strings were checked by grep. They contain no brand, health, allergy or safety
    wording.

  **OK**
- **D1 (part):** see section 4 for the missing Material Icons row. Also, the
  `../store/feature-graphic.png` row is stale. It still describes the asset-art render (an "EV"
  monogram plate and an italic line, made by `make_art.py`). But the file committed in 801c77b
  is rendered by `app/test_store/store_screenshots_test.dart` from the app's card painters: a
  "CL" monogram, "YOUR GUESTS · YOUR MENUS · YOUR CARDS", a menu card and four place cards
  (listing, Graphics). The 8 store screenshots have no row. Both are original studio renders
  with the bundled OFL fonts, so there is no licence problem. But the provenance record must
  match the files.

## 3. Dependencies
- `flutter pub deps --style=compact` was run on 2026-12-11 (`/home/user/sdk/flutter`). 93
  packages are in the non-dev graph. I classified each hosted package's LICENSE in the pub
  cache at the locked version, the same files pub.dev shows. **All 105 hosted packages in
  `pubspec.lock` (dev included) are permitted:**
  - 81 BSD-3-Clause;
  - 6 BSD-2-Clause (the `sqflite` family);
  - 11 MIT: `archive`, `bidi`, `flutter_svg`, `path_parsing`, `petitparser`, `posix`, `sqlite3`,
    `synchronized`, `uuid`, `xml`, `yaml`;
  - 7 Apache-2.0: `barcode`, `clock`, `cryptography`, `fake_async`, `image`,
    `material_color_utilities`, `pdf`.

  There is no GPL, AGPL, LGPL, MPL or unknown licence (`dbus` is not in this graph).
  `studio_base` is our own path package, and the SDK packages are BSD-3.
- Native Android: AndroidX and the Kotlin stdlib (Apache-2.0), plus the platform SQLite (public
  domain). There is no ads, Firebase or Play services SDK (data-safety and `policy_test`).
  `sqflite_common_ffi` and `sqlite3` are only in the test path, and `hooks.user_defines` uses the
  system libsqlite3, so no binary is bundled.
- ASSETS.md's dependency table is accurate for the direct packages. `url_launcher` and
  `shared_preferences` come in through `studio_base` (BSD-3), as data-safety says.

## 4. Notices and credits
- **Open-source licences:** Settings → `StudioBaseSettingsTiles` → "Open-source licences"
  (`showLicensePage`). `main.dart` calls `registerStudioLicenses()`, which adds the Material
  Icons CC BY 4.0 credit line and licence text, and `registerFontLicences()` (both OFL texts).
  **OK**
- **D1 (BLOCK, agent-fixable: flutter-builder for the string, asset-art for ASSETS.md).** The app
  sets `uses-material-design: true` and uses `Icons.*` 23 times
  (`cards_screen.dart`, `settings_screen.dart`, `monogram_screen.dart`, `dinner_screen.dart`).
  So it bundles `MaterialIcons-Regular.otf`, which the studio treats as CC BY 4.0. But:
  1. Settings → Credits (`Strings.credits` in `lib/app/strings.dart`) names only Cormorant
     Garamond and Inter and says "Crests, seals, card layouts and icon are original to Host
     Folio." It does not name Material Icons. The statement is accurate, but it leaves out a
     CC-BY asset. The checklist requires credits for any CC-BY asset, and the studio standard
     set by Ghar Register D1 is to name it on the Credits screen too.
  2. `ASSETS.md` has no row for the Flutter SDK Material Icons font. Nine of our apps carry that
     row.

  Fix:
  - Append to `Strings.credits` something like "Interface icons: Material Icons by Google (CC
    BY 4.0). Full licence texts are under Open-source licences." Keep or adjust the test that
    covers the Credits text.
  - Add the ASSETS.md row (Flutter SDK `MaterialIcons-Regular.otf` via `uses-material-design`,
    Google, CC BY 4.0, credited in Credits and on the licence page).
  - Correct the feature-graphic row and add a screenshots row (section 2).

  This changes no store copy or data handling. Attempt 2 is a delta check.

## 5. Privacy policy and data safety
- `store/privacy-policy.md` exists. It follows HF-11: the template with every AdMob, UMP,
  consent and advertising paragraph **removed**, which is correct because the app has no ads
  SDK. It contains:
  - the placeholders `{{Developer name}}` and `{{SUPPORT_EMAIL}}` (Founder F-12), plus a draft
    box that must be removed before publishing;
  - no collection, local-only storage and the cloud-backup exclusion;
  - the encrypted backup (AES-256-GCM, PBKDF2-HMAC-SHA256 600,000 iterations);
  - edition codes with no personal data;
  - information about other people (guests), with the "not a health or dietary safety check"
    line;
  - deletion routes;
  - "not directed to children … under 13".

  The checklist's "names AdMob" and "UMP consent" items do not apply to an app without ads.
  **OK**
- **It matches `store/data-safety.md`:** "collects or shares: No"; the same local-only data list
  (including the session count and the edition code); the share-sheet or SAF transfers that the
  user starts; the cloud-backup rules; the deletion routes; the passphrase never stored; no
  account; no advertising ID; the browser-only privacy link. The release manifest has no
  INTERNET, ACCESS_NETWORK_STATE or AD_ID (QA, CI run 47732054613). **OK**
- **[HUMAN] H2-14.** This is the studio's **first no-ads, no-collection policy**. The
  Founder-approved text (H2-1/H2-2) was the ad-supported template. This policy has **no US-state
  section**, on the reasoning that nothing is sold, shared or transmitted. Please confirm:
  1. no US-state (CCPA/CPRA etc.) section is needed for a paid app that collects nothing;
  2. the sentence in "Edition codes", **"We keep a record of which numbers were issued and when,
     with no names attached."** If the 300 codes go to people by email or message (F-20), the
     sent messages link names to numbers. Either issue codes so that no such link is kept, or
     change the sentence (for example "…a record of which numbers were issued, to whom and
     when, used only to issue codes") before publishing.
- **[HUMAN] H2-15 (encryption export; flagged by compliance-prebuild for legal).** The app
  contains AES-256-GCM (backup file), PBKDF2-HMAC-SHA256 and Ed25519 signature verification
  (edition codes), all from the open-source `cryptography` and `crypto` packages. The
  encryption protects only the user's own data and verifies authenticity. As I understand it
  (not a lawyer), under the US EAR that is usually mass-market or exempt, so no filing is
  required. But the answer depends on where the developer is based and on any import rules
  (for example France), and Play does not ask. Counsel or the Founder should confirm that
  worldwide distribution needs no export or import filing. A one-line "no filing needed" is
  enough.

## 6. Store copy
- Title (30/30), short description (80/80), full description (2,928/4,000), release notes,
  feature graphic and the 8 screenshots: no third-party brand, competitor, font-vendor or real
  person; no comparative claims. "#1", "best", "ultimate", "perfect", "smart", "AI", "first"
  and "only" in the claim sense do not occur. "Only" appears once, in a factual limit ("Files
  leave your phone only when you share or save them").
- **No health, financial or legal claims.** "Avoids" is framed as the host's own notes, "not a
  check of ingredients". There is no allergy, allergen, safe or medical wording, and no alcohol.
  The price appears in no metadata or image.
- Privacy claims ("No ads, no analytics and no tracking", "no internet permission", "left out
  of Android's cloud backup", "the app never stores the passphrase") are each backed by the
  manifest, `policy_test` and QA evidence cited in the listing. "Encrypted backup file
  protected by a passphrase" makes no "military-grade" or similar claim.
- **Founding Table paragraph:** "a numbered run of 300 … issued by invitation … no more than 600
  Guest codes exist … codes are never sold". This is the wording the pre-check and compliance
  allowed (HF-8). It is true only if the Founder signs exactly 300 Founding codes (F-19/F-20).
  Free codes with no purchase and no draw are not a lottery or sweepstakes. If the Founder
  decides not to issue codes, the paragraph must go (listing open item 4). **OK** on that
  condition.

## 7. Open matters
There is no takedown, complaint, legal threat or regulator contact involving Host Folio,
HOSTFOLIO or "Founding Table". **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-29 (F-41):** search USPTO, WIPO, TMview (and IP India, a priced market) for `host folio`,
  `hostfolio` and `founding table`. Open HOSTFOLIO reg. 5855988 and check for any newer
  Hostfolio filing in classes 9/41/42. Scan live FOLIO marks in class 9/42 (EVENTFOLIO sn
  85616362 first). Open FOUNDERS TABLE sn 88724546 and THE FOUNDER'S TABLE sn 98444890. Save
  screenshots to `apps/host-folio/research/` (or reply "nothing found").
- **H1-30 (F-42):** accept "Host Folio" and the "Founding Table" seal name in writing (agent
  view: low to moderate, because of HOSTFOLIO in class 36), or order a rename before the first
  upload.
- **H2-14 (F-43):** approve the first no-ads, no-collection privacy policy variant (no US-state
  section), and settle the issuance-record sentence against how F-20 codes are handed out.
- **H2-15 (F-44):** confirm that no encryption export or import filing is needed.

Record each outcome as a line in `studio/decisions/log.md`. None of these is a §6.4 one-way
door, so no `/escalate` is needed.

## Re-screen
Attempt 2: delta check of the D1 fix (`Strings.credits`, ASSETS.md rows, and any test). Then a
PASS once H1-29, H1-30, H2-14 and H2-15 are recorded. Re-check the name, store copy, assets,
`pubspec.lock` or the shared packages only if they change. The uncommitted
`studio_base`/`studio_core` edits need a delta check once they are committed, if Host Folio picks
them up.
