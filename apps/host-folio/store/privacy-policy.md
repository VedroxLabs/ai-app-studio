# Privacy Policy for Host Folio

_Last updated: 2026-12-07_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL even for an app
>   that collects nothing. Hosting is Founder item F-13. The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (Founder item F-12).
> - Written from `templates/privacy-policy.md` with every advertising, consent and AdMob
>   paragraph **removed** (compliance HF-11): Host Folio has no ads SDK, no consent tool and no
>   network access. There is no US-state "sale/sharing" section because no personal
>   information is sold, shared or even transmitted; the compliance-gate (or the Founder)
>   confirms that no such section is needed.
> - The section "Edition codes" assumes codes are issued as described in the listing (F-19,
>   F-20). If the Founder decides not to issue codes, that section stays accurate (the App
>   still contains the code field) but the listing paragraph about the run of 300 is removed.
> - The compliance-gate checks this text against `store/data-safety.md` and the release
>   manifest.

This policy describes how Host Folio (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App is a paid, ad-free notebook for people who host dinners at
home. It keeps a record of your guests, your dinners and the dishes you served, reminds you of
your own notes while you plan a menu, helps you seat the table, and makes menu cards, place
cards and thank-you notes.

## Summary
- **We collect nothing.** We have no servers and no accounts. The App has no internet
  permission, so it cannot send anything off your phone by itself.
- Everything you enter stays on your phone, in the App's private storage. It is kept out of
  Android's cloud backup.
- Files leave your phone only when you choose to share or save them (cards, an encrypted
  backup, a Guest code).
- No ads, no analytics, no crash reporting, no tracking.

## What the App keeps on your phone
The App saves, in a database in its private storage on your device:
- **your guests:** the name or nickname you type, what they like, short phrases about what
  they avoid, and your private notes about them;
- **your dinners:** date, occasion, guest list, menu by course, seating (table shape, number
  of seats and who sits where), the notes you dismissed with "Keep anyway", and the message for
  thank-you notes;
- **your dish book:** dish names and your notes on them;
- **your monogram:** your initials and the crest style you chose;
- **an edition code**, if you enter one (see below);
- **your settings:** theme and default paper size, and a count of how many times the App has
  been opened (used only on the phone).

### Information about other people
Your guests' names and notes are information about other people, which you type in yourself.
It stays in your private notebook on your phone. We never receive it. Please keep it accurate,
keep it to what you need for hosting, and do not record anything a guest would not be
comfortable with. The App has no fields for contact details, birthdays, photos or health
information, and it does not read your contacts.

The "Avoids" phrases (for example "not fond of coriander") and the App's reminders are your own
notes played back to you. They are not a health or dietary safety check.

## What leaves your phone, and only when you choose
- **Cards.** When you export a menu, place cards or thank-you notes as a PDF or image, you
  choose to share the file (through Android's share sheet, to an app you pick) or to save it
  to a folder you pick. Cards show your monogram, the occasion, the date, the menu and, for
  place cards and thank-you notes, a guest's name.
- **Encrypted backup.** You can save a backup file to a place you choose. The file is
  encrypted with AES-256-GCM, using a key derived from your passphrase with
  PBKDF2-HMAC-SHA256 (600,000 iterations). The App never stores your passphrase, and we never
  see it. If you lose the passphrase, nobody can open the backup, including us. Restoring a
  backup replaces everything the App holds on the phone. There is no unencrypted export.
- **Guest codes.** If you hold a Founding Table code, you can pass on its two Guest codes
  through the share sheet.

Whatever app or place you send these files to handles them under its own terms.

## Edition codes
An edition code holds only a format version, a code type, an edition number, a guest number
and a digital signature. It contains no name, email, phone number or other personal
information. The App checks a code on the phone, with no connection to us. We keep a record of
which numbers were issued and when, with no names attached.

## Android backup
The App tells Android to leave all of its data out of cloud backup, so your guests and dinners
are not copied to your Google account backup. When you move to a new phone with a direct
phone-to-phone transfer, Android may copy the App's data across. To keep a copy of your own,
use the App's encrypted backup.

## What we collect
Nothing. The App has no account, no ads, no analytics and no crash reporting, and its release
version has no internet permission. We do not receive, sell or share any information about you
or your guests.

The "Privacy policy" link in Settings opens this page in your phone's web browser. The browser
handles that visit under its own policy; the App itself does not connect.

## Children
The App is meant for adults who host dinners and is not directed to children. We do not
knowingly collect information from anyone, including children under 13.

## Deleting your information
- **A guest:** Guests → the guest → Delete guest. They are removed from past and planned
  dinners, seating, reminders and cards.
- **A dinner:** open the dinner → Delete dinner.
- **Everything:** Settings → Delete all data (guests, dinners, dishes, monogram and code).
- **Uninstalling** the App removes all of its data from the phone.
- Backup files and exported cards you saved or shared are yours; delete them where you saved
  or sent them.

## Your rights
Because we hold no information about you or your guests, there is nothing for us to access,
correct or delete on our side. You control all of it on your phone with the steps above. You
can still contact us with any question.

## Changes to this policy
If a future version changes how the App handles information, we will update this page and the
date above before that version is released.

## Contact
{{SUPPORT_EMAIL}}
