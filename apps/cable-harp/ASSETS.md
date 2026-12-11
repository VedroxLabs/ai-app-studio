# Assets & dependencies: Cable Harp (`cable-harp`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

> **Staging note for game-builder (asset-art, 2026-12-07).** `apps/cable-harp/app/` does not exist
> yet, so every file is staged under `apps/cable-harp/art/` with the same relative path it must have
> under `app/`. After `python3 scripts/new_app.py cable-harp --name "Cable Harp" --kind game`, copy
> `art/assets/**` → `app/assets/**`, `art/android/app/src/main/res/**` → `app/android/app/src/main/res/**`
> (overwrite the starter mipmaps), `art/lib/theme/ch_palette.dart` → `app/lib/theme/`. Register
> `assets/images/`, `assets/audio/` and `assets/palette.json` in `pubspec.yaml`. Keep `art/tools`,
> `art/design` and `audio/` in the repo (sources, not bundled). If new_app.py overwrites this file,
> keep these rows and append level files and dependencies. `store/icon-512.png` and
> `store/feature-graphic.png` are already in their final place.
> Rebuild everything: `python3 apps/cable-harp/art/tools/make_art.py && python3 apps/cable-harp/audio/compose.py && python3 scripts/chiptune.py apps/cable-harp/audio/sounds.json --out apps/cable-harp/art/assets/audio`
> (after the copy, use `--out apps/cable-harp/app/assets/audio`). Both steps are deterministic;
> re-rendering the WAVs was checked byte-identical on 2026-12-07 (spec AC 12).

## Visual identity
- **Palette (16 colours, hex; every sprite uses only these):** #101A2E night navy (letterbox, sky), #1D2B47 navy mid (water, far shore), #4A5A78 fog blue, #6E7480 dusk grey (towers, steel), #9AA1AC grey light, **#C9D1D9 cable silver**, #F3E6C4 deck-lamp warm white, **#A8D13B harness lime** (hero straps + UI accents only), **#CDB98F oatmeal** (Halvard's jumper, dominant), #9C8862 oatmeal shade, #34343C charcoal (beanie, trousers), #6E4B2E glove brown, #D9A684 skin, #A87157 skin shade, #2A211C beard dark (beard, boots), #07090F ink (outlines). Registry palette: night navy #101A2E / cable silver #C9D1D9 / harness lime #A8D13B (unchanged).
- **Palette finding for the uniqueness gate** (`apps/ghar-register/art/tools/check_accent_de.py`, 2026-12-07): lime #A8D13B is ΔE76 ≥ 34.9 from every other app (clear). Spec-fixed colours that sit close to others: night navy #101A2E is ΔE 6.1 from Host Folio's icon ink #0B0F1F (both very dark grounds; Host Folio's icon is linen/gold, ours a silver bridge bay); oatmeal #CDB98F is ΔE 15.5 from Shaping Steps' #D7C7B8 and 18.8 from Host Folio's antique gold #B08D57. These colours come from the spec / precheck (C1 recolour), so asset-art kept them. Auditor to rule.
- **Typography:** "Harp 5x7", an original upright pixel font (glyphs drawn by asset-art in `art/tools/px.py`); upper case only. No third-party font. Settings/legal screens may use the system font.
- **Icon [C5]:** side view of one bridge bay: a silver main cable slopes from upper left to mid-span right; three hanger cables of falling length drop to a grey deck, so the bay reads as a harp frame. The middle hanger is plucked into a warm-white wave with a sparse fog-blue afterimage; one small lime "caught note" spark. Night-navy ground with a dithered navy water band. No character, no text, no bell, not the Boiler Shift gauge composition, not a dark-ground / text-left / picture-right layout. Foreground stays inside the 66 dp safe circle (max radius 15.7 px of 16.5 on the 54 px grid).
- **Icon pHash** (`store/icon-512.png`, imagehash 4.3.2, same method as `scripts/similarity_check.py --icons`): **`876b68763c931b4c`**; nearest on 2026-12-07: boiler-shift 24, float-rule 24, ghar-register 24, host-folio 24 (minimum 12): PASS. The registry's `icon_hash` column is outside asset-art's write scope; Orchestrator to copy this value into `studio/registry/concepts.csv`.
- **Feature graphic** (`store/feature-graphic.png`, 1024x500): full-bleed bridge at night, towers cropped at both edges, irregular hanger spacing, one hanger plucked, Halvard mid-swing in the centre, the title "CABLE HARP" spelled on a HUD staff strip across the top centre. Not the dark-ground / text-left / picture-right layout. No "Human Harp", no bell, no real-bridge silhouette, no night-shift framing.

