# Concept brief: Pinhole Bench

- **Slug:** `pinhole-bench`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Photography  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05

## One-line pitch
For people who build or shoot pinhole cameras, Pinhole Bench designs the camera (best pinhole diameter, f-number and coverage for the film format), saves it as a profile, and then converts a reading from any ordinary meter into a reciprocity-corrected pinhole exposure with a countdown. It works offline and needs no camera permission.

## The gap
Android pinhole apps either **meter** or **calculate a hole size**. None takes the user from "I am building a camera" to "this frame needs 3 min 40 s".
- **Pinhole Exposure Meter** (1K+) needs the phone's camera to meter, keeps only 3 saved settings, and has no design step. Its recent update notes include reciprocity fixes for some films, so reciprocity data gets wrong.
- **Pinhole Camera Calculator / Pinhole Calculator** (com.pinhole, anidea.pinhole) are small diameter calculators. Their Play pages could not be fetched, so installs and ratings are unverified. They do not carry the design into an exposure or a timer.
- **Lightmeter: Film & Logbook** (100K+, 4.0) has pinhole profiles and reciprocity behind Pro (one-time or subscription). Reviewers call its numeric sliders "fussy" and ask for typed values and their own film stocks.
- **Exposure Assistant** (1K+, 4.8, $5.99): a reviewer asks for custom formulas for films that are not built in. **Exposure Calculator** (500K+) is a strong long-exposure tool, but its reciprocity sits in Settings ("couldn't find the reciprocity calculator"). It has no pinhole design.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Pinhole Exposure Meter (com.pinhold.app) | 1K+ | n/a | Camera metering only, 3 presets, no design |
| Lightmeter: Film & Logbook (com.vodemn.lightmeter) | 100K+ | 4.0 | Pinhole + reciprocity paywalled; fiddly sliders |
| Exposure Calculator (com.quicosoft.exposurecalculator.app) | 500K+ | 4.5 | General tool; reciprocity hidden; no pinhole geometry |
| Exposure Assistant (com.mbognar.reciprocity_failure) | 1K+ | 4.8 | Paid; fixed film list, no custom formula |
| Pinhole Camera Calculator (com.pinhole) | unverified | n/a | Hole size only, no exposure or timer |

## Differentiator
**Design → profile → meter-transfer → timer** in one flow.
1. **Camera designer.** Inputs are focal length (the hole-to-film distance), film format (135, 120 6×6/6×9, 4×5, paper) and constant (Rayleigh/Petzval presets or a custom value). Outputs are the optimal diameter, the f-number, the angle of view, a coverage and vignetting warning for the format, and the nearest common needle/drill size. All of these are public formulas.
2. **Measured-hole mode.** For someone who has already made a hole, they enter the measured diameter, for example from a scanned or magnified ruler reading, and the app uses the real f-number. It does not assume the theoretical one.
3. **Meter transfer.** Take a reading on any meter or camera at f/16 or f/22 and type in the time. The app converts it to the pinhole's f-number. No camera permission is used. A plain light-condition picker gives a fallback starting point.
4. **Custom reciprocity.** Choose a power-law exponent or type a 3–5 point table from your film's datasheet. The app shows the curve and warns when a value is extrapolated. It ships no brand presets.
5. **Multi-frame countdown** with screen-on, a vibration cue near the end and a per-frame note ("frame 4, 3:40, overcast"). Profiles store several cameras.
6. **Solargraphy card.** A long-exposure log for can cameras: start date, place label (typed, no GPS), planned end date and a local reminder.

## Monetization fit
Session length: 3–15 min in the field, because pinhole exposures last minutes and the countdown screen stays open. Sessions/day: 1–3 on a shooting day, plus design sessions while building. Natural ad breaks: interstitial after a countdown completes (capped, never in a first session). Banner on the designer and the profile list, but not over the running countdown digits. Rewarded hook: none.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 2/5 | 4/5 | 5/5 | 3/5 | 4/5 | **18/25** (≥ 17 to proceed) |

- **Demand 2:** pinhole is a sub-hobby. Supply on Android is several small (1K+) apps, and the pinhole profiles in Lightmeter's 100K+ app show interest. There is a yearly community event (Worldwide Pinhole Photography Day).
- **Build cost:** formulas, local profiles and a timer on the Flutter starter.

## Rejection-rule check
- [x] Not aimed at under-13s (adult film hobbyists; listing avoids school-project framing and child imagery)  - [x] No sensitive permissions (no camera, no location; local notifications only)  - [x] No third-party IP (no film brand presets; user enters datasheet values)
- [x] No paid API/backend (fully offline)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Compliance/legal:** the app has **no solar-eclipse viewing or sun-projection content** (eye-safety claims would be health). The solargraphy card is about film and paper exposure only, with a static note "never look at the sun through any device". Needle/drill sizes are generic gauge numbers.
- **Data:** profiles and notes stay on the device. Place labels are free text. No new data category.
- **Distinctness:** the exposure core overlaps a little with `meterless` (both use the public EV light table). Keep listing wording distinct: this app is a tool for real cameras, Meterless is a game.
- **Palette:** pale sky #E3EEF7 background, graphite #2E3440 primary, sun yellow #F4C430 accent. Icon idea: a small round hole casting an inverted triangle onto a rectangle. No camera-brand silhouettes.
