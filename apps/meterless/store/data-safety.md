# Play Data safety answers: Meterless (`meterless`)

Author: growth-publisher · Date: 2026-12-06 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no text input, no network calls of our own, no
  analytics backend (studio_core's `DebugAnalyticsService` only prints in debug builds; no
  Firebase), no leaderboards. Stars, field notes, daily-roll results and settings are stored
  locally with `shared_preferences` 2.5.6; studio_core keeps the session counter there. A roll
  in progress lives in memory only and is lost if the player leaves it ("Frames shot so far
  will be lost").
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP `user-messaging-platform`
  4.0.0 (both pinned in `google_mobile_ads` 9.2.0's `android/build.gradle` in the pub cache;
  9.2.0 is in `pubspec.lock`). Meterless uses three ad formats from that SDK: banner (Home after
  the first session, Rolls, Field notes), interstitial (leaving the Contact sheet, ≥ 90 s
  apart, never during a roll, never in the first session) and **rewarded** (opt-in Spot meter,
  ≤ 2 per roll, and Re-shoot, ≤ 1 per roll, not on daily rolls). Since 9b6eb3e each rewarded ad is preceded by an offer
  sheet ("Watch a short ad to …", Watch ad / Not now); no ad is requested unless the player
  chooses Watch ad. The rewarded format adds no
  data type of its own: the reward callback runs on the device and only changes the current
  roll in memory. Nothing about the reward is sent by our code.
- **Audio:** `audioplayers` 6.8.1 (`audioplayers_android` 5.3.0) plays three bundled WAV files
  from the app's assets. It declares no Android permission and our code never gives it a URL,
  so it opens no network connection. Nothing is recorded (no microphone).
- **No permissions added by the App.** The release manifest has only the 9 permissions merged
  from the Google SDKs and AndroidX (list below). No camera, microphone, location, storage or
  notification permission. The daily roll is seeded by the local date; no network time.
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
| Financial info (including purchase history) | No in-app purchases. Rewarded hints are not purchases and cannot be stored. |
| Photos and videos | No camera access. Scenes are drawn by the App; it takes and reads no photos. |
| Audio | No microphone. The App only plays its own bundled sounds. |
| Health and fitness, Messages, Files and docs, Calendar, Contacts | Not accessed. No notifications. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Dial settings, grades and stars stay on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Best stars per campaign roll | `shared_preferences` key `meterless.stars` | Settings → Reset progress; clear storage; uninstall |
| Unlocked field notes (ids) | `meterless.notes` | Reset progress; clear storage; uninstall |
| Daily-roll results (date → stars, last 60 days) | `meterless.daily` | Reset progress; clear storage; uninstall |
| Settings: sound, haptics | `meterless.sound`, `meterless.haptics` | Clear storage; uninstall |
| Session count (no banner or interstitial in the first session) | `studio.session_count` (studio_core) | Clear storage; uninstall |
| Roll in progress (frames, dial settings, hint uses) | Memory only | Leaving the roll; closing the App |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not set
`android:allowBackup` or backup rules, so Auto Backup is on by default and the data above can
be included in the user's own Google backup and restored to a new device. This is
user-controlled OS backup, not collection by us; it is disclosed in the privacy policy
("Android backup"). If the compliance-gate prefers to exclude it, the fix is a manifest change
by `game-builder`, after which the policy paragraph must be updated. This draft does not change
app code.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, local
  storage, Android backup, deletion routes (including Reset progress), US-state sale/share
  wording, the three ad formats and "no banner or full-screen ad in the first session".
- Manifest permissions on the release build: app-ci run 47575395654 at 266f5f2, job
  "release-manifest" (success), as recorded in `gates/qa.md` attempt 2 ("unchanged from attempt
  1, all from the ads SDK"):
  `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.FOREGROUND_SERVICE`, `android.permission.ACCESS_ADSERVICES_AD_ID`,
  `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`,
  `com.vedroxlabs.meterless.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none. None
  is a sensitive or runtime permission. No CAMERA. Re-confirm on the signed AAB (the
  compliance-gate may re-read the artifact or job log of that run).
