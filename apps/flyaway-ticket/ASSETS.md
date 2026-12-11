# Assets & dependencies: Flyaway Ticket (`flyaway-ticket`)

Owner: asset-art (assets), builders (dependencies). The legal-screen gate rejects the app if any
file under `app/assets/` is missing from this table.

> **Copied into `app/` by game-builder on 2026-12-07** (assets, launcher mipmaps, theme Dart files;
> folders registered in `app/pubspec.yaml`). The staging copy under `art/` stays as the source.
>
> **Staging note for game-builder (asset-art, 2026-12-07).** `apps/flyaway-ticket/app/` did not
> exist yet, so every file is staged under `apps/flyaway-ticket/art/` with the same relative path it
> must have under `app/`. After `python3 scripts/new_app.py flyaway-ticket --name "Flyaway Ticket" --kind game`,
> copy `art/assets/**` → `app/assets/**`, `art/android/app/src/main/res/**` → `app/android/app/src/main/res/**`
> (overwrite the starter mipmaps), `art/lib/theme/*.dart` → `app/lib/theme/`. Register
> `assets/images/`, `assets/audio/`, `assets/palette.json` and `assets/ticket_text.json` in `pubspec.yaml`.
> Keep `art/tools`, `art/design` and `audio/` in the repo (sources, not bundled). If new_app.py
> overwrites this file, keep these rows and append level files and dependencies.
> `store/icon-512.png` and `store/feature-graphic.png` are already in their final place.
> Rebuild everything: `python3 apps/flyaway-ticket/art/tools/make_art.py && python3 apps/flyaway-ticket/audio/compose.py && python3 scripts/chiptune.py apps/flyaway-ticket/audio/sounds.json --out apps/flyaway-ticket/art/assets/audio`
> (after the copy, use `--out apps/flyaway-ticket/app/assets/audio`). Deterministic; the WAVs
> re-rendered byte-identically on 2026-12-07 (spec AC 12).

## Band name [C1]: one place only
The ticket's fictional act is **QUILLFEN** (web-checked 2026-12-07, no band, artist or label found;
see `research/characters.md` "Web check"). It is defined once, as `BAND_NAME` in
`art/tools/make_art.py`, which generates the only places it appears:
`assets/images/ticket_card_text.png` (its own text layer over the ticket card),
`assets/ticket_text.json` and `lib/theme/ft_ticket_text.dart` (`kTicketBand`, `kTicketTime`, `kTicketLine`).
The ticket sprites carry no text. Builders must read the Dart constant and never type the name.
The old placeholder name (see characters.md) appears nowhere in the art, audio or tools (string-scanned 2026-12-07).

