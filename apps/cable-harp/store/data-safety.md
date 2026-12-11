# Play Data safety answers: Cable Harp (`cable-harp`)

Author: growth-publisher · Date: 2026-12-11 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis (build be6d186, handoff 03, QA attempt 1):
- **Our code** collects nothing: no accounts, no text input except naming a kept melody
  (stored on the device only), no network calls of our own, no analytics backend
  (studio_core's `DebugAnalyticsService` only prints in debug builds; no Firebase), no
  leaderboards. Stars, best score and best combo per span, the Long Span best score and
  distance, up to 20 kept melodies (note-event lists with a name), the last run's melody and
  the settings (music, sound effects, haptics, beat offset) are stored locally with
  `shared_preferences` 2.5.6 (`ProgressStore.keys`); studio_core keeps the session counter
  there. A span in progress lives in memory only.
- **Share WAV** (`lib/app/share.dart`): a ≤ 30 s 16-bit mono WAV mixed in Dart from the
  bundled note files, handed to `share_plus` 13.3.1, which writes it to the app cache and opens
  the Android share sheet. It runs only when the user taps Share WAV and goes only to the
  target the user picks: a user-initiated transfer, which Play does not count as collection
  or sharing. No storage permission (QA attempt 1, AC 7).
- **SDKs that send data off the device:** Google Mobile Ads SDK (via `google_mobile_ads`
  9.2.0, from `studio_core`, in `pubspec.lock`) and Google UMP, the same pins as Boiler Shift
  and our other ad-supported apps. Cable Harp uses three ad formats from that SDK: banner
  (Title after the first session, Bridge map, Melodies; never on the Play screen or the Melody
  card), interstitial (leaving the Melody card after every 2nd completed span, ≥ 180 s apart,
  never in the first session, never after the share sheet, never mid-span:
  `lib/features/ads/ad_breaks.dart`) and **rewarded** (opt-in Safety Line after the 3rd
  fall, once per attempt, and Mode preview on the Bridge map). Each rewarded ad is preceded by
  an offer sheet (`lib/features/ads/rewarded_offer.dart`: "Watch a short ad to …", Watch ad /
  Not now); no ad is requested unless the player chooses Watch ad (AC 9 tests; QA attempt 1:
  ad rules hold). The rewarded format adds no data type of its own: the reward runs on the
  device and only changes the current span in memory. Nothing about the reward is stored or
  sent by our code.
- **Audio:** `flame_audio` → `audioplayers` plays 175 bundled WAV files from the app's assets
  (ASSETS.md). It declares no Android permission and our code never gives it a URL, so it
  opens no network connection. Nothing is recorded (no microphone).
- **No permissions added by the App.** `android/app/src/main/AndroidManifest.xml` declares
  no `uses-permission` (QA attempt 1: no storage or microphone permission); everything in the
  release manifest is merged from the Google SDKs and AndroidX. The 30 spans and the Long Span
  rules are bundled JSON; nothing is downloaded.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used for
  our other apps. Google states that developers are solely responsible for their answers.
  **Re-read that page whenever the SDK version changes.** The compliance-gate should confirm
  that UMP adds no data type beyond those below.

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** (through the Google Mobile Ads SDK) |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google: TLS for Mobile Ads SDK traffic) |
| Do you provide a way for users to request that their data is deleted? | **No.** We hold no user data. Ad data is held by Google; users can reset or delete the advertising ID and use Google's tools. The privacy policy says this and offers the support email. (The compliance-gate may switch this to "Yes" with the support email once #7 exists; it must match the policy either way.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (not in Families; declared target audience 16+) |

## Section 2: Data types (Collected **and** Shared, recipient Google)

