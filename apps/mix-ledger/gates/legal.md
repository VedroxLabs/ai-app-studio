---
gate: legal
app: mix-ledger
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-05
attempt: 2
---

# Legal gate: Soup Count (`mix-ledger`, formerly "Mix Ledger") (attempt 2)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

Screened: commit 080a4c2 (rename applied). This is a delta screen against attempt 1
(commit c4c4eaa; attempt-1 report is in git at 9a12f79), with a **full** name screen for the new
name. Inputs: the diff c4c4eaa..080a4c2 under `apps/mix-ledger/`, `app/`, `ASSETS.md`,
`store/listing.md`, `store/privacy-policy.md`, `store/data-safety.md`.

## Verdict
**BLOCK (for human review). No agent-fixable defects were found.** The rename removes the
attempt-1 LEDGER concern. The remaining items are the same kind we hold for every app: the three
trademark databases cannot be searched by the agent, the name needs a written accept, and the
US-state privacy section of this file needs a one-line confirmation. This BLOCK stays until a
human records **H1-15, H1-16 and H2-6** (Founder list **F-24, F-25, F-23**). H1-13/H1-14
(F-21/F-22, "Mix Ledger") are **superseded** by the rename. After the outcomes are recorded,
attempt 3 is expected to PASS unless the searches find a conflict.

| Area | Result |
|---|---|
| 1. Name and trademark ("Soup Count" / "Soup Count: Film Bath Life") | **Open [HUMAN] H1-15, H1-16.** No "Soup Count" app or mark found. Agent view: low risk. |
| 2. Assets and content | OK (delta: SVG comments and the feature-graphic / screenshot text only) |
| 3. Dependencies and in-app notices | OK (`pubspec.lock` unchanged; ASSETS.md now lists the indirect packages) |
| 4. Privacy policy and data safety | OK, except the US-state section: **open [HUMAN] H2-6** (still identical to approved text) |
| 5. Store copy | OK |
| 6. Open matters | OK (none) |

## 1. Name and trademark: "Soup Count" / store title "Soup Count: Film Bath Life"
### USPTO, WIPO Global Brand Database, EUIPO/TMview: **not searched by the agent**
Tried once each on 2026-12-05 for `soup count`, no workaround attempted: tmsearch.uspto.gov
returned only a JavaScript shell with no results, branddb.wipo.int returned binary data, and
TMview refused the fetch tool earlier the same day (robots.txt unreachable). All three move to
**[HUMAN] H1-15**. Partial evidence from public mirrors of USPTO data (trademarks.justia.com,
markinton.com), found by web search on 2026-12-05:

| Mark | Status | Class / goods | Relevance |
|---|---|---|---|
| SOUP COUNT / SOUPCOUNT | no record found | n/a | none |
| SOUP (sn 98812920, an individual, NC) | **pending, suspended** (last entry 2026-01-14) | class 9/38: downloadable app for messaging, AI-moderated forums, image/video sharing | shares "Soup" in class 9; different goods (social/messaging). Human to open |
| SOUP (reg. 5656206, sn 87117054) | live | classes 35/37/41/43: nonprofit consulting, charitable services, cultural events, housing | class 41 overlap is events/entertainment, not software. Human to note |
| SOUP (sn 85500542, 74091678, 75101749) | details not retrievable (site errors) | unknown | human scan in H1-15 covers these |
| MAGIC SOUP GAMES (sn 97837705), MONSTER SOUP (sn 85374860), LETTER SOUP (sn 87004761) | not retrieved | likely games (class 9/28/41) | different names; "soup" appears as one word among others. Human to note |
| CUP-A-SOUP, SOUP TIME, SOUP EXPRESS, SOUP MASTER and similar | various | food and restaurants (classes 29/30/43) | outside 9/28/41 |

No live `... COUNT` mark combined with "soup" was found. "Count" is an ordinary descriptive
word (the app counts rolls).

