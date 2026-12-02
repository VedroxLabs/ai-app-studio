import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ad_unit_ids.dart';
import 'interstitial_pacer.dart';
import 'rewarded_attempt.dart';

export 'rewarded_attempt.dart' show RewardedResult;

/// Ads facade used by apps. Apps never call the Google Mobile Ads SDK
/// directly, so placement rules are enforced in one place.
abstract class AdsService {
  /// True once the SDK is initialised. This happens only after consent allows it.
  bool get isReady;

  /// Listenable view of [isReady]. Widgets that are built before
  /// [StudioBootstrap] finishes (for example [BannerSlot] on the first screen)
  /// listen to this so they update when ads become ready.
  ///
  /// It flips to true only inside [initialize], which [StudioBootstrap] calls
  /// only after consent allows ads, so listening never bypasses consent.
  ValueListenable<bool> get readiness;

  /// Initialise the SDK. [StudioBootstrap] calls this only after
  /// `ConsentService.canRequestAds` is true.
  Future<void> initialize();

  /// Stops all ads for the rest of the session, e.g. after the user withdraws
  /// consent in the privacy options form. [isReady] and [readiness] become
  /// false (so [BannerSlot]s free their banners), any preloaded interstitial
  /// is discarded, and interstitials and rewarded ads are refused until
  /// [initialize] is called again under valid consent. Idempotent.
  Future<void> disable();

  /// Creates a banner for [BannerSlot], or null if ads are not ready.
  ///
  /// Ownership: the caller owns the returned banner and must dispose it once.
  /// If [onFailed] is given and the banner fails to load, the service calls
  /// it and does **not** dispose the banner (the caller does). Without
  /// [onFailed] the service disposes a failed banner itself, as before.
  BannerAd? createBanner({
    required void Function() onLoaded,
    void Function()? onFailed,
  });

  /// Show an interstitial at a natural break if the pacer allows it.
  /// Returns true if an ad was shown.
  Future<bool> maybeShowInterstitial({required bool isFirstSession});

  /// Show an opt-in rewarded ad. Calls [onReward] only if the user earned it.
  ///
  /// The future completes when the request is over: after the ad is closed
  /// ([RewardedResult.rewarded] or [RewardedResult.notRewarded]), or as soon
  /// as it is clear no ad will show ([RewardedResult.unavailable]: not ready,
  /// no fill, load error, load timeout, show failure). An ad that loads after
  /// the load timeout is discarded, never shown. Callers that ignore the
  /// result keep working unchanged.
  Future<RewardedResult> showRewarded({required void Function() onReward});
}

/// Production implementation backed by Google Mobile Ads.
class GoogleAdsService implements AdsService {
  GoogleAdsService({
    this.ids = AdUnitIds.fromEnvironment,
    InterstitialPacer? pacer,
    this.rewardedLoadTimeout = RewardedAttempt.defaultLoadTimeout,
  }) : pacer = pacer ?? InterstitialPacer();

  final AdUnitIds ids;
  final InterstitialPacer pacer;

  /// How long [showRewarded] waits for an ad to load before it reports
  /// [RewardedResult.unavailable]. A later load is disposed, not shown.
  final Duration rewardedLoadTimeout;

  final ValueNotifier<bool> _readiness = ValueNotifier<bool>(false);
  bool _sdkInitialized = false;
  InterstitialAd? _interstitial;

  bool get _ready => _readiness.value;

  @override
  bool get isReady => _ready;

  @override
  ValueListenable<bool> get readiness => _readiness;

  @override
  Future<void> initialize() async {
    if (_ready) return;
    if (!_sdkInitialized) {
      await MobileAds.instance.initialize();
      await MobileAds.instance.updateRequestConfiguration(
        RequestConfiguration(maxAdContentRating: MaxAdContentRating.pg),
      );
      _sdkInitialized = true;
      // Only once per app run: re-enabling after a consent change must not
      // reset the pacer's caps.
      pacer.startSession();
    }
    _readiness.value = true;
    _preloadInterstitial();
  }

  @override
  Future<void> disable() async {
    if (!_ready && _interstitial == null) return;
    _readiness.value = false;
    final ad = _interstitial;
    _interstitial = null;
    await ad?.dispose();
  }

  /// Banner listener with single ownership of failed ads. See [createBanner].
  @visibleForTesting
  static BannerAdListener bannerListener({
    required void Function() onLoaded,
    void Function()? onFailed,
  }) => BannerAdListener(
    onAdLoaded: (_) => onLoaded(),
    onAdFailedToLoad: (ad, error) {
      debugPrint('Banner failed to load: $error');
      if (onFailed != null) {
        onFailed();
      } else {
        ad.dispose();
      }
    },
  );

  void _preloadInterstitial() {
    if (!_ready) return;
    InterstitialAd.load(
      adUnitId: ids.interstitial,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          // Consent may have been withdrawn while this was loading.
          if (!_ready) {
            ad.dispose();
            return;
          }
          _interstitial = ad;
        },
        onAdFailedToLoad: (error) {
          debugPrint('Interstitial failed to load: $error');
          _interstitial = null;
        },
      ),
    );
  }

  @override
  BannerAd? createBanner({
    required void Function() onLoaded,
    void Function()? onFailed,
  }) {
    if (!_ready) return null;
    return BannerAd(
      adUnitId: ids.banner,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: bannerListener(onLoaded: onLoaded, onFailed: onFailed),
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
  Future<RewardedResult> showRewarded({
    required void Function() onReward,
  }) async {
    if (!_ready) return RewardedResult.unavailable;
    final attempt = RewardedAttempt(
      onReward: onReward,
      isReady: () => _ready,
      loadTimeout: rewardedLoadTimeout,
    )..start();
    try {
      await RewardedAd.load(
        adUnitId: ids.rewarded,
        request: const AdRequest(),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            // Timed out, or consent withdrawn while this was loading.
            if (!attempt.adLoaded()) {
              ad.dispose();
              return;
            }
            ad.fullScreenContentCallback = FullScreenContentCallback(
              onAdDismissedFullScreenContent: (ad) {
                ad.dispose();
                attempt.dismissed();
              },
              onAdFailedToShowFullScreenContent: (ad, error) {
                debugPrint('Rewarded failed to show: $error');
                ad.dispose();
                attempt.showFailed();
              },
            );
            unawaited(
              ad
                  .show(onUserEarnedReward: (_, _) => attempt.earned())
                  .catchError((Object error) {
                    debugPrint('Rewarded show threw: $error');
                    ad.dispose();
                    attempt.showFailed();
                  }),
            );
          },
          onAdFailedToLoad: (error) {
            debugPrint('Rewarded failed to load: $error');
            attempt.loadFailed();
          },
        ),
      );
    } catch (error) {
      debugPrint('Rewarded load threw: $error');
      attempt.loadFailed();
    }
    return attempt.result;
  }
}
