# Store listing: Cable Harp (`cable-harp`)

Author: growth-publisher · Date: 2026-12-11 · Gates: QA attempt 1 FAIL (2026-12-11, at be6d186: D1 sound-effect player leak), leak fixed in 419177d, re-test pending; compliance, uniqueness, legal **pending**

**Status: `draft (pre-gates)`.** Not `ready-to-publish`. That needs
`python3 scripts/gate_status.py cable-harp` to report all four gates PASS (today: QA attempt 1 FAIL with the
fix in 419177d awaiting re-test, the others MISSING), a public privacy-policy URL, a support email, and the open items at the end.
The ship gates read this draft.

| Field | Value | Limit |
|---|---|---|
| App name (title) | Cable Harp: Swing Melodies | 26 / 30 chars |
| Short description | Swing from cable to cable. Each catch plays a note, and your run becomes a tune. | 80 / 80 chars |
| Category | Game → Music | |
| Tags | Music; Arcade; Pixelated; Single player; Offline. Pick the closest matches from Play Console's fixed game tag list at upload | up to 5 |
| Contact email | `{{SUPPORT_EMAIL}}`: **not created yet** (F-12; docs/tools-and-accounts.md #7) | |
| Privacy policy URL | `{{PRIVACY_URL}}`: **no public URL exists yet** (F-13; docs/tools-and-accounts.md #5). Source text: `store/privacy-policy.md`. The release build must pass the same URL with `--dart-define=PRIVACY_POLICY_URL=...` | public |
| Target audience | 16–17, 18+ (spec "Data": audience 16+; adult hero with a trade, no mascots, no "for kids" framing; not in the Families programme) | |
| Contains ads | Yes (Google AdMob: banners on Title after the first session, Bridge map and Melodies, never during a span or on the Melody card; one interstitial when leaving the Melody card after every 2nd completed span, ≥ 180 s apart, never right after the share sheet and never in the first session; two opt-in rewarded extras behind an offer sheet, Safety Line and Mode preview) | |
| In-app purchases | No | |
| Website | none | |

Title choice: brand first, then what you do and what you get. The listing leads with making
music by swinging (precheck C5), so the subtitle says "Swing Melodies" rather than a genre
label; it is not built like the siblings' titles (C5: not templated from Boiler Shift or
Flyaway Ticket). No superlative, no "free", no "game"/"app" filler.

## Full description (≤ 4000 chars)

Character count: 3,468 of 4,000.

```
Cable Harp is a one-touch swing game where you compose as you go. Every hanger cable you catch plays a note, so a run across the bridge becomes a melody of your own that you can replay, keep and share.

Hold, swing, let go
Hold anywhere on the play field to grab the nearest cable, swing, and let go to fly to the next one. Let go right at the top of a swing for a tuck release and a little extra speed. That is the whole control scheme: a single touch, all about timing.

Your swing writes the tune
Short cables near the towers play high notes and the long cables in the middle play low ones, and every cable is tuned to the span's scale, so no note is ever wrong. Once the bass and drums come in, catch a cable on the beat and it adds a chord tone and builds your combo. Catch it off the beat and the note still plays, just without the harmony. Timing earns music, not penalties.

30 spans in three modes
Ten Pentatonic spans at 92 BPM, ten Dorian at 104 and ten Mixolydian at 116, with a bass-and-drum loop for every mode. Later spans bring wind that sways the cables (a pennant on the tower and wisps of fog warn you a second before each gust), maintenance cradles sliding along the main cable, and fog banks that hide the far cables while their notes still show on the staff at the top of the screen. Reach the tower for a star and the next span; finish with at most one fall and half your catches on the beat for two stars, or with no falls and three quarters on the beat for three.

Falls are part of it
Miss every cable and Halvard Nye, the rigger you play, drops onto his safety lanyard and is reeled back to the last cable, with a rest in your melody. Two falls are allowed; the third ends the span.

Long Span
After span 10, the Long Span opens: a bridge that keeps going, with a new gust every 30 seconds. See how far you get and how much music you make.

Keep your melodies
At the end of each span the Melody card shows your tune as a pixel score and plays it back. Keep up to 20 melodies, rename them, play them again, or share one as a WAV audio file of up to 30 seconds through your phone's share sheet. On the title screen, Halvard whistles your last tune.

Extras you can choose
A third fall doesn't have to end things: a short optional video clips you onto a Safety Line, so you carry on from your last cable (once per attempt). From the bridge map, another optional video previews the opening span of the next locked mode; the mode itself still opens by playing. You see the offer with Watch ad and Not now before any video loads. No coins, no shop.

Made for this game
Pixel art in a night palette, an original pixel font, and every note, chord and loop generated from our own note data, with no samples. The spans were made by our studio for this game.

Free to play, supported by ads
Your first session carries no banners and no full-screen ads; a video you opt into may still play. From then on, banners can sit on the title screen, the bridge map and your melody list, never while you swing and never on the Melody card. A full-screen ad can follow the Melody card once every two completed spans, at most once in 3 minutes and never straight after you share. Nothing to buy, no sign-in. Progress and kept melodies stay on your phone, and the spans play offline (ads need a connection). Settings holds music, sound effects and vibration switches, plus a beat offset you calibrate by tapping along, so the beat window matches your phone's audio.
```

Copy notes (for the uniqueness, compliance and legal gates):
- Written from `lib/app/strings.dart`, `lib/game/engine/` (`swing_sim.dart`, `tuning.dart`,
  `modes.dart`, `scoring.dart`, `span.dart`, `long_span.dart`, `melody.dart`),
  `lib/game/audio/` (`wav.dart`, `melody_player.dart`), `lib/app/share.dart`,
  `lib/features/ads/`, the three `ContentBanner` placements, `assets/levels/*.json`, the spec,
  handoff 03 (with its deviations) and `gates/qa.md` attempt 1. Every claim maps to built,
  tested behaviour:
  - hold anywhere on the field to grab within reach (1.5 tiles), release keeps momentum, tuck
    release within 0.2 s of an apex = +10 % speed (`Tuning.tuckWindow`, `tuckBoost`; handoff
    deviation 2: "a little extra speed" rather than "needed for gaps"): AC 5 rules tests;
  - cable length → scale degree of the span's mode, all catches in key; clean = within
    ±90 ms of a beat after the beat offset (`Tuning.cleanWindow`), adds a chord tone and +1
    combo; off-beat sounds without harmony and resets the combo; nothing fails for timing:
    AC 5 tests; drums start at 25 s in span 1 (AC 8 test); screenshots 01, 03, 04;
  - 30 spans: 3 modes × 10 at 92/104/116 BPM, one loop per mode (`modes.dart`,
    `assets/audio/loop_*`, 175 WAVs per the copy test); wind with a 1.0 s warning
    (`Tuning.gustWarn`, pennant and fog wisps per spec), cradles, fog banks with pitch ticks on
    the staff strip: spec difficulty table, `spans_test`; screenshots 02, 03;
  - stars: tower = ★ and unlocks the next span; ★★ ≤ 1 fall and ≥ 50 % clean; ★★★ no falls
    and ≥ 75 % clean of rated catches (`starsFor`, AC 5);
  - falls: safety lanyard, reeled to the last cable, combo reset, a rest in the melody, 2 falls
    allowed, the 3rd ends the span (`SwingState.outOfLanyard`, AC 5);
  - Long Span after span 10 (`Strings.longSpanLocked`), seeded, a gust every 30 s (spec;
    `long_span.dart`); screenshot 07 shows the button;
  - Melody card (16-bar pixel score, replay, Keep, Share WAV), Keep caps at 20, rename/delete/
    share in Melodies, Share WAV 16-bit mono ≤ 30 s via share_plus with no permission
    (`Wav.maxSeconds`, AC 7 `melody_test`); title whistle of the last melody
    (`TitleScreen.whistleTune`); screenshots 04, 05, 07;
  - Safety Line (after the 3rd fall, continue once per attempt from the last cable) and Mode
    preview (first span of the next locked mode, once; does not unlock it), both behind the
    offer sheet (Watch ad / Not now): `Strings.safetyOfferBody`, `previewOfferBody`, AC 9;
  - ad rules: `ContentBanner(hideInFirstSession: true)` on Title, Bridge map, Melodies; none
    on the Melody card or the Play screen; interstitial only on leaving the Melody card after
    every 2nd completed span, ≥ 180 s, never in the first session, never after the share
    sheet (`AdBreaks.leavingMelodyCard`), AC 9 tests and QA attempt 1 ("ad rules hold");
  - "every note, chord and loop generated from our own note data, with no samples" =
    `Strings.creditsBody` and ASSETS.md (`audio/sounds.json` → `scripts/chiptune.py`);
  - **spans: generated once by `tool/make_spans.dart` with fixed seeds and shipped as fixed
    files** (handoff 03). The copy says "made by our studio for this game" and never
    describes them as made by hand;
  - beat offset −100…+100 ms with tap-along calibration, music/SFX/haptics switches
    (`settings_screen.dart`, `Strings.calibrate`); progress and up to 20 melodies in
    `shared_preferences` (`progress_store.dart`), offline play.
- **Music wording:** the player composes the melody by catching cables; no sound in the copy is
  described with the struck-metal words the precheck and spec ban (C2, AC 2). The copy test
  (`test/qa/copy_scan_test.dart`) scans every file under `store/`, so the banned words and
  names are deliberately not repeated here; checked 2026-12-11 with that test (pass, after
  these files were written).
- **Lead (C5, AC 10):** the description opens with composing by swinging, not with the hero's
  job. Halvard is introduced once, in the falls paragraph, as "the rigger you play". No real
  game, character, studio, band or bridge is named or compared; the bridge is fictional.
- **Span length:** the spec's 60–180 s band is not met by a fluent player (handoff deviation
  1: 15–85 s), so the copy gives no span duration.
