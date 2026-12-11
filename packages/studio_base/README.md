# studio_base

Ads-free half of the studio's shared core. Owner: **platform-core** agent.

Use it directly in **paid / ads-free, network-free apps** (`new_app.py --kind app --no-ads`).
Ad-supported apps depend on `studio_core`, which depends on this package and re-exports it,
so they never import `studio_base` themselves.

**Dependency rule (host-folio compliance-prebuild HF-1/HF-2):** this package never depends,
directly or transitively, on `google_mobile_ads`, UMP, Firebase, webview or any plugin that
merges a permission into the app manifest. `test/no_ads_dependency_test.dart` checks
`pubspec.lock`. Today's plugins are `shared_preferences` (no permissions) and `url_launcher`
(no permissions; the privacy policy opens in the system browser).

| Module | What it does |
|---|---|
| `StudioBaseServices` | `analytics`, `session`, `privacyPolicyUrl`. `.production(privacyPolicyUrl:)` |
| `StudioBaseBootstrap` | Startup: licences, session start (local only), `app_start` event. No consent, no ads |
| `StudioBaseSettingsTiles` | Privacy policy link + open-source licences (required on every Settings screen). Optional privacy-options hooks used by `studio_core` |
| `SessionTracker` / `PrefsSessionTracker` | First-session flag, local `shared_preferences` counter |
| `AnalyticsService` / `DebugAnalyticsService` | Debug-only logger. Never log personal data or free text. An ads-free, network-free app must not get a networked analytics backend |
| `registerStudioLicenses()` | Material Icons font licence (CC BY 4.0) on the licence page |
| `testing.dart` | `FakeSessionTracker`, `RecordingAnalyticsService`, `mockPreviousSessions`, `fakeStudioBaseServices` |

Apps depend on this package by path. Builders must not edit it. Request changes from
platform-core.
