# Spec: Roz Ek Sawal (`story-chair`)

Author: product-spec · Builder: flutter-builder · Date: 2026-12-06 · Tier: simple
Concept: `concept.md` (working name Story Chair) · Pre-check: `gates/uniqueness-precheck.md` (PASS, conditions **[U1–U6]**) ·
Compliance pre-build: `gates/compliance-prebuild.md` (PASS, conditions **[SC-0–SC-14]**) ·
Permissions exception: `studio/decisions/log.md` 2026-12-05, matrix row 13 (SC-0 met). All conditions are binding.
**Name [U1]:** "Roz Ek Sawal" / "रोज़ एक सवाल" ("one question every day"), chosen 2026-12-06 after legal found a live "Baithak" voice app (uniqueness-precheck Addendum 1). Formerly "Baithak Voice". The slug stays `story-chair`. "Story" may appear in descriptions, never in the title or launcher label. Store name search and a similarity re-run under the new name are still due (see handoff 02).

## Goal
For older adults (18+, not a kids' product [U5, SC-14]): hear one warm question a day in Hindi or English, answer it by talking, and send the recording to family through any messaging app, with three taps and no account.

## Screens
Senior-first everywhere: question text ≥ 32 sp, body ≥ 22 sp, buttons ≥ 64 dp tall with text labels (no icon-only controls), record button ≥ 160 dp. Layout survives 200% system font on 360 × 640 dp (scrolls, never clips). Text contrast WCAG AAA (≥ 7:1). No swipe-only or long-press actions, no auto-dismissing messages, no timers except the final-60 s clip countdown. Portrait only. Language follows the device (Hindi if `hi`), switchable in Settings.
| # | Screen | Purpose | Key elements | Ads |
|---|---|---|---|---|
| 1 | Language (first run) | Choose language | Two big buttons "हिन्दी" / "English" | none |
| 2 | Setup (first run, for the family helper) | Optional set-up | Storyteller first name (optional, card only); deck choice; "Add your own questions"; reminder time (off by default) **[SC-9]**; one big "Start" button. Everything skippable. | none |
| 3 | **Today (home) [U6]** | The daily question | Today's question, very large; "सुनें / Listen" (system TTS reads it); giant round marigold "बोलें / Speak" button; "Another question"; "My Stories" button | **none** |
| 4 | Mic explanation **[SC-2]** | Before the system prompt | Full screen, shown only on the first Speak tap: "Roz Ek Sawal uses the microphone only while you are recording an answer. Your recordings are saved on this phone. Nothing is sent anywhere unless you tap Send." Buttons "Continue" / "Not now"; Back = Not now | none |
| 5 | Recording **[SC-3]** | Answer | Large "● Recording / रिकॉर्डिंग हो रही है" banner (colour + text), elapsed time, big "Stop" button. Screen kept on. Countdown only in the last 60 s of the 15-min cap | none |
| 6 | Saved | Send | Haptic + large "Saved ✓"; Play; "भेजें / Send" (system share sheet: AAC + optional story card); "Record again"; "Done" | none |
| 7 | Mic declined **[SC-4]** | Stay usable | One calm explanation, "Open settings", "Back". Never re-prompts in a loop | none |
| 8 | My Stories (secondary) | Shelf | Answered questions by date: Play, Send, Delete (with confirm) **[SC-8]**; "Send all" (zip) **[SC-5]**; empty-state hint "Stories are kept only on this phone. Use Send all to keep a copy with your family." **[SC-7]** | banner after first session |
| 9 | Settings | Studio tiles | Language; read question aloud automatically; storyteller name; decks; own questions (add/edit/delete); reminder on/off + time; "Delete all my recordings" (confirm); backup note (SC-7 wording); privacy policy; privacy options (UMP); licences; credits | none |

## Core loop
Notification at the chosen time (optional) → Today → (Listen) → **Speak → Stop → Send** (three taps) → message arrives in the family group → story lands on the shelf. One question per local day from the chosen deck(s); family-typed questions come first in the queue. An unanswered question stays until answered or skipped with "Another question". Recordings: AAC (.m4a), mono, about 64 kbps, app-private storage only. Recording stops and saves itself on app background/inactive/hidden, audio-focus loss (calls) or screen-off, and tells the user on return **[SC-3]**. Every Send is a fresh tap that opens the system chooser; no default recipient, auto-send or direct messenger intent **[SC-6]**. Story card = PNG with question, date and optional first name; our own design.
**Out of scope [U2, U3]:** no speech-to-text, summaries, AI questions or voice cloning; no `SpeechRecognizer`; no book or PDF; no account, sign-in, server or network calls of our own; no other third-party SDK besides Google Mobile Ads + UMP **[SC-10]**.

## Content set
Type: daily question decks · Count: 365 English + 365 Hindi (min quota **300 per language** [U4]) · Source: **original**, written fresh for this app, not copied or paraphrased from Storyworth, Remento, StoryCorps or "questions to ask your grandparents" lists, and not reused in any other studio app · Stored at `assets/questions/en.json`, `assets/questions/hi.json` (id, deck, text). Decks: Childhood home, School days, Work life, Weddings and customs, Festivals, Food and kitchen, Music and radio days, Places and journeys, Lessons for the family. Rules: warm topics only, no illness, death or money prompts **[SC-14]**; no film, song, brand or celebrity names (IP); addressed to the adult storyteller, never written to children. Hindi is natural Hindi, not literal translation, and gets a fluent review before listing.

## Ads
| Format | Placement | Frequency cap |
|---|---|---|
| Banner | My Stories only, anchored adaptive, outside the list, via `ContentBanner`. ≥ 32 dp clear space from every Play/Send/Delete control; never adjacent to Send. **None in the first session.** | – |
| Interstitial | **None** (no interstitial, app-open or rewarded in v1) **[SC-10]** | – |
| Rewarded | None | – |
Never on Today, Mic explanation, Recording, Saved, Declined, Setup or Settings. Max ad content rating **G**. Start-up through `StudioBootstrap`; ads only via `AdsService`; Google test ad unit IDs only.

## Data
Collected by our code: **none** (pre-approved new local data type, `compliance-prebuild.md`). Stored locally: recordings, story cards and zip in app-private dirs/cache **[SC-5]**; story list, custom questions, name, decks, reminder time, question position in local prefs/DB. Recordings, cards and export cache excluded from cloud backup, allowed in device-to-device transfer **[SC-7]**. Permissions: AdMob/UMP set + `RECORD_AUDIO` + `POST_NOTIFICATIONS` + `RECEIVE_BOOT_COMPLETED` only; everything in SC-1's forbidden list absent (vet each plugin's merged manifest; `tools:node="remove"` needs compliance sign-off) **[SC-1]**. Notifications: permission asked only when a reminder time is set, after a short explanation; daily inexact; text "Today's question is waiting" only **[SC-9]**. Audience declared 16–17 + 18+, not Families **[SC-14]**.