- **No claims the app does not meet.** No "best", "#1", "first", "unique", "ultimate",
  "addictive", "relaxing", "classic" or "hand-made" claims; no "kids" or "family" framing; no
  claim about latency (AC 6 is still unmeasured on a device).

Screening with `scripts/similarity_check.py`'s `features()` + `cosine()` and `name_ratio()`
(short + full description; other apps' listing.md; full title for name ratios). Thresholds:
0.30 own portfolio, 0.40 store, name 0.85 (measured 2026-12-11):

| Compared with | Text cosine | Name ratio |
|---|---|---|
| boiler-shift / flyaway-ticket listings (batch siblings) | 0.252 / 0.251 | 0.12 / 0.26 |
| Other own listings (11 apps, incl. host-folio) | ≤ 0.190 | ≤ 0.47 |
| Registry rows of other apps (all fields) | ≤ 0.070 | ≤ 0.46 |
| `research/competitors.csv` (7 rows; names not repeated here, the copy test bans some of them) | ≤ 0.090 | ≤ 0.38 |

All below the lines. The first draft scored 0.322 against Boiler Shift (REVIEW band) because
the rewarded-offer and ad-rules paragraphs followed the sibling's wording; both were rewritten
(0.252), which also keeps C5 (not templated from the siblings). Competitor rows are one-line
summaries, so treat those scores as indicative.

## Keywords

Primary: **music swing game** ·
Secondary: **one touch music game**, **compose melody game**, **pixel music game**,
**rhythm swing**, **offline music game**

Research (2026-12-11, free sources only, no logins):
- **Play search autocomplete** is not reachable from this environment (the suggest endpoints
  time out through the egress proxy; same as our other listings). Substitutes:
  `research/competitors.csv`, the precheck's store review and the registry keywords.
- The competitor rows are either one-touch swing games with no music or tile-tapping music
  games that play preset songs; none lets the run itself compose the melody. "Swing" and
  "melody" are in the title; "one-touch", "music", "compose", "beat", "pixel" and "offline"
  occur naturally in the description, never as a list.
- **Recheck before upload:** type the keywords into Play search on a device and adjust
  description wording (not the title) if a phrasing is clearly preferred.

## Graphics
- Icon 512×512: `store/icon-512.png` (asset-art, ASSETS.md; 24-bit RGB): hanger cables as a
  musical staff with one plucked into a wave, on navy, no character (C5). Checked and kept.
- Feature graphic 1024×500: `store/feature-graphic.png` (asset-art, ASSETS.md; 24-bit RGB).
  Checked and kept: a full-bleed night view of the fictional bridge between two tapered towers,
  hanger cables under the main cable, Halvard mid-swing in the centre holding a plucked cable,
  and "CABLE HARP" in the pixel font on a staff across the top centre. The scene is the whole
  ground and the title sits in it: not the dark-ground / text-left / icon-right layout. No real
  bridge silhouette, no brand names.
- Phone screenshots, **1920×1080 landscape** (the game is landscape-locked; Play accepts
  landscape phone screenshots, 16:9, each side ≥ 1080 px), 24-bit PNG (no alpha), under
  `store/screenshots/`, in upload order:
  1. `01-span-1.png`: Span 1, hint "Catch on the beat for harmony", Halvard in flight between
     cables, the caught notes on the staff strip, the tower at right.
  2. `02-span-14.png`: Span 14 (Dorian), fog banks over the far cables, a maintenance cradle
     on the main cable, Halvard in flight, notes and chord tones on the staff.
  3. `03-span-24.png`: Span 24 (Mixolydian), Halvard in flight, combo ×3 on the staff strip.
  4. `04-melody-card.png`: the real Melody card of that run: "Span 24 complete", ★☆☆, Tower
     reached, Score 390, New best!, Catches 21 · Clean 8 · Best combo 3 · Falls 0, the pixel
     score with chord tones, Replay / Keep / Share WAV, Menu / Retry / Next. (One star,
     because the scripted player does not aim for the beat; shown as played, not staged.)
  5. `05-melodies.png`: Melodies, "3 of 20 kept": the melodies of the three runs, each with
     play, rename, share and delete.
  6. `06-bridge-map.png`: Pentatonic and Dorian sections with stars and best combos.
  7. `07-title.png`: Title: "CABLE HARP", the tagline, "Play · Span 25", Bridge map,
     Melodies, Long Span, Settings.
- Data in the shots: shipped spans run by the real `SwingSim` on the real `PlayScreen` and
  `CableHarpGame`, driven only by the QA suite's `SwingBot` (span 1 as the patient
  first-timer of the AC 8 test); melodies kept with the real Keep button; the bridge map
  record (spans 1–23) is the same bot's runs scored with the game's own `starsFor` and
  `spanScore`. No sim state is set by hand. No ad slot appears (ads never initialised).
