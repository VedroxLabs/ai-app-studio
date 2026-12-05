# Store listing: Needle Hour (`pinhole-bench`)

Author: growth-publisher · Date: 2026-12-05 · Gates: QA PASS (2026-12-05, attempt 2, at 2ed5391); compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py pinhole-bench` to report all four gates PASS (today: QA PASS,
compliance/uniqueness/legal MISSING), a public privacy-policy URL, a support email, and human
review of the US-state privacy section of `store/privacy-policy.md`.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Needle Hour: Pinhole Designer | 29 / 30 chars |
| Short description | Size the hole for your pinhole camera, check coverage and log long exposures. | 77 / 80 chars |
| Category | App → Photography | |
| Tags | Photography; Tools; Hobbies; Reference; Productivity. Pick the closest matches from Play Console's fixed tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (Founder account item, docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` (`AppConfig.privacyPolicyUrl` still defaults to a placeholder) | public |
| Target audience | 16–17, 18+ (pilot decision: 16+, `studio/decisions/log.md` 2026-12-02; adult hobby, no school-project framing; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners at the end of Cameras, below the Designer result and on the Films list; one capped interstitial when leaving Countdown after a completed frame, never while a frame runs; no rewarded ads; nothing in the first session) | |
| In-app purchases | No | |
| Website | none | |

Title choice: binding condition B1 of `gates/uniqueness-precheck.md`. The brand "Needle Hour"
comes first; "Pinhole" sits in the subtitle after the colon, never as the first word. The
subtitle "Pinhole Designer" leads with the differentiator (hole design, B3) and avoids "Meter",
"Calculator", "Exposure", "Timer", "Cam" and "Obscura" (crowded competitor titles) and
"game"/"train"/"practice" (B5). No superlatives, no "free", no "app" filler. Name ratios are in
the screening table below: all below the 0.50 rename line and the 0.85 store line.

Spelling: no British/US variant words in the description ("meter" is the instrument in both;
"colour" does not occur), so one text serves en-GB and en-US.

## Full description (≤ 4000 chars)

Character count: 3,483 of 4,000.

