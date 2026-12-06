---
gate: compliance-prebuild
app: host-folio
verdict: PASS
reviewer: compliance-gate
date: 2026-12-05
attempt: 1
---

# Compliance pre-build review: Host Folio (paid, no ads, no network, offline edition codes)

## Verdict
**PASS (pre-build, conditional)**: Host Folio may go to spec and build under binding conditions HF-1 to HF-12. It adds no new *collected* data category, because nothing leaves the device and there is no network permission.

It does introduce three things new for the studio:
- third-party personal data (guests' names and preferences) stored locally;
- an ads-free, network-free build;
- signed edition codes that unlock cosmetic features.

Each carries a policy risk that the conditions below contain. This is not a ship verdict. The full `gates/compliance.md` review on the release AAB is still required.

## Scope reviewed
- `apps/host-folio/concept.md` (2026-12-05) and `handoffs/01-market-analyst-to-uniqueness-auditor.md`. Item 3 there asks this gate to judge the fake-scarcity risk.
- `packages/studio_core/pubspec.yaml`: depends directly on `google_mobile_ads` ^9.2.0. `packages/studio_core/lib/src/bootstrap.dart`: `StudioServices.production` always builds `GoogleAdsService` and `UmpConsentService`.
- No `app/`, `spec.md` or `store/` exists yet.

## Policy checks (2026-12-05)
- Play Policy Center index: not fetchable (robots.txt unreachable). Help Center pages were checked instead.
- **Payments** (support.google.com/googleplay/android-developer/answer/9858738):
  - In-app purchases of digital features must use Google Play's billing system.
  - Apps "may not lead users to a payment method other than Google Play's billing system".
  - The page says nothing about codes redeemed from outside Play. Any doubt is therefore resolved by HF-6: codes are never sold.
- **User Data** (answer/10144311): all apps, including those that access no personal data, must post a privacy policy. Unauthorised publishing or disclosure of people's non-public contacts is not allowed.
- **Data safety** (answer/10787469): data processed only on device is not disclosed. Apps with no collection still complete the form and provide a policy link.

## Ruling on data
| Data | Whose | Where | Collected / shared |
|---|---|---|---|
| Guest names, "likes"/"avoids" notes, dinners attended, dishes served, seating history | Third parties, entered by the host | Local DB only | Not collected, not shared (no network) |
| Host initials/monogram, menus | User | Local | Not collected |
| Edition code (number, lineage number, signature) | Studio-issued | Local | Not collected |
| Encrypted backup file, card PDFs/images | User | Wherever the user saves or shares them (user-initiated) | Not collected or shared (user-initiated exemption) |

Third-party data is acceptable because the host enters it into a private notebook, it never leaves the device through our code, and the fields are minimised (HF-3). This is the same posture as a paper address book.

## Binding conditions
**HF-1. No ads SDK in the dependency tree (platform-core prerequisite).**
- `studio_core` currently pulls `google_mobile_ads` unconditionally. Merely not calling it is **not enough**: the plugin still merges `INTERNET`, `ACCESS_NETWORK_STATE`, `AD_ID` and Play-services components.
- platform-core must provide an ads-free path that leaves `google_mobile_ads` and UMP out of the resolved graph without forking `studio_core`. Examples: split ads/consent into a separate `studio_ads` package, or move the GMA dependency behind a separate package that ad-supported apps add.
- Evidence at the full gate:
  - `pubspec.lock` contains no `google_mobile_ads` or `user_messaging_platform`;
  - `flutter build appbundle` merged release manifest has **zero** `uses-permission` entries, or only ones compliance approves case by case;
  - no `com.google.android.gms.ads` components.

**HF-2. No network at all.**
- No `INTERNET`, `ACCESS_NETWORK_STATE` or `AD_ID` in the release manifest. Use `tools:node="remove"` if any transitive library adds them.
- No analytics backend and no crash reporting.
- Opening the privacy-policy link uses an external browser intent (`url_launcher`), which needs no permission.
- Play Console: Advertising ID = **No**, Contains ads = **No**.

**HF-3. Field minimisation for guest data.**
- Allowed fields: name (or nickname), free-text "Likes", free-text "Avoids", dinner/menu/seating links, the host's private notes.
- **Not allowed in v1:**
  - phone, email, address, birthday, photo, social handles;
  - contacts import, camera or photo picker;
  - any structured field for allergy, medical condition, diet-for-health, religion, caste, pregnancy or alcohol use.
- Helper text for "Avoids" must not suggest health or religion (for example "e.g. not fond of coriander, prefers tea after dinner"). Never "allergies".

**HF-4. "Served before" guard is a reminder, not a safety tool.**
- Copy says "From your notes: Priya had this on 12 Oct" / "Your note says: avoids mushrooms".
- No use anywhere of "allergy", "allergen", "safe", "dietary safety" or "medical". No allergen detection and no ingredient database.
- The listing must not present the guard as protecting guests' health.

**HF-5. Backup.**
- The database contains third parties' data, and the product promise is "data lives on your device". So the DB is **excluded from cloud backup** (`dataExtractionRules` `<cloud-backup>` exclude for API 31+, `fullBackupContent` exclude for ≤ 30). Device-to-device transfer may include it.
- The optional backup file:
  - encrypts with AES-256-GCM using a key derived from a user passphrase (Argon2id, or PBKDF2-HMAC-SHA256 with ≥ 600,000 iterations), via a permissive, maintained Dart package;
  - never stores the passphrase;
  - warns that a lost passphrase means the backup cannot be recovered;
  - is saved via SAF `ACTION_CREATE_DOCUMENT` or the share sheet, with no storage permission.
- No unencrypted full export in v1.
- Listing copy may say "encrypted backup file". It may not say "military-grade", "unhackable" or "bank-level".

**HF-6. Edition codes: Payments policy.**
- Codes are **never sold, auctioned or exchanged for money or anything of value**, inside or outside Play. They are never bundled with an off-Play purchase.
- No in-app text, link or listing copy mentions buying, requesting, applying for or "joining a waitlist" for a code.
- What a code unlocks stays **cosmetic only**: the seal plus the two exclusive card layouts. All functional features ship to every buyer.
- The Founder's "invite-only paid app" idea is compliant only in this form: the app is paid on Play and open to every buyer, and the invitation is a free cosmetic code. Charging for codes, or restricting purchase to invitees outside Play's own mechanisms, would be a **BLOCK** and needs a new review.

**HF-7. Code payload contains no personal data.**
- The signed payload holds only edition number, lineage/guest number, format version and signature. No names, emails or phone numbers.
- Verification is offline with the embedded Ed25519 **public** key only.
- The private signing key is generated and held by the Founder and never enters the repo, CI logs or the app.
- Issuing codes to real people is contact outside the repo and needs a Founder decision record (CLAUDE.md rule 7).

**HF-8. No fake scarcity or misleading claims (handoff item 3).**
- Allowed: "300 numbered Founding Table seals are issued by invitation" and "No. 047 of 300" on the seal. Both are true if the studio really signs only 300 Founding codes. Record the issuance log (numbers only) in `studio/decisions/` when codes are issued.
- Not allowed:
  - "only 300 people will ever have…" (offline codes can be copied, so the app cannot enforce it);
  - "X left", countdowns or "claimed" counters (no server);
  - "exclusive club" or "members";
  - implying that buying the app grants a code.
- The listing must state that the app is fully usable without a code (item E47: no hidden features).
- Give the Play reviewer one valid code in App access notes.

**HF-9. Pricing and metadata.** No price or promotion in the title or icon ("₹999", "premium deal", "#1", "best"). No competitor or brand names (Storyworth-style references, "Food52") in metadata.

**HF-10. Audience and content.**
- Declared target audience 18+.
- No alcohol features: no wine or cocktail pairing, no bar inventory, no alcohol imagery in default content or screenshots.
- Food & Drink category.

**HF-11. Privacy policy (from `templates/privacy-policy.md`).**
- Required even with zero collection. It states:
  - no data collected or shared;
  - guest information the user types is stored only on the device and is the user's responsibility to keep accurate and private;
  - the cloud-backup exclusion and encrypted backup file;
  - edition codes contain no personal data;
  - deletion: delete guest, delete all, uninstall.
- No AdMob section. The ad-supported template paragraphs must be removed, not left in.

**HF-12. Data safety.** "Does your app collect or share any required user data types?" = **No**. A privacy policy URL is provided. Permission list is empty, or each permission is justified.

## Defects
None at concept stage.

## Notes
- Founder items already known: F-16 (merchant profile for a paid app), the signing-key custody, code distribution (rule 7) and F-17 (offline codes for v1). None blocks spec or build.
- Legal-screen should look at the bundled fonts' licences and at encryption-export questions (not a Play item).
- `scripts/validate_repo.py` `GATE_FILES` does not include `compliance-prebuild`. platform-core must add it before commit.
