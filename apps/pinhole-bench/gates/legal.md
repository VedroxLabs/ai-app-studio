---
gate: legal
app: pinhole-bench
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-05
attempt: 1
---

# Legal gate: Needle Hour (`pinhole-bench`) (attempt 1)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit abfe3e5 (full screen). Inputs: `app/` (pubspec, `pubspec.lock`, `lib/`,
`assets/`, `test_store/`), `ASSETS.md`, `store/listing.md`, `store/privacy-policy.md`,
`store/data-safety.md`, `store/feature-graphic.png`.

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** The open items are the same
kind we hold for every app: the three trademark databases cannot be searched by the agent, the
name needs a written accept, and the US-state privacy section needs a one-line confirmation.
This BLOCK stays until a human records **H1-17, H1-18 and H2-7** (Founder list **F-26, F-27,
F-28**). After the outcomes are recorded, attempt 2 is expected to PASS unless the searches
find a conflict.

| Area | Result |
|---|---|
| 1. Name and trademark ("Needle Hour" / "Needle Hour: Pinhole Designer") | **Open [HUMAN] H1-17, H1-18.** No "Needle Hour" app or mark found. Agent view: low risk. |
| 2. Assets and content (incl. store-only fonts) | OK |
| 3. Dependencies and in-app notices | OK (dbus MPL-2.0 is transitive, Linux only, and confirmed absent from the Android AOT build) |
| 4. Privacy policy and data safety | OK, except the US-state section: **open [HUMAN] H2-7** (identical to approved text) |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Needle Hour" / store title "Needle Hour: Pinhole Designer"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
Tried once each on 2026-12-05 for `needle hour`, no workaround attempted: tmsearch.uspto.gov
returned only a JavaScript shell ("Trademark search", no results), branddb.wipo.int returned
binary data, and TMview refused the fetch tool (robots.txt unreachable). All three move to
**[HUMAN] H1-17**. Partial evidence from public mirrors of USPTO data (trademark.justia.com,
markinton.com), found by web search on 2026-12-05:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| NEEDLE HOUR / NEEDLEHOUR | no record found | n/a | none |
| NEEDLE (Needle LLC, reg. 8004333, sn 99074408) | **live**, registered 2025-10-28 | 9/45: dating and social-networking app | shares "Needle" in class 9; different goods (dating). Human to open |
| NEEDLE MUSIC (sn 90452746) | suspension letter 2022-01-23; current status unknown | 9: music listening/sharing app | different goods and name. Human to note |
| NEEDLE (Needle Technologies, sn 90269977) | dead (abandoned 2023) | 9: dating app | none |
| NEEDLE (sn 80994257) | not retrievable (site error) | unknown | human scan in H1-17 covers it |
| NEEDLE BY NEEDLE, NEEDLE & CLOTH, THE NEEDLE LADY, ONE SECOND NEEDLE, WILD NEEDLE, NEEDLEBEARD GAMES and similar | various | sewing/craft goods, watches, game studio name | different names; "needle" is one word among others |

