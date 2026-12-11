---
gate: legal
app: yarn-runway
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-02
attempt: 2
---

# Legal gate: Yarn Runway (attempt 2)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

## Verdict
**BLOCK (for human review). All agent-fixable defects are closed.** This BLOCK stays until
a human records the outcomes of H1-5, H1-6 and H2 (see "Human items" below and
`studio/decisions/2026-12-02-founder-checklist-first-release.md`). No further agent rework can clear it.
After the human outcomes are recorded, a delta re-screen (attempt 3) is expected to PASS, unless
the human searches find a conflict or the name is changed.

| Attempt-1 item | Status (attempt 2, working tree 2026-12-02) |
|---|---|
| L1 "Google AdMob" in store copy | **Closed.** The full description now reads "Free, with ads. …". The ```-fenced copy contains no Google/AdMob or other third-party brand. "Google AdMob" stays only in the internal "Contains ads" field and the privacy policy, where naming the SDK is required. |
| L2 age declaration | **Closed.** `listing.md` target audience is now "16–17, 18+" and open item 6 is closed with a reference to the decision. `data-safety.md` says "declared target audience 16+". `privacy-policy.md` Children: "intended for people aged 16 and over; not directed to children under 13 …". All match `studio/decisions/log.md` and shaping-steps. |
| H1-5 WIPO/TMview searches | **Open [HUMAN].** |
| H1-6 "RUNWAY" name decision | **Open [HUMAN].** |
| H2 first-release sign-off incl. US-state section | **Open [HUMAN].** |

Delta check: since attempt 1, the only changes are in `store/listing.md`, `store/privacy-policy.md` and
`store/data-safety.md`. Nothing under `app/`, `ASSETS.md`, `pubspec.lock` or the assets changed, so the §2 and §3 findings stand.
`data-safety.md` also now lists the merged release-manifest permissions, which include `ACCESS_ADSERVICES_*`. That is a
compliance-gate matter, not a new legal finding. The privacy policy already discloses the Google SDK data
categories.

The sections below are the attempt-1 findings, kept for the record. L1 and L2 are now resolved as shown above.

## 1. Name and trademark: "Yarn Runway" / store title "Yarn Runway: Enough Yarn?"
### USPTO (tmsearch.uspto.gov, JSON search API behind the public UI): searched 2026-12-02
To check that the API returns results, I queried "knitcompanion", which returned the live KNITCOMPANION mark, class 9, sn 85334407.

| Query (wordmark / pseudo-text unless noted) | Result |
|---|---|
| `"yarn runway"`, `yarn AND runway`, `yarnrunway OR "yarn-runway"` | 0 |
| `"yarn runway"` in owner name and goods/services | 0 |
| `"enough yarn" OR "yarn enough"` | 0 |
| `runway` (first 500 hits, live marks in classes 9/28/41) | 61 marks. None is identical. Relevant ones below. |
| `yarn` (first 500 hits, live marks in classes 9/28/41) | 37 marks. None contains RUNWAY. Nearest in the niche: YARNPAL (9), YARN LOOP (9, pending), YARN IT! (9/41, pending), YARNCRAFT (41). Not confusingly similar to "Yarn Runway". |

Marks that need a human decision **[HUMAN, checklist H1-6]**:
- **RUNWAY** (Runway AI, Inc.; sn 97220795; registered 2024-05-21). Class 9: downloadable
  software and mobile apps using AI/ML for video editing. Classes 41 and 42 are related. The mark is identical
  to the distinctive element of our name. "Yarn" is descriptive for our goods. The goods are
  different (craft calculator vs AI video editing), but both are class 9 mobile apps.
- **PROJECT RUNWAY** (Le Film Distribution LLC, sn 88806280 and 87467809; Spyglass Media Group, sn 99385429, pending).
  A famous fashion TV franchise. Live in class 9 for downloadable programmes and video game software, and class 41
  for online games. It sits next to our textile-craft niche. Brand-association and dilution risk is for counsel.
- Mitigating: the "… RUNWAY" field is crowded. Live coexisting class-9/41 marks include SUPER RUNWAY,
  SMARTRUNWAY, RUNWAY SDK, CALORIE RUNWAY, RUNWAY HEROES, RUNWAY STORY, RUNWAY AUDIO and RUNWAY (FHI Heat, hair irons, class 9).
  That suggests each owner's protection is narrow. Our "runway" is the aviation sense (distance left to
  the finish, a runway icon with a finish flag), not the fashion catwalk.
- **Agent assessment:** no identical or near-identical mark, and risk low to moderate. Under "any doubt → don't ship",
  the Founder or counsel must either accept the name in writing or order a rename. A rename is a two-way door owned by the Orchestrator,
  and it is cheap before launch.

### WIPO Global Brand Database and EUIPO/TMview: **not searchable by an agent**
I did not try again here. In the shaping-steps re-screen the same day, both sites blocked automated
clients (WIPO serves an ALTCHA bot challenge; the TMview API returns its firewall's "Request Rejected" page). I do not bypass bot
protection. **[HUMAN, checklist H1-5]** lists the exact queries: `yarn runway`, `yarnrunway`, `enough yarn`, plus a
scan of live `runway` marks in classes 9/28/41.

### Web and Google Play
Web search for "Yarn Runway" and for "Yarn Runway" with app/knitting/crochet/Google Play found no app or brand of that
name. It did find yarn **products** called "Runway": Yarn Bee "Runway Hit", Fashion School Dropout
"Runway DK" and the colourway "Runway Red" from Hip Wool. These are class 23 (yarn), outside 9/28/41. Counsel may note them
under H1-6. "Enough Yarn" found no app or mark. Play search itself is robots-blocked for the
fetch tool.

**Name verdict: BLOCK until H1-5 and H1-6 are recorded.**

## 2. Assets
- `app/assets/icon/icon.svg`, `icon-foreground.svg` and `icon-background.svg` are listed as Original (studio). I read the sources: plain paths and shapes with descriptive comments only, and no `<text>`, `<image>`, fonts or external references. **OK**
- 15 launcher PNGs plus `mipmap-anydpi-v26/ic_launcher.xml` are listed. I re-rendered the SVGs: foreground and background
  match pixel for pixel (mean diff 0.00) at all 5 densities. Legacy `ic_launcher.png` and
  `store/icon-512.png` are the same artwork, masked (checked visually). The checkered flag is a generic motif. **OK**
- MaterialIcons-Regular.otf (bundled, CC BY 4.0) has an ASSETS.md row. It is credited in the Credits text
  (`Strings.creditsBody`: "Material Icons by Google, licensed under CC BY 4.0 …") and registered by
  `registerStudioLicenses()` in `main.dart`. The verified studio_core code and licence text are the same as for
  shaping-steps. `test/studio_policy_test.dart` passes ("Material Icons (CC BY 4.0) is credited and on the
  licences page"). **OK**
- `store/feature-graphic.png` and 6 screenshots have ASSETS.md rows (original renders, Roboto Apache-2.0,
  Material Icons). The screenshots show only the app's UI and invented project and colour names (Raglan
  sleeve, Harbour scarf, Striped blanket, Mustard, Slate). There are no third-party brands. **OK**
- Content: the runway and buy-estimate maths are original. No third-party tables or text were found. **OK**

## 3. Dependencies
I ran `flutter pub deps --style=compact` (Flutter 3.50.1). The resolved package set and versions in `pubspec.lock` are
**identical** to shaping-steps, which was checked package by package today (pub.dev tags and LICENSE files):
all BSD-3/Apache-2.0/MIT, with no copyleft or unknown licence. Direct dependencies are studio_core (path), material_ui and
shared_preferences. Settings → Open-source licences (`showLicensePage`) is reachable. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists. It names Google AdMob / the Mobile Ads SDK, links partner-sites, has the
  `{{SUPPORT_EMAIL}}` placeholder, covers UMP consent in EEA/UK/CH and says the app is not directed to under-13s. **OK**
- It matches `store/data-safety.md`: the same SDK data types (approximate location, app interactions, crash logs and
  diagnostics, device IDs), no developer collection, and local-only storage that matches the listed keys. **OK**
- The US-state sale/share section is present and marked HUMAN REVIEW REQUIRED. Its wording is nearly identical to
  shaping-steps. **[HUMAN, checklist H2]** (H2 now names this file too).
- **L2 (age declaration inconsistent with the Orchestrator decision).** `studio/decisions/log.md`
  (2026-12-02) sets the declared Play target audience for pilot apps at **16+**, to avoid the CCPA opt-in
  requirement for known under-16 users. This app still declares **13–15, 16–17, 18+** (`listing.md`,
  plus open item 6, which says "not decided here"), "target audience 13+" (`data-safety.md`) and "for
  teenagers and adults" (`privacy-policy.md` Children). That does not match the decision or
  shaping-steps. If 13–15 is declared alongside personalised AdMob ads, there is a real
  CCPA risk.

## 5. Store copy
- Title "Yarn Runway: Enough Yarn?" (25 chars) and the short description are fine. There are no "#1/best/most/accurate"
  claims, results are labelled as estimates, and there are no health, financial or legal claims. Competitor names appear only in
  the internal title-choice note.
- **L1:** the full description ends "Free, with ads from **Google AdMob**." That puts a third-party
  trademark in the store copy, which the checklist does not allow. Play's "Contains ads" label already covers this.

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Defects (agent-fixable): both closed in attempt 2
1. **L1** (owner **growth-publisher**): in `store/listing.md` full description, change "Free, with ads from
   Google AdMob." to brand-free wording, e.g. "Free, with ads." Keep "Google AdMob" only in internal fields
   and in the privacy policy, where naming the SDK is required.
2. **L2** (owner **growth-publisher**; compliance-gate to confirm): apply the 16+ decision. In `listing.md`, set the target
   audience to "16–17, 18+" and close open item 6. In `data-safety.md`, change "target audience 13+" to "16+". In
   `privacy-policy.md` Children, use wording like shaping-steps: "intended for people aged 16 and over; not
   directed to children under 13 …".

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-5:** WIPO and TMview searches for `yarn runway`, `yarnrunway`, `enough yarn`, plus a `runway` scan in
  classes 9/28/41. Save screenshots to `apps/yarn-runway/research/`.
- **H1-6:** accept "Yarn Runway" in writing given RUNWAY (Runway AI) and PROJECT RUNWAY, or order a
  rename. If renamed, the uniqueness and legal gates re-run on the new name.
- **H2:** the first-release sign-off. It now also covers this app's US-state section.
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way doors, so no
`/escalate` is needed.

## Re-screen
Attempt 3 will check only the recorded outcomes of H1-5, H1-6 and H2, plus a delta check of any store, asset, dependency or name change. Everything else
only needs a delta check, unless dependencies, assets or the name change.
