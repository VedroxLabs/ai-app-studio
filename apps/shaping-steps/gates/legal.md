---
gate: legal
app: shaping-steps
verdict: BLOCK
reviewer: legal-screen
date: 2026-12-02
attempt: 2
---

# Legal gate: Shaping Steps (attempt 2, head 2d79930)

> **Automated pre-screen by an AI agent; not legal advice.** The legal-screen is not a lawyer.
> Items marked **[HUMAN]** can only be closed by the Founder or counsel they choose.

## Verdict
**BLOCK (for human review). Every agent-fixable defect is closed.** This BLOCK stays until a
human does the actions listed under **"Human actions required"** below. No further agent rework
can clear it. After the human actions are recorded, a delta re-screen (attempt 3) is expected
to PASS, unless the human searches find a conflict.

| Attempt-1 defect | Status at 2d79930 |
|---|---|
| D1 Trademark clearance | **Partly closed.** USPTO is now searched: clear. WIPO Global Brand Database and TMview still **cannot be searched by an agent** because both sites block automated clients (details below). **Open: H1 [HUMAN].** |
| D2 Material Icons CC BY 4.0 attribution | **Closed** (verified below). |
| D3 CCPA/CPRA sale/share | **Agent part closed.** The section is drafted and consistent with data safety. It is marked HUMAN REVIEW REQUIRED, so under standing policy it blocks until reviewed. **Open: H2 [HUMAN].** |

## 1. Name and trademark
Names checked: "Shaping Steps" and the new store title **"Shaping Steps: Knit Row Plans"**.
"Knit Calculator" was dropped (listing.md, "Title change").

### USPTO Trademark Search (tmsearch.uspto.gov): reached 2026-12-02, **clear**
I queried the site's own search backend (`/prod-stage-v1-0-0/tmsearch`, the JSON API behind the public
UI). To check that the API returns results at all, I queried "knitcompanion", which returned the live class-9 KNITCOMPANION mark, sn 85334407.

| Query (wordmark / pseudo-text unless noted) | Result |
|---|---|
| `"shaping steps"` | 0 |
| `"shaping step"`, `shaping AND step*` | 1: BODYSHAPING STEP (sn 74192177), class 28, **dead** (cancelled §8) |
| `shapingsteps OR shapingstep` | 0 |
| `shaping AND steps`, `shape AND steps`, `"shape steps"` | 0 |
| `"shaping steps"` in owner name and goods/services | 0. "Shaping Steps ABA" has no US filing. |
| `"knit row plans" / "knit row plan" / "row plans"`, `"knit row"`, `"row plan"` | 0 |
| `"knit calculator"` (old title) | 0 |
| `knit* AND step*`, `stitch* AND step*`, `steps AND (knit* OR crochet* OR yarn*)` | 0 live |
| `shaping` (first 500 hits, filtered to live marks in classes 9/28/41) | 66 marks, all "SHAPING + other word" phrases, e.g. SHAPING CHANGE (28/41/44), SHAPING THE FUTURE (9/41), DIGITAL SHAPING (9) and INPUT SHAPING (9). **None** is identical. None combines SHAPING with STEP(S) or covers knitting/craft software. Not confusingly similar in my view. |

### WIPO Global Brand Database (branddb.wipo.int): **not searchable by an agent**
The host is now reachable (HTTP 200), but every page, including `/en/quicksearch`, is served behind
an **ALTCHA bot-challenge** (`api.branddb.wipo.int/captcha`). Results only load after a browser
solves the challenge. WebFetch returns "[binary data]". I will not solve or bypass an anti-bot
challenge, so **H1** applies.

### EUIPO / TMview (www.tmdn.org/tmview): **not searchable by an agent**
The page shell loads (HTTP 200, JavaScript-only). The search API (`/tmview/api/search/results`) returned the
site firewall's **"Request Rejected"** page to a plain request, and `robots.txt` does not
answer, so WebFetch refuses the site. I made no further attempts, because going further would mean working around the site's
bot protection. **H1** applies.

### Google Play and web
Play search pages are robots-disallowed for the fetch tool. Web searches from attempt 1 (Play,
App Store and general web) found no app or brand named "Shaping Steps".

### "Shaping Steps ABA" (identical trade name)
This is an ABA therapy provider in Austin, TX (healthcare services, class 44 territory). USPTO
shows **no** application or registration for it or for any "Shaping Steps" mark. Under this
gate's rule (a live mark in class 9/28/41 that is identical or confusingly similar), it is **not a blocking
conflict**. The goods and services are unrelated, and there is no registration. **I am not a lawyer, though.** The human
should confirm this in the same review session as H1 (see H1 step 4). If the human prefers
caution, the fallback is a rename, which would be a two-way door owned by the Orchestrator.

## 2. Assets
- Nothing under `app/assets/` or the launcher `res/mipmap-*` has changed since attempt 1 (git diff
  e03d65f..HEAD is empty). The icon findings from attempt 1 still stand: original SVGs, PNGs reproduced from them. **OK**