| Play category → data type | Collected | Shared | Processed ephemerally? | Required or optional | Purposes |
|---|---|---|---|---|---|
| **Location** → Approximate location (from IP address) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App activity** → App interactions (launches, taps, ad views) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |
| **App info and performance** → Crash logs | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **App info and performance** → Diagnostics (launch time, hang rate, energy use) | Yes | Yes | No | Required | Analytics; Fraud prevention, security and compliance; Advertising or marketing |
| **Device or other IDs** → Advertising ID, app set ID (and IDs related to signed-in accounts, where applicable) | Yes | Yes | No | Required | Advertising or marketing; Analytics; Fraud prevention, security and compliance |

Notes:
- "Required" is the conservative answer: outside consent regions users cannot switch this SDK
  collection off inside the App once banners and interstitials are active (after the first
  session). Watching a rewarded ad is optional, but banners and interstitials are not, so the
  types stay "Required". In EEA/UK/CH no ad is requested until the UMP step has completed; in
  US states with a published US-states message, users can opt out of sale/sharing via
  Settings → Privacy options (restricted data processing), but basic ad serving data is still
  collected.
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type.
- Approximate location is declared although the App requests no location permission (IP-based
  estimate by the SDK).
- "Shared" is answered **Yes** for all types, consistent with the privacy policy's US-state
  section, which does not claim that no sale/sharing takes place.
- The SDK initialises at start-up (consent and ad bootstrap), also in the first session, and a
  player may start an opt-in rewarded ad then. The declaration does not depend on it.

## Not collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts and no text fields. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| Precise location | No location permission. |
| Financial info (including purchase history) | No in-app purchases. Safety Line and Mode preview are not purchases and cannot be stored. |
| Photos and videos | No camera or media access. |
| Audio | No microphone. The App only plays its own bundled notes and loops. A shared melody WAV is built from those bundled notes and sent only when the user taps Share WAV and picks a target (user-initiated transfer, not collection). |
| Health and fitness, Messages, Files and docs, Calendar, Contacts | Not accessed. No notifications. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher` 6.3.3. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Stars, scores, combos, melodies and settings stay on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Stars per span | `shared_preferences` key `cable_harp.stars` | Settings → Reset progress; clear storage; uninstall |
| Best score per span | `cable_harp.best` | Reset progress; clear storage; uninstall |
| Best combo per span | `cable_harp.combo` | Reset progress; clear storage; uninstall |
| Long Span best score and distance | `cable_harp.long_best`, `cable_harp.long_metres` | Reset progress; clear storage; uninstall |
| Kept melodies (≤ 20; notes, mode, name) | `cable_harp.melodies` | Melodies → Delete; clear storage; uninstall (Reset progress keeps them) |
| Last run's melody (title whistle) | `cable_harp.last_melody` | Replaced by the next run; clear storage; uninstall |
| Settings: music, sound effects, haptics, beat offset | `cable_harp.music`, `.sfx`, `.haptics`, `.beat_offset_ms` | Clear storage; uninstall |
| Session count (no banner or interstitial in the first session) | `studio.session_count` (studio_base) | Clear storage; uninstall |
| Shared WAV file | App cache, written by `share_plus` when the user shares | OS cache clearing; clear storage; uninstall |
| Span in progress (positions, notes so far, Safety Line use) | Memory only | Leaving the span or the Melody card; closing the App |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest does not set `android:allowBackup` or backup rules, so
Auto Backup is on by default and the data above can be included in the user's own Google
backup and restored to a new device. This is user-controlled OS backup, not collection by us;
it is disclosed in the privacy policy ("Android backup").

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, local
  storage (including kept melodies), Share WAV as a user-initiated transfer, Android backup,
  deletion routes (Reset progress, Melodies → Delete), US-state sale/share wording, the three
  ad formats and "no banner or interstitial in the first session" (an optional rewarded ad the
  player chooses may play then).
- Manifest permissions on the release build: app-ci run 47765439382 at be6d186. **QA has not
  yet recorded the merged list** for this app; expected to match Boiler Shift's 9 SDK/AndroidX
  permissions (with this app's package name on `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`),
  since the SDK pins are the same. QA and the compliance-gate confirm it on the signed AAB,
  including FOREGROUND_SERVICE if present.
