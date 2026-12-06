import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:studio_base/studio_base.dart';

import 'ads_service.dart';

/// A fixed-height slot that shows a banner when ads are allowed.
///
/// The slot listens to [AdsService.readiness], so it can be built before
/// [StudioBootstrap] finishes: it stays empty until ads are ready (which
/// happens only after consent allows ads) and then requests a banner. If
/// ads are disabled later (consent withdrawn), it disposes its banner.
/// The slot owns its banner and disposes it exactly once.
///
/// First-session rule: pass [session] and `hideInFirstSession: true` rather
/// than `enabled: !session.isFirstSession`. The slot then reads
/// [SessionTracker.isFirstSession] lazily, each time it decides whether to
/// show (including when [AdsService.readiness] flips). [StudioBootstrap]
/// starts the session tracker before ads become ready, so the answer is
/// correct even when the slot was built before bootstrap, when the tracker
/// still reports "first session".
///
/// Renders nothing when [enabled] is false, whatever the ads state. Use that
/// on the first screen of the first session, on splash screens, and on
/// settings screens. Callers no longer need to pass `ads.isReady` in
/// [enabled]; doing so still compiles and is safe, but a slot built before
/// bootstrap finishes then stays empty until its parent rebuilds.
///
/// Lazy lists: inside a `ListView.builder`, `SliverList` or similar, the slot
/// keeps itself alive ([keepAlive], default true) so scrolling it off screen
/// and back does not dispose the banner and request a new one. Otherwise user
/// scrolling would refresh ads faster than AdMob's 30 s minimum. Outside lazy
/// lists keep-alive has no effect.
///
/// Placement and system insets ([inline]): the ad view is always the full
/// banner size (for example 320 x 50 dp), whatever inset reaches the slot.
/// - Bottom bar (`Scaffold.bottomNavigationBar`): the slot adds the bottom
///   system inset (gesture bar, which edge-to-edge exposes on Android 15+
///   at targetSdk 36) *below* the ad, so its height is ad height + inset.
/// - Inline (inside scrolling content): no inset is added and the
///   inherited `MediaQuery` padding is removed below the slot, so a parent
///   box of exactly the ad height holds the whole ad.
/// By default ([inline] null) the slot picks inline when it sits inside a
/// vertical [Scrollable] and bottom bar otherwise. Pass `inline: true` or
/// `false` to force either one.
class BannerSlot extends StatefulWidget {
  const BannerSlot({
    super.key,
    required this.ads,
    this.enabled = true,
    this.session,
    this.hideInFirstSession = false,
    this.keepAlive = true,
    this.inline,
  }) : assert(
         !hideInFirstSession || session != null,
         'hideInFirstSession needs a session tracker',
       );

  final AdsService ads;
  final bool enabled;

  /// Read lazily for [hideInFirstSession].
  final SessionTracker? session;

  /// Hide the banner while [session] reports the first session.
  final bool hideInFirstSession;

  /// Keep the slot (and its banner) alive when a lazy list scrolls it out of
  /// view. Set false only if the slot is never inside a lazy list and you
  /// want it disposed eagerly; default true.
  final bool keepAlive;

  /// `true`: inline in content (no inset added, MediaQuery padding removed).
  /// `false`: bottom bar (bottom inset added below the ad). `null` (default):
  /// inline when inside a vertical [Scrollable], bottom bar otherwise.
  final bool? inline;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot>
    with AutomaticKeepAliveClientMixin<BannerSlot> {
  BannerAd? _banner;
  bool _requested = false; // Reset only when the slot should hide.
  bool _loaded = false;

  @override
  bool get wantKeepAlive => widget.keepAlive;

  @override
  void initState() {
    super.initState();
    widget.ads.readiness.addListener(_onReadinessChanged);
    _sync();
  }

  @override
  void didUpdateWidget(BannerSlot oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!identical(oldWidget.ads, widget.ads)) {
      oldWidget.ads.readiness.removeListener(_onReadinessChanged);
      widget.ads.readiness.addListener(_onReadinessChanged);
      _release();
    }
    if (oldWidget.keepAlive != widget.keepAlive) updateKeepAlive();
    _sync(); // A rebuild follows didUpdateWidget, so no setState needed.
  }

  void _onReadinessChanged() {
    if (mounted) setState(_sync);
  }

  bool get _shouldShow {
    if (!widget.enabled || !widget.ads.isReady) return false;
    if (widget.hideInFirstSession && (widget.session?.isFirstSession ?? true)) {
      return false; // Unknown session state counts as first session.
    }
    return true;
  }

  /// Requests a banner when the slot should show one and releases it when it
  /// should not. Idempotent. Callers handle the rebuild.
  void _sync() {
    if (!_shouldShow) {
      _release();
      return;
    }
    if (_requested) return;
    _requested = true;
    BannerAd? created;
    created = widget.ads.createBanner(
      onLoaded: () {
        if (mounted && identical(_banner, created)) {
          setState(() => _loaded = true);
        }
      },
      // This slot owns the banner, so it disposes a failed one exactly once.
      // _requested stays true: no retry loop on every parent rebuild.
      onFailed: () {
        if (mounted && identical(_banner, created)) {
          setState(_disposeBanner);
        }
      },
    );
    _banner = created;
  }

  /// Idempotent: clears the reference before disposing.
  void _disposeBanner() {
    final banner = _banner;
    _banner = null;
    _loaded = false;
    banner?.dispose();
  }

  void _release() {
    _disposeBanner();
    _requested = false;
  }

  @override
  void dispose() {
    widget.ads.readiness.removeListener(_onReadinessChanged);
    _release();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    super.build(context); // AutomaticKeepAliveClientMixin.
    final banner = _banner;
    if (!_shouldShow || banner == null || !_loaded) {
      return const SizedBox.shrink();
    }
    return BannerSlotFrame(
      size: Size(banner.size.width.toDouble(), banner.size.height.toDouble()),
      inline: widget.inline,
      child: AdWidget(ad: banner),
    );
  }
}

/// The layout [BannerSlot] puts around a loaded ad: an exact [size] box for
/// the ad, plus the bottom system inset below it in a bottom bar, or with
/// `MediaQuery` padding removed when inline. See [BannerSlot.inline].
///
/// Public so tests (which cannot load real ads) can check the geometry.
@visibleForTesting
class BannerSlotFrame extends StatelessWidget {
  const BannerSlotFrame({
    super.key,
    required this.size,
    required this.child,
    this.inline,
  });

  final Size size;
  final Widget child;
  final bool? inline;

  /// Whether a frame at [context] lays out inline for the given [inline].
  static bool resolveInline(BuildContext context, bool? inline) =>
      inline ?? Scrollable.maybeOf(context, axis: Axis.vertical) != null;

  @override
  Widget build(BuildContext context) {
    final ad = SizedBox.fromSize(size: size, child: child);
    if (resolveInline(context, inline)) {
      return MediaQuery.removePadding(
        context: context,
        removeLeft: true,
        removeTop: true,
        removeRight: true,
        removeBottom: true,
        child: ad,
      );
    }
    // Bottom bar: the inset goes outside the ad box, never into it.
    return SafeArea(top: false, child: ad);
  }
}
