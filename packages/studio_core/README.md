# studio_core

Shared services for every studio app and game. Owner: **platform-core** agent.

| Module | What it enforces |
|---|---|
| `StudioBootstrap` | Order: session → UMP consent → ads init (only if `canRequestAds`) |
| `AdsService` / `GoogleAdsService` | Apps never call the ads SDK directly. Content rating capped at PG |
| `InterstitialPacer` | ≥ 90 s between interstitials, none in the first 90 s of the first session, max per session |
| `AdUnitIds` | Test IDs by default. Real IDs only via `--dart-define` from CI secrets |
| `BannerSlot` | Banner widget that can be disabled per screen. The ad area is always the full banner size: as a bottom bar the gesture inset goes below the ad, and inline (auto-detected inside vertical lists, or `inline: true`) MediaQuery padding is stripped. Kept alive in lazy lists |
| `ConsentService` / `UmpConsentService` | Google UMP consent + privacy options form |
| `StudioSettingsTiles` | Privacy policy link, privacy options, licences (required on every Settings screen) |
| `registerStudioLicenses()` | Adds the Material Icons font licence (CC BY 4.0, exact SDK text) to the licence page. Called by `StudioBootstrap.run()` and by starter `main()` |
| `AnalyticsService` | Debug-only logger until a Firebase project exists |
| `testing.dart` | Fakes for app tests |

Apps depend on this package by path. Builders must not edit it. Request changes from
platform-core.
