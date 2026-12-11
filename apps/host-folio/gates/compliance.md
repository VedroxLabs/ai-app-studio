---
gate: compliance
app: host-folio
verdict: PASS
reviewer: compliance-gate
date: 2026-12-11
attempt: 2
---

# Compliance gate: Host Folio

## Attempt 2 (delta): PASS
Scope: items 54 and 57 (Defect 1), plus a check that nothing else moved. Verdict is PASS for `ready-to-publish`; the RP-1 to RP-9 release preconditions below still apply and a Play upload needs a new attempt against the signed AAB.
- **Item 54 (icon, no misleading badge): now [x].** Viewed `store/icon-512.png`, `mipmap-xxxhdpi/ic_launcher.png` and `ic_launcher_foreground.png` (regenerated in 1903856). The icon is a plate with HF monogram, fork and knife, and a plain flat gold disc at the rim. There are no lobes, no star, no number and no text, so it cannot read as an award or ranking badge and does not show the code-only Founding seal. Defect 1 option (b) is met.
- **Item 57 (512x512 icon): now [x].** 512x512, original, mimics no system icon. All five legacy and foreground launcher densities were regenerated from the same source (git diff 4346888..HEAD); the foreground shows the same plain disc. ASSETS.md describes the plain disc, and the icon pHash is recorded (nearest 14, min 12, uniqueness).
- **Nothing else changed since attempt 1** (`git diff 4346888 HEAD`): no change to `AndroidManifest.xml`, `pubspec.yaml`, `pubspec.lock`, `data-safety.md` or `privacy-policy.md`. In `lib/` only `Strings.credits` changed (cc0579c: Material Icons CC BY 4.0 credit, "icon" no longer claimed as original text), plus tests. No ads, permission, network or data change. The permission set is still the single approved androidx signature entry, so the data safety and privacy policy answers stand.
- **Ruling kept:** `DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` remains approved (see Ruling below).
- Items 41 and 45 unchanged (uniqueness PASS; legal gate has its own file).

## Attempt 1 (BLOCK, superseded)

## Verdict
**BLOCK**: one defect, in the store icon. The app itself is clean. There is no network, no ads, nothing is collected, and Data safety, the privacy policy and the listing all agree with the code. The single release permission is approved (ruling below). The block is because the icon carries a gold scalloped rosette with a star in its corner. A reviewer or buyer can read that as an award or quality badge, and Play's icon rules forbid "badges ... that suggest ranking ... or otherwise mislead users". The rosette also shows the Founding seal, a cosmetic feature that only code holders get, on the icon of a paid app. Any doubt → BLOCK. The fix is cheap and art-only (Defect 1).

Scope: app code at `8ea8068` (QA attempt 2 PASS, `gates/qa.md`). HEAD changes only `test_store/` under `app/`, and that is not shipped. Store package at `801c77b`. Like our other apps, a PASS from this gate will cover `ready-to-publish` only. Any Play upload needs a new compliance attempt against the signed release AAB, with RP-1 to RP-9 evidenced.

## Ruling: `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (spec AC2)
**Approved. Keep it. Do not strip it.**
- androidx.core (1.9+) declares `<permission ... protectionLevel="signature">` under the app's own package and adds a matching `uses-permission` for it. `ContextCompat.registerReceiver(..., RECEIVER_NOT_EXPORTED)` uses it on API < 33, so that only apps signed with our key can reach receivers registered at runtime. It is a protection, not an access right.
- It grants access to no user data, device feature, network or other app. Users never see it and are never asked for it. It is not a Play-restricted or declaration-form permission, and it creates no Data safety item.
- HF-1/HF-2 required zero `uses-permission` entries "or only ones compliance approves case by case". This is that approval. Spec AC2's purpose is no network, no ads and no data-access permissions, and that purpose is met. Removing the permission with `tools:node="remove"` would weaken the not-exported protection on API 24–32 and could break the plugins' own broadcasts. Do not remove it.
- The same entry appears in every studio app's merged manifest and has been accepted each time (boiler-shift, meterless, mix-ledger, hook-across, float-rule, shaping-steps, yarn-runway, round-repeat). The difference here is that it is the *only* entry.
- product-spec should change AC2 on its next touch to read: "no `uses-permission` other than the app-private, signature-level `<pkg>.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION` (compliance 2026-12-11)". This is not a defect.

