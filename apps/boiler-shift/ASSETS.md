# Assets & dependencies: Boiler Shift (`boiler-shift`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

> **Staging note (asset-art, 2026-12-06).** `apps/boiler-shift/app/` does not exist yet. Every file
> below is staged under `apps/boiler-shift/art/` with the same relative path it must have under
> `app/`: `art/assets/**` → `app/assets/**` (Flame's default `assets/images/` and flame_audio's
> `assets/audio/` prefixes), `art/android/app/src/main/res/**` → `app/android/app/src/main/res/**`
> (overwrite the starter mipmaps), `art/lib/theme/bs_palette.dart` → `app/lib/theme/`. After
> `python3 scripts/new_app.py boiler-shift --name "Boiler Shift" --kind game` the builder copies
> those three folders, registers `assets/images/`, `assets/audio/` and `assets/palette.json` in
> `pubspec.yaml`, and keeps `art/tools` + `art/design` (sources, not bundled). new_app.py keeps this
> ASSETS.md; the builder appends level files and dependencies. `store/icon-512.png` and
> `store/feature-graphic.png` are already in their final place. Rebuild everything with
> `python3 art/tools/make_art.py && python3 art/tools/make_audio.py`.

## Visual identity
- Palette (16 colours, hex; every sprite uses only these, checked at build): #16161D soot (letterbox, outlines), #2B2B36 iron, #4D4F57 slate (coat), #6E7383 slate light, #A7A9B0 ash (hair, steel), #E8E4DA steam white, #7A3B1A copper dark, **#C26A2E copper (lead)**, #E39A5B copper light, #D9A07A skin, #A86A4C skin shade, #F07A1A safety orange (gauntlets only), **#3FA7A0 gauge teal** and #23615D teal dark (gauge faces only), #C9302C alarm red (gauge red zone and needle tip only), #F2D45C spark yellow (sparks, lamps, stars). Registry palette: soot #16161D / copper #C26A2E / gauge teal #3FA7A0.
- **Palette finding for the uniqueness gate (2026-12-06, `apps/ghar-register/art/tools/check_accent_de.py '#C26A2E' --self boiler-shift`):** copper is CIE76 ΔE **9.3** from Shaping Steps' icon terracotta #C4673F. Shaping Steps has no registered palette, so the precheck's "copper ≥ 28.6 from every other app" covered registry rows only. The icons are far apart (Shaping Steps: cream ground, flat teal/terracotta stitch V's; ours: soot ground, pixel gauge; pHash distance ≥ 28) and the precheck sets no palette threshold for this app, so asset-art kept the spec copper. Auditor to rule. Gauge teal is ΔE 13.0 from Flyaway Ticket sky teal and stays a gauge-face detail (condition 6).
- Typography: "Shift 5x7", an original pixel font drawn by asset-art (`assets/images/font.png`); no third-party font. Settings/legal screens may use the system font.
- Icon (condition 6/7): copper-bezelled pressure gauge on a soot riveted plate; steam-white dial with teal and teal-dark arc, red zone, needle deep in the red, cracked glass at upper left, a copper open-jaw wrench lying across the lower dial. No face, no character, no text, no "Fenwick". Copper leads; teal is only the dial arc. On the 54 px grid (108 dp) the foreground fill reaches r = 17.1 px and its outline 17.9 px: inside the 18 px (72 dp) visible viewport; the jaw tip and ring end overshoot the 16.5 px (66 dp) safe circle by under 1 px, the gauge itself is inside it.
- Icon pHash (store/icon-512.png, imagehash 4.3.2, same method as `scripts/similarity_check.py --icons`): `cecb3834c39196ce`; nearest on 2026-12-06: float-rule 16, ghar-register 28, meterless 28, mix-ledger 28, round-repeat 28 (minimum 12): PASS.
- CRT scanlines: soot at 15 % (`BsPalette.scanline`).

## Character: Ebba Fenwick (16x24) vs research/characters.md
Every "change made" item is implemented and checked:
| characters.md item | In the art |
|---|---|
| Mario: no cap, moustache, overalls, red or blue; pipes never warps | Bare grey bob, clean-shaven profile (skin pixels only), knee-length slate coat. The build asserts Ebba uses no red, teal or yellow; no blue exists in the palette. The tile set has no pipe or tube tiles at all. |
| TF2 Engineer: no hard hat, no welding goggles, no overalls, orange gauntlets on both hands, no turrets | No headwear in any frame. Round spectacles (one iron-framed lens with a steam-white glint), not goggles. Long coat. Gauntlets on both hands in crank and climb frames. No buildables. |
| Rosie the Riveter: no bandana, no blue shirt, no flexed arm | Not drawn. No flexed-arm pose in any frame, the icon or the feature graphic. |
| Bob the Builder: no hard hat, no tool belt; older adult, muted palette | The coat belt carries only a tea flask (white with a copper cap). Grey hair, muted slate/copper palette. |
| Ape-and-barrel game: no sloped girders, barrels, ape or rescue | Catwalk tiles are flat only (no slope tile exists). No barrel or round rolling object anywhere. Hazards are steam jets, soot clouds and sparks. |
| Rules for asset-art 1-3 | Silhouette: coat hem flare and the U-jaw wrench over the shoulder read at 1x. No red/blue, yellow hard hat or polka dots. Hazards are faceless (soot cloud rim is irregular so it never reads as eyes). |
| Precheck C2: no hammer, wrench never swung | No hammer asset. The wrench is carried over the shoulder or strapped across the back (climb). In crank frames its head and shaft (x 11-15) are pixel-identical in all four frames; the build asserts this. The jaw is at (15, 12); only the valve tile turns. |
| Precheck C2: no Gordon Freeman read | Orange is on the gauntlets only, no crowbar shape, round glasses, no goatee. |
| Precheck C3: nothing falls | Jet sprites are horizontal (`jet_h`) or upward (`jet_v`) only. Drop-chutes are player routes (hatch + walls), not hazards. |

## Feature graphic brief (for growth-publisher)
Superseded 2026-12-06. asset-art's graphic (title column on plain soot at left, room cut-away
at right) used the dark-ground / text-left / picture-right layout the Orchestrator ruled out
for this app. growth-publisher replaced it with a full-bleed render of shipped shift 18 (game
`RoomPainter`, 4x, no HUD; Ebba beside valve 3 with its jet firing away from her) and a
riveted copper nameplate reading "BOILER SHIFT" in the Shift 5x7 font, generated by
`app/test_store/store_screenshots_test.dart`. Copper and soot lead; teal only on gauge faces.
It contains none of the C5 banned words and no "Fenwick". Details: `store/listing.md`, Graphics.

