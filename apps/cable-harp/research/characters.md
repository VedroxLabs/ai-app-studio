# Character research: Cable Harp

Author: market-analyst · Date: 2026-12-05 · Status: pre-design research (before any sprite work)

## Method
- Web searches for swing heroes, bell-ringer and rope games, and "bridge cables as instrument".
- This search surfaced the closest design ancestor, **Hunchback (1983)**: rope swings plus ringing a bell. Because of it, the first theme idea (a bell tower with bell ropes) was **dropped** and the theme moved to a modern suspension bridge with no bells.
- No formal trademark database search has been done; that is a legal-screen item.

## Character 1: Halvard Nye (playable)
**Design (as proposed; jumper recoloured to oatmeal on 2026-12-06, see "Recolour" below):** a man in his 30s with a compact, stocky build. Bottle-green cable-knit jumper, lime climbing harness with two carabiners, charcoal rolled beanie, short dark beard, fingerless leather gloves. Quiet and methodical, and he whistles your last melody. Moves: pluck-catch, tuck release.

| Closest existing | Why it is close | Source | Change made |
|---|---|---|---|
| Quasimodo in Hunchback (Century Electronics 1983; Ocean ports) | Rope swing plus bells; green sprite | en.wikipedia.org/wiki/Hunchback_(video_game) (swings on ropes over pits, rings the bell at the far right, green outfit kept from a Robin Hood prototype) | No bells, castle, knights, hunch or rescue. Upright build. Darker bottle green paired with lime and charcoal, not a single bright green tunic. Continuous cable-to-cable traversal on a bridge. |
| Belle (Curse Crackers: For Whom the Belle Toils) | Ex-acrobat who swings, with a bell companion called Chime | tvtropes.org/pmwiki/pmwiki.php/VideoGame/CurseCrackersForWhomTheBelleToils | Male worker, not an acrobat. No companion, no bell, no combat. |
| Circus Charlie (Konami 1984) | Trapeze stage; the Founder's circus reference | en.wikipedia.org/wiki/Circus_Charlie (stage 6: swinging from trapeze to trapeze) | No clown, no trapeze bars, no circus props, no ring or tent. |
| Bellringer (Geir Straume, C64) | Bell-ringer hero who pulls bell ropes | rawg.io/games/bellringer-geir-straume | No bells or ropes to pull. |
| Pitfall Harry (Activision 1982) | Vine swing | General knowledge (explorer hat, jungle) | No hat brim, no jungle, no vines. |
| Spider-Man (Marvel) and Bionic Commando (Capcom) | Swinging traversal | General knowledge (web-shooting; grapple arm) | He holds the cable with his bare gloved hands. No projectile line, no mechanical arm. |
| Stickman Hook figure (Madbox) | Mobile swing hero | play.google.com/store/apps/details?id=com.mindy.grap1 | A full-colour stocky human, not a stick figure. |
| Naruto (orange and navy) | A risk if the harness colours were orange and navy | General knowledge | The orange and navy palette was rejected in drafting; lime, bottle green and charcoal were chosen instead. |

Related non-game: the "Human Harp" art project (Di Mainstone, Clifton Suspension Bridge, 2013; cliftonbridge.org.uk/human-harp) turned bridge cables into an instrument. There is no character, but the store copy must not use "Human Harp" or show the Clifton bridge.

Name check: searching for "Halvard Nye" with game or character terms found no fictional or game character (2026-12-05). For "Cable Harp", only harp-instrument apps were found (harpSampler, Harp Real, Harp Sim). Legal-screen should check musical-instrument and app class marks.

## Recolour (product-spec, 2026-12-06)
Required by uniqueness-precheck condition 1 (a mostly green figure swinging between hanging lines reads as the 1983 Hunchback hero). The bottle-green jumper is replaced by an **oatmeal cable-knit jumper (#CDB98F)**, which is the dominant sprite colour. Lime (#A8D13B) stays only on the harness straps. Beanie charcoal, gloves brown, beard dark. Stocky and upright, no hunch, tunic or hood.
- Rust was rejected because it sits near Boiler Shift's copper; slate was rejected because Ebba Fenwick wears a slate-grey coat (precheck condition 5, sibling separation).
- Acceptance test (spec AC 1): green/lime hues < 15 % of the hero sheet's opaque pixels, and the most common colour is not green. Silhouette test at 16×24: he must not read as a green figure on a rope.

## Rules for asset-art
1. Silhouette: stocky, beanie, harness straps visible at 16×24. Must not read as hunched.
2. No bells anywhere in the game, including UI sounds (use plucked-string and chime-free tones).
3. Gulls are background pixels with no faces.
