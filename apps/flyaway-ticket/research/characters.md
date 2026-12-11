# Character research: Flyaway Ticket

Author: market-analyst · Date: 2026-12-05 · Status: pre-design research (before any sprite work)

## Method
- Web searches for the name, for "chase a ticket or hat blown by the wind" games, and for runner-genre protagonists.
- Compared with the top runner and chase heroes on Play and the classic chase icons named by the Founder.
- No formal trademark database search has been done; that is a legal-screen item.

## Character 1: Tove Rundle (playable)
**Design (as proposed):** an adult in their mid-20s, lanky. Oversized colour-block windbreaker (teal, plum and mustard blocks), loose cargo trousers rolled at the ankle, flat canvas shoes, mid-length hair tied back with a pencil through it, and a canvas tote bag that flaps in the wind. Deadpan. Moves: long-reach lunge, lamp-post swing-up.

| Closest existing | Why it is close | Source | Change made |
|---|---|---|---|
| Jake (Subway Surfers) | Young urban runner | play.google.com/store/apps/details?id=com.kiloo.subwaysurf (escape from the Inspector or Guard) | No hoodie, no cap, no graffiti, no hoverboard. He is chased; we chase an object. |
| Jet Set Radio protagonist (Sega) | Punk with headphones, urban movement | en.wikipedia.org/wiki/Jet_Set_Radio (design began as "a punky character with headphones and rollerblades") | No headphones, goggles or skates. Headphones were removed from the first draft for this reason. |
| Faith (Mirror's Edge, EA) | Rooftop parkour runner | General knowledge (red accents, black tactical clothing) | No red, no tactical clothing, no wall-runs. Movement is street level up to awnings and rooftops. |
| Vector runner (Nekki) | Parkour silhouette escaping pursuers | play.google.com/store/apps/details?id=com.nekki.vector | Full-colour pixel character, not a silhouette. No flips or slides. |
| Sonic (Sega) | Speed and sneakers | General knowledge (blue hedgehog, red shoes) | Human, canvas flats, no blue or red. |
| Road Runner and Wile E. Coyote (Warner Bros.) | The chase icons named in the Founder brief | General knowledge | No animals, no traps, no predator and prey. The opponent is weather. |
| Street Chaser hero (iGold) | Chasing a thief through streets | apps.apple.com/us/app/-/id1190360439 | No thief and no combat or throwing. The target is an object. |

## Object: the ticket
A pink-and-cream admission ticket with a stub. It is never given a face. The only text printed on it is a fictional act and time.
- Close references: the paper planes in Chase the Wind (malina19.itch.io/chase-the-wind) and RibbonChase (rawg.io/games/ribbonchase). In both the player controls the paper. Ours is uncontrollable.
- **Resolved 2026-12-06:** the placeholder "The Low Tides" was replaced by "Quillfen" (see "Band rename" below). Live web search done 2026-12-07 (see "Web check" below): no act found, Quillfen is final.

Name check: searching for "Tove Rundle" with game or character terms found no fictional or game character (2026-12-05). The title "Gust Chase" was dropped because of the 1983 Gust Buster (en.wikipedia.org/wiki/Gust_Buster). "Flyaway Ticket" found only the 2014 arcade redemption game "Flying Tickets" (nextquest.dev/games/flying-tickets), which is a different name and genre.

## Band rename: "The Low Tides" → "Quillfen" (product-spec, 2026-12-06)
Required by uniqueness-precheck condition 1 (Lowtide is an active Melbourne band; Low Tide Trio and Low Tide String Band also exist). The ticket reads "QUILLFEN · 9 PM". No venue is named.

**Why "Quillfen":** an invented compound (quill + fen), not a common phrase, with no "Tide"/"Tides", as the precheck prefers.

**Rejected candidates**
| Name | Reason |
|---|---|
| The Night Tides / Riptide variants | Contain "Tide" (banned by condition 1). |
| The Dusk Lanterns, Paper Moon, Velvet Static | Common phrases; real bands or songs likely. |
| Marrowlark | Kept as the fallback. |

**Checks done (2026-12-06)**
- **Repo check.** `grep -ri "quillfen\|marrowlark"` over the repository found no other use.
- **Own knowledge.** product-spec knows of no band, artist, label or fictional act called Quillfen or Marrowlark.
- **Superseded by "Web check" below (closed 2026-12-07). Originally not done: the live web search.** The searches `"Quillfen" band` and `"Quillfen" music` were **not run**, because this product-spec session had no web-search tool. This is an open item: uniqueness-auditor or legal-screen must run them and record the result here **before any ticket art or store text is final**. Any active band, artist or label hit switches to the fallback, Marrowlark, which needs the same two searches. Only the ticket sprite text and strings change.

## Move redesign: lamp-post swing-up → post vault (product-spec, 2026-12-06)
Required by uniqueness-precheck condition 2 (one-arm swing around a lamp post in weather = *Singin' in the Rain*). New move: **post vault**, a two-hand vault from a bollard or crate stack up to the awning or roof lane. Lamp posts are scenery only. No rain, umbrella or dance pose anywhere, and the vault is never a hero pose on the icon, feature graphic or screenshots.

## Rules for asset-art
1. No cap, hoodie, headphones, skates, red accents or blue-with-red pairing on the hero.
2. The tote bag and the windbreaker hem must animate with the wind field. They are gameplay tells.
3. Pedestrians stay faceless 2-tone sprites. No recurring rival or mascot.

## Web check: "Quillfen" (asset-art, 2026-12-07). **Closed: name is clear, Quillfen stays.**
Run with the WebSearch tool before any ticket art was finalised.

| Query | Result |
|---|---|
| `"Quillfen" band` | No band, artist or label. Hits were only on "quill" (quillwork bands, Quill office supply, Wikipedia "Quill", "Quilt (band)"). |
| `"Quillfen" music` | No act named Quillfen. Hits were other names containing "quill": a Bandcamp user "tquillfeldt", DJ Lydon Quill (thedailyaztec.com; page fetched, "Quillfen" absent), a MuseScore user "quill" (page fetched, absent), an OpenGameArt user page and an itch.io post that could not be fetched (robots / client error) and that were not titled Quillfen, library tracks "Quill and Candle", "Quill of Acceptance", "Silent Quill". |
| `"Quillfen"` (exact, extended search) | Non-music uses only: "Quillfen Hollow Inc." (a New York corporation filing; business type not shown), a "Quillfen" cashmere-wool jacket sold by the retailer Hilltop Nord (page fetched: a product name, not music), a synthetic-data example in a GitHub gist ("Quillfen geo lift"), and a town-name generator list. |
| `Quillfen opengameart OR itch.io OR bandcamp OR spotify` | No Quillfen act, track or asset; only generic itch.io pages. |
| Fallback `"Marrowlark" band OR music` (for comparison only) | No exact hit, but many nearby "Marrow" acts (Marrow, Mud & Marrow, Muscle and Marrow, Mortar and Marrow). Quillfen is the clearer of the two. |

**Decision (asset-art, per the rule above: switch only on an active band, artist or label hit):** keep **Quillfen**. The jacket product name and the NY company are different classes and not music. A formal trademark search is still a legal-screen item.
**Where the name lives:** only `BAND_NAME` in `apps/flyaway-ticket/art/tools/make_art.py`. That constant generates the ticket text layer `assets/images/ticket_card_text.png`, `assets/ticket_text.json` and `lib/theme/ft_ticket_text.dart` (`kTicketBand`). The ticket sprites themselves carry no text. To switch to the fallback, change the constant, re-run the script, and run the same two searches for the new name first.