- How they are made: `app/test_store/store_screenshots_test.dart` (outside `test/`, so the QA
  suite is unchanged). It runs with `flutter run` on the headless flutter-tester device so the
  SDK's Roboto renders. All shots run inside one test, because the app's atlas and font futures
  are cached in statics and would not resolve in a second test's zone. Regenerate from
  `apps/cable-harp/app`:
  1. `FLUTTER_TEST=true flutter run -d flutter-tester -t test_store/store_screenshots_test.dart`
     (exits by itself, about 15 s);
  2. flatten to 24-bit PNG (renders are opaque, so lossless):
     `python3 -I -c "import glob; from PIL import Image; [Image.open(p).convert('RGB').save(p, optimize=True) for p in glob.glob('../store/screenshots/*.png')]"`.
  `flutter analyze test_store` is clean and `dart format` reports no change. No file under
  `lib/` was edited.
- Shots come from the Flutter renderer, not a device (no status bar). Optional before upload:
  recapture on an emulator. Play allows 2–8 phone screenshots: upload all 7.

## Content rating (IARC questionnaire answers)
Category: Game (music/arcade). Violence: none (no enemies or fighting; a missed cable drops
Halvard onto his safety lanyard and he is reeled back, with no injury, no death animation
and no full-screen flash) · Fear: none · Sexuality: none · Language: none · Controlled
substances: none · Gambling: none (no simulated gambling, no loot boxes, no random paid
rewards; stars are earned by play; rewarded extras are opt-in and cannot be stored) · Crude
humour: none · User interaction: none (no chat, no online sharing inside the app, no
multiplayer, no leaderboards; Share WAV hands a file to the Android share sheet only when the
player taps it) · Shares location: no (the app does not access device location; the ads SDK's
IP-derived approximate location is declared in Data safety) · Digital purchases: no ·
Contains ads: yes (max ad content rating PG via `RequestConfiguration` in studio_core).
Expected result: Everyone / PEGI 3 / equivalent.

