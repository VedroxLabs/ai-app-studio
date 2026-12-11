# Play Data safety answers: Host Folio (`host-folio`)

Author: growth-publisher · Date: 2026-12-11 · Status: **draft (pre-gates)**. The
compliance-gate verifies this file against the merged manifest of the signed release AAB and
the privacy policy (HF-12).

Basis (build at `3bf96e4`, handoff 03; re-checked at `8ea8068`, the QA fixes D1–D4, which
change only `MainActivity.kt` SAF threading and Dart error handling: no manifest, permission
or dependency change):
- **No ads, consent or network SDK.** `pubspec.lock` has no `google_mobile_ads`,
  `user_messaging_platform`, `in_app_purchase`, Firebase, `studio_core` or `google_fonts`
  (`test/no_ads_dependency_test.dart`, `test/policy_test.dart`). The app depends on
  `packages/studio_base` only.
- **No internet permission.** Release APK permissions (apkanalyzer, app-ci run 47732054613):
  only `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`, the app's own
  signature-level permission added by androidx.core. No `INTERNET`, `ACCESS_NETWORK_STATE`,
  `AD_ID` or `com.google.android.gms.ads` component. `INTERNET`, `ACCESS_NETWORK_STATE` and
  `AD_ID` carry `tools:node="remove"` in `android/app/src/main/AndroidManifest.xml`.
  **Compliance ruling on the androidx permission is still open** (handoff 03).
- **Our code sends nothing.** No analytics backend (`studio_base`'s `DebugAnalyticsService`
  prints in debug builds only), no crash reporting.
- **Local storage:** SQLite (`sqflite`) database `host_folio.db` in app-private storage;
  `shared_preferences` holds `studio_base`'s session count.
- **User-initiated transfers** (Play: not "collected" or "shared"): card PDFs/PNGs, the
  encrypted backup file and Guest codes go out only through the Android share sheet
  (`share_plus`) or a Storage Access Framework save the user starts. No storage permission.
- **Privacy-policy link** opens the external browser (`url_launcher` intent; no permission).

## Section 1: Overview questions

| Question | Answer |
|---|---|
| Does your app collect or share any of the required user data types? | **No** |
| Is all of the user data collected by your app encrypted in transit? | Not asked once the answer above is No |
| Do you provide a way for users to request that their data is deleted? | Not asked once the answer above is No. (In-app deletion exists anyway: delete guest, delete dinner, Delete all data; uninstall.) |
| Does your app allow users to create an account? | **No** |
| Independent security review | Not done (optional) |
| Committed to Play Families Policy | **No** (target audience 18+, HF-10) |

Privacy policy URL: `{{PRIVACY_URL}}` (required even with no collection; Founder item F-13).

## Section 2: Data types
None collected, none shared.

| Category | Why not collected or shared |
|---|---|
| Personal info (name, email, user IDs, address, phone, etc.) | Guests' names (third parties) and the host's initials are typed by the user and stored only on the device; no network permission, nothing transmitted. No accounts. |
| Health and fitness | No health fields (HF-3). "Avoids" is a free-text preference stored on the device only. |
| Financial info | No in-app purchases. The app price is paid through Google Play; we receive no purchase data in the app. |
| Location, Contacts, Calendar, Photos and videos, Audio, Messages | Not accessed. No permissions for them; guests are typed in, never imported. |
| Files and docs | Cards and backups are written only when the user chooses to share or save them (user-initiated, so not "collected"). |
| App activity, Web browsing, App info and performance | No analytics, no crash reporting, no web content in the app. |
| Device or other IDs | No ads SDK, no advertising ID (`AD_ID` removed), no other identifiers read. |

## Local-only data (never leaves the device through our code)

| Data | Where | Removed by |
|---|---|---|
| Guests: name/nickname, likes, avoids phrases, private notes | `host_folio.db` (app-private) | Delete guest; Delete all data; uninstall |
| Dinners: date, occasion, guest list, courses and dishes, seating, dismissed reminders, thank-you message | `host_folio.db` | Delete dinner; Delete all data; uninstall |
| Dish book: dish names and notes | `host_folio.db` | Delete all data; uninstall |
| Monogram (initials, crest style), theme, paper size | `host_folio.db` settings table | Delete all data; uninstall |
| Edition code text (number, type, guest index, signature; no personal data, HF-7) | `host_folio.db` settings table | Remove code; Delete all data; uninstall |
| Session count | `shared_preferences` (`studio.session_count`) | Clear storage; uninstall |
| Backup passphrase | Memory only, during the backup or restore | Never stored |

**Android backup:** `data_extraction_rules.xml` excludes every domain from `<cloud-backup>`
(API 31+) and allows device-to-device transfer; `backup_rules.xml` excludes every domain for
API 30 and lower (HF-5). Nothing goes to the user's Google cloud backup.

## Play Console items next to Data safety
- Ads declaration: **Contains ads = No.**
- Advertising ID declaration: **No** (the app does not use the advertising ID).
- App access: all functions are available without a login. The Founding Table seal and its two
  layouts need a code; give the reviewer a **Review code** in App access notes (HF-8). That
  needs the real signing key (F-19) first.

## Must stay consistent with
- `store/privacy-policy.md`: no collection, data listed above stays on the phone, cloud-backup
  exclusion, encrypted backup (AES-256-GCM, PBKDF2-HMAC-SHA256 600,000 iterations), edition
  codes without personal data, deletion routes, no ads section.
- The signed release AAB's merged manifest: re-confirm zero network permissions and the
  compliance ruling on `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (or its removal).
- If a later version adds any network use (for example the F-17 server for codes), this
  answer changes to Yes and both files must be rewritten before that release.
