---
gate: legal
app: mix-ledger
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-05
attempt: 1
---

# Legal gate: Mix Ledger (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit c4c4eaa. Inputs: `app/`, `ASSETS.md`, `store/listing.md`,
`store/privacy-policy.md`, `store/data-safety.md`, `gates/uniqueness-precheck.md`. (The working
tree also had uncommitted pinhole-bench and meterless changes from other agents; I did not use
or change them.)

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** This BLOCK stays until a
human records the outcomes of H1-13, H1-14 and H2-6 (see "Human items" below and
`studio/decisions/2026-12-02-founder-checklist-first-release.md`; Founder list F-21 to F-23).
No agent rework can clear it. After the outcomes are recorded, a delta re-screen (attempt 2) is
expected to PASS, unless the human searches find a conflict or the name is changed.

The name carries more risk than our earlier names: "Ledger" is the house mark of a well-known,
actively enforcing crypto-wallet company with live class 9 rights. The agent's view is
**low to moderate** risk (see section 1), and it is a human decision.

| Area | Result |
|---|---|
| 1. Name and trademark | **Open [HUMAN] H1-13, H1-14.** No "Mix Ledger" app or mark found; LEDGER (Ledger SAS) is live in class 9; databases not searchable by the agent. |
| 2. Assets and content (icon, `formats.json`, store graphics) | OK |
| 3. Dependencies and in-app notices (incl. new `studio_base`, url_launcher_windows 3.1.7) | OK |
| 4. Privacy policy and data safety | OK, except the US-state section, which is **open [HUMAN] H2-6** (identical to approved text) |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Mix Ledger" / store title "Mix Ledger: Darkroom Bath Log"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
Tried once each on 2026-12-05, no workaround attempted: tmsearch.uspto.gov returned only a
JavaScript shell with no results; branddb.wipo.int returned binary data; tmdn.org/tmview was
refused (robots.txt unreachable). All three move to **[HUMAN] H1-13**. Partial evidence from
public mirrors of USPTO, UK IPO and WIPO data (trademarks.justia.com, markinton.com,
ipo.gov.uk journal, WIPO UDRP decision D2025-0296), found by web search on 2026-12-05:

| Mark | Owner | Status | Class / goods | Relevance |
|---|---|---|---|---|
| MIX LEDGER / MIXLEDGER | n/a | no record found | n/a | none |
| LEDGER (US reg. 7666835, sn 98225514) | Ledger SAS (Paris) | **live**, registered 2025-01-28 | class 9: hardware and firmware for generating and securing cryptographic private keys | **shares "Ledger"; class 9.** Goods are crypto security hardware/firmware, not record-keeping apps |
| LEDGER OS (sn 79425344, IR 1858291) | Ledger | pending (US); auto-protection date 2026-12-05 | classes 9/35/38/42, incl. broad "downloadable applications", database management | **broadest class 9 software wording found**; human to open |
| LEDGER NANO / LEDGER (UK designation of IR 1889951) | Ledger SAS (rep. Tmark Conseils) | published 2025-12-19 | class 9: hardware, cards, e-wallets, crypto keys | crypto goods |
| LEDGER (sn 87765473, figurative, chip-card device; "LEDGER" disclaimed) | Ledger SAS | allowed, 3rd extension (not registered) | classes 9/35/38/42: crypto key security | note the US word was disclaimed in this filing |
| LEDGER (French word mark 2015, classes 35/36/38) and EU figurative LEDGER (2021, classes 6/9/35/36/38/42) | Ledger SAS | live (cited in D2025-0296) | finance, crypto | EU rights exist; TMview needed |
| LEDGER BLUE, LEDGER NANO S, LEDGER VAULT, LEDGER STAX | Ledger SAS | various | crypto | family of LEDGER-prefixed marks |
| MIXLOG (reg. 5301906, sn 86507750) | individual | **live** | class 9: software for creating searchable databases | same "mix + record" structure; different word and goods focus. Human to note |
| IXLEDGER (sn 87585928) | iXledger Ltd. | status not retrieved | likely blockchain/insurance | human scan covers it |

Enforcement note: Ledger SAS uses counsel to file UDRP complaints (D2025-0296, LEDGER STAX,
denied 2025-04-07). The panel did not accept that use of "ledger" alone showed targeting of the
brand. "Ledger" is a dictionary word for a record book, and it is widely used for accounting
and record-keeping software.

