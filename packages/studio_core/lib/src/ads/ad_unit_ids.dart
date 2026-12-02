/// Ad unit IDs.
///
/// Defaults are Google's public **test** IDs, which are safe to commit and
/// show test ads only. Real IDs are injected at release build time from CI
/// secrets, for example:
///
///   flutter build appbundle --dart-define=ADMOB_BANNER_ID=ca-app-pub-xxx/yyy
///
/// Never hard-code real IDs in the repository.
class AdUnitIds {
  const AdUnitIds({
    required this.banner,
    required this.interstitial,
    required this.rewarded,
  });

  /// Google's documented Android test IDs.
  static const String testBanner = 'ca-app-pub-3940256099942544/6300978111';
  static const String testInterstitial =
      'ca-app-pub-3940256099942544/1033173712';
  static const String testRewarded = 'ca-app-pub-3940256099942544/5224354917';

  /// Reads IDs from `--dart-define`, falling back to test IDs.
  static const AdUnitIds fromEnvironment = AdUnitIds(
    banner: String.fromEnvironment('ADMOB_BANNER_ID', defaultValue: testBanner),
    interstitial: String.fromEnvironment(
      'ADMOB_INTERSTITIAL_ID',
      defaultValue: testInterstitial,
    ),
    rewarded: String.fromEnvironment(
      'ADMOB_REWARDED_ID',
      defaultValue: testRewarded,
    ),
  );

  final String banner;
  final String interstitial;
  final String rewarded;

  bool get usesTestIds =>
      banner == testBanner &&
      interstitial == testInterstitial &&
      rewarded == testRewarded;
}