## Visual identity
- **Palette (16 colours, hex):** **#2B2140 dusk violet** (lead; letterbox, sky top), #4A3766 violet mid, #7A3E6E plum, **#F25C8A ticket pink** (lead), #B8406A pink dark (ticket border/perforation), **#F4E9D0 lamp cream**, **#5EC4C9 sky teal** (secondary), #2F7F89 teal dark (river, trams), #D9A52B mustard (windbreaker block, pencil, leaves; **never on the ticket**, asserted at build), #E3AE8B skin, #A9705A skin shade, #3E2A24 hair brown, #8C8466 cargo khaki, #8E5A4B brick, #77708A stone grey, #170F21 ink. Registry palette: dusk violet #2B2140 / ticket pink #F25C8A / sky teal #5EC4C9 (unchanged).
- **Palette finding for the uniqueness gate** (`apps/ghar-register/art/tools/check_accent_de.py`, 2026-12-07): all three registry colours were fixed by the spec / precheck C7 and asset-art kept them. Close pairs to rule on: dusk violet ΔE76 6.8 from Host Folio's #1B2340 (both dark grounds; ours is violet with a pink ticket, Host Folio's is linen/gold); ticket pink ΔE 18.1 from Round Repeat's coral #E36F7A (different icons: ours is a tilted ticket on violet); sky teal ΔE 13.0 from Boiler Shift's gauge teal (already noted in Boiler Shift's ASSETS.md; here teal is secondary, used on the windbreaker block, glass and motion-line tips).
- **Typography:** "Ticket 5x7", the studio's pixel glyphs drawn by asset-art in the slanted cut (top three rows pushed right by 1 px, 6 px cells); upper case only. No third-party font.
- **Icon [C2, C7]:** a pink ticket mid-flip (tilted −24° and foreshortened) with a cream perforated stub and two cream printed lines (no text), three cream motion lines with teal tips trailing down-left, on dusk violet with a dithered violet-mid halo. No character, no post vault, no gold, no face, no text. Not a dark-ground / text-left / picture-right layout. Foreground max radius 16.32 px of the 16.5 px safe circle (54 px grid).
- **Icon pHash** (`store/icon-512.png`, imagehash 4.3.2, `scripts/similarity_check.py --icons` method): **`94946a6acb9d3536`**; nearest on 2026-12-07: pinhole-bench 24, hook-across 28, shaping-steps 28, boiler-shift 30; cable-harp (sibling) 24+ (minimum 12): PASS. Registry `icon_hash` is outside asset-art's write scope; Orchestrator to copy it into `studio/registry/concepts.csv`.
- **Feature graphic** (`store/feature-graphic.png`, 1024x500): full-bleed Market Row at dry dusk; the title "FLYAWAY TICKET" is printed on a big pink-and-cream ticket blowing across the top centre with motion lines; laundry snapping in the gap between buildings; Tove small at lower left, sprinting (not vaulting); faceless pedestrians and pigeons. Not the text-left / picture-right layout. No band name on the feature graphic.

## Character: Tove Rundle vs research/characters.md and spec [C2, C5]
| Rule | In the art |
|---|---|
| Teal / plum / mustard colour-block windbreaker, rolled cargos, canvas flats, hair tied back with a pencil, tote | Yes: teal shoulders and sleeves, plum middle band, mustard lower block; khaki cargos with cream rolled cuffs; cream flats with stone soles; dark-brown hair with a knot and a mustard pencil; cream tote on a teal-dark strap. |
| No cap, hoodie, headphones, skates, red accents, blue-with-red | No headwear; stand collar, not a hood. The build asserts Tove uses neither brick nor pink dark (the red-reading keys). The only pink on her is the ticket she holds in the catch frames. |
| Tote bag and hem animate with the wind (gameplay tell) | The sheet has 5 rows, one per local wind level (−2..+2 relative to facing): the tote swings fore/aft and lifts, and the mustard hem flares downwind; odd columns carry the flutter variant. |
| Post vault: two hands at a bollard or crate stack; no one-arm swing, spin or dance pose | 4 vault frames, both arms reach the post top (`vault_hands` anchor). Lamp-post tiles are named `lamp_*_scenery` and are scenery only. No rain, umbrella or dance-pose asset exists. |
| Pedestrians and pigeons faceless | Two-tone pedestrians (6 tone pairs) with blank heads; pigeons have no eye pixel. |
| Ticket [C3]: pink and cream, perforated stub, never gold, no face, no chocolate-factory or train wording | Ticket and card use only pink, cream and pink dark (asserted: no mustard). The card has a wind-swirl print and serial dashes on the stub; the only words are band + time on the separate text layer. |
| Districts [C6] fictional; Old Arcade Street is a covered gallery | 5 tile rows (Market Row, Tram Depot, Old Arcade Street, Dockside, Ferry Steps); the arcade special tile is a glass roof. No cabinet, marquee, logo, real landmark or skyline. Tram has no logo or number. |

## Assets
All rows: Source original, Licence Original (studio), Author asset-art, Credit needed no.
| File (under app/) | Type | Source | Licence | URL / tool | Author | Credit needed? |
|---|---|---|---|---|---|---|
| assets/images/tove.png | Tove sprite sheet, 32 frames x 5 wind rows in 32x32 cells (figure ~12x24): idle 2, run 6, sprint 6, jump 3, vault 4, drop 2, lunge 3, recover 2, stumble 2, catch 2 | original | Original (studio) | pixel puppet `art/tools/tove.py`, rendered by `art/tools/make_art.py` (Pillow 13.0.0) | asset-art | no |
| assets/images/tove.json | atlas: columns, wind rows, anchors (feet, vault_hands, reach_hand), animations with timings | original | Original (studio) | generated by `art/tools/make_art.py` | asset-art | no |
| assets/images/ticket.png | in-game ticket flip x8 (12x8), float-on-river x2, splash x3, 64x28 ticket card (no text) | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/ticket.json | atlas + notes | original | Original (studio) | generated | asset-art | no |
| assets/images/ticket_card_text.png | 64x28 text layer: "QUILLFEN" / "· 9 PM" in Ticket 5x7, dusk violet; draw over the card | original | Original (studio) | generated from `BAND_NAME` in `art/tools/make_art.py` | asset-art | no |
| assets/ticket_text.json | band, time, full line (runtime strings) | original | Original (studio) | generated from `BAND_NAME` | asset-art | no |
| assets/images/tells.png | wind tells: laundry x4, chimney smoke x4, awning flap x3 in pink/teal/plum, leaves x4 | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/tells.json | atlas + notes | original | Original (studio) | generated | asset-art | no |
| assets/images/street.png | faceless two-tone pedestrians (6 x 2 frames), pigeons x4, tram, market cart x2 | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/street.json | atlas + notes | original | Original (studio) | generated | asset-art | no |
| assets/images/districts.png | 8x8 tile sets, one row per district (21 tiles each: walls, windows, door, ledge, awning l/m/r, roof, chimney, street, kerb, bollard top/base, crate, scenery lamp top/pole, district special) + river x3 + river line | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/districts.json | atlas, tile names, district names, notes | original | Original (studio) | generated | asset-art | no |
| assets/images/bg_sky.png | 320x176 dry dusk sky gradient (violet → plum → pink), thin clouds, stars | original | Original (studio) | procedural, `art/tools/make_art.py` | asset-art | no |
| assets/images/bg_far_market.png, bg_far_tram.png, bg_far_arcade.png, bg_far_dock.png, bg_far_ferry.png | 320x72 fictional far rooftops per district (seeded; generic crane masts at Dockside) | original | Original (studio) | seeded procedural, `art/tools/make_art.py` | asset-art | no |
| assets/images/ui.png | buttons ◀ ▶ ▲ ▼ lunge pause, lock, stars, gap-meter ticket + Tove pip, bar segments, river icon, reach ring x2 (r 12 px = 1.5 tiles), gust-ghost marker, map pin, 9-slice panel | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/images/ui.json | atlas + notes | original | Original (studio) | generated | asset-art | no |
| assets/images/font.png | "Ticket 5x7" slanted pixel font atlas (white, tint at draw time) | original | Original (studio) | glyphs in `art/tools/px.py`, rendered by `art/tools/make_art.py` | asset-art | no |
| assets/images/font.json | glyph rects, advance 6, line height 9 | original | Original (studio) | generated | asset-art | no |
| assets/palette.json | the 16-colour palette | original | Original (studio) | generated | asset-art | no |
| assets/icon/icon-foreground-54.png, assets/icon/icon-background-54.png | icon pixel sources (54 px = 108 dp) | original | Original (studio) | hand-coded pixels in `art/tools/make_art.py` | asset-art | no |
| assets/audio/music_chase_120.wav, music_chase_135.wav, music_chase_150.wav | music: "Dusk Errand", one original 8-bar 4-channel tune at 120 / 135 / 150 BPM (16.0 / 14.2 / 12.8 s), seamless loops; switch on loop boundaries | original | Original (studio) | generated by `scripts/chiptune.py` from `audio/sounds.json` (written by `audio/compose.py`; melody, harmony, bass and drums composed by asset-art) | asset-art | no |
| assets/audio/sfx_flutter, sfx_gust, sfx_laundry_snap, sfx_jump, sfx_drop, sfx_vault, sfx_lunge, sfx_stumble, sfx_catch, sfx_splash, sfx_escape, sfx_star (.wav, 12) | SFX: ticket flutter, gust whoosh (noise sweep), laundry snap tell, jump, drop, vault, lunge, stumble, catch arpeggio, river splash, escape phrase, star | original | Original (studio) | same | asset-art | no |
| assets/audio/ui_tap.wav, ui_back.wav | UI blips | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,hdpi,xhdpi,xxhdpi,xxxhdpi}/ic_launcher.png (5) | legacy launcher icon | original | Original (studio) | `art/tools/make_art.py` via `px.write_mipmaps` | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,…,xxxhdpi}/ic_launcher_foreground.png (5) | adaptive foreground (also monochrome) | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-{mdpi,…,xxxhdpi}/ic_launcher_background.png (5) | adaptive background | original | Original (studio) | same | asset-art | no |
| android/app/src/main/res/mipmap-anydpi-v26/ic_launcher.xml | adaptive icon XML | original | Original (studio) | written by `art/tools/px.py` | asset-art | no |
| assets/levels/chase_01.json … chase_30.json | 30 chase layouts (5 districts x 6): lanes, vault points, lamp posts (scenery), chimneys, eddies, galleries, street obstacles, wind parameters and fixed seed | original | Original (studio) | authored with `app/tool/gen_chases.dart` (game-builder), checked by `app/test/content/chases_test.dart` | game-builder | no |
| lib/theme/ft_palette.dart | `FtPalette` colour constants | original | Original (studio) | generated | asset-art | no |
| lib/theme/ft_ticket_text.dart | `kTicketBand`, `kTicketTime`, `kTicketLine` | original | Original (studio) | generated from `BAND_NAME` | asset-art | no |
| ../store/icon-512.png | Play store icon 512x512 (RGB) | original | Original (studio) | `art/tools/make_art.py` | asset-art | no |
| ../store/feature-graphic.png | Play feature graphic 1024x500 (RGB) | original | Original (studio) | `art/tools/make_art.py` (built from the same sprites) | asset-art | no |
| ../audio/compose.py, ../audio/sounds.json | audio source (note data), NOT bundled | original | Original (studio) | hand-written Python / generated JSON | asset-art | no |
| ../art/design/preview.png | review sheet, NOT bundled | original | Original (studio) | `art/tools/make_art.py` | asset-art | no |
| ../art/tools/px.py, tove.py, make_art.py | generators, NOT bundled | original | Original (studio) | hand-written Python | asset-art | no |
| (Flutter SDK) MaterialIcons-Regular.otf, bundled via `uses-material-design: true` | icon font: UI icons (`Icons.*` in `lib/`) | third party: Google, from the Flutter SDK | CC BY 4.0 (as the studio treats it; `packages/studio_base` `registerStudioLicenses()`) | Flutter SDK | Google | yes: credited in Settings → Credits ("Material Icons by Google (CC BY 4.0)") and full text under Open-source licences |

