# Spec: Needle Hour (`pinhole-bench`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-05 · Tier: simple (~1 day)
Concept: `concept.md` (working name "Pinhole Bench") · Pre-check: `gates/uniqueness-precheck.md` (PASS, 6 binding conditions → **[B1–B6]**)
**Name [B1]:** **Needle Hour** (auditor's first choice, name ratio 0.42). Registry `name` updated; slug stays `pinhole-bench`. "Pinhole" may appear only as a keyword, in the subtitle and in descriptions, never as the first word of the title. Launcher label: "Needle Hour".

## Goal
Design a pinhole camera from its hole, save it, and turn a reading from any ordinary meter into a reciprocity-corrected exposure with a countdown. Works offline with no camera permission.

## Screens
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Cameras (home) | Saved camera profiles | Cards: name, focal length, format, hole Ø, f-number, coverage badge. FAB "Design a camera". Films, Solargraphy, Settings in the app bar. **First run skips this and opens Designer [B2].** | none in first session; `ContentBanner` at list end afterwards |
| 2 | Designer **[B2]** | Entry of the core loop | Toggle **Design** / **Measured hole**. Inputs: focal length (mm), format (135, 120 6×6, 120 6×9, 4×5, Paper/custom W×H mm), constant (Rayleigh 1.9 / Petzval 1.56 / custom 1.0–2.5) or measured Ø, material thickness (default 0.05 mm). Outputs: optimal Ø, f-number, diagonal angle of view, corner falloff in stops, coverage warnings, nearest drill size, "+27 % vs optimal" in measured mode. Typed values, no sliders. Save as camera. | `ContentBanner` below outputs, after first session |
| 3 | Exposure (from a camera only) | Meter transfer | Film picker, meter aperture (f/1.4–f/32, ⅓ stops) and time (typed or ⅓-stop list, 1/4000–60 s), "No meter? pick light" plain text list (Sunny-16 rows **[B5]**), result card: pinhole time, corrected time, "extrapolated" badge when applicable. Add to countdown. | **none** |
| 4 | Countdown | Running exposures | Frame queue, big mm:ss digits, Start / Stop, per-frame note ("frame 4, 3:40, overcast"), screen kept on while running. | **none**; interstitial allowed when leaving, see Ads |
| 5 | Films | User films | List (name typed by user, ISO, reciprocity model). Editor: None / Power law (exponent p 1.0–2.0) / Table (3–5 points, metered → corrected) with a log-log curve preview. Empty on first run **[B4]**. | banner on the list only |
| 6 | Solargraphy | Long-exposure log | Cards: label, start date, place label (typed text, no GPS), planned end date, reminder toggle, note. Static line: "Never look at the sun through any device." | **none** |
| 7 | Settings | Studio tiles | Privacy policy, privacy options (UMP), licences, credits, "About the formulas" | none |

## Core loop
Design (or measure) the hole → save the camera → on a shooting day open the camera, type a meter reading → read the corrected time → run the countdown frame by frame with notes → refine the camera or film data.
**Out of scope [B4, B5]:** no camera-based metering, no CAMERA permission, no built-in film or reciprocity presets, no scoring, guessing, practice or game mode, no contact-sheet view, no illustrated scenes, no eclipse or sun-viewing content.

## Rules (canonical, λ = 0.00055 mm)
- **Optimal Ø** `d = c × √(f × λ)`; **f-number** `N = f / d` (shown rounded to a whole number, maths unrounded).
- **Angle of view** `2 × atan(halfDiag / f)`. Formats (image mm): 135 36×24, 6×6 56×56, 6×9 56×84, 4×5 96×120, custom W×H.
- **Corner falloff** `−log2(cos⁴θ)`, θ = atan(halfDiag / f). Warning "strong vignetting" when > 2 stops. **Cut-off** warning "hole edge cuts the corners" when tan θ ≥ d / thickness.
- **Nearest drill:** metric 0.10–1.00 mm in 0.05 steps (`assets/drill_sizes.json`, generic values).
- **Meter transfer** `t_p = t_m × (N / N_m)²` (set the meter to the film's ISO).
- **Reciprocity.** None: `t_c = t_p`. Power law: `t_c = t_p^p` when t_p > 1 s, else t_p. Table: log-log linear interpolation; below the first point uncorrected; beyond the last point extrapolated from the last segment and badged "extrapolated". Table points must rise in both columns.
- **Countdown** uses a wall-clock end time, so leaving and returning shows the right remainder or "ended 0:42 ago". Vibration at T−10 s (exposures ≥ 30 s) and at 0. Times ≥ 60 s show m:ss, under 60 s one decimal.

## Content set
Type: tool · Count: 3 constants, 5 formats, 19 drill sizes, 6 light-condition rows · Source: original compilation of public formulas and standard sizes · Stored at: `assets/drill_sizes.json`, `assets/formats.json`. No film brands or datasheet values ship.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | Cameras, Designer (below outputs), Films list; after the first session. Never on Exposure, Countdown, Solargraphy, editors. | – |
| Interstitial | When leaving Countdown after ≥ 1 completed frame. Never at the moment a frame ends (the user must close the shutter). | ≥ 90 s, never in the first session (`InterstitialPacer` + `SessionTracker`) |
| Rewarded | none | – |
All via `studio_core` with Google test IDs; `ContentBanner` spacing (32 dp + divider) to every tappable element.

## Data
Collected by our code: **none**. No compliance pre-approval needed. Permissions added: `POST_NOTIFICATIONS` (asked on first reminder toggle), `RECEIVE_BOOT_COMPLETED`, `VIBRATE`. No camera, microphone, location or exact-alarm permission. Stored locally (JSON in app-private storage): cameras, films, frame notes, solargraphy cards; settings in shared_preferences. Place labels are free text and never leave the device. Audience 16+, no school-project framing. Portrait lock.

## Limits & performance
≤ 30 cameras, ≤ 50 films, ≤ 50 solargraphy cards, ≤ 36 frames per queue, notes ≤ 120 chars. Ranges: focal 5–500 mm, Ø 0.05–5 mm, thickness 0.01–1 mm. Inline errors out of range. Cold start < 3 s.

## Visual direction (for asset-art) **[B6]**
- **Palette:** pale sky #E3EEF7 background, graphite #2E3440 primary, sun yellow #F4C430 accent.
- **Icon:** a small round hole casting an inverted triangle onto a rectangle. No camera body silhouette, no needle-and-thread craft look (keep it apart from the craft apps).
- **Feature graphic:** light pale-sky ground, centred composition: the hole-and-triangle motif large in the centre with the light cone spanning the width, "Needle Hour" centred below it. Not dark-ground / text-left / icon-right, not icon-left, and not this batch's other layouts (Mix Ledger: card stack left, text right; Meterless: full-bleed contact strip).
- **Store copy [B3, B5]:** lead with hole design, measured-hole f-number, format coverage/vignetting and the solargraphy log. Never claim meter transfer, custom reciprocity or the countdown as unique. No "game", "train", "practice", "meter" in the title.

## Acceptance criteria
1. **Designer first [B2].** A fresh install goes from consent straight to Designer. Exposure is reachable only from a saved camera; with no camera saved there is no route to it.
2. **Design maths.** f = 50 mm, Rayleigh → Ø 0.32 mm, f/159, nearest drill 0.30 mm, 135 angle of view 46.8°. Petzval → Ø 0.26 mm, f/193. Unit tests within ±0.5 %.
3. **Coverage.** 50 mm on 135 → falloff 0.5 stop, no warning. 50 mm on 4×5 → 3.5 stops and "strong vignetting". Ø 0.32 mm in 0.3 mm material on 4×5 → "hole edge cuts the corners".
4. **Measured hole.** f = 50 mm, Ø 0.40 mm → f/125 and "+27 % vs optimal"; exposure uses 125, not 159.
5. **Meter transfer.** Camera f = 40 mm, measured Ø 0.25 mm (f/160), meter f/16 at 1/25 s → 4.0 s. f/16 at 1/250 → 0.4 s, no correction.
6. **Reciprocity.** With 4.0 s: power p = 1.5 → 8.0 s; table (1→1, 10→20, 100→400) → 6.1 s. Meter f/16 at 2 s → 200 s → 16:26 with the "extrapolated" badge. A table with 2 points or falling values cannot be saved.
7. **No presets / no camera [B4].** Films is empty on first run; no film brand or datasheet value is bundled (string scan). The merged release manifest has no CAMERA, RECORD_AUDIO or location permission; app-added entries are only those in Data.
8. **Countdown.** Screen stays on while running; vibration fires at T−10 s and 0 (fake clock); leaving for 60 s and returning shows the correct remainder or "ended … ago"; notes persist per frame.
9. **Solargraphy.** A card with an end date and the reminder on schedules one notification at 09:00 that day; turning it off cancels. The sun line is visible; no eclipse wording exists in the app.
10. **Kept apart from meterless [B5].** No score, guess, practice, game or contact-sheet UI; the light fallback is a plain text list with no illustrations.
11. **Ads.** No ad in the first session. Banners only on Cameras, Designer and Films, ≥ 32 dp plus divider at every 10 dp of scroll (sweep test). Interstitial only on leaving Countdown after a completed frame, ≥ 90 s apart; never when a frame ends.
12. **Persistence & layout.** All data survives restart; limits enforced inline. Portrait lock; 1.3× text on 320 × 640 dp has no overflow; tap targets ≥ 48 dp.
13. **Name & identity [B1, B6].** Launcher and in-app title "Needle Hour"; "Pinhole" never starts the title. Palette hexes and icon as above recorded in `ASSETS.md`; feature graphic uses the centred composition.
14. App passes `checklists/qa-release.md`.

## Acceptance (filled by product-spec after build)
| Criterion | Result | Note |
|---|---|---|