### Web and Google Play
Searched 2026-12-05: `"Mix Ledger" app OR trademark`, `"Mix Ledger" darkroom OR film OR
chemistry OR android`, `"MIXLEDGER" OR "MIX LEDGER"`, `LEDGER trademark Ledger SAS class 9`,
`Ledger SAS trademark opposition "ledger" app name dispute`, `DARKROOM trademark class 9`.
- **No app, tool or brand named "Mix Ledger"** was found (agrees with the uniqueness pre-check).
- Ledger SAS's app is "Ledger Wallet" / "Ledger Live" (crypto). Search results are full of
  sites.google.com pages impersonating it. This shows the brand is a phishing target, so Google
  may treat "Ledger" app names with extra care (a Play impersonation-policy reading is a
  compliance-gate question, not a trademark one).
- "Darkroom" in the subtitle: DARKROOM (reg. 5714905, Darkroom Studios LLC) is live in classes
  35/42 (software development and branding services), and there is a well-known iOS editor
  "Darkroom: Photo & Video Editor" (Bergen Co.). Our use is the literal photographic darkroom,
  in a descriptive subtitle, next to our own brand. Human to note in H1-13.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- "Mix Ledger" is not a celebrity, franchise or character. "Ledger" is a famous brand only in
  the crypto field.

### Agent assessment
- **For:** "Ledger" is a common word and descriptive of what the app is (a record of each
  bath). "Mix" comes first and is the dominant word in our mark. The goods differ (offline
  photo-chemistry record keeping, Photography category, vs. crypto key hardware and wallet
  software). The listing, icon and colours contain nothing crypto- or finance-like. A US filing
  by Ledger SAS disclaimed "LEDGER".
- **Against:** Ledger SAS holds live class 9 rights, some EU/UK rights may carry a reputation
  claim that does not require similar goods, the LEDGER OS filing claims broad "downloadable
  applications", and the owner enforces through counsel. Any dispute, even a weak one, would
  be a Founder one-way door (legal threat).
- **Rating:** low to moderate. Under "any doubt → don't ship": **Name verdict: BLOCK until
  H1-13 and H1-14 are recorded.** A rename is a two-way door owned by the Orchestrator and is
  cheap now: the listing says only `AppConfig.appName`, the Android label, the title, the
  feature graphic text and the listing brand mentions would change. If the Orchestrator would
  rather avoid the human item, a rename without "Ledger" is the agent-side route (then the
  uniqueness and legal gates re-run on the new name).

## 2. Assets and content
- **Coverage:** all 4 files under `app/assets/` (`formats.json`, `icon/icon.svg`,
  `icon/icon-foreground.svg`, `icon/icon-background.svg`) have rows in ASSETS.md. So do the
  15 launcher PNGs, `mipmap-anydpi-v26/ic_launcher.xml`, `store/icon-512.png` and the Material
  Icons font (CC BY 4.0). Apart from these, `android/.../res` holds only Flutter's template
  `launch_background.xml` and `styles.xml`. `pubspec.yaml` bundles `assets/formats.json` and
  `assets/icon/`, and no fonts. **OK**
- **Icon:** the SVGs contain no `<text>`, `<image>`, font or link reference. I re-rendered
  foreground and background with cairosvg at all 5 densities: they match the shipped PNGs
  pixel for pixel (mean difference 0.0). The graduate-with-tallies design has no brand-like or
  crypto-like marks. **OK**
- **`assets/formats.json`:** five generic film formats (135-36, 135-24, 120, 4×5, 8×10) with
  roll-equivalent numbers. Factual, no brands, no third-party data. The app ships no developer,
  kit or rule presets (spec, listing B3, `scope_guard_test`). **OK**
- **Screenshots and feature graphic:** rendered from the app's own widgets. I viewed the
  feature graphic and 01: only app UI, generic user labels ("Dev A", "Fixer 1", "Stop bath"),
  no third-party brands or ad creatives. Rendered with SDK Roboto (Apache-2.0); no merged or
  patched fonts this time. **OK**
- No AI-generated assets, no audio, no third-party text.
- *Non-blocking (asset-art/builder):* ASSETS.md's "Staging note" still says `app/` does not
  exist yet. It is stale; remove it on the next edit.

## 3. Dependencies
`flutter pub deps --style=compact` (Flutter 3.50.1, Dart 3.14.0) was run in
`apps/mix-ledger/app`. It lists 79 packages. Compared with hook-across today, the only
difference is `url_launcher_windows` 3.1.7 (hook-across 3.1.6), BSD-3-Clause. Both apps now
resolve the new path package `studio_base` 0.1.0 (studio's own code, re-exported by
`studio_core`). I checked the LICENSE file in the pub cache for every hosted package: all are
BSD-3-Clause, Apache-2.0 (`clock`, `fake_async`, `google_mobile_ads`,
`material_color_utilities`) or MIT (`yaml`). SDK packages (`flutter`, `flutter_localizations`,
`flutter_test`, `flutter_web_plugins`, `sky_engine`) are covered by the Flutter SDK licences.
There is no GPL, AGPL, LGPL or unknown licence. **OK**
*Non-blocking suggestion (flutter-builder):* the ASSETS.md dependency table lists direct
dependencies only; adding `path_provider_android`, `path_provider_foundation`, `jni_flutter`
and `studio_base` would make it complete.