### Web and Google Play
Searched 2026-12-05: `"Soup Count" app OR trademark OR game`, `"SOUP COUNT" OR "SOUPCOUNT"
trademark`, `SOUP trademark class 9 software app`, `"Soup Count" film developing OR darkroom OR
photography`, `"Soup" app Google Play photography OR darkroom OR film developing`.
- **No app, tool or brand named "Soup Count"** was found.
- Nearby store names are food or casual-game apps ("More Soup!", "Soup Scramble", "Soup
  Maker", "Give Me A Soup"). None is in Photography, and none is called "Soup Count".
- "Soup" is long-standing darkroom slang for developer, and "film soup" / "film souping" is
  also a known creative technique (soaking film in liquids before developing). Both are
  ordinary hobby vocabulary, not brands. The subtitle "Film Bath Life" is descriptive.
- Play search itself is robots-blocked for the fetch tool (same as the other apps).
- "Soup Count" is not a famous brand, celebrity, franchise or character. It is not a
  combination with a well-known mark (CAMPBELL'S and the like are not referenced).

### Agent assessment
Both words are ordinary and fit the app ("soup" is the darkroom word for developer, "count" is
what it does). I found no identical or confusingly similar live mark in classes 9/28/41: the
only class 9 SOUP filing covers a messaging app and is suspended, and the live SOUP
registration is for charity and housing services. **Risk: low.** Under "any doubt → don't
ship", the name stays **BLOCK until H1-15 and H1-16 are recorded**, as for every app.

## 2. Assets and content (delta)
- The diff touches only the comment line of the three icon SVGs ("Mix Ledger" → "Soup Count").
  The launcher PNGs and `store/icon-512.png` are unchanged, so the attempt-1 pixel match still
  holds. The icon has no lettering. `formats.json` is unchanged.
- The feature graphic and screenshots 01, 05 and 08 were regenerated. I viewed the feature
  graphic: only "Soup Count", the tagline and the app's own cards. No third-party brands.
- ASSETS.md: the stale staging note is replaced by a rename note, and every file under
  `app/assets/` still has a row. **OK**

## 3. Dependencies and notices (delta)
- `pubspec.lock` is **unchanged** since attempt 1. The 79 packages are still all
  BSD-3-Clause, Apache-2.0 or MIT. ASSETS.md now lists `studio_base`, `path_provider_android`,
  `path_provider_foundation` and `jni_flutter` (the attempt-1 suggestion). **OK**
- The Credits text takes its name from `AppConfig.appName`, so it now reads "Soup Count is made
  by ..." and still credits Material Icons (CC BY 4.0). I re-ran `test/ad_policy_test.dart` and
  `test/app_test.dart` at 080a4c2: **16 passed**. The new `Strings.formatEquivalent` ("1 roll")
  is cosmetic. **OK**

## 4. Privacy and terms (delta)
- The policy and `data-safety.md` changed only the app name and "ledger" → "record(s)" /
  "batch records". The data described is the same, and the two files still match. The internal
  file name `ledger.json` remains in data-safety.md, which is accurate. **OK**
- The US-state section is still **word-for-word identical** to the float-rule text the Founder
  approved on 2026-12-02 (diffed again at 080a4c2). **[HUMAN, H2-6 / F-23]** still applies.

## 5. Store copy (delta)
- The title is "Soup Count: Film Bath Life" (26/30). Brand mentions in the full description now
  say "Soup Count", and "The ledger works offline" became "Your records work offline". No
  user-facing text says "ledger" any more. The only remaining uses are internal identifiers
  (`LedgerStore`, `ledger.json`, the `mix_ledger` package), which users do not see.
- There are no third-party brands, no superlatives and no health, safety or financial claims.
  The "keeps records ... does not give chemistry, safety or disposal advice" line is
  unchanged. "Soup" cannot be read as a food claim: the subtitle and description are clearly
  about film baths, and the category is Photography. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human items (in `studio/decisions/2026-12-02-founder-checklist-first-release.md`)
- **H1-13 / H1-14 (F-21 / F-22): superseded** by the rename to Soup Count. No action needed.
- **H1-15 (F-24):** USPTO, WIPO and TMview searches for `soup count`, `soupcount` and
  `film bath life`, plus a scan of live `soup` marks in classes 9/28/41. Open SOUP sn 98812920
  (class 9 app, suspended), SOUP reg. 5656206 (class 41 events) and the SOUP filings the agent
  could not open (sn 85500542, 74091678, 75101749). Save screenshots to
  `apps/mix-ledger/research/`.
- **H1-16 (F-25):** accept "Soup Count" in writing (agent view: low risk), or order a rename.
  If renamed, the uniqueness and legal gates re-run on the new name.
- **H2-6 (F-23):** confirm the US-state section of this app's privacy policy (identical to the
  approved float-rule text).
Each outcome is recorded as a line in `studio/decisions/log.md`. These are not §6.4 one-way
doors, so no `/escalate` is needed.

## Re-screen
Attempt 3 will check the recorded outcomes of H1-15, H1-16 and H2-6. Everything else only needs
a delta check (store, assets, `pubspec.lock`, name), unless dependencies, assets or the name
change.