## Character: Halvard Nye vs research/characters.md and spec [C1, C6]
| Rule | In the art |
|---|---|
| Oatmeal cable-knit jumper dominant; lime only on harness straps (AC 1) | Checked at build by `hero_colour_check()` over all 23 frames: green/lime hues **5.37 %** of opaque pixels (279 of 5200, all of them the lime straps); most common fill colour oatmeal #CDB98F. The outline ink #07090F is the single most common key because the sprites are tiny; if the builder's AC 1 test counts outline pixels, it should either skip ink or assert "most common colour is not green" (true either way). |
| Stocky, upright, no hunch, no tunic or hood, no hat brim | Wide torso (8 px), straight back, rolled charcoal beanie with no brim, short trousers + boots; jumper ends at the hip. |
| Charcoal beanie, short dark beard, brown fingerless gloves | Yes; glove tips show one skin pixel (fingerless). |
| No grapple, line or web; holds the cable with gloved hands | Hang/swing/catch frames put both gloves on a `grip` anchor; no projectile or line sprite exists. The safety lanyard is drawn at runtime from the `lanyard` anchor in cable silver. |
| Not Ebba (Boiler Shift) | No slate coat, no copper, nothing carried on the shoulder. |
| Hazards and gulls faceless | Gulls are wing strokes + body with no eye pixel; cradles are empty; fog has no features. |
| No bells anywhere | No bell, chime or ding asset or sound; span ends are tower / anchorage sprites. |

## Assets
All "original" rows: Licence = Original (studio), Author = asset-art, Credit needed = no.
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/images/halvard.png | Halvard sprite sheet, 23 frames in 32x32 cells (figure 16x24 upright): idle 2, reach 2, hang 2, swing 5 (-36/-18/0/18/36°), release 2, tuck 4, catch 2, fall 2, reel 2; facing right | original | Original (studio) | pixel puppet `art/tools/halvard.py`, rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/halvard.json | atlas: frame rects, per-frame anchors (feet / grip / centre / lanyard), animations | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/bridge.png | fictional tower (40x152: tapered dusk-grey legs, two unequal crossbeams, ladder, lamps), anchorage, deck lamp, deck tiles (top, truss x2, rail), water x3, cable clamp, hanger foot, pluck vibration overlay x3 | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/bridge.json | atlas + notes (main cable and hangers are drawn at runtime in cable silver) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/props.png | gulls x3 (faceless), maintenance cradle x2 (empty), tower pennant x3 (gust tell), fog wisps x3, lanyard hook, fog banks x3 | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/props.json | atlas + notes | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/ui.png | staff strip tile, note heads (plain / clean lime / fog ghost), chord dot, rest, fog tick, stars full/empty, buttons (pause, play, keep, share, delete, rename), lock, map tower, 9-slice panel, beat pulse ring x3 | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/ui.json | atlas + notes | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/font.png | "Harp 5x7" pixel font atlas (white, tint at draw time): A-Z, 0-9, punctuation, ★ ☆ ♪ ◀ ▶ ▲ ▼ × · | original | Original (studio) | glyphs drawn in `art/tools/px.py`, rendered by `art/tools/make_art.py` | asset-art | no |
| assets/images/font.json | glyph rects, advance 6, line height 9 | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/bg_far.png | 320x96 parallax: stars and low fictional shore hills with a few windows (no skyline, no landmark) | original | Original (studio) | seeded procedural, `art/tools/make_art.py` | asset-art | no |
| assets/palette.json | the 16-colour palette (key, hex, name) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/icon/icon-foreground-54.png, assets/icon/icon-background-54.png | icon pixel sources (54 px = 108 dp) | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/audio/pluck_pen_00.wav … pluck_pen_14.wav (15) | pluck notes, C major pentatonic C3..A5, 0.36 s, pulse 25 %, plucked decay | original | Original (studio) | generated by `scripts/chiptune.py` from `audio/sounds.json` (written by `audio/compose.py`) | asset-art | no |
| assets/audio/pluck_dor_00.wav … pluck_dor_20.wav (21) | pluck notes, D Dorian D3..C6 | original | Original (studio) | same | asset-art | no |
| assets/audio/pluck_mix_00.wav … pluck_mix_20.wav (21) | pluck notes, G Mixolydian G3..F6 | original | Original (studio) | same | asset-art | no |
| assets/audio/chord_pen_00 … chord_pen_14, chord_dor_00 … chord_dor_20, chord_mix_00 … chord_mix_20 (.wav, 57) | chord tone for each scale degree (diatonic third above), pulse 12.5 %, softer; play with the pluck on a clean catch | original | Original (studio) | same | asset-art | no |
| assets/audio/whistle_00.wav … whistle_41.wav (42) | title whistle, chromatic C4..F7 (index = MIDI − 60), smooth triangle, 0.28 s | original | Original (studio) | same | asset-art | no |
| assets/audio/loop_pen.wav, loop_dor.wav, loop_mix.wav | bass-and-drum loops, 8 bars each, no melody: 92 BPM (20.87 s), 104 BPM (18.46 s), 116 BPM (16.55 s); seamless | original | Original (studio) | same; grooves composed by asset-art in `audio/compose.py` | asset-art | no |
| assets/audio/sfx_grab, sfx_release, sfx_tuck, sfx_fall, sfx_lanyard_catch, sfx_reel, sfx_gust, sfx_cradle_roll, sfx_span_clear, sfx_star, sfx_keep, sfx_share, sfx_delete (.wav, 13) | SFX: glove rasp, release whoosh, tuck flip, fall, lanyard thunk, reel ratchet (1 s, loop it), gust, cradle roll, span-clear plucked arpeggio, star, keep, share, delete | original | Original (studio) | same | asset-art | no |
| assets/audio/ui_tap.wav, ui_back.wav, calib_tick.wav | UI plucks and the beat-offset calibration tick (short noise click) | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png (5) | legacy launcher icon (72 dp viewport) | original | Original (studio) | `art/tools/make_art.py` via `px.write_mipmaps` | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,…,xxxhdpi}/ic_launcher_foreground.png (5) | adaptive foreground (also monochrome layer) | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,…,xxxhdpi}/ic_launcher_background.png (5) | adaptive background | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | written by `art/tools/px.py` | asset-art | no |
| lib/theme/ch_palette.dart | `ChPalette` colour constants | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| ../store/icon-512.png | Play store icon 512x512 (RGB) | original | Original (studio) | `art/tools/make_art.py` | asset-art | no |
| ../store/feature-graphic.png | Play feature graphic 1024x500 (RGB) | original | Original (studio) | `art/tools/make_art.py` (built from the same sprites) | asset-art | no |
| ../audio/compose.py, ../audio/sounds.json | audio source (note data), NOT bundled | original | Original (studio) | hand-written Python / generated JSON | asset-art | no |
| ../art/design/preview.png | review sheet of all sprites at 3x, NOT bundled | original | Original (studio) | `art/tools/make_art.py` | asset-art | no |
| ../art/tools/px.py, halvard.py, make_art.py | generators, NOT bundled | original | Original (studio) | hand-written Python | asset-art | no |
| (Flutter SDK) MaterialIcons-Regular.otf, bundled via `uses-material-design: true` | icon font: UI icons (`Icons.*` in `lib/`, e.g. title screen) | third party: Google, from the Flutter SDK | CC BY 4.0 (as the studio treats it; `packages/studio_base` `registerStudioLicenses()`) | Flutter SDK | Google | yes: credited in Settings → Credits ("Material Icons by Google (CC BY 4.0)") and full text under Open-source licences |