## Evidence
- `git pull --no-rebase`: already up to date. `git diff 8ea8068 HEAD -- apps/host-folio/app`: only `test_store/store_screenshots_test.dart` (+4 lines), which is not shipped.
- CI run 47765655275 (head `8ea8068`), job `release-manifest (host-folio)` 146450218096. I read its log:
  - `apkanalyzer manifest permissions` on the release APK gives exactly one line: `com.vedroxlabs.host_folio.DYNAMIC_RECEIVER_NOT_EXPORTED_PERMISSION`;
  - components: 2 `<provider>` and 2 `<receiver>`, no `<service>` and no `foregroundServiceType`.
  - I could not download the artifact (blob host refused by the proxy), so I could not see the exported flags or the component names. The usual set is androidx startup/profileinstaller and share_plus's FileProvider/receiver. Re-check on the AAB (RP-4).
- `release-guard` 146450218140 fails as designed: `PRIVACY_POLICY_URL` unset, debug signing.
- `AndroidManifest.xml` (main) has `tools:node="remove"` on INTERNET, ACCESS_NETWORK_STATE and AD_ID; `allowBackup` uses `data_extraction_rules.xml` (cloud-backup excludes root/file/database/sharedpref/external; device-transfer includes them) and `backup_rules.xml` (all excluded). `<queries>` contains only Flutter's PROCESS_TEXT.
- `pubspec.yaml` dependencies are crypto, cryptography, flutter_svg, material_ui, path, pdf, share_plus, sqflite and studio_base. `packages/studio_base` depends on material_ui, shared_preferences and url_launcher.
  - `pubspec.lock` has no google_mobile_ads, user_messaging_platform, firebase*, in_app_purchase, studio_core or google_fonts.
  - The pure-Dart `http` package is in the lock as a transitive dependency. `lib/` never imports it, and without INTERNET it could not connect anyway.
- `grep` of `lib/` for `package:http`, HttpClient, Socket, WebView, `launchUrl` and `http(s)://`: the only hit is the `AppConfig.privacyPolicyUrl` default `https://example.com/privacy`, which is release-guarded (RP-1).
- `grep -i` of `lib/` for allerg|medical|dietary safety|safe|lorem|TODO|waitlist|club|members|claimed|buy|purchase|wine|cocktail|beer|alcohol: no copy hits (only geometry identifiers like `left` and `best`).
- `MainActivity.kt`: the SAF `ACTION_CREATE_DOCUMENT`/`ACTION_OPEN_DOCUMENT` calls are user-initiated, need no storage permission, and do no dynamic loading.
- `studio_base` `DebugAnalyticsService` prints only under `kDebugMode`, with no sink.
- Graphics:
  - icon 512×512; feature graphic 1024×500; 8 screenshots, each 1080×1920.
  - I viewed the icon, the feature graphic, `01-menu-notes.png` and `06-guest.png`: real UI, fictional sample guests, no alcohol, no price.
- Policy pages checked 2026-12-11 (the Play Policy Center index was not fetchable: robots.txt unreachable; the Help Center pages were used instead):
  - Target API (answer/11926878): new apps and updates must target API 36 from 2026-08-31.
  - Payments (answer/9858738): charging for downloads must use Play billing; the app may not lead users to another payment method. The page says nothing about free codes.
  - User Data (answer/10144311): a privacy policy is required even with no personal data. It must be linked in Play Console **and inside the app**.
  - Data safety (answer/10787469): "collect" means transmitting off the device. Processing only on the device is not disclosed. User-initiated transfers the user expects are exempt from "sharing".
  - Store graphics (answer/9866151): an icon must "not include badges or text that suggest ranking, price, Google Play categories, or otherwise mislead users".

## Checklist results (`checklists/pre-submission-policy.md`, checked against policy 2026-12-11)

### A. Technical / platform
1. [x] targetSdk = `flutter.targetSdkVersion`: 36 on the studio's Flutter 3.50.x (CI 3.50.1), which meets the API 36 requirement *(checked 2026-12-11)*. Re-confirm on the signed AAB (RP-4).
2. [x] minSdk = `flutter.minSdkVersion` (starter value). CI emulator smoke passes on API 24 and API 34.
3. n/a: no AAB until the upload key exists. `build.gradle.kts` also refuses a release bundle without the real edition public key (F-19). See RP-4.
4. [x] `com.vedroxlabs.host_folio` is new and not reused.
5. [x] `1.0.0+1`.
6. [x] There is no `android:debuggable`. Release is built by Flutter's release mode. The debug banner is off (QA).
7. [x] QA attempt 2 PASS: no crash in emulator smoke on API 24 or API 34; the D1–D3 crash paths are fixed. Device checks are still owed before `live` (QA list).
8. [x] Flutter's default ABIs (arm64-v8a included).
9. [x] No dynamic code loading. Edition codes are data verified with Ed25519, not code.
10. [x] Fully offline by design, with no network at all.

