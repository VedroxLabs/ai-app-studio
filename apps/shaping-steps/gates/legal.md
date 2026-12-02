---
gate: legal
app: shaping-steps
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-02
attempt: 1
---

# Legal gate: Shaping Steps

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[counsel]** need review by the Founder or counsel they choose.

## Verdict
**BLOCK.** Three defects:
1. The three official trademark databases could not be queried from this environment.
2. The app ships the Flutter SDK's Material Icons font, which comes with a CC-BY-4.0 licence
   file, and the app shows no attribution for it.
3. The privacy policy has no CCPA/CPRA sale/share statement. This needs a human to decide.

Dependencies, original artwork, store copy and the other privacy-policy items are clear.

## 1. Name and trademark: "Shaping Steps" / "Shaping Steps: Knit Calculator"
Searches run on 2026-12-02. Free sources only, no logins.

| Source | Result |
|---|---|
| USPTO Trademark Search (tmsearch.uspto.gov) | **Not reachable.** The egress proxy refused curl (HTTP 403, host not allowed). WebFetch returned only the empty JS shell ("Trademark search"), with no results. |
| WIPO Global Brand Database (branddb.wipo.int) | **Not reachable.** curl was refused by the proxy (403). WebFetch of the quick-search URL returned "[binary data]" (JS app), with no results. |
| EUIPO / TMview (tmdn.org/tmview) | **Not reachable.** curl was refused by the proxy (403). WebFetch failed with "robots.txt unreachable". |
| Google Play search | **Not reachable.** play.google.com/store/search is robots-disallowed for the fetch tool. As a substitute I ran a web search over Play and App Store pages: no app named "Shaping Steps" found. |
| Web search: "Shaping Steps", "Shaping Steps" trademark, "Shaping Steps" app, "Shaping Steps" knitting/crochet/Google Play, "Knit Calculator" trademark | No mark or app named "Shaping Steps" found. In secondary sources (Justia), no "KNIT CALCULATOR" mark found. Other hits are noted below. |

Secondary hits (not conflicts in my view, but **[counsel]** should confirm):
- **"Shaping Steps ABA"** (Shaping Steps ABA PLLC, Austin TX): an ABA therapy provider that uses
  the identical name as a trade name. These are healthcare services (likely Nice class 44, not
  9/28/41). Registration status unknown, because USPTO could not be queried.
- **STEPS** (USPTO reg. from serial 86203927): live, class 9, covering downloadable media in the
  field of "personal potential". It shares only a single common word, and the goods are different.
- Other "SHAPING ..." / "... STEP ..." marks on Justia (SHAPING CHANGE, STEP 'N SHAPE, SHAPE IT
  UP and others): none is identical, and none has been shown to be in class 9/28/41 for craft
  software. Not checked against the official register.
- The name is not a famous brand, celebrity, franchise or character as far as I can tell. "Knit
  Calculator" in the title is descriptive.

**Name verdict: BLOCK** (standing rule: a database that can't be reached is recorded and
blocked, never guessed).

## 2. Assets
| Item | Finding |
|---|---|
| `app/assets/icon/icon.svg`, `icon-foreground.svg`, `icon-background.svg` | Listed in ASSETS.md as Original (studio). I read the source: plain hand-written paths and rects, with no embedded fonts, text, images or external references. **OK** |
| 15 launcher PNGs (`mipmap-{mdpi..xxxhdpi}/ic_launcher{,_foreground,_background}.png`) + `mipmap-anydpi-v26/ic_launcher.xml` | All listed. I re-rendered the SVGs with cairosvg: the foreground and background PNGs match pixel for pixel (mean diff 0.00). The legacy `ic_launcher.png` files and `store/icon-512.png` are the same artwork, cropped or masked (checked visually). **OK** |
| `store/icon-512.png` | Listed. Original. **OK** |
| `store/feature-graphic.png`, `store/screenshots/01..06.png` | Not in ASSETS.md. Provenance is documented in `store/listing.md` and `app/test_store/store_screenshots_test.dart`: rendered from the app's own widgets, the original icon, Roboto and Material Icons from the SDK. The screenshots contain no third-party brands or content. The ASSETS.md row rule applies to `app/assets/`, so this does not block on its own. It is part of the defect 2 fix. |
| Roboto (store graphics only, not bundled in the app; Android uses the system font) | SDK `material_fonts/Roboto_LICENSE.txt` = **Apache-2.0**. Commercial use is OK and rendered images need no credit. **OK** |
| **Material Icons font** (`MaterialIcons-Regular.otf`, bundled into the APK because `uses-material-design: true`; also visible in the screenshots) | The SDK's `bin/cache/artifacts/material_fonts/MaterialIcons_LICENSE.txt` is **CC-BY 4.0**. The app's NOTICES (what `showLicensePage` shows) has **no** entry for it. I checked the built `NOTICES.Z`: no "Attribution 4.0" text and no Material Icons mention. The Credits dialog does not mention it. ASSETS.md does not list it. **DEFECT 2** |
| Content (shaping maths, pattern wording) | Original. Abbreviations such as k2tog, M1, sc/dc, BO/CO and "rep from *" are generic craft terms. No copied text found. **OK** |
| AI-generated assets | None. |

## 3. Dependencies
Ran `flutter pub deps --style=compact` (Flutter 3.50.1). I checked every resolved package two
ways: the LICENSE file in the pub cache, and the pub.dev licence and publisher tags (API, 2026-12-02).
- All 68 hosted packages are **BSD-3-Clause**, except: `clock`, `fake_async` and
  `material_color_utilities` (**Apache-2.0**), and `yaml` (**MIT**). `google_mobile_ads` 9.2.0 is
  **Apache-2.0** (publisher google.dev).