- **Notices:** `main.dart` calls `registerStudioLicenses()` (now in `studio_base`, re-exported
  by `studio_core`; idempotent). Settings shows `StudioSettingsTiles` (Open-source licences via
  `showLicensePage`) and a Credits dialog whose text ends "Material Icons by Google, licensed
  under CC BY 4.0 (https://creativecommons.org/licenses/by/4.0/)". I ran
  `test/ad_policy_test.dart` (incl. "Material Icons (CC BY 4.0) is credited and on the
  licences page") and `test/app_test.dart` (incl. "settings has privacy policy, licences,
  credits"): **all 16 passed**. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template structure. It names Google AdMob /
  Google Mobile Ads SDK and links https://policies.google.com/technologies/partner-sites. The
  contact is the `{{SUPPORT_EMAIL}}` placeholder and the developer name is a placeholder. It
  covers UMP consent in the EEA, UK and Switzerland, and says "intended for people aged 16 and
  over ... not directed to children under 13" (matches the listing's 16+). **OK**
- It discloses the app-specific behaviour: ledger in one app-private file, settings in
  preferences, free-text labels and notes stay on the phone, nothing from the ledger goes to the
  ads SDK, Android backup is on, no notification permission in v1 (reminders off), no
  location/camera/storage permissions, the stopwatch needs no permission. **OK**
- It matches `store/data-safety.md`: the same four SDK data groups, "shared: yes", no developer
  collection, the same local data and keys, two ad formats with no rewarded ads, no ads in the
  first session, the same deletion routes. **OK**
- The "US state privacy rights (including California)" section is marked HUMAN REVIEW REQUIRED.
  I diffed it against `apps/float-rule/store/privacy-policy.md`: it is **word-for-word
  identical** to the section the Founder approved on 2026-12-02 (H2-2). I do not extend that
  approval to a new file. **[HUMAN, H2-6]**
- The policy calls the app "a free record-keeping tool". If the Orchestrator ever moves this
  app to the paid / ads-free `studio_base` track, the policy, data safety and listing must be
  rewritten and re-screened.

## 5. Store copy
- Title, short and full descriptions, release notes and the feature graphic contain no
  third-party brands: no developer, fixer, kit, film, manufacturer or competitor names
  (checked against `research/competitors.csv`, incl. "Chem Log"). "135", "120", "4×5", "8×10",
  "blix" and "stop" are generic. "Darkroom" is used in its ordinary meaning (see section 1).
  **OK**
- No "#1", "best", "only" (market sense), "first" (market sense), "easy", "perfect" or
  "accurate" claims, no ratings and no "no other app" claim. Feature claims map to tested
  behaviour (listing copy notes, `gates/qa.md`). **OK**
- **No health, safety or financial claims.** The copy says plainly: "Mix Ledger keeps records.
  It does not give chemistry, safety or disposal advice: follow your chemistry's own
  instructions and local disposal rules." The same line is in the app (`Strings.disposalLine`).
  This is the right framing for an app about photographic chemicals. "Ledger" here is a record
  of baths; the copy contains no money, finance or crypto wording. **OK**
- Reminders are off in v1 and not mentioned anywhere. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-13 (F-21):** USPTO, WIPO and TMview searches for `mix ledger`, `mixledger` and
  `darkroom bath log`, plus a scan of live `ledger` marks in classes 9/28/41 (and EU/UK marks
  with a reputation claim). Open LEDGER reg. 7666835, LEDGER OS sn 79425344 / IR 1858291, the
  EU figurative LEDGER mark, MIXLOG reg. 5301906 and DARKROOM reg. 5714905. Save screenshots to
  `apps/mix-ledger/research/`.
- **H1-14 (F-22):** accept "Mix Ledger" in writing (the agent rates the risk low to moderate:
  "ledger" is descriptive and the goods differ, but Ledger SAS has live class 9 rights and
  enforces), or order a rename. If renamed, the uniqueness and legal gates re-run on the new
  name.
- **H2-6 (F-23):** confirm the US-state section of this app's privacy policy (identical to the
  approved float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 2 will check the recorded outcomes of H1-13, H1-14 and H2-6. Everything else only needs
a delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name
change. A rename makes the attempt-2 name section a full screen.