## Data safety
See `store/data-safety.md`. It must match `store/privacy-policy.md`.

## Release notes (v1.0.0)
```
First release.
• Swing from cable to cable; every catch plays a note of your melody.
• Catch on the beat to add harmony and build a combo.
• 30 spans in three musical modes, plus the endless Long Span.
• Keep up to 20 melodies and share them as WAV files.
• Pixel art and original music, no samples. Plays offline.
```
314 of 500 characters.

## Release plan
Track: internal → closed (≥ 12 testers × 14 days on a new personal account) → production.
Planned week: **not scheduled.** Blocked on Founder items: Play Console (#1), privacy-policy
hosting (F-13 / #5), AdMob (#2, including the rewarded ad unit and the US-states message in
Privacy & messaging, see privacy policy) and support email (F-12 / #7), plus all ship gates
PASS. Release in a week with ≤ 3 releases and **not on the same day as Boiler Shift or
Flyaway Ticket** (the other retro/pixel games of this batch), per the release spacing rule.

## Open items before `ready-to-publish`
1. QA D1 fix (game-builder: pooled SFX/whistle players) and re-test, including the owed
   device checks (AC 6 latency, 60 fps on span 30, Share WAV in a player, fog readability).
   If the fix changes nothing visible, the screenshots stand; if tuning changes (QA notes
   tight release windows in spans 21–30), re-run the harness. Then compliance, uniqueness and
   legal all PASS. Legal: "Cable Harp" and "Cable Harp: Swing Melodies" in music-instrument
   and app classes, and "Halvard Nye" (spec open item). Uniqueness: this copy, the screenshots
   and the siblings (C5).
2. Public privacy-policy URL: in this table, in the release build's `PRIVACY_POLICY_URL`, and
   in Play Console.
3. Support email and developer name: in this table and in `privacy-policy.md`.
4. Founder confirmation that the US-state section of `privacy-policy.md` is the approved
   Float Rule text (word for word; checked with a diff). It still depends on the AdMob
   US-states message (H2-3).
5. Real AdMob app, banner, interstitial and rewarded unit IDs injected in release CI.
6. Release manifest: QA records the merged permission list (app-ci run 47765439382) in
   `gates/qa.md`; `data-safety.md` assumes the same Google SDK set as Boiler Shift and must be
   re-checked against it.