- `material_ui` and `cupertino_ui` are verified publisher **flutter.dev**, BSD-3, so they are not typosquats.
  `listen`, `record_use`, `jni_util`, `code_assets` and `hooks` are flutter.dev/dart.dev, BSD-3.
- SDK packages (`flutter`, `flutter_localizations`, `flutter_web_plugins`, `flutter_test`) are
  covered by the Flutter BSD-3 licence. `sky_engine` is an engine aggregate notice. Its only "GNU"
  mention is a libjpeg note about the Autoconf build script, which is not a GPL obligation.
- `studio_core` is in-house (path dependency) with no LICENSE file. That is acceptable for internal code.
- No GPL, AGPL, LGPL or unknown licence. **OK**
- Note, non-blocking: the native Google Mobile Ads SDK (`play-services-ads`) and UMP are
  proprietary Google SDKs under Google's terms, not open source. Those terms are accepted when
  the Founder creates AdMob (account item #2). This is inherent to the ad-supported model
  approved on 2026-12-01.
- `showLicensePage` is reachable: Settings → "Open-source licences" (`studio_core`
  `StudioSettingsTiles`). **OK**

## 4. Privacy and terms
| Check | Finding |
|---|---|
| `store/privacy-policy.md` exists, derived from template | Yes |
| Names Google AdMob / Google Mobile Ads SDK and links partner-sites policy | Yes |
| Matches `store/data-safety.md` | Yes. Data safety lists 5 rows: approximate location, app interactions, crash logs, diagnostics, device IDs. The policy covers all of them (crash logs fall under "Diagnostic information"). Both say there is no developer collection, local-only storage and no accounts. On deletion, data safety says "No" and the policy says "we hold no data; Google tools" (consistent). |
| Contact email placeholder | `{{SUPPORT_EMAIL}}` is present for the Founder to fill. `{{Developer name}}` is also a placeholder. **OK for the gate**, but both must be filled before publish. |
| GDPR/UK GDPR consent via UMP | Covered. |
| Not directed to children under 13 | Stated. |
| **CCPA/CPRA "we do not sell" wording reviewed** | **Missing.** CCPA/CPRA is named only in "Your rights". There is no statement on "sale" or "sharing for cross-context behavioural advertising". With AdMob ads (personalised where allowed), a plain "we do not sell" claim may not be accurate, and Google's US-state (RDP) settings may matter. **DEFECT 3 [counsel]** |
| Privacy-policy URL in app | Placeholder `https://example.com/privacy`. This belongs to the compliance gate and the Founder (#5). Not a legal defect, but it must be fixed before publish. |

## 5. Store copy (`store/listing.md`)
- Title "Shaping Steps: Knit Calculator" (30 chars), short and full description: no
  third-party brand names, no competitor comparisons, no "#1/best/most", no ratings or awards,
  no health, financial or legal claims. "Calculators work offline" matches local-only maths. **OK**
- Brand names (DROPS, Lion Brand, My Row Counter, StitchEven, Amidoria) appear only in the
  internal keyword-research notes, never in the copy that ships. **OK**

## 6. Open matters
- No takedown, complaint, legal threat or regulator contact is known for this app or name. **OK**

## Defects (attempt 1)
1. **Trademark clearance not completed.** USPTO, WIPO Global Brand Database and TMview could
   not be reached (proxy 403, JS-only pages, robots), and Play search is robots-blocked.
   *Owner:* **Orchestrator**. Either have the egress allowlist opened for `tmsearch.uspto.gov`,
   `branddb.wipo.int` and `www.tmdn.org` (JSON endpoints) and re-run this gate, or have a human
   run the three searches in a browser ("shaping steps", "shaping step", "shapingsteps";
   classes 9/28/41) and record the results, with dates and screenshots, in this file's next
   attempt. [counsel] should also look at "Shaping Steps ABA" (identical trade name, therapy
   services).
2. **Material Icons font: CC-BY-4.0 attribution missing, and the font is not recorded.**
   *Owners:*
   - **platform-core**: in `packages/studio_core`, register the Material Icons licence with
     `LicenseRegistry.addLicense` so it shows in the "Open-source licences" page for every app.
     Use the text and licence name from the SDK's `MaterialIcons_LICENSE.txt`, with "Material
     Icons by Google" credit.
   - **flutter-builder**: add a credit line to `Strings.creditsBody`, for example "Icons: Material
     Icons by Google, licensed under CC BY 4.0".
   - **asset-art**: in ASSETS.md, add rows for the bundled Material Icons font (SDK, CC-BY-4.0,
     credit yes) and for `store/feature-graphic.png` and `store/screenshots/*`. Record their
     sources: original UI, Roboto (Apache-2.0) and Material Icons (CC-BY-4.0).
   - [counsel]: Google's upstream material-design-icons repository is generally published under
     Apache-2.0, while the Flutter SDK artifact ships a CC-BY-4.0 file. Crediting under both is
     the safe course.
3. **Privacy policy has no CCPA/CPRA sale/share disclosure.** *Owner:* **compliance-gate** to
   draft the wording in `store/privacy-policy.md` (and check it against data-safety and the
   AdMob US-states and RDP settings). Then **Founder/counsel** to review it as part of the
   first-release sign-off below. **BLOCK for human review.**

## Release condition (not a gate defect, but required before the first public release)
- The Founder (or chosen counsel) must read `templates/privacy-policy.md` and
  `checklists/legal-screen.md` once, and record that in `studio/decisions/`. No such record exists
  yet (`studio/decisions/` contains only `log.md`). *Owner:* Orchestrator, to raise this with the
  Founder before any upload. This is the studio's first-ever release candidate.

## Re-screen
After the fixes, run attempt 2 and re-check items 1 to 3. Everything else passed and only
needs a delta check, unless dependencies or assets change.