No other third-party asset, font, sample or AI-generated image is used. The only CC-BY item is the Material Icons font (row above), credited in Settings → Credits.

## Notes for game-builder
- **Pitch mapping.** File index = scale degree from the lowest note (index 0 = longest mid-span cable). Pentatonic 15, Dorian 21, Mixolydian 21. On a clean catch, play `chord_<mode>_<i>` together with `pluck_<mode>_<i>`.
- **Loops vs plucks.** Loops are in the key of their mode (C / D / G) at the span tempi in the spec (92 / 104 / 116).
- **Size.** Audio is 2.9 MB on disk (175 WAVs, 8-bit 22.05 kHz mono), slightly above the handoff's ~2 MB estimate because of the 42-step title whistle (0.26 MB) and full 8-bar loops. If APK size matters, the whistle set can be dropped and the title tune played on the pluck set.
- **Share WAV.** Mix the pluck/chord WAVs in Dart as the spec says; all share 22050 Hz / 8-bit / mono.
- **Swing frames** are chosen by pendulum angle, not played as a loop; align the `grip` anchor with the cable point.

## Levels (game-builder)
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/levels/span_01.json … span_30.json (30) | hand-tuned span layouts (hanger x / length, fog banks, cradles, wind, hints) | original | Original (studio) | per-span plans in `app/tool/make_spans.dart` (fixed seeds), laid out by `BayBuilder` and checked by `SpanRules` | game-builder | no |
| assets/levels/long_span.json | Long Span generator rules (seeded endless) | original | Original (studio) | hand-written | game-builder | no |
| app/tool/make_spans.dart | span authoring tool, NOT bundled | original | Original (studio) | `dart run tool/make_spans.dart` | game-builder | no |

## Dependencies (pub.dev)
Checked 2026-12-07 from the pub cache LICENSE files.
| Package | Version | Licence | Use |
|---|---|---|---|
| flame | ^1.38.2 | MIT | game loop (starter) |
| flame_audio | ^2.12.2 | MIT | WAV playback, bgm |
| audioplayers (via flame_audio) | 6.8.1 | MIT | low-latency AudioPool (Android SoundPool) |
| shared_preferences | ^2.5.6 | BSD-3-Clause | local progress, settings, kept melodies |
| share_plus | ^13.3.1 | BSD-3-Clause | Share WAV via the system share sheet (no permission) |
| studio_core | path | studio | consent, ads (test IDs), settings tiles |
| flame_test, flutter_lints, fake_async (dev only) | ^2.3.1 / ^6.0.0 / ^1.3.3 | MIT / BSD-3 / Apache-2.0 | tests only, not bundled |