No live `NEEDLE ... HOUR` combination was found. "Hour" marks found ("GOLDEN HOUR", "MAGIC
HOUR") are photography-timing names unrelated to "Needle Hour".

### Web and Google Play
Searched 2026-12-05: `"Needle Hour" app OR trademark OR game`, `"NEEDLE HOUR" OR "NEEDLEHOUR"
trademark`, `"Needle Hour" pinhole OR photography OR podcast OR knitting`, `"Needle Hour"
Google Play OR App Store`, `"Needle Hour" -knitting brand OR company OR studio`, `NEEDLE
trademark class 9 software app live registration`.
- **No app, tool, company or brand named "Needle Hour"** was found.
- Nearby store names: "Needle Music" (iOS music app), "Needle Rush - Timing Challenge" (game),
  "NeedlePop" (puzzle), "Sticky Needle", "Needle Knit". None is in Photography and none is
  called "Needle Hour".
- One search result is an event organiser's page that may use "needle hour" informally for
  craft meetups. That is not a mark and is outside software.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- "Needle Hour" is not a famous brand, celebrity, franchise or character, and it is not a
  combination with a well-known mark. The subtitle "Pinhole Designer" is descriptive.

### Agent assessment
Both words are ordinary and fit the app (the pinhole is pricked with a needle; pinhole
exposures run long). The only live class 9 NEEDLE registration found covers a dating app.
**Risk: low.** Under "any doubt → don't ship", the name stays **BLOCK until H1-17 and H1-18
are recorded**, as for every app.

## 2. Assets and content
- All 9 files under `app/assets/` have a row in `ASSETS.md` (3 icon SVGs, the empty-state SVG
  and its 3 PNG densities, `drill_sizes.json`, `formats.json`). Launcher mipmaps,
  `ic_launcher.xml`, `nh_palette.dart` and `store/icon-512.png` are also listed. All are
  "Original (studio)", with tool and author named. No AI-image tools were used. **OK**
- Content data: 19 generic metric drill sizes and 5 standard image formats. These are facts,
  with no brand or catalogue data. **OK**
- Material Icons font (SDK, CC BY 4.0): listed, and credited in-app (see 3). **OK**
- Feature graphic viewed: the hole-and-cone motif and "Needle Hour" only. Screenshot data uses
  generic names ("Tin 50", "Roll film A", "Can 3") per the listing. No third-party brands.
  **OK**
- **Store-only fonts (`app/test_store/make_store_fonts.py`).** The script copies one glyph
  (U+2192 →) from the system DejaVu Sans into copies of the SDK's Roboto, written to
  `app/build/store_fonts/`. Checked:
  - `git check-ignore` confirms `build/` is ignored (`app/.gitignore:33`). No `.ttf`/`.otf` is
    tracked under `app/`. The fonts are loaded only by `test_store/store_screenshots_test.dart`
    and are not in `pubspec.yaml`, so they never ship in the APK/AAB.
  - Roboto (SDK `Roboto_LICENSE.txt`) is Apache-2.0, which permits modification.
  - DejaVu is under the Bitstream Vera licence with DejaVu changes in the public domain
    (`/usr/share/doc/fonts-dejavu-core/copyright`). It permits modification and adding glyphs
    if the result is not named "Bitstream" or "Vera". The output keeps the name Roboto, so
    that condition is met.
  - Nothing is distributed: the only output that leaves the repo is the rendered PNG
    screenshots, which are images, not font software.
  **OK.** (Suggestion, not a gate item: add one ASSETS.md line describing this build-time-only
  tool, as hook-across's listing did, so a later screen does not need to rediscover it.)

## 3. Dependencies and notices
- `flutter pub deps --style=compact` run at abfe3e5 (Flutter 3.50.1, Dart 3.14.0). Each hosted
  package's LICENSE in the pub cache was classified (pub.dev shows the same files): 87 hosted
  packages; all are BSD-3-Clause, BSD-2-Clause (`timezone`), Apache-2.0 (`clock`,
  `fake_async`, `google_mobile_ads`, `material_color_utilities`) or MIT (`petitparser`, `xml`,
  `yaml`), except **`dbus` 0.7.15: MPL-2.0**. No GPL/AGPL/LGPL. Path packages `studio_core` and
  `studio_base` are our own.
- **`dbus` (MPL-2.0).** Chain: `flutter_local_notifications` → `flutter_local_notifications_linux`
  (default Linux implementation) → `dbus`. It is pure Dart, with no native Android code. To
  confirm it is not in the Android build, I compiled the app with Flutter's own frontend server
  in release AOT mode with type-flow tree-shaking (`--aot --tfa -Ddart.vm.product=true`), the
  same step `flutter build apk` runs before `gen_snapshot`, once with `--target-os android` and
  once with `--target-os linux`:
  - Android kernel: **0** references to `package:dbus/` and 0 to `dbus-0.7.15`.
  - Linux kernel (control): 23 `package:dbus/` references.
  So `dbus` code is removed from the Android binary. (A full `flutter build apk` was not
  possible here: no Android SDK in this environment. The kernel is the input to the
  Android snapshot, so nothing removed there can reappear.) MPL-2.0 is file-level copyleft and
  would only matter if it were distributed. Even then, the duty would be to offer the unmodified
  MPL source files, not to open our own code. **Not in the Android build: OK, no human review
  needed.** If a desktop (Linux) build is ever made, that is a new screen.
- ASSETS.md records the `dbus` (MPL-2.0, Linux only) note under `flutter_local_notifications`.
  **OK**
- In-app notices: Settings → `StudioSettingsTiles` → "Open-source licences" (`showLicensePage`
  in studio_base). `registerStudioLicenses()` is called in `main.dart` and adds the Material
  Icons CC BY 4.0 text. The Settings → Credits dialog says "Material Icons by Google, licensed
  under CC BY 4.0" with the licence URL. I re-ran `test/ad_policy_test.dart` and
  `test/ac13_identity_test.dart` at abfe3e5: **24 passed**. **OK**

## 4. Privacy and terms
- `store/privacy-policy.md` exists and follows the template. It names Google AdMob / Google
  Mobile Ads SDK and links the partner-sites policy and Google's Privacy Policy. Contact is the
  `{{SUPPORT_EMAIL}}` placeholder and the developer name is `{{Developer name}}`. It covers
  UMP consent (EEA/UK/CH), US-state "sale/sharing" (it does not claim "we do not sell"), and
  "not directed to children under 13" (target 16+). **OK**
- Matches `store/data-safety.md`: the same four SDK data groups (Collected and Shared), no
  developer collection, local-only data (`needle_hour.json`, the plugin's reminder store, the
  session count, the UMP state), the three app permissions (POST_NOTIFICATIONS,
  RECEIVE_BOOT_COMPLETED, VIBRATE) with the same uses, Android backup, banner +
  interstitial / no rewarded / nothing in the first session, and the same deletion routes.
  **OK**
- US-state section: **word-for-word identical** to the float-rule text the Founder approved on
  2026-12-02 (diffed at abfe3e5). **[HUMAN, H2-7 / F-28]** applies, as for every app after
  the first.

## 5. Store copy
- Title "Needle Hour: Pinhole Designer" (29/30), short description and full description:
  no third-party brands, no film, camera or manufacturer names, no comparative claims about
  competitors, and no "#1/best/only/accurate/perfect" claims (grep).
- **"Rayleigh" and "Petzval"** appear as the names of the two optical constants (1.9 and 1.56),
  in the description and in the app's "About the formulas". They are the surnames of 19th-
  century scientists (Lord Rayleigh, Joseph Petzval), used in the ordinary scientific sense
  for public formulas. No endorsement is implied, and no live mark for either name in classes
  9/28/41 surfaced in the searches above. **OK**
- No health, financial or legal claims. "Treat results as a starting point and bracket
  important frames" is a proper caveat. The in-app line "Never look at the sun through any
  device." is a safety warning, not a claim. The copy does not mention the sun or eclipses.
  **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-17 (F-26):** USPTO, WIPO and TMview searches for `needle hour`, `needlehour` and
  `pinhole designer`, plus a scan of live `needle` marks in classes 9/28/41. Open NEEDLE reg.
  8004333 (class 9 dating app), NEEDLE MUSIC sn 90452746 and NEEDLE sn 80994257. Save
  screenshots to `apps/pinhole-bench/research/`.
- **H1-18 (F-27):** accept "Needle Hour" in writing (agent view: low risk), or order a rename.
  If renamed, the uniqueness and legal gates re-run on the new name.
- **H2-7 (F-28):** confirm the US-state section of this app's privacy policy (identical to the
  approved float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 2 will check the recorded outcomes of H1-17, H1-18 and H2-7. Everything else only needs
a delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name
change. If `pubspec.lock` changes, re-run the Android/Linux kernel check for `dbus`.