## Visual direction (for asset-art) [U5]
Mood: warm, dignified sitting room; calm, unhurried. Palette: warm ivory #FFF8EC background, deep maroon #6B1E2E text/primary (≈ 12:1 on ivory), marigold #F2A900 record button with maroon label ≥ 24 sp bold. Icon: a grown-up armchair (wingback or cane chair) with a sound wave rising; no children, toys, books-as-bedtime or cartoon style. Screenshots show an older adult storyteller. Fonts: Noto Sans + Noto Sans Devanagari (OFL). Must differ from Ghar Register (cream/ink blue/tick green, Hisaab card) and Host Folio (linen/navy/gold, place cards): story card shares no template with them.

## Acceptance criteria
1. **Three taps [U6].** After first run, the app opens on Today; Speak → Stop → Send opens the system share sheet with the .m4a (and card if enabled). No menu on this path.
2. **Senior layout.** At 200% font on 360 × 640 dp no text clips on screens 1–9; every target ≥ 64 dp; text contrast ≥ 7:1 (checked from theme tokens); no swipe-only/long-press actions; Listen reads the question via system TTS in the chosen language.
3. **Mic explanation [SC-2].** Appears only on the first Speak tap, before the system dialog; never at launch; no timer; Back = Not now.
4. **Mic limits [SC-3].** Mic is open only between Start and Stop; backgrounding, a simulated call (focus loss) or screen-off stops and saves with a notice; 15-min cap auto-saves; no foreground service; recording state shown as colour + text.
5. **Declined [SC-4].** With the permission denied, questions, playback, re-share and Settings all work; one explanation with "Open settings"; no re-prompt loop.
6. **Storage and send [SC-5, SC-6].** Files only in app-private dirs; sharing via FileProvider URI; Send all builds a zip in cache, shares or saves via SAF, then deletes it; no code path sends without a user tap.
7. **Backup [SC-7].** `dataExtractionRules` and `fullBackupContent` exclude recordings, cards and export cache from cloud backup; SC-7 wording shown in Settings and the My Stories empty state.
8. **Deletion [SC-8].** Delete one story and Delete all recordings both confirm and remove files from disk (test).
9. **Notifications [SC-9].** Permission requested only from the reminder setting; inexact daily schedule survives reboot; text is exactly the generic line; off switch works.
10. **Ads [SC-10].** No ad in the first session; banner only on My Stories with ≥ 32 dp clearance; no interstitial/app-open/rewarded code path; rating G; test IDs only.
11. **Permissions and SDKs [SC-1].** Merged release manifest = AdMob/UMP set + the three allowed permissions; no other third-party SDK.
12. **Content [U4, SC-14].** ≥ 300 questions per language in assets (target 365); a scan finds no illness/death/money prompts and no film, song or brand names; one question per day, custom questions first.
13. **Copy and name [U1, U2, U5, SC-13].** Title and launcher label "Roz Ek Sawal" / "रोज़ एक सवाल"; no "Story" in the title; strings contain none of: dementia, Alzheimer, memory loss, memory care, cognitive, brain, therapy, AI, secure, encrypted, WhatsApp, bedtime, kids. Privacy line present: "Recordings stay on your phone until you choose to send them."
14. **Language.** Every string in Hindi and English (ARB); Devanagari renders correctly on screens, card and notification.
15. App passes `checklists/qa-release.md`; `flutter analyze` clean, `flutter test` passes.

## Acceptance (filled by product-spec after build)
Rework cycles so far: 0.
| Criterion | Result | Note |
|---|---|---|
