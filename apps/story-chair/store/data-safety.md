# Play Data safety answers: Baithak Voice (`story-chair`)

Author: growth-publisher · Date: 2026-12-06 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the release AAB, the
privacy policies (`store/privacy-policy.md`, `store/privacy-policy.hi.md`) and the
pre-build ruling in `gates/compliance-prebuild.md` (SC-11).

Basis:
- **Our code** collects nothing: no accounts, no server, no network calls of our own, no
  analytics backend (studio_core's `DebugAnalyticsService` only prints in debug builds; no
  Firebase). QA attempt 1: "no network calls in app code".
- **Voice recordings** (AAC .m4a, via `record` 7.2.0 / `record_android` 2.3.0) are written to
  app-private storage (`filesDir/recordings`) and leave the phone **only** when the user taps
  Send (one story) or Send all (a zip built in cache and deleted after sharing). Both open the
  Android system share sheet through `share_plus` 13.3.1's FileProvider, with no default
  recipient, no auto-send and no direct messenger intent (SC-5, SC-6, AC6). The user picks the
  app and the recipient. Under the Data safety rules this is a user-initiated transfer to a
  recipient the user chooses, so recordings are **neither collected nor shared** (ruling in
  `gates/compliance-prebuild.md`, "Ruling on the new data category"). Audio is never passed to
  any SDK, analytics or endpoint; there is no transcription or speech recognition (SC-4 of the
  pre-build list, U2).
- **Picture card** (PNG: question, date, optional first name) is drawn on the device
  (`CanvasCardRenderer`), stored in `filesDir/cards` and shared only with a recording through
  the same Send tap. Same ruling.
- **Question text read aloud** (Listen, optional auto-read) is handed to the phone's system
  text-to-speech engine (`flutter_tts` 4.2.5). This is a system service the user's phone
  provides, used at the user's request; our code does not send the text anywhere.
- **SDKs that send data off the device:** Google Mobile Ads SDK `play-services-ads` 25.5.0 and
  Google UMP `user-messaging-platform` 4.0.0 (both pinned in `google_mobile_ads` 9.2.0's
  `android/build.gradle` in the pub cache; `google_mobile_ads` comes from `studio_core`).
  Baithak Voice uses one ad format: a **banner** at the end of the My Stories list, never in
  the first session (SC-10). No interstitial, app-open or rewarded ads. They are the only
  third-party SDKs that send data (SC-10). Because `RECORD_AUDIO` is granted to the whole app
  process, adding any other SDK needs a new compliance review.
- SDK data types follow Google's "Google Play data disclosure" page for the Mobile Ads SDK
  (developers.google.com/admob/android/privacy/play-data-disclosure), the same source as for
  `apps/yarn-runway/store/data-safety.md` and our other apps (SC-11). Google states that
  developers are solely responsible for their answers. **Re-read that page whenever the SDK
  version changes.**