## Assets
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/images/ebba.png | Ebba Fenwick sprite sheet: 25 frames, 16x24, rows idle 4 / run 6 / climb 4 (back view) / jump 3 / crank 4 / stagger 2 / hop 2; facing right. Crank row revised 2026-12-06 after QA attempt 1 (game-builder, in `art/tools/sprites.py`, same 16-colour palette and characters.md rules): Ebba stands beside the valve, both gauntlets on the handle, the wrench runs down to the nut, open jaw at (15, 20) on the nut, wrench pixels identical in all 4 frames; the wheel stays visible | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/ebba.json | atlas for ebba.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/tiles.png | 8x8 tile set: flat catwalk l/m/r/post, ladder + top, wall panels, boiler shell, chute hatch + wall, floor vent closed/open, wall vent, fuse box idle/telegraph/spark, conveyor belt x4, valve wheel x4 | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/tiles.json | atlas for tiles.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/gauge.png | 16x16 pressure gauge: needle 0-100 % in 11 frames, cracked, burst | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/gauge.json | atlas for gauge.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/hazards.png | steam jet horizontal x3 and upward x3 (8x8), spark x3, scald puff x2, soot cloud x2 (16x8); all faceless | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/hazards.json | atlas for hazards.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/ui.png | 16x16 UI glyphs: ◀ ▶ ▲ ▼, jump, crank (turn arrow), star full / empty | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/ui.json | atlas for ui.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/font.png | "Shift 5x7" original pixel font atlas (white, tint at draw time): A-Z, 0-9, punctuation, ★ ▶ ◀ ▲ ▼ × | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/font.json | atlas for font.png (frame rects, anchors, notes) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/palette.json | the 16-colour palette (key, hex, name) | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/audio/crank.wav | SFX: valve crank ratchet, 0.66 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/bleed.wav | SFX: steam jet hiss, 2.0 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/hop.wav | SFX: steam hop, 0.28 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/scald.wav | SFX: scald, 0.3 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/burst.wav | SFX: gauge burst, 1.1 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/spark.wav | SFX: fuse-box crackle, 0.25 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/shift_end.wav | SFX: end-of-shift two-tone whistle, 1.2 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/star.wav | SFX: star award arpeggio, 0.53 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/ui_tick.wav | SFX: UI tick, 0.04 s; 22.05 kHz mono 16-bit | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/whistle_01.wav … whistle_10.wav (10 files) | SFX: gauge whistle steps, one semitone per 10 % from A4, 0.45 s each | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/audio/music_shift.wav | music: "Night Shift Loop", original 8-bar 4-channel chiptune, 112 bpm, 17.14 s, seamless loop | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise); melody, chords and drum pattern composed by asset-art | asset-art | no |
| assets/audio/music_shift.json | the same song as note events (for a runtime synth, platform-core option B) | original | Original (studio) | synthesised from scratch by `art/tools/make_audio.py` (Python standard library, seed 20261206; square/pulse/4-bit triangle/LFSR noise) | asset-art | no |
| assets/icon/icon-foreground-54.png, assets/icon/icon-background-54.png | icon pixel sources (54 px = 108 dp, nearest-neighbour upscaled) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-mdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-hdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher.png | legacy launcher icon | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_foreground.png | adaptive icon foreground (also monochrome layer) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-xxxhdpi/ic_launcher_background.png | adaptive icon background | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | hand-written XML | asset-art | no |
| lib/theme/bs_palette.dart | theme tokens (Dart constants): 16-colour palette, scanline colour | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| ../store/icon-512.png (apps/boiler-shift/store/) | Play store icon 512x512 (RGB) | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| ../store/feature-graphic.png (apps/boiler-shift/store/) | Play feature graphic 1024x500 (RGB). **Regenerated 2026-12-06 by growth-publisher** (new layout, see "Feature graphic brief"): shipped shift 18 drawn full-bleed at 4x by the game's own `RoomPainter` from the sprite sheets above, plus a copper nameplate with "BOILER SHIFT" in the Shift 5x7 font | original | Original (studio) | `app/test_store/store_screenshots_test.dart` (Flutter render of the shipped atlases; not bundled). Note: `art/tools/make_art.py` still writes the superseded asset-art layout to this path; do not re-run it for the store without restoring this file | growth-publisher (from asset-art sprites) | no |
| assets/levels/shift_01.json … shift_30.json (30 files) | room data: the 30 shifts (40 x 22 tile grid, gauges, valves, jets, vents, soot lanes, fuse boxes, hints) | original | Original (studio) | shift 1 laid out by hand, shifts 2-30 composed from the spec's difficulty curve by `app/tool/gen_rooms.py` (seeded, deterministic, Python standard library); checked by `test/content/rooms_test.dart` | game-builder | no |
| assets/levels/overtime.json | room data: the endless Overtime room (7 gauges) | original | Original (studio) | `app/tool/gen_rooms.py` | game-builder | no |
| ../app/tool/gen_rooms.py | room generator, NOT bundled | original | Original (studio) | hand-written Python | game-builder | no |
| ../art/design/preview.png | all sheets at 4x on a grey ground; review aid, NOT bundled | original | Original (studio) | hand-placed pixels (`art/tools/sprites.py`), rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| ../art/tools/sprites.py, make_art.py, make_audio.py | generators, NOT bundled | original | Original (studio) | hand-written Python | asset-art | no |

## Dependencies (pub.dev)
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets |
| flame | ^1.38.2 | MIT | game loop (starter dependency) |
| flame_audio | ^2.12.2 | MIT | plays the pre-rendered WAVs (docs/retro-audio.md, option A) |
| audioplayers | 6.8.1 (via flame_audio) | MIT | audio backend of flame_audio (Android SoundPool / MediaPlayer) |
| shared_preferences | ^2.5.6 | BSD-3-Clause | local stars, bests and settings |
| flame_test (dev) | ^2.3.1 | MIT | Flame widget tests |