No other third-party asset, font, sample or AI-generated image is used. One CC-BY credit is needed: Material Icons by Google (CC BY 4.0), given in Settings → Credits.

## Notes for game-builder
- **Wind rows.** Choose the `tove.png` row from the local wind component along her facing, quantised to −2..+2; flip the sprite for left and negate the wind sign.
- **Tells** are drawn for wind toward +x; flip for −x. Start each tell 1.0–2.0 s before its gust (AC 5).
- **Vault** only at `bollard_*` tiles or crate stacks; align the post top with `vault_hands`. `lamp_*_scenery` tiles must have no collision or interaction.
- **Lunge** timing in `tove.json` animations matches the spec (0.35 s active); the reach ring sprite has radius 12 px (1.5 tiles).
- **Audio** totals 1.1 MB (17 WAVs, 8-bit 22.05 kHz mono).

## Dependencies (pub.dev)
Added by game-builder (2026-12-07); versions from `app/pubspec.lock`, licences read from the package LICENSE files.
| Package | Version | Licence | Why |
|---|---|---|---|
| studio_core | path | Original (studio) | shared core (consent, ads, analytics, session, settings tiles) |
| material_ui | ^1.12.0 | BSD-3-Clause | UI widgets (starter dependency) |
| flame | ^1.38.2 | MIT | game loop (starter dependency) |
| flame_audio | ^2.12.2 | MIT | plays the pre-rendered WAVs (docs/retro-audio.md, option A) |
| audioplayers | 6.8.1 (via flame_audio) | MIT | audio backend of flame_audio (Android SoundPool / MediaPlayer) |
| shared_preferences | ^2.5.6 | BSD-3-Clause | local stars, bests, Daily Wind best and settings |
| flame_test (dev) | ^2.3.1 | MIT | Flame widget tests |

No font, sample, image or code from any third party or any existing game is bundled.
