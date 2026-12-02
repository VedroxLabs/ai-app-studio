import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_unit_ids.dart';
import 'interstitial_pacer.dart';

/// Ads facade used by apps. Apps never call the Google Mobile Ads SDK
/// directly, so placement rules are enforced in one place.
abstract class AdsService {
  /// True once the SDK is initialised. This happens only after consent allows it.
  bool get isReady;

  /// Initialise the SDK. [StudioBootstrap] calls this only after
  /// `ConsentService.canRequestAds` is true.
  Future<void> initialize();

  /// Creates a banner for [BannerSlot], or null if ads are not ready.
  BannerAd? createBanner({required void Function() onLoaded});

  /// Show an interstitial at a natural break if the pacer allows it.
  /// Returns true if an ad was shown.
  Future<bool> maybeShowInterstitial({required bool isFirstSession});

  /// Show an opt-in rewarded ad. Calls [onReward] only if the user earned it.
  Future<void> showRewarded({required void Function() onReward});
}

/// Production implementation backed by Google Mobile Ads.
class GoogleAdsService implements AdsService {
  GoogleAdsService({
    this.ids = AdUnitIds.fromEnvironment,
    InterstitialPacer? pacer,
  }) : pacer = pacer ?? InterstitialPacer();

  final AdUnitIds ids;
  final InterstitialPacer pacer;

  bool _ready = false;
  InterstitialAd? _interstitial;

  @override
  bool get isReady => _ready;

  @override
  Future<void> initialize() async {
    if (_ready) return;
    await MobileAds.instance.initialize();
    await MobileAds.instance.updateRequestConfiguration(
      RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
    );
    _ready = true;
    pacer.startSession();
    _preloadInterstitial();
  }

  void _preloadInterstitial() {
    if (!_ready) return;
    InterstitialAd.load(
      adUnitId: ids.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) => _interstitial = ad,
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitial = null;
        },
      ),
    );
  }

  @override
  BannerAd? createBanner({required void Function() onLoaded}) {
    if (!_ready) return null;
    return BannerAd(
      adUnitId: ids.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          debugPrint('Banner failed to load: $error');
          ad.dispose();
        },
      ),
    )..load();
  }

  @override
  Future<bool> maybeShowInterstitial({required bool isFirstSession}) async {
    final ad = _interstitial;
    if (!_ready || ad == null) return false;
    if (!pacer.canShow(isFirstSession: isFirstSession)) return false;
    _interstitial = null;
    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (ad) {
        ad.dispose();
        _preloadInterstitial();
      },
      onAdFailedToShowFullScreenContent: (ad, error) {
        ad.dispose();
        _preloadInterstitial();
      },
    );
    await ad.show();
    pacer.recordShown();
    return true;
  }

  @override
  Future<void> showRewarded({required void Function() onReward}) async {
    if (!_ready) return;
    await RewardedAd.load(
      adUnitId: ids.rewarded,
      request: const AdRequest(),
      rewardedAdLoadCallback: RewardedAdLoadCallback(
        onAdLoaded: (ad) {
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) => ad.dispose(),
            onAdFailedToShowFullScreenContent: (ad, _) => ad.dispose(),
          );
          ad.show(onUserEarnedReward: (_, _) => onReward());
        },
        onAdFailedToLoad: (error) =>
            debugPrint('Rewarded failed to load: $error'),
      ),
    );
  }
}