### B. Permissions & sensitive APIs
11. [x] Stricter than the item asks: no INTERNET, ACCESS_NETWORK_STATE or AD_ID. The only entry is the androidx signature permission, approved above.
12. [x] None of the listed permissions. Files go through SAF, the share sheet and the external browser, so no storage, contacts or camera permission is needed.
13. [x] No `<service>` and no foreground service type (CI components list).
14. n/a: no ads SDK and no advertising ID. AD_ID is explicitly removed, and Play Console's Advertising ID declaration will be **No**.
15. [x] No background work, location or alarms.
16. [x] No device identifiers are read.
17. [x] No accessibility services.
18. n/a: no notifications, no POST_NOTIFICATIONS.

### C. Ads policy
19–30. n/a: paid app with no ads SDK, no consent SDK and no IAP (`no_ads_dependency_test`, `policy_test`, lockfile). Settings correctly has no privacy-options/UMP tile. Listing and Play Console: Contains ads = No.

### D. Privacy, Data safety, children
31. [x] `store/data-safety.md` answers "collects or shares: No". That is correct per the Data safety definition: nothing is transmitted, and cards, backups and Guest codes leave only through user-initiated share or SAF saves. It lists the local data accurately, including the `shared_preferences` session count, and covers the ads/AD_ID declarations (No). The ads-SDK disclosure in this item does not apply because there is no ads SDK.
32. [x] `store/privacy-policy.md` follows HF-11:
    - no collection; third-party guest data stays on the device and is the user's responsibility;
    - cloud-backup exclusion; AES-256-GCM with PBKDF2-HMAC-SHA256 at 600k iterations, which matches the code;
    - edition codes carry no personal data;
    - deletion by guest, by dinner, all data, and uninstall;
    - no AdMob or consent section.
    - Not adding a US-state "sale/sharing" section is correct: nothing is transmitted, so nothing is sold or shared.
    - URL, developer name and email are Founder placeholders (RP-1, RP-2).
33. [x] Settings has a Privacy tile that opens the external browser. The URL is a release-guarded placeholder (RP-1); Play requires it in-app as well.
34. [x] Our code collects nothing: no accounts, no email, no network.
35. [x] Local data does include third parties' names and free-text preferences. The pre-build ruling accepted this under HF-3 (minimised fields, no health/religion/contact fields; Avoids helper text exactly "e.g. not fond of coriander, prefers tea after dinner", seen in screenshot 06) and HF-5 (excluded from cloud backup; backup only as an encrypted file). Still accepted.
36. [x] Target audience 18+ in the listing; not in Families; the policy says the app is not directed to children.
37. [x] Engraved stationery and a linen/navy palette for adult dinner hosts. No characters, mascots or cartoon art.
38. [x] IARC answers are drafted (all none; controlled substances none). Everyone / PEGI 3 is expected; the target audience is still 18+.
39. [x] Food & Drink, not a sensitive category. The guard is framed as "your own notes played back", "not a check of ingredients" (HF-4), so the Health policy is not engaged. No alcohol features (HF-10).
40. [x] No accounts.

### E. Content, spam & repetitive content
41. [x] `gates/uniqueness.md` is PASS (84/100, 2eb2ede; it landed while this review ran). Note that Defect 1 changes the icon, so uniqueness must re-record the icon hash.
42. [x] Spec quotas are met: 8 layouts (spec ≥ 8), 10 crest styles (spec ≥ 8), fictional sample table. All original, with OFL fonts bundled (legal gate to confirm).
43. [x] A native tool, not a webview or a thin template.
44. [x] No impersonation.
45. Deferred to the legal gate (not run yet; trademark search of "Host Folio" and "Founding Table" pending).
46. [x] No inappropriate content.
47. [x] The description maps to tested behaviour (listing copy notes; QA AC1–AC13). The app is stated to be complete without a code, codes are said to be cosmetic and never sold, and the 300/600 figures sit next to "issued by invitation" (HF-8). These are only true once codes are actually issued as described (RP-7).
48. [x] Not scheduled. The listing requires a week with ≤ 3 releases (RP-8).
49. [x] No placeholder text in `lib/`. Store placeholders are tracked Founder items (RP-1, RP-2).
50. [x] QA confirms back behaviour in tests. A device back check is owed before `live` (QA device list).