## Permissions (release manifest, 12)
From the CI `release-manifest` job at c9373da (app-ci run 47639827017; unchanged from attempt
1's run 47615824809), recorded in `gates/qa.md` attempt 2:

| Permission | Declared by | Purpose |
|---|---|---|
| `android.permission.RECORD_AUDIO` | app manifest and `record_android` | Record the user's spoken answer, only between Speak and Stop, in the foreground. Asked on the first Speak tap after the in-app explanation (SC-2). Runtime permission |
| `android.permission.POST_NOTIFICATIONS` | app manifest | The optional daily reminder ("Today's question is waiting"). Off by default; asked only when the user turns the reminder on, after an explanation (SC-9). Runtime permission on Android 13+ |
| `android.permission.RECEIVE_BOOT_COMPLETED` | app manifest | Re-schedule the daily reminder after the phone restarts, from local settings only (SC-9). Not a runtime permission |
| `com.google.android.gms.permission.AD_ID` | Google Mobile Ads SDK | Advertising ID for ads |
| `android.permission.INTERNET` | Google Mobile Ads SDK | Ad requests (our code makes none) |
| `android.permission.ACCESS_NETWORK_STATE` | Google Mobile Ads SDK | Ad loading |
| `android.permission.WAKE_LOCK` | Google SDKs / AndroidX (merged) | SDK-internal; our code takes no wake lock (the screen stays on while recording through the window flag) |
| `android.permission.FOREGROUND_SERVICE` | Google SDKs / AndroidX (merged) | SDK-internal; the app has no service and never records in the background (SC-3). No `FOREGROUND_SERVICE_MICROPHONE` |
| `android.permission.ACCESS_ADSERVICES_AD_ID` | Google Mobile Ads SDK | Privacy Sandbox ad ID |
| `android.permission.ACCESS_ADSERVICES_ATTRIBUTION` | Google Mobile Ads SDK | Privacy Sandbox attribution |
| `android.permission.ACCESS_ADSERVICES_TOPICS` | Google Mobile Ads SDK | Privacy Sandbox topics |
| `com.vedroxlabs.baithak_voice.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` | AndroidX core (merged) | Internal, protects the app's own dynamic receivers |

The 9 SDK-merged permissions are the same AdMob set as hook-across and float-rule (QA). No
camera, location, contacts, storage/media, phone-state, Bluetooth or exact-alarm permission.
Re-confirm on the signed AAB.

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **Yes** (through the Google Mobile Ads SDK only) |
| Is all of the user data collected by your app encrypted in transit? | **Yes** (Google: TLS for Mobile Ads SDK traffic). This refers to the SDK's traffic only; recordings are not encrypted on the phone and the listing makes no "secure"/"encrypted" claim (SC-13) |
| Do you provide a way for users to request that their data is deleted? | **No.** We hold no user data. Recordings and cards are deleted on the phone (Delete, Delete all my recordings, uninstall). Ad data is held by Google; users can reset or delete the advertising ID and use Google's tools. The policies say this and offer the support email. (The compliance-gate may switch this to "Yes" with the support email once #7 exists; it must match the policy either way.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (not in Families; declared target audience 18+) |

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
  collection off inside the App once the banner is active (after the first session). In
  EEA/UK/CH no ad is requested until the UMP step has completed; in US states with a published
  US-states message, users can opt out of sale/sharing via Settings → Privacy options
  (restricted data processing), but basic ad serving data is still collected.
- Google lists the purposes for the SDK as a whole, so every purpose is declared for every
  type. Approximate location is declared although the App requests no location permission.
- "Shared" is answered **Yes** for all types, consistent with the privacy policy's US-state
  section, which does not claim that no sale/sharing takes place.
- The SDK initialises at start-up through `StudioBootstrap` (consent first), also in the first
  session; the declaration does not depend on whether a banner is shown.

## Not collected or shared

| Category | Why not |
|---|---|
| **Audio → Voice or sound recordings** | **Not collected, not shared.** Justification (SC-11): processed and stored on the device only; transfers happen only through a specific user-initiated share action (Send / Send all → system share sheet) to a recipient the user chooses. Never sent to us, to an SDK or to any endpoint; no transcription. Excluded from cloud backup. |
| Audio → Music files, Other audio files | Not accessed. The app reads only its own recordings in app-private storage; no media or storage permission. |
| Personal info → Name | **Not collected** (SC-11). The optional storyteller first name stays in local preferences and is printed only on the picture card, which leaves the phone only with a user's Send tap. |
| Personal info (email, user IDs, address, phone number, other) | No accounts and no other personal fields. Signed-in-account identifiers the SDK may read are covered by "Device or other IDs" (compliance-gate to confirm the mapping, as for the other apps). |
| App activity → Other user-generated content | **Not collected.** Family-typed custom questions and the picture cards stay on the phone; they leave it only through the user's Send tap (same ruling as recordings). |
| Photos and videos | No camera or media access. The picture card is drawn by the App and is not a photo from the user. |
| Precise location | No location permission. |
| Financial info | No purchases, no payments. |
| Health and fitness, Messages, Files and docs, Calendar, Contacts | Not accessed. The App does not read or send messages; it hands files to the share sheet, and the user's chosen app sends them. |
| Web browsing | No web content in the App; the policy link opens the external browser. |
| App activity → In-app search history, Installed apps, Other actions | Not collected. Question position, answered days and settings stay on the device. |

## Local-only data (never leaves the device through our code)

| Data | Where | Cloud backup? | Removed by |
|---|---|---|---|
| Voice recordings (.m4a) and the story index (`stories.json`) | `filesDir/recordings/` | **Excluded** (`data_extraction_rules.xml` `<cloud-backup>`, `backup_rules.xml`) | Delete (one story, confirmed); Settings → Delete all my recordings (confirmed); clear storage; uninstall |
| Picture cards (PNG) | `filesDir/cards/` | **Excluded** | Delete all my recordings; clear storage; uninstall |
| "Send all" zip | app cache, deleted after sharing (`share_plus` may keep its own cache copy until the next share; cache is not backed up) | **Excluded** | Automatic; clear cache; uninstall |
| Storyteller first name, language, chosen topics, own questions, auto-read, picture-card switch, reminder on/off and time, question queue | `shared_preferences` (`bv.*` keys) | May back up (SC-7 allows settings and deck state) | Settings; clear storage; uninstall |
| Session count (no banner in the first session) | `studio.session_count` (studio_core) | May back up | Clear storage; uninstall |
| UMP consent state | Stored on device by the UMP SDK | Per Android defaults | Settings → Privacy options (where shown); clear storage; uninstall |

**Android backup:** `android:allowBackup="true"` with `dataExtractionRules` (API 31+) and
`fullBackupContent` (API ≤ 30) that exclude `recordings/`, `cards/` and the cache from cloud
backup. A user-started device-to-device transfer may carry recordings and settings to a new
phone (SC-7). Settings and question state may go into the user's own Google backup; this is
user-controlled OS backup, not collection by us, and is disclosed in the privacy policy. The
app tells the user in Settings and on My Stories: "Stories are kept only on this phone. Use
Send all to keep a copy with your family."

## Must stay consistent with
- `store/privacy-policy.md` and `store/privacy-policy.hi.md`: the same five SDK data groups, no
  developer collection, the microphone-and-recordings section (SC-12), system TTS, local
  storage, backup exclusion and device transfer, deletion routes, US-state sale/share wording,
  the one banner placement and "no ads in the first session".
- The 12-permission release manifest above, re-confirmed on the signed AAB.
- `store/listing.md`: the exact SC-13 privacy sentence and no "secure"/"encrypted" wording.
