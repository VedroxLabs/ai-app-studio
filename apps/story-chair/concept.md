# Concept brief: Roz Ek Sawal (slug story-chair; formerly "Baithak Voice" and "Story Chair")

- **Slug:** `story-chair`  ·  **Kind:** app  ·  **Tier:** simple
- **Category (Play):** Lifestyle  ·  **Author:** market-analyst  ·  **Date:** 2026-12-05
- **Portfolio line:** Senior citizens

## One-line pitch
For grandparents and older adults, Story Chair asks one warm question a day in Hindi or English ("What was the first film you saw in a cinema?"), lets them answer by pressing one giant button and talking, and sends the recording to family on WhatsApp or any messenger. It is free, offline, with no account and no subscription.

## The gap
"Record your parents' stories before it's too late" is a proven, evergreen need. It is sold as a pricey US gift that assumes email, typing and an account, and Android has almost nothing for the storyteller:
- **Storyworth** (web, no Android app): $69–$199, with Unlimited renewing at $99 a year. It sends a weekly question by email or text. Its own FAQ admits the emails land in spam in the first weeks, and the answers are typed or go through phone-call transcription.
- **Remento** (web/app, $99 bundle): Trustpilot complaints are about support that never replies, AI transcripts that are "not so good", and AI that "changed her words". The storyteller loses their own voice.
- **Storied: Family History** (Android, 50K+, 4.2): a companion to an online genealogy account. Reviewers report an unexpected $100 membership charge and refund trouble.
- **Talk to Koe** (Android, 50+) and **Corrido** (Android, 5+, testing build): private audio journals or family platforms, with AI subscriptions ($4.99/month for Koe) or personal-data collection (Corrido declares personal info and photos).
- The many iOS memoir apps from 2025–26 (Memoir, Chapters, LifeScribe AI, HereAfter AI) are AI-and-subscription products, English only. None is built for a 75-year-old's eyes and hands, and none speaks Hindi.

What is missing: a **free, senior-first, voice-first** app where the older person owns the recording, nothing is uploaded, and family receive it in the messenger they already use.

## Competitors (top 5, full list in research/competitors.csv)
| App | Installs band | Rating | Weakness we exploit |
|---|---|---|---|
| Storied: Family History (com.storied) | 50K+ | 4.2 | Genealogy account + membership; charge and refund complaints |
| Storyworth (web only) | n/a (web) | n/a | $69–$199, weekly email prompts that land in spam, typing-centric |
| Remento (web/iOS) | n/a | Trustpilot mixed | $99, AI transcripts alter words, unreachable support |
| Talk to Koe (com.koe.app) | 50+ | n/a | Personal AI journal, $4.99/month, not for elders or family sharing |
| Corrido (com.corrido.app) | 5+ | n/a | Testing build, collects personal info and photos |

## Differentiator
1. **One question, one button.** The home screen shows today's question in very large type (scales to 200% system font without breaking) and one huge round "Bolo / Speak" button. Tap to start, tap to stop, then "Bhejo / Send". Three taps in total. No menus on the main path.
2. **Senior-grade accessibility.** High-contrast theme (WCAG AAA text contrast), 64 dp minimum targets, no swipe-only or long-press gestures, no timers that rush the user. The question can be read aloud by the phone's own text-to-speech for low-vision users. Haptic and big-text confirmation that the recording was saved.
3. **Culturally grounded question decks** in Hindi and English (about 365 each, original wording): childhood home, school, first job, wedding customs, festivals, food, songs, the first radio or TV in the house, lessons for grandchildren. Topics are chosen to be warm, with no prompts about illness, death or money. Family can pick a deck or type their own questions while setting the phone up.
4. **The voice stays theirs.** Recordings are AAC files on the device. There is no transcription and no AI, so nothing rewrites their words. Sharing goes through the Android share sheet (WhatsApp, Telegram, email, Bluetooth). Each clip can carry a story card image (question, date, storyteller's first name) for the family group.
5. **A shelf of stories.** Answered questions sit on a simple "My Stories" shelf to replay or re-share. A "send all as a folder" export creates a zip for the family archive.
6. **No account, no cloud, no personal data collected.** The microphone is used only between the Start and Stop taps, with a large on-screen "recording" state; nothing leaves the phone unless the user taps Send.

## Monetization fit
Session length: 3–6 min (listen to the question, record 1–4 min, send). Sessions/day: about 1 (daily prompt, plus a gentle local notification at a time family sets, e.g. 7:30 PM). Natural ad breaks: a banner on the My Stories shelf only. No ads on the recording screen. No interstitials at all, because seniors mistake full-screen ads for errors. Rewarded hook: none in v1. This is an ad-light app, so revenue per user is low. Its portfolio value is reach and retention (daily habit, word of mouth inside families).

## Score
| Demand | Competition weakness | Build cost (5 = cheapest) | Ad fit | Originality | **Total** |
|---|---|---|---|---|---|
| 3/5 | 4/5 | 4/5 | 2/5 | 4/5 | **17/25** (≥ 17 to proceed) |

- **Demand 3:** Storyworth and Remento are established paid businesses with Trustpilot volumes in the hundreds, and 2025–26 brought a wave of iOS memoir apps. Proven demand, but mostly from the gift-buying adult child in the US. India/Hindi demand is inferred, not measured.
- **Competition weakness 4:** Android has no senior-first, free, offline option. Paid ones carry support and billing complaints.
- **Build cost 4:** a recorder (permissive-licence Flutter plugin), a local list, two question decks and a share sheet. Writing about 730 original prompts is the main content cost.
- **Ad fit 2:** a deliberately ad-light senior audience with only one session a day.
- **Originality 4:** a voice-only, no-AI, senior-first, bilingual daily-question loop with messenger-native sharing.

## Rejection-rule check
- [x] Not aimed at under-13s (storytellers are older adults; grandchildren are the listeners, not the users)  - [x] No sensitive permissions from the forbidden list (microphone only, foreground only, and only while recording; no contacts, SMS, call log, location or all-files access)  - [x] No third-party IP (original questions; no films, songs or brands named in prompts)
- [x] No paid API/backend (offline; uses on-device TTS only)    - [x] Not a restricted category (no health, memory or dementia claims; not marketed as therapy or reminiscence therapy)

Notes for later gates:
- **Compliance:** RECORD_AUDIO is a runtime permission. The spec must show the rationale screen before the system prompt and never record in the background. The recordings are user content stored locally and not collected (Data safety: none collected), but the compliance gate should confirm the wording. The listing must avoid "dementia", "memory loss" and "therapy".
- **Ads with seniors:** banners only, never adjacent to the Send button (accidental-click risk, which is also an AdMob policy issue).
- **Trend check:** AI memoir apps are a 2025–26 wave, but our core (asking elders questions and keeping their voice) is decades old and does not depend on AI.
- **Palette idea:** warm ivory #FFF8EC background, deep maroon #6B1E2E text/primary, marigold #F2A900 record button. Icon idea: a simple armchair with a sound wave rising from it.
