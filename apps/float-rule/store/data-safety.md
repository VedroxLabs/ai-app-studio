# Play Data safety answers: Float Rule (`float-rule`)

Author: growth-publisher · Date: 2026-12-02 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB and the
privacy policy.

Basis:
- **Our code** collects nothing: no accounts, no text input, no network calls of our own, no
  analytics backend (studio_core's debug analytics only prints in debug builds; no Firebase).
  Stars, hints, the work-in-progress chart, settings and the session counter are stored
  locally with `shared_preferences`.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0
  (via `google_mobile_ads` 9.2.0, from `studio_core`; `pubspec.lock` at b4e880e) and Google UMP
  `user-messaging-platform` 4.0.0. Float Rule uses three ad formats from that one SDK:
  banner (Pack screen), interstitial (Complete → Next) and **rewarded** (opt-in hint). The
  rewarded format adds no data type of its own: the reward callback runs on the device and
  only adds a hint to the local count. Nothing about the reward is sent by our code.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source used for
  `shaping-steps` and `yarn-runway` on 2026-12-02. Google states that developers are solely
  responsible for their answers. **Re-read that page whenever the SDK version changes.** The
  compliance-gate should confirm that UMP adds no data type beyond those below.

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
- "Required" is the conservative answer: outside consent regions users cannot switch this
  SDK collection off inside the App once ads are active (after level 3). In EEA/UK/CH no ad
  is requested until the UMP step has completed; in US states with a published US-states
  message, users can opt out of sale/sharing via Settings → Privacy options (restricted data
  processing), but basic ad serving data is still collected. Watching a rewarded ad is
  optional, but banners and interstitials are not, so the types stay "Required".
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type.
- Approximate location is declared although the App requests no location permission (IP-based
  estimate by the SDK).
- "Shared" is answered **Yes** for all types. This is consistent with the privacy policy's
  US-state section, which does not claim that no sale/sharing takes place.
- The SDK may initialise before level 3 (consent and ad bootstrap run at start-up), even
  though no ad is requested or shown before then. The declaration does not depend on it.

## Not collected or shared

| Category | Why not |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | No accounts and no text fields. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for shaping-steps and yarn-runway). |
| Precise location | No location permission. |
| Financial info (including purchase history) | No in-app purchases. Rewarded hints are not purchases. |
| Health and fitness, Messages, Photos and videos, Audio, Files and docs, Calendar, Contacts | Not accessed. The optional click sound uses the system click; nothing is recorded. |
| Web browsing | No web content in the App; the policy link opens the external browser via `url_launcher`. |
| App activity → In-app search history, Installed apps, Other user-generated content, Other actions | Not collected. Stars, hints and placed stitches are stored only on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Stars per level (best result) | `shared_preferences` key `float_rule.stars` | Clear storage; uninstall |
| Hints held (0–5) | `float_rule.hints` | Clear storage; uninstall |
| Work in progress on one chart: level id, placed stitches, hint-pinned stitches, mistakes, hints used | `float_rule.work` (cleared when that chart is finished) | Finishing the chart; clear storage; uninstall |
| Settings: sound, colour-blind palette | `float_rule.sound`, `float_rule.colour_blind` | Clear storage; uninstall |
| Session count (no interstitial in the first session) | `studio.session_count` | Clear storage; uninstall |
| UMP consent state | Stored on device by the UMP SDK | Settings → Privacy options (where shown); clear storage; uninstall |

**Android Auto Backup:** the manifest (`android/app/src/main/AndroidManifest.xml`) does not
set `android:allowBackup` or backup rules, so Auto Backup is on by default and the data above
can be included in the user's own Google backup and restored to a new device. This is
user-controlled OS backup, not collection by us; it is disclosed in the privacy policy
("Android backup"). If the compliance-gate prefers to exclude it, the fix is a manifest
change by `game-builder` (`android:allowBackup="false"` or `dataExtractionRules` /
`fullBackupContent`), after which the policy paragraph must be updated. This draft does not
change app code.

## Must stay consistent with
- `store/privacy-policy.md`: same four SDK data groups, no developer collection, local
  storage, Android backup, deletion routes, US-state sale/share wording, the three ad
  formats and the "nothing before level 3" rule.
- Manifest permissions on the release build: app-ci run 46820436214 at b4e880e, job
  "release-manifest (float-rule)" (143252580561, success), `apkanalyzer manifest permissions`
  on `app-release.apk` (51.9 MB):
  `com.google.android.gms.permission.AD_ID`,
  `com.vedroxlabs.float_rule.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`,
  `android.permission.INTERNET`, `android.permission.FOREGROUND_SERVICE`,
  `android.permission.ACCESS_NETWORK_STATE`, `android.permission.WAKE_LOCK`,
  `android.permission.ACCESS_ADSERVICES_AD_ID`, `android.permission.ACCESS_ADSERVICES_ATTRIBUTION`,
  `android.permission.ACCESS_ADSERVICES_TOPICS`.
  All are merged from the Google SDKs and AndroidX; the app's own manifest declares none.
  None is a sensitive or runtime permission. This matches the list in `gates/qa.md`.
  Source note: the `float-rule-release-manifest` artifact (id 15575756296) is listed by
  `gh api …/runs/46820436214/artifacts`, but its zip download redirects to a blob-storage
  host that the egress proxy here refuses. The list above was read from the job log
  (`gh api …/actions/jobs/143252580561/logs`), where the same step prints the artifact's
  `manifest-permissions.txt` verbatim. The compliance-gate may re-download the artifact from
  an environment with access (it expires 30 days after 2026-12-02). Re-confirm on the
  signed AAB.
