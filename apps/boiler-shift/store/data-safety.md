# Play Data safety answers: Boiler Shift (`boiler-shift`)

Author: growth-publisher · Date: 2026-12-06 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no text input, no network calls of our own, no
  analytics backend (studio_core's `DebugAnalyticsService` only prints in debug builds; no
  Firebase), no leaderboards. Stars and best score per shift, the Overtime best and the four
  settings (music, sound effects, CRT scanlines, vibration) are stored locally with
  `shared_preferences` 2.5.6 (`ProgressStore.keys`); studio_core keeps the session counter
  there. A shift in progress lives in memory only.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`) and Google UMP `user-messaging-platform`
  4.0.0 (both pinned by `google_mobile_ads` 9.2.0, which is in `pubspec.lock`; same pins as
  our other apps). Boiler Shift uses three ad formats from that SDK: banner (Title after the
  first session, Shift select, Results card; never on the Shift screen), interstitial
  (leaving the Results card after every 2nd completed shift, ≥ 180 s apart, never in the first
  session, never mid-shift: `lib/features/ads/ad_breaks.dart`) and **rewarded** (opt-in Spare
  gauge, once per attempt after a burst, and Shift preview). Each rewarded ad is preceded by
  an offer sheet (`lib/features/ads/rewarded_offer.dart`: "Watch a short ad to …", Watch ad /
  Not now); no ad is requested unless the player chooses Watch ad (QA attempt 1, AC 7). The
  rewarded format adds no data type of its own: the reward callback runs on the device and
  only changes the current shift in memory. Nothing about the reward is stored or sent by our
  code.
- **Audio:** `flame_audio` 2.12.2 → `audioplayers` 6.8.1 (`audioplayers_android` 5.3.0) plays
  21 bundled WAV files from the app's assets (ASSETS.md). It declares no Android permission
  and our code never gives it a URL, so it opens no network connection. Nothing is recorded
  (no microphone).
- **No permissions added by the App.** The release manifest has only the 9 permissions merged
  from the Google SDKs and AndroidX (list below). No camera, microphone, location, storage or
  notification permission. The 31 rooms are bundled JSON; nothing is downloaded.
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
| Financial info (including purchase history) | No in-app purchases. Spare gauge and Shift preview are not purchases and cannot be stored. |
| Photos and videos | No camera or media access. |
| Audio | No microphone. The App only plays its own bundled music and sounds. |
| Health and fitness, Messages, Files and docs, Calendar, Contacts | Not accessed. No notifications. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher` 6.3.3. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Stars, scores and settings stay on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Stars per shift | `shared_preferences` key `boiler_shift.stars` | Settings → Reset progress; clear storage; uninstall |
| Best score per shift | `boiler_shift.best` | Reset progress; clear storage; uninstall |
| Best Overtime score | `boiler_shift.overtime_best` | Reset progress; clear storage; uninstall |
| Settings: music, sound effects, CRT scanlines, vibration | `boiler_shift.music`, `.sfx`, `.scanlines`, `.haptics` | Clear storage; uninstall |
| Session count (no banner or interstitial in the first session) | `studio.session_count` (studio_base) | Clear storage; uninstall |
| Shift in progress (positions, gauges, Spare gauge use) | Memory only | Leaving the shift; closing the App |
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
  wording, the three ad formats and "no banner or interstitial in the first session" (an optional rewarded ad the player chooses may play then).
- Manifest permissions on the release build: app-ci run 47641237318 at 292535d, job
  "release-manifest" (success), as recorded in `gates/qa.md` attempt 3 ("the same 9
  permissions as attempt 2"):
  `com.google.android.gms.permission.AD_ID`, `android.permission.INTERNET`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.FOREGROUND_SERVICE`, `android.permission.ACCESS_ADSERVICES_AD_ID`,
  `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`,
  `com.vedroxlabs.boiler_shift.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none. None
  is a sensitive or runtime permission. QA flagged FOREGROUND_SERVICE (merged from a
  dependency) for the compliance-gate to confirm, as on Meterless. Re-confirm on the signed
  AAB.
