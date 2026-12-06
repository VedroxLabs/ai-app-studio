# Privacy Policy for Ghar Register

_Last updated: 2026-12-06_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL. Hosting is a
>   Founder account item (docs/tools-and-accounts.md #5). The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - The policy is published in **Hindi and English** (`privacy-policy.hi.md`, compliance
>   GR-10). The English text governs if the two differ. The Hindi text needs a fluent review.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (account items #1 and #7).
> - **HUMAN REVIEW REQUIRED (Founder or counsel): the section "US state privacy rights
>   (including California)".** It was drafted by an AI agent and is not legal advice. It is
>   word for word the float-rule section approved on 2026-12-02 (checked with a diff). Its
>   opt-out description is accurate only if the AdMob account publishes a **US states
>   regulations message** in AdMob → Privacy & messaging, so that Google's consent tool shows
>   a "Privacy options" entry to US users. If that message is not set up, that paragraph
>   must be rewritten before release.
> - The compliance-gate checks this text against `store/data-safety.md` and the merged
>   release manifest.

This policy describes how Ghar Register (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App is a household register for doorstep services such as
milk, newspapers and household help. It fills in each usual day, lets you mark changes, and
at month end checks the amount a vendor asks for against your register. The App is free and
shows ads. It is not a payment app: it does not send, receive or hold money.

## Summary
- **No account, no login. We never receive your register.** We have no servers, and our own
  code sends nothing off your phone.
- Your register is saved on your phone. If Android backup is on, Android may copy it to your
  own Google account backup (see "Android backup").
- A Hisaab card or year PDF leaves your phone only when you tap Share and choose an app and a
  person in your phone's share menu.
- The ads in the App come from Google AdMob. Google's ad software collects device
  identifiers, approximate location, app interactions and diagnostics. You have choices about
  how Google uses this, described below.

## What the App keeps on your phone
The App saves, in a database in its private storage on your phone:
- **your vendors:** the label you give each one (this can be a service, such as "Doodh", or
  the name of the person you pay, such as your household help), the kind of service, the usual
  quantity and unit, the rate, free leave days per month, and a short note if you add one. The
  App does not ask for phone numbers, addresses, photos, ID numbers, bank or UPI details, or
  anyone's age;
- **your register:** the days a vendor came with a different quantity, didn't come, or was on
  leave, and the dates when a rate changed;
- **settled months:** the register total, the amount the vendor asked for, and whether you put
  the "Paid ✓" label on the card (a note for you only; the App does not handle payments);
- **your settings:** language, Hindi numerals, the daily reminder (on or off, and its time),
  and an optional household name that appears only on the Hisaab card;
- a count of how many times the App has been opened (used to keep ads out of your first
  session);
- the privacy choice you make in Google's consent form, stored by Google's consent tool.

We never receive any of this. Please do not put sensitive details about other people (for
example health, religion or ID numbers) in vendor notes.

**Deleting.** You can delete a vendor (with its register, rates and settled months), delete one
month for all vendors, or use **Settings → Delete everything**. Each asks you to confirm first.
Clearing the App's storage in Android settings, or uninstalling the App, also removes all of it
from the phone.

**Android backup.** The App does not opt out of Android's standard app-data backup. If backup
is turned on for your Google account, Android may copy the data listed above into your device
backup in your Google account and restore it when you set up a new phone. That backup is
managed by you and Google under your Google account settings. We cannot see or access it. You
can turn backup off in your phone's settings.

## Sharing a Hisaab card or the year PDF
When you tap **Share** on a Hisaab card, the App draws the card (month, vendor label, day
marks, register total, the amount the vendor asked, the difference, the optional household name
and the "Paid ✓" label if you chose it) as a picture in temporary storage and opens Android's
share menu. When you make the **year PDF**, the App makes one page per vendor for the year in
the same way. You choose the app (for example a messaging app) and the people to send it to.
Nothing is sent automatically, and the temporary file is deleted afterwards. Once you send it,
the app you chose handles it under its own privacy policy, and the people you sent it to keep
their copy.

## Daily reminder (notifications)
The reminder is **off** unless you turn it on in Settings. When you turn it on, the App first
explains the reminder, and then your phone asks whether notifications are allowed. Once a day,
at about the time you chose, the App shows "आज का रजिस्टर / Aaj ka register". The notification
never shows names, amounts or ads. To bring the reminder back after the phone restarts, the App
re-reads your reminder setting on the phone. You can turn it off in Settings at any time.

## What we collect
Nothing. The App has no sign-in and does not ask for your email address, contacts, SMS,
photos, files or location. It asks for only one permission, notifications, and only if you
turn on the reminder. It does not request location, camera, contacts, SMS, storage or phone
permissions.

## Advertising (Google AdMob)
The App shows ads served by Google through the Google Mobile Ads SDK. There are no ads in your
first session. After that:
- a banner may appear at the bottom of the **Aaj** and **Vendors** screens. There is no ad on
  the Hisaab check, the Hisaab card, the Away screen or Settings;
- in Settings you may choose to watch a rewarded video ad to make the **year PDF**. Before any
  such ad loads, the App shows what you get, with **Watch ad** and **Not now**; an ad plays only
  if you choose Watch ad. In your first session, or when your privacy choices do not allow ads,
  the PDF is made without an ad.

The App has no full-screen ads between screens and no in-app purchases. Ads are requested with
a maximum content rating suitable for general audiences.

To serve and measure ads and to prevent fraud, Google's SDK collects the following from your
device and sends it to Google, as Google describes in its own disclosure for the SDK:
- **Device or other identifiers:** the Android advertising ID and app set ID, and, where
  applicable, other identifiers related to accounts signed in on the device;
- **Approximate location:** estimated from your IP address (the App itself does not access
  your location);
- **App interactions:** such as app launches, taps and ad views;
- **Diagnostics:** such as crash logs, launch time, hang rate and energy use.

Google encrypts this data in transit. The ad software never receives your register, your
vendors, amounts or names. How Google uses this data is explained at
https://policies.google.com/technologies/partner-sites and in Google's Privacy Policy at
https://policies.google.com/privacy. You can reset or delete your advertising ID in your
phone's settings (for example Settings → Privacy → Ads, or Settings → Google → Ads, depending
on your phone).

## Consent in the EEA, UK and Switzerland
In these regions, the App shows Google's consent form (Google User Messaging Platform) before
any ad is requested. Ads load only after that step is complete. Your choices decide whether
Google may store information on your device and use your data for personalised ads. If you
decline personalisation, Google may still show ads that are not personalised or "limited
ads", in line with your choices. You can change your decision at any time in **Settings →
Privacy options**.

## US state privacy rights (including California)
_[HUMAN REVIEW REQUIRED: see the box at the top.]_

Several US state laws, including the California Consumer Privacy Act as amended by the
California Privacy Rights Act (CCPA/CPRA), give residents rights over personal information
and define "selling", "sharing" and "targeted advertising" broadly.

- **We do not claim that no "sale" or "sharing" happens.** We do not collect your
  information ourselves and we do not sell it for money. However, the App lets Google's ad
  SDK collect the identifiers, approximate location, app interactions and diagnostics listed
  above so that Google can show ads, which may be personalised. Under these laws, making that
  information available to Google for personalised (cross-context behavioural) advertising
  may count as "sharing", "selling" or processing for "targeted advertising". In the 12 months
  before the date above, the categories involved are: identifiers; internet or other
  electronic network activity (app interactions); approximate geolocation; and diagnostic
  information. The recipient is Google, as our advertising partner.
- **How to opt out.** If you are in a US state with these laws, the App shows a
  **Settings → Privacy options** entry, provided by Google's consent tool. Use it to opt out
  of the sale or sharing of your personal information and of targeted advertising. Google then
  limits how it uses data from the App (Google calls this restricted data processing), and you
  may still see ads that are not personalised. You can also reset or delete your advertising
  ID in your phone's settings, as described above.
- **Sensitive personal information.** The App does not collect or use sensitive personal
  information.
- **Your other rights.** You may have the right to know what personal information is
  collected, to access, correct or delete it, and not to be treated differently for using
  your rights. We hold no personal information about you, so there is nothing on our side to
  provide or delete. Data held by Google can be managed with Google's tools (see "Your
  choices and requests"). You, or an agent you authorise, can contact us at the address
  below and we will help.
- **Retention.** We keep nothing. Google keeps advertising data according to its own
  policies linked above.

## Children
The App is intended for adults aged 18 and over who run a household. It is not directed to
children under 13, and we do not knowingly collect information from children. The App does not
ask for your age.

## Your choices and requests
Depending on where you live (for example under the GDPR, the UK GDPR, India's Digital Personal
Data Protection Act or US state laws), you may have rights to access, correct, delete or
object to the use of personal data.
- **On your phone:** edit or delete vendors, delete a month, use Settings → Delete everything,
  clear the App's storage, or uninstall it.
- **With Google:** change your privacy choices in **Settings → Privacy options** where shown,
  reset or delete your advertising ID, manage or delete your device backup, or use
  https://myaccount.google.com/data-and-privacy.
- **With us:** write to the address below. We will answer, even though we hold no data
  about you.

## Changes to this policy
If this policy changes, we will publish the new version at this address and update the date
at the top.

## Contact
{{SUPPORT_EMAIL}}