### F. Store listing metadata
51. [x] "Host Folio: Dinner Party Notes", 30/30 characters. No stuffing, emoji or caps.
52. [x] Short description 80/80; full description 2,928/4,000.
53. [x] No third-party names. Guest names are fictional sample data.
54. [!] Title is clean (no price, "premium" or "best"). **Icon:** the gold star rosette badge is a promotional/accolade signal. See Defect 1.
55. [x] No testimonials.
56. [x] Screenshots are real app renders with fictional data and no device frames.
57. [!] 512×512, original, mimics no system icon, but carries the badge described in Defect 1.
58. [x] 1024×500, with no seal, price or brand.
59. [x] Food & Drink. Tags are accurate. Email and privacy URL are Founder placeholders (RP-1, RP-2).
60. [x] Release notes are accurate. Rating and audience match D36–D38.

## Paid-app policy points
- The price is set in Play Console and paid through Play billing. No price appears in the title, icon, screenshots or copy (HF-9; grep and visual check).
- No IAP and no external payment link. No buy, request or waitlist wording for codes. Codes are free and cosmetic (seal + 2 layouts), every functional feature ships to all buyers, and the listing states "codes are never sold" (HF-6; Payments policy, 2026-12-11).
- Code payload: version, type, number, guest index and signature only (HF-7). The app holds the public key only. The release AAB build fails without a real key.
- App access notes must include a Review code (RP-6).

## Defects
1. **Icon shows an award-style badge (F54, F57)**:
   - What is wrong: `store/icon-512.png` and the launcher mipmaps (`assets/icon/icon.svg`, ASSETS.md "14-lobe rosette seal (linen ring + star)") put a gold scalloped rosette with a star over the plate rim at lower right. At launcher and search sizes this reads as a rating, award or "premium" badge. Play's icon rule forbids "badges ... that suggest ranking ... or otherwise mislead users". It also advertises the Founding seal on the icon, although most buyers never get it (HF-8 spirit).
   - Remediation, either option:
     - (a) remove the seal from the icon (plate + HF monogram + cutlery stays distinctive); or
     - (b) replace it with a plain round wax-seal shape: no lobes or scallops, no star, no number, no text. An engraved line motif such as a tiny fork or a ring is fine.
   - Regenerate `store/icon-512.png`, the adaptive icon layers and all `mipmap-*` launcher icons from the same source. Update ASSETS.md. The in-app seal SVGs are unaffected.
   - Then uniqueness-auditor re-runs the icon pHash/ΔE checks. compliance-gate does a delta re-check (attempt 2: items 54/57 only). No QA re-test is needed beyond confirming the launcher icon renders.
   - Owner: asset-art.

## Release preconditions (not defects; pipeline target is `ready-to-publish`)
- **RP-1** A public privacy-policy URL (F-13), the same in the listing, Play Console and the release `--dart-define=PRIVACY_POLICY_URL` (today it falls back to `https://example.com/privacy`). Remove the draft box from the hosted text.
- **RP-2** Developer name and support email (F-12) in the policy and the listing.
- **RP-3** Play payments/merchant profile (F-16) before the paid listing exists. The price is set in Console only.
- **RP-4** Signed release AAB with an upload key from CI secrets. On that AAB, re-confirm:
  - the permission list is only the approved androidx entry;
  - no `com.google.android.gms.ads` components;
  - providers/receivers are not exported (except the launcher activity);
  - targetSdk ≥ 36.
- **RP-5** Real Ed25519 public key (F-19) in the release build. The private key never enters the repo or CI logs.
- **RP-6** Play Console declarations match the store files:
  - Data safety "No";
  - Contains ads No; Advertising ID No;
  - target audience 18+, not Families;
  - IARC as drafted;
  - App access notes contain one Review code.
- **RP-7** Code issuance (F-20, Founder decision record, rule 7): ≤ 300 Founding codes, 2 Guest codes each, Review codes ≤ 5, and a numbers-only log in `studio/decisions/`. If codes will not be issued, remove the listing's Founding Table paragraph before upload.
- **RP-8** Release in a week with ≤ 3 releases, not the same day as a similar app of ours.
- **RP-9** QA's device checks (cold start, PDF timing, KDF time, TalkBack, back, SAF with real providers) are done before `live`.

## Notes
- Non-blocking, for growth-publisher on the next touch: the `listing.md` header still says "QA FAIL ... re-test pending". QA attempt 2 is now PASS. Update the status line and open item 1.
- Non-blocking, for product-spec: change the AC2 wording as in the ruling above.
- QA N1 (test-key fingerprint sync test) is a builder item. It does not affect compliance.
