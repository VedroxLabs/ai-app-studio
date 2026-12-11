# studio_core

Shared services for every **ad-supported** studio app and game. Owner: **platform-core** agent.

`studio_core` depends on [`studio_base`](../studio_base) and re-exports all of it
(`studio_core.dart` and `testing.dart`), so ad-supported apps keep one import:
`package:studio_core/studio_core.dart`. Paid / ads-free apps depend on `studio_base` only,
which keeps `google_mobile_ads` and UMP (and the INTERNET, ACCESS_NETWORK_STATE and AD_ID
permissions they merge) out of the app.

| Package | Contains | Pulls the ads SDK |
|---|---|---|
| `studio_base` | `AnalyticsService`, `SessionTracker`, `registerStudioLicenses()`, `StudioBaseSettingsTiles`, `StudioBaseServices`, `StudioBaseBootstrap`, base fakes | No |
| `studio_core` | Everything below + re-export of `studio_base` | Yes |

| Module | What it enforces |
|---|---|
| `StudioBootstrap` | Order: session → UMP consent → ads init (only if `canRequestAds`) |
| `AdsService` / `GoogleAdsService` | Apps never call the ads SDK directly. Content rating capped at PG |
| `InterstitialPacer` | ≥ 90 s between interstitials, none in the first 90 s of the first session, max per session |
| `AdUnitIds` | Test IDs by default. Real IDs only via `--dart-define` from CI secrets |
| `BannerSlot` | Banner widget that can be disabled per screen. The ad area is always the full banner size: as a bottom bar the gesture inset goes below the ad, and inline (auto-detected inside vertical lists, or `inline: true`) MediaQuery padding is stripped. Kept alive in lazy lists |
| `ConsentService` / `UmpConsentService` | Google UMP consent + privacy options form |
| `StudioServices` | Extends `StudioBaseServices` with `consent` and `ads` |
| `StudioSettingsTiles` | Privacy policy link, privacy options, licences (required on every Settings screen). Wraps `StudioBaseSettingsTiles` with the UMP privacy-options hook |
| `registerStudioLicenses()` (from studio_base) | Adds the Material Icons font licence (CC BY 4.0, exact SDK text) to the licence page. Called by `StudioBootstrap.run()` and by starter `main()` |
| `AnalyticsService` (from studio_base) | Debug-only logger until a Firebase project exists |
| `testing.dart` | Ads/consent fakes + re-export of `package:studio_base/testing.dart` |

Apps depend on this package by path. Builders must not edit it. Request changes from
platform-core.
