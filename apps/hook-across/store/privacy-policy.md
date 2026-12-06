# Privacy Policy for Hook Across

_Last updated: 2026-12-03_

> **Draft status (remove this box before publishing):**
> - **No public URL exists yet.** Play requires this policy at a public URL. Hosting is a
>   Founder account item (docs/tools-and-accounts.md #5). The release build must pass the real
>   URL with `--dart-define=PRIVACY_POLICY_URL=...`; the app's default is a placeholder.
> - `{{Developer name}}` and `{{SUPPORT_EMAIL}}` are placeholders (account items #1 and #7).
> - **HUMAN REVIEW REQUIRED (Founder or counsel): the section "US state privacy rights
>   (including California)".** It was drafted by an AI agent and is not legal advice. Its
>   opt-out description is accurate only if the AdMob account publishes a **US states
>   regulations message** in AdMob → Privacy & messaging, so that Google's consent tool shows
>   a "Privacy options" entry to US users. If that message is not set up, that paragraph
>   must be rewritten before release.
> - The compliance-gate checks this text against `store/data-safety.md`.

This policy describes how Hook Across (the "App"), published by {{Developer name}} ("we",
"us"), handles information. The App is a free crochet tool that shows ads. It works out
whether a crochet pattern uses US or UK terms, converts it to the other set, and shows every
term it changed.

## Summary
- We have no servers and no accounts, and our own code sends nothing off your phone.
- Pattern text you paste or share into the App is read and converted on your phone. It is
  kept only if you save it, and then only on your phone (and in your own Android backup, if
  you have backup turned on).
- Pattern text leaves the App only when you copy it or share it yourself.
- The ads in the App come from Google AdMob. Google's ad software collects device
  identifiers, approximate location, app interactions and diagnostics. You have choices about
  how Google uses this, described below.

## Pattern text you bring in
You can bring a pattern into the App in three ways, and each one is started by you:
- **Share:** select text in another app (for example your browser) and choose Hook Across in
  Android's share sheet. The App reads only the plain text the other app hands over (if you
  share a whole web page rather than selected text, that is usually just its address). It
  does not accept files or images.
- **Paste:** when you tap Paste pattern, Paste, or the text field's own Paste option, the
  App reads the text currently on your phone's clipboard and puts it in the text field. It
  does not read the clipboard's contents at any other time.
- **Typing** into the text field, or **Try an example**, which opens a sample pattern bundled
  with the App.

The App checks and converts that text on your phone. Nothing about it is sent to us or to
Google. Text you do not save is discarded when you leave the screen or close the App.

## What the App keeps on your phone
The App saves, in its private storage on your device:
- **your saved patterns, up to 100**, each only after you tap Save: the title (by default
  the pattern's first line; you can change it), the original text, the converted text, the
  direction (US to UK or UK to US), the list of terms changed or left as written, the terms
  found during detection, and the date saved. The pattern text is kept in files in the App's
  private folder; a short list of titles, directions, dates and counts is kept in the App's
  settings storage;
- **your settings:** the Glossary filter you last chose;
- a count of how many times the App has been opened (used to keep ads out of your first
  session);
- the privacy choice you make in Google's consent form, stored by Google's consent tool.

Other apps cannot read the App's private storage, and we never receive any of it. You can
delete a saved pattern on the Your patterns screen. Clearing the App's storage in Android
settings, or uninstalling the App, removes all of it from the phone.

Saved patterns may contain text you did not write. Please use the App with patterns you own,
for your own use.

**Android backup.** The App does not opt out of Android's standard app-data backup. If backup
is turned on for your Google account, Android may copy the data listed above, including the
text of your saved patterns, into your device backup in your Google account and restore it
when you set up a new phone. That backup is managed by you and Google under your Google
account settings. We cannot see or access it. You can turn backup off in your phone's
settings.

## Copying and sharing a converted pattern
- **Copy** puts the converted text on your phone's clipboard, where other apps you use can
  paste it, as with anything you copy.
- **Share** opens Android's share sheet with the converted text. The text goes only where you
  send it (for example a messaging app, your notes or an email), and that app's or service's
  own terms then apply.

The App does not upload pattern text anywhere itself, and it needs no storage permission for
any of this.

## What we collect
Nothing. We do not ask for your name, email address, contacts, photos, files or location,
and the App has no sign-in. The App does not request any location, camera, microphone,
contacts or storage permission, and it does not open PDFs, images or other files.

## Advertising (Google AdMob)
The App shows ads served by Google through the Google Mobile Ads SDK. No ad of any kind is
shown in your first session. After that:
- a banner may appear on the Your patterns screen and in the Glossary;
- a full-screen ad may appear when you leave a converted pattern (the Result screen) after
  your second or later conversion in that session (at most once every 90 seconds).

The Detect and Result screens and Settings show no banner. The App has no rewarded ads and no
in-app purchases. The App does not pass your pattern text to the ads SDK.

To serve and measure ads and to prevent fraud, Google's SDK collects the following from your
device and sends it to Google, as Google describes in its own disclosure for the SDK:
- **Device or other identifiers:** the Android advertising ID and app set ID, and, where
  applicable, other identifiers related to accounts signed in on the device;
- **Approximate location:** estimated from your IP address (the App itself does not access
  your location);
- **App interactions:** such as app launches, taps and ad views;
- **Diagnostics:** such as crash logs, launch time, hang rate and energy use.

Google encrypts this data in transit. How Google uses it is explained at
https://policies.google.com/technologies/partner-sites and in Google's Privacy Policy at
https://policies.google.com/privacy. Ads are requested with a maximum content rating of PG.
You can reset or delete your advertising ID in your phone's settings (for example Settings →
Privacy → Ads, or Settings → Google → Ads, depending on your phone).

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
The App is intended for people aged 16 and over. It is not directed to children under 13,
and we do not knowingly collect information from children. The App does not ask for your
age.

## Your choices and requests
Depending on where you live (for example under the GDPR, the UK GDPR or US state laws), you
may have rights to access, correct, delete or object to the use of personal data.
- **On your phone:** delete saved patterns in the App, clear the App's storage, or uninstall
  it.
- **With Google:** change your privacy choices in **Settings → Privacy options** where shown,
  reset or delete your advertising ID, or use https://myaccount.google.com/data-and-privacy.
- **With us:** write to the address below. We will answer, even though we hold no data
  about you.

## Changes to this policy
If this policy changes, we will publish the new version at this address and update the date
at the top.

## Contact
{{SUPPORT_EMAIL}}
