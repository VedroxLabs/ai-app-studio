# Concept brief: Hook Across

- **Slug:** `hook-across`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Lifestyle  ·  **Author:** market-analyst  ·  **Date:** 2026-12-02

## One-line pitch
For crocheters holding a pattern written "across the pond", Hook Across converts pasted or shared pattern text between US and UK terms offline, detects which dialect the pattern uses before it changes anything, and highlights every swapped term so nothing gets converted twice or silently guessed.

## The gap
US and UK crochet use the same words for different stitches (UK "double crochet" = US "single crochet"; UK "treble" = US "double"). Every big crochet site publishes a conversion chart, which shows steady demand, but the tools that convert whole patterns are weak or not on Android.
- **Web converters are naive.** FiberTools' converter does a single pass over a fixed list and warns that it does not work out whether an unlabelled pattern is UK or US. Users must identify the dialect themselves. CrochetTranslator.com is a web form still "in testing mode". CrochetConvert (GitHub) is a Blazor web page.
- **Converters on Android sit inside subscription apps.** Hooked has a US/UK toggle inside a pattern app with a Pro subscription. Crochets (Boroto) bundles a converter with £6.99/month plans and an account. PepperTools' Pattern Translator (100+ installs) sends PDFs to a server, gives 5 free translations and then asks for a subscription.
- **Settings complaints.** A Crochet Studio reviewer (2.2★, 50K+) says "the settings won't allow you to change uk to us". PlanetJune's guidance for patterns that only use ambiguous terms like "dc" is to inspect the stitches or ask the designer. No tool does that detection step for the user.
- **Non-stitch terms are ignored.** Hook sizes (US letters vs mm vs old UK numbers), yarn weights (DK vs light worsted, aran vs worsted, 4-ply vs fingering), tension vs gauge, miss vs skip and yrh vs yo are left out of most converters.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Crochet Studio (com.mycraftlife.crochetstudio) | 50K+ | 2.2 | Designer app; no reliable US/UK switch ("settings won't allow you to change uk to us"); crashes |
| Hooked: Crochet & Knitting (Android + iOS) | new, unknown | n/a | Toggle buried in a pattern/stash app with Pro subscription and account flow |
| Pattern Translator: Knit & Sew (de.peppertools.translator) | 100+ | n/a | Server-side PDF translation, 5 free then subscription; not offline |
| Crochets (crochets.app, web/phone, Boroto Ltd) | unknown | n/a | Converter inside a £6.99/month account-based suite |
| FiberTools UK↔US converter (web) | web only | n/a | Single-pass list; no dialect detection; "results need checking" |

## Differentiator
Detect first, then convert, then show the evidence. Built offline, with no accounts.
1. **Dialect detector.** The app scans for terms that only one system uses (US: sc, hdc, skip, gauge, yo; UK: htr, tr, dtr, miss, tension, yrh) and shows a verdict with the evidence ("Looks UK: found htr ×6, miss ×3"). If only shared terms like "dc" or "ch" appear, it asks the user and never guesses.
2. **Single-pass tokenizer.** Each term is converted exactly once, so the "dc→sc→…" chain mistake cannot happen. Stitch counts, brackets, repeats (`*…*`, `[ ]x3`) and numbers stay untouched.
3. **Diff view.** Every changed term is tinted. Tap it to see the original. A summary line shows the result ("23 terms changed, 0 ambiguous").
4. **Beyond stitches.** Converts hook sizes (letter ↔ mm ↔ old UK number), yarn-weight names, tension ↔ gauge, miss ↔ skip, yrh ↔ yo and a small knitting set (cast off ↔ bind off, stocking ↔ stockinette).
5. **Input via Android share sheet.** Select text in a browser or PDF reader and choose "Share → Hook Across". Paste also works. No storage permission. Converted patterns are kept in a local list, so a user can reopen one while crocheting. There is no row tracker (that is shaping-steps' job).

It also includes an offline glossary of about 60 terms with both names side by side.

## Monetization fit
Session length: 2–5 min to convert, and up to 30 min when the converted pattern is reopened while working. Sessions/day: 1–2 during an active project. Natural ad breaks: interstitial after the second conversion in a session (capped), and a banner on the glossary and saved list (never over the pattern text). Rewarded hook: none needed.

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 4/5 | 4/5 | 5/5 | 3/5 | 3/5 | **19/25** (≥ 17 to proceed) |

- **Demand:** US/UK crochet terms is an evergreen query. LoveCrafts, Gathered, KnitPro, DMC, King Cole, Ribblr and PlanetJune all run conversion pages, and printable cheat sheets sell on Etsy.
- **Competition weakness:** no standalone, offline Android converter was found. The others are web forms or sit behind subscriptions.
- **Build cost:** a text pipeline plus a list on the Flutter starter. The term tables are original data compiled from public facts, which is not copyrightable.
- **Originality:** 3, not 4. Converting terms already exists. Our angle is detection, safety and the evidence shown to the user.

## Rejection-rule check
- [x] Not aimed at under-13s (adult crocheters working from published patterns; text utility, no characters)  - [x] No sensitive permissions (share-sheet text intake and paste; no storage, clipboard-history or network permission beyond ads)  - [x] No third-party IP (no pattern content shipped; glossary is our own wording)
- [x] No paid API/backend (fully offline, deterministic rules, no AI/LLM)    - [x] Not a restricted category (health, finance, gambling, news, VPN)

Notes for later gates:
- **Legal:** users paste patterns they own for personal use. The app does not publish or share them, and any export goes only through the user's own share action. Legal-screen should confirm the listing wording ("for patterns you own").
- **Data:** pattern text stays on the device. No new data category.
- **Palette (must differ from our apps; no cream+rust):** pale lilac #EEE8F4 background, deep plum #4A2545 primary, mint #6FC2A0 accent. Icon idea: a crochet hook drawn as a bridge arc between two small "sc" / "dc" tags. Use no flags and no frog imagery.