```
Needle Hour starts where a pinhole camera starts: with the hole. Type the distance from the hole to the film and pick your format, and the app works out the hole size, the f-number and how well the image covers the frame. Save the result as a camera and keep using it on every shooting day. It works offline, with no account and no camera permission.

Design the hole
Enter the focal length (5 to 500 mm) and a format: 135, 120 6×6, 120 6×9, 4×5 sheet, or your own paper size in mm. Choose the Rayleigh constant (1.9), the Petzval constant (1.56) or your own value. The Designer shows:
• the optimal hole diameter and its f-number
• the diagonal angle of view
• the corner falloff in stops
• the nearest metric drill size, 0.10 to 1.00 mm
For example, 50 mm on 135 film gives a 0.32 mm hole at f/159 and a 46.8° angle of view.

Measure the hole you made
A needle-pricked hole is seldom exactly the planned size. Switch to Measured hole, type the diameter you measured and Needle Hour shows the real f-number and how far it is from optimal, such as "+27 % vs optimal" for a 0.40 mm hole at 50 mm. That measured f-number is the one used for your exposures.

See coverage before you build
A short focal length on a big format darkens the corners. When the falloff passes 2 stops, the Designer warns "Strong vignetting". It also checks the thickness of your hole material and tells you when the edge of the hole will cut off the corners of the image.

Keep a log of solargraphy cans
Very long exposures run for weeks or months. Give each can or box a card with a label, start date, a place you type in yourself (no GPS) and a planned end date, plus a note. Switch on a reminder and the app sends one notification around 09:00 on the end date, so you remember to take it down.

From a meter reading to a time
Open a saved camera, set your light meter or meter app to the film's ISO and type the reading, for example f/16 at 1/25 s. Needle Hour converts it to the camera's f-number. If you have no meter, a plain list of light conditions fills in a starting value. Add your films with their ISO and, if you like, the reciprocity values from the datasheet, as a power law or a table of 3 to 5 points with a log-log curve preview. No film data comes bundled: you type in your own. Results beyond your table's last point are marked "extrapolated".

A countdown for each frame
Queue up to 36 frames, start each one when you open the shutter and see large minutes and seconds. For exposures of 30 seconds or more, the phone vibrates 10 seconds before the end and again at zero, and the screen stays on while a frame runs. Leave the app and come back: the countdown follows the clock, so it shows the time left or how long ago the frame ended. Add a note to each frame.

Settings include "About the formulas", which lists every formula the app uses. Treat results as a starting point and bracket important frames.

Permissions
Notifications: on Android 13 and later you are asked once, when you switch on a solargraphy reminder. Run at startup: restores your reminders after the phone restarts. Vibration: countdown cues. No camera, microphone or location access.

Free, with ads. No ads in your opening session. After that, a banner can appear at the end of the camera list, below the Designer result and on the film list. A full-screen ad can appear when you leave the countdown after a frame has finished, at most once every 90 seconds and never while a frame is running. No in-app purchases.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, the spec, `lib/features/ads/ad_breaks.dart`, the
  manifest and `gates/qa.md` (attempt 2). Every claim maps to shipped, tested behaviour:
  - focal 5–500 mm, the five formats, Rayleigh 1.9 / Petzval 1.56 / custom constant, optimal
    Ø, f-number, diagonal angle, falloff, nearest drill 0.10–1.00 mm: spec screen 2, AC2
    (`optics_test`, `ac02_04`); "50 mm on 135 → 0.32 mm, f/159, 46.8°" is AC2's case;
    screenshot 01;
  - measured hole, "+27 % vs optimal" at Ø 0.40 / 50 mm, exposure uses the measured f-number:
    AC4; screenshot 03;
  - "Strong vignetting" over 2 stops and "Hole edge cuts the corners" from material thickness:
    AC3; screenshot 02;
  - solargraphy cards (label, start, typed place, planned end, reminder, note), one inexact
    notification at 09:00 local on the end date ("around" because it is inexact): AC9,
    `qa_reminder_edge`; screenshot 08;
  - meter transfer, light-condition fallback list, user films with ISO, power law or 3–5 point
    table with log-log preview, "extrapolated" badge, no bundled film data: AC5–AC7; screenshots
    05, 07;
  - countdown: 36-frame queue, m:ss digits, vibration at T−10 s for exposures ≥ 30 s and at 0,
    screen kept on while running, wall-clock remainder / "ended … ago", per-frame notes: AC8;
    screenshot 06;
  - "About the formulas" and "bracket important frames": `Strings.formulasBody`;
  - permissions paragraph: merged release manifest (QA): `POST_NOTIFICATIONS` (asked on the
    first reminder toggle), `RECEIVE_BOOT_COMPLETED` (plugin boot receiver), `VIBRATE`; no
    CAMERA, RECORD_AUDIO or location;
  - ad rules: spec "Ads", AC11, `ad_breaks.dart` (never while a frame runs, ≥ 90 s, never in
    the first session), `ad_policy_test`.
- **Pre-check binding conditions:**
  - **B1:** "Pinhole" is not the first word of the title; it appears in the subtitle,
    short and full description only.
  - **B2/B3:** the lead and the first four sections are hole design, measured hole, coverage and
    the solargraphy log. Meter transfer, reciprocity and the countdown follow, described
    plainly with no comparative or "unique" wording.
  - **B4:** no camera metering, no camera permission, no film presets ("No film data comes
    bundled"). No film, camera or manufacturer names anywhere (copy, screenshots, graphic).
  - **B5:** "game", "train", "practice", "score", "guess" and "contact sheet" do not appear.
    The light-condition list is called "a plain list".
- **No eclipse or sun-viewing content.** The words "sun" and "eclipse" do not occur in the
  title, descriptions or release notes. Solargraphy is described as very long exposures
  of cans and boxes. The in-app safety line ("Never look at the sun through any device.") is
  visible in screenshot 08 as shipped UI; the copy does not elaborate on it.
- **No "best/only/first/#1/most/easy/perfect/accurate/unique" claims.** None of these words occur in the
  title, short or full description or release notes (checked with grep; the release notes open
  with "Initial release." rather than our usual "First version."). The ads sentence says "opening session" instead of "first session"; "most" occurs once, in the cap "at most once every 90 seconds".
  "Results are a starting point" is the app's own caveat.
- **No third-party trademarks** in the title, descriptions, release notes, screenshots or
  feature graphic. "Rayleigh" and "Petzval" are the names of the optical constants (public
  science), not brands. The ads SDK vendor is named only in the privacy policy, Data safety and
  this internal table.

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description of each listing.md; concept.md for our apps without a listing; the
full title "Needle Hour: Pinhole Designer" for name ratios). All are below the 0.30 own-portfolio line and the 0.40
store line:

| Compared with | Text cosine | Name ratio |
|---|---|---|
| mix-ledger listing (Soup Count: Film Bath Life) | 0.180 | 0.29 |
| hook-across listing | 0.150 | 0.24 |
| round-repeat listing | 0.128 | 0.27 |
| yarn-runway listing | 0.127 | 0.22 |
| float-rule listing | 0.124 | 0.28 |
| shaping-steps listing | 0.109 | 0.24 |
| meterless concept.md (no listing yet; batch sibling) | 0.193 | 0.26 (registry name) |
| ghar-register / host-folio / story-chair concept.md | ≤ 0.107 | ≤ 0.31 |
| Registry rows of other apps (name + pitch + keywords + differentiator) | ≤ 0.078 (meterless) | ≤ 0.31 |
| Pinhole Camera Calculator (Play) | 0.151 | 0.37 |
| Pinhole Exposure Meter (Play) | 0.148 | 0.47 |
| Lightmeter: Film & Logbook (Play) | 0.144 | 0.29 |
| Pinhole Calculator (Play) | 0.043 | 0.38 |
| Exposure Assistant / Exposure Calculator (Play) | ≤ 0.047 | ≤ 0.26 |
| Pinhole Assist (iOS; scratch row from the pre-check's summary, not in the CSV) | 0.098 | 0.47 |
| PinholeMeter / PinholeCam (iOS; scratch rows, thin one-line summaries) | ≤ 0.131 | ≤ 0.49 |

Measured 2026-12-05 (title 29, short 77, full 3,483 chars). The listing
vs our own `pinhole-bench` registry row is 0.318 (same app, expected). The three iOS rows are
not yet in `research/competitors.csv` (the pre-check's non-blocking ask of market-analyst is
still open); their summaries here are one-liners, so treat those three scores as indicative.
`python3 scripts/similarity_check.py apps/pinhole-bench/store/listing.md --registry … --competitors …`
scores 0.000 everywhere because it parses concept-brief fields that a listing does not have;
the table above applies the same functions to the listing text directly (as for mix-ledger).

## Keywords

Primary: **pinhole camera calculator** ·
Secondary: **pinhole size**, **pinhole f-number**, **solargraphy**, **pinhole exposure**,
**reciprocity failure**

Research (2026-12-05, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (same limitation as our
  other listings). Substitutes: `research/competitors.csv` and the pre-check's web searches.
- Competitor titles carry "pinhole calculator", "pinhole camera calculator" and "pinhole
  exposure meter", so those phrasings are what users type; we use them as keywords in the
  description, not in the title (B1). "Pinhole" is in our title subtitle; "hole size",
  "f-number", "focal length", "vignetting", "solargraphy", "reciprocity" and "drill size" occur
  naturally in the description without repetition lists. "Solargraphy" has no Android tool in
  the CSV.
- **Recheck before upload:** once a Play Console account exists, type the keywords into Play
  search on a device and adjust description wording (not the title) if a phrasing is clearly
  preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, recorded in ASSETS.md; 24-bit RGB).
- Feature graphic 1024×500: `store/feature-graphic.png` (24-bit RGB), per the ASSETS.md brief.
  Pale sky #E3EEF7 ground, centred composition: the icon's hole-and-cone motif drawn large in
  code (`_MotifPainter`, same parts as `assets/icon/icon-foreground.svg`): a graphite image
  plane spanning 700 px with a small inverted sun-yellow image, the sun-yellow light cone
  widening upward from the hole across most of the width, and the graphite plate with the hole
  ring in the lower third; "Needle Hour" centred below in graphite #2E3440, Roboto bold 84 px.
  No icon tile, no camera body, no dark ground, no tagline, no "game/train/practice/meter"
  wording. Differs from the dark-ground / text-left / icon-right layout (round-repeat,
  hook-across), icon-left (shaping-steps, float-rule), card-stack-left (mix-ledger) and the
  full-bleed strip reserved for meterless.
- Phone screenshots, 1080×1920, 24-bit PNG (no alpha), under `store/screenshots/`:
  1. `01-designer.png`: Designer, Design mode, 75 mm on 120 6×9, Rayleigh, 0.05 mm material →
     Ø 0.39 mm, f/194, 67.9°, 1.1 stops, drill 0.4 mm, "No coverage warning"; Save as camera.
  2. `02-coverage.png`: Designer, 50 mm on 4×5, 0.3 mm material → 113.9°, 3.5 stops, chips
     "Strong vignetting" and "Hole edge cuts the corners".
  3. `03-measured-hole.png`: Measured hole 0.40 mm at 50 mm on 135 → "+27 % vs optimal",
     f/125, 46.8°, 0.5 stops.
  4. `04-cameras.png`: Cameras with four saved profiles: Tin 50 (f/159, Good coverage), Box 40
     (measured 0.25 mm, f/160), Shoebox 4×5 (75 mm, Petzval, f/237, Vignetting), Oat can 6×9
     (measured 0.35 mm, f/171); pinned "Design a camera".
  5. `05-exposure.png`: Exposure on Box 40 · f/160 with "Roll film A" (table film), meter f/16
     at 1/8 s → pinhole time 12.5 s, corrected 26.7 s; Add to countdown, Countdown.
  6. `06-countdown.png`: Countdown: big "2:14 Running"; Frame 1 ended 6:00 ago with note, Frame 2
     running (3:42) with Stop, Frame 3 ready (26.7 s) with note.
  7. `07-film-table.png`: Edit film "Roll film A": Table model, points 1→1, 10→20, 100→400,
     log-log curve preview with the dashed extrapolated segment.
  8. `08-solargraphy.png`: Solargraphy with the safety line and three cards (Can 3 21 Jun →
     21 Dec 2026, north fence, reminder on; Can 5 1 Sep 2026 → 1 Mar 2027, reminder on; Can 6
     from 20 Nov 2026, balcony rail).
- Data in the shots: generic names only ("Tin 50", "Box 40", "Roll film A", "Sheet film B",
  "Paper negative", "Can 3"), typed places, "today" fixed at 5 Dec 2026 10:00. No brand,
  manufacturer or film-stock names. Every number comes from the app's own engine.
- How they are made: `app/test_store/store_screenshots_test.dart` seeds `needle_hour.json`
  (as if from earlier sessions) in a temporary folder, then drives the real app (Designer
  inputs, mode switch, format and film pickers, typed meter time, Films and Solargraphy app-bar
  buttons) with fake, never-initialised ad services (no ad slot appears) and fake device seams
  (fixed clock, no haptics, no keep-screen-on channel, a no-op reminder scheduler). It runs
  with `flutter run` on the headless flutter-tester device so real Roboto glyphs render.
  The SDK's Roboto lacks "→" (solargraphy dates), so, as for hook-across,
  `test_store/make_store_fonts.py` (needs fontTools) writes Roboto copies with that glyph from
  DejaVu Sans to `build/store_fonts/` (git-ignored, never shipped); the harness refuses to run
  without them. Regenerate from `apps/pinhole-bench/app`:
  1. `python3 test_store/make_store_fonts.py` (once);
  2. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 25 s);
  3. flatten to 24-bit PNG (the renders are fully opaque, so this is lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in ['../store/feature-graphic.png'] + glob.glob('../store/screenshots/*.png')]"`.
  The harness sits outside `test/`, so the QA suite is unchanged; `flutter analyze` is clean.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Not required by Play.
