# Tools and accounts

Budget is **$0**. Everything below is free unless it is marked **PAID**. Nothing paid has been
bought.

## Free tools per agent

| Agent | Free tools it needs | Account needed? |
|---|---|---|
| Orchestrator | Claude Code, git, GitHub (private repo, Issues, Actions), this repo's skills | GitHub (have) |
| Market Analyst | Web search/fetch, public Google Play pages, Google Trends, public reviews | None |
| Product Spec | Templates in this repo | None |
| Flutter Builder | Flutter SDK (stable), Dart, Android SDK + command-line tools, pub.dev packages with permissive licences | None |
| Game Builder | Above + **Flame** engine (MIT), `flame_audio`, Tiled map editor (free) for level layouts | None |
| Platform/Core | `google_mobile_ads` plugin (includes Google UMP consent SDK), GitHub Actions, `scripts/` (Python stdlib) | GitHub (have) |
| Asset/Art | Inkscape, Krita, GIMP, Google Fonts (OFL), Kenney.nl (CC0), Freesound (CC0 filter), jsfxr for SFX, `flutter_launcher_icons` | None |
| QA | `flutter test`, `integration_test`, Android emulator on GitHub Actions (`reactivecircus/android-emulator-runner`) | None. Firebase Test Lab later (free Spark quota) |
| Compliance Gate | Google Play Policy Center, Play Console Help pages, `apkanalyzer` (Android SDK), checklist | None |
| Uniqueness Auditor | `scripts/similarity_check.py` (stdlib), optional `pillow` + `imagehash` (free) for icon hashing, Google Play search | None |
| Legal Screen | USPTO Trademark Search, WIPO Global Brand Database, EUIPO/TMview, pub.dev licence data, `flutter pub deps` | None |
| Growth/Publisher | Play search autocomplete, `integration_test` screenshots, fastlane `supply` (free, MIT) | **Play Console** to publish |

### GitHub Actions minutes

The repo is private. GitHub Free includes **2,000 Actions minutes/month** for private repos, and
Linux minutes count 1×. One `flutter build apk --debug` run takes about 5–8 minutes. CI is
path-filtered so only changed apps build. At 2–3 apps/week this stays well inside the free
tier. If it gets close, Platform/Core reports it (spend would be an escalation). Making the repo
public would make Actions free and unlimited, but it would expose unreleased concepts, so it is
not recommended.

## Accounts you (the Founder) will need to create later

The agents must not create these. Each one needs your identity, terms acceptance or payment.
They are listed in the order you'll need them.

| # | Account | Cost | Needed for | Notes |
|---|---|---|---|---|
| 1 | **Google Play Console** developer account | **PAID: $25 one-time** (flagged, not bought) | Any publishing, including closed testing | Identity verification required. New **personal** accounts must run a **closed test with ≥ 12 opted-in testers for 14 continuous days** before applying for production. An **organization** account needs a free D-U-N-S number and a legal entity, and skips that testing requirement. Max ~40 apps per account (handbook §4.2). Decide personal vs organization together with #6 |
| 2 | **AdMob** | Free | Real ad revenue | Needs a Google account. Payment profile and tax info are needed before payouts. Until then, apps ship with Google's public test ad IDs |
| 3 | **Firebase** project (Spark plan) | Free | Analytics, Crashlytics, Test Lab (free daily quota on virtual and physical devices) | Stay on Spark. Moving to Blaze (pay-as-you-go) is spend, so it would be an escalation |
| 4 | **Google Cloud service account** for the Play Developer API | Free | Automated uploads via fastlane from CI | Create it inside the Play Console project. The key goes only into GitHub Actions secrets |
| 5 | **Public hosting for privacy policies** | Free | Play requires a public privacy-policy URL per app | GitHub Pages is free only on *public* repos under GitHub Free. Use a separate public repo (e.g. `VedroxLabs/legal`) holding only policies, or Google Sites |
| 6 | **Legal entity** (LLC/Ltd) | **PAID** (varies by country) | Organization Play account, liability shield, handbook's multi-entity strategy | One-way door. Your decision. Not needed for a personal-account pilot |
| 7 | Support email | Free | Play listing contact + privacy policy contact | A dedicated mailbox, e.g. a new Gmail |
| 8 | Apple Developer Program | **PAID: $99/yr** | iOS | Out of scope (Android-first) |

### Recommended order for the pilot

1. Now: nothing. Agents can produce `ready-to-publish` packages with $0 and no accounts.
2. When the first 3 apps are ready to publish: create #7, #1 (the $25 decision), #5 and #2. Then
   recruit 12 closed-test testers (friends, family or a testing community) and start the 14-day
   clock. During that window, the pipeline keeps building the buffer of approved apps
   (handbook §4.2).
3. After the first app is in production: #3 and #4.