- **D2 closed.** Evidence:
  - `packages/studio_core/lib/src/licenses/studio_licenses.dart`: `registerStudioLicenses()`
    adds a `LicenseRegistry` entry "Material Icons". It contains a credit line ("Material Icons font by Google
    ... CC BY 4.0", with the licence URL) followed by the full licence text.
  - The licence text in `material_icons_license_text.dart` is **identical** to the SDK's
    `MaterialIcons_LICENSE.txt`. I compared them myself, and `licenses_test.dart` checks it too.
  - `main.dart` calls `registerStudioLicenses()` before `runApp`. `StudioBootstrap.run()` also
    calls it, and it is idempotent. Because this is a runtime entry, its absence from the build-time `NOTICES.Z` is expected.
  - `Strings.creditsBody` now says "Icons: Material Icons by Google, licensed under CC BY 4.0
    (creativecommons.org/licenses/by/4.0)". It is shown in Settings → Credits.
  - Tests run 2026-12-02 (Flutter 3.50.1): `packages/studio_core/test/licenses_test.dart` 3/3
    pass. The app's `test/studio_policy_test.dart` passes, including "Material Icons CC BY 4.0
    licence is registered and credited".
  - ASSETS.md now has rows for the bundled MaterialIcons-Regular.otf (CC BY 4.0, credit yes),
    `store/feature-graphic.png` and all 6 screenshots (original renders, Roboto Apache-2.0,
    Material Icons CC BY 4.0). The re-rendered screenshots show only the app's own UI. **OK**
- [Note for counsel, non-blocking] Google's upstream icon repository is published under
  Apache-2.0. The credit given satisfies CC BY 4.0, which is the stricter of the two.

## 3. Dependencies
`pubspec.yaml`, `pubspec.lock` and studio_core's `pubspec.yaml` are unchanged since attempt 1.
All 68 hosted packages are BSD-3/Apache-2.0/MIT (pub.dev tags and LICENSE files). There is no
copyleft or unknown licence. The Open-source licences page is reachable from Settings. **OK** (carried over from attempt 1).

## 4. Privacy and terms
- Names AdMob and the Mobile Ads SDK, links partner-sites, includes the `{{SUPPORT_EMAIL}}` placeholder, covers UMP consent, and states the app is
  not directed to under-13s (now "intended for 16 and over"). **OK**
- Matches `store/data-safety.md`. The same SDK data types are listed in both, and both say there is no developer collection. Data safety
  now cross-references the consent wording and the US-state section. **OK**
- **New US-state section (D3).** I read it: it does not claim "we do not sell". It
  names the categories (identifiers, network activity, approximate geolocation, diagnostics)
  and the recipient (Google), and it describes opt-out via Privacy options and RDP. To me it is internally consistent.
  It depends on a Founder-side AdMob configuration (a US states regulations message), and it is
  explicitly marked HUMAN REVIEW REQUIRED. **Open: H2 [HUMAN].**
  Points for the reviewer: (a) whether a "Do Not Sell or Share" notice or link is needed
  in the store listing or app beyond the policy; (b) Global Privacy Control signal handling; (c) whether
  the 12-month category disclosure meets CCPA notice-at-collection requirements.
- Still needed before publish, but not legal defects: the public privacy-policy URL (the app still defaults to
  `example.com/privacy`), `{{Developer name}}` and `{{SUPPORT_EMAIL}}`.

## 5. Store copy
New title **"Shaping Steps: Knit Row Plans"** (29 chars). The short description is unchanged. The full description
adds "a knitting and crochet calculator" (descriptive). No third-party brand names, no
comparatives, no "#1/best/most", and no health, financial or legal claims. Competitor names appear only in
the internal research notes. **OK**

## 6. Open matters
There is no takedown, complaint, legal threat or regulator contact. **OK**

## Human actions required (these are what keep the verdict at BLOCK)
Owner: **Founder or counsel they choose.** The Orchestrator arranges this and records each
outcome as one line in `studio/decisions/log.md`. For H2, that line also serves as the first-release
sign-off record. Then the Orchestrator asks legal-screen for attempt 3, a delta check of these
items only.

**H1: Trademark searches an agent cannot run (about 15 minutes in a normal browser):**
1. WIPO Global Brand Database (branddb.wipo.int). Search the brand name `shaping steps`, then
   `shaping step`. Filter or scan for Nice classes 9, 28 and 41 and status Active/Pending.
2. TMview (tmdn.org/tmview). Search the trade mark name `shaping steps` across all offices, then
   `shaping step`. Same class and status filter.
3. Record any identical or near-identical live mark in classes 9/28/41 (name, office, number,
   classes, owner). Or record "none found", with the date and a screenshot of each results page saved
   under `apps/shaping-steps/research/`.
4. Confirm that the "Shaping Steps ABA" trade-name overlap (therapy services, no US filing) is
   acceptable, or order a rename.
- Outcome rule for attempt 3: "none found" plus ABA accepted means name **clear**. Any hit in classes 9/28/41
  means **BLOCK** and a rename (Orchestrator → market-analyst/growth-publisher).

**H2: First-release legal sign-off (required anyway before the studio's first public release):**
1. Read `templates/privacy-policy.md` and `checklists/legal-screen.md` once. This is the standing first-release
   requirement, and there is still no record of it in `studio/decisions/`.
2. Review the section "US state privacy rights (including California)" in
   `apps/shaping-steps/store/privacy-policy.md`, including points (a) to (c) in §4 above. Approve it as written or
   edit it.
3. Confirm that when AdMob is created (account item #2), a **US states regulations message**
   will be published in AdMob → Privacy & messaging. The policy's opt-out paragraph is only true
   if that message exists. If it won't be, the paragraph must be rewritten first.
- Outcome rule for attempt 3: a recorded approval, with or without edits, closes H2. Any edits
  get a quick consistency check against `store/data-safety.md`.

Neither H1 nor H2 is a §6.4 one-way door (no lawsuit, threat or spend), so `/escalate` is **not**
required. They are human-only review tasks under the legal standing policy.

## Re-screen
Attempt 3 only needs to check the H1 and H2 records, plus a quick delta check if the title, store copy, dependencies or assets
change in the meantime.