- Cosmetic notes for `flutter-builder` (not gate items): in screenshot 02 the Designer list is
  at its scroll end, so the focal field is half hidden under the app bar; in 06 the disabled
  "Again"/"Start" buttons look greyed while another frame runs (expected behaviour).

## Content rating (IARC questionnaire answers)
Category: Utility, Productivity, Communication or Other (calculator and log for a photography
hobby). Violence: none · Sexuality: none · Language: none · Controlled substances: none ·
Gambling: none · User interaction: none (no chat, no accounts, no sharing between users) ·
Shares location: no (the app does not access device location; place labels are typed text that
stays on the device; the ads SDK's IP-derived approximate location is declared in Data safety)
· Digital purchases: no · Contains ads: yes (max ad content rating PG via `RequestConfiguration`
in studio_core). Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
Initial release.
• Design a pinhole: hole size, f-number, angle of view and nearest drill.
• Measured-hole mode with the real f-number.
• Coverage check: corner falloff, vignetting and cut-off warnings.
• Solargraphy log with an optional reminder on the end date.
• Exposure from your meter reading, your own film data and a frame countdown.
```
341 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder account items: Play Console (#1),
privacy-policy hosting (#5), AdMob (#2, including the US-states message in Privacy &
messaging, see privacy policy) and support email (#7), plus all ship gates PASS. Release in a
week with ≤ 3 releases and **not on the same day as mix-ledger or meterless** (the other
film-photography apps of this batch), per the release spacing rule (portfolio spam risk).

## Open items before `ready-to-publish`
1. Compliance, uniqueness and legal gates: all PASS (`gates/*.md`). Uniqueness: re-run with
   Pinhole Assist, PinholeMeter and PinholeCam added to `research/competitors.csv` (pre-check
   ask). Legal: trademark name check of "Needle Hour" / "Needle Hour: Pinhole Designer".
   Compliance: the notification, boot and vibrate permissions vs the policy and Data safety.
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email: in this table and in `privacy-policy.md`.
4. Developer name in `privacy-policy.md`.
5. **Human review (Founder/counsel) of the "US state privacy rights" section** of
   `privacy-policy.md` (same text as our other apps; depends on the AdMob US-states message).
6. On a device (QA notes, non-blocking): the Android 13+ prompt appears once, the 09:00
   reminder arrives and survives a reboot in the R8 release build. If reminders do not work on
   the release build, drop the reminder sentences from the description before upload.
7. Release manifest: re-confirm the 12 permissions (QA, release-manifest job 145794181567) on
   the signed AAB.
