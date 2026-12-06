import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import 'ads_service.dart';
import 'banner_slot.dart';

/// A banner that lives at the end of (or inside) a screen's scrolling
/// content, never pinned under action buttons. Use it for in-content
/// banners. For a bottom-bar banner use [BannerSlot] directly.
///
/// Layout, top to bottom:
/// - [gap] (32 dp) of clear space
/// - a 1 dp divider
/// - the banner area (key [areaKey]): [size] (320 × 50 dp) reserved while
///   ads are on, so the layout does not jump when the ad loads, and 0 dp
///   tall when ads are off
/// - a 1 dp divider
/// - [gap] (32 dp) of clear space
///
/// The gaps meet the accidental-click spacing between a banner and any
/// button. Dividers are transparent while ads are off.
///
/// Behaviour:
/// - System insets (gesture bar under edge-to-edge) are removed around the
///   ad, and the inner [BannerSlot] is forced `inline: true`, so the whole
///   50 dp ad fits the reserved area.
/// - It stays alive when scrolled out of a lazy list, so the banner is not
///   re-requested on every scroll (AdMob's 30 s refresh minimum).
/// - [BannerSlot] waits for consent-gated ads readiness. With
///   [hideInFirstSession] and a [session], the first-session rule is read
///   lazily.
///
/// Pair it with [actionBarTopPadding] above the button of a pinned action
/// bar, so a banner scrolling under the bar's edge still keeps [gap] from
/// the button.
class ContentBanner extends StatefulWidget {
  const ContentBanner({
    super.key,
    required this.ads,
    this.session,
    this.hideInFirstSession = false,
  }) : assert(
         !hideInFirstSession || session != null,
         'hideInFirstSession needs a session',
       );

  /// Minimum clear space between the banner and any button. A divider is
  /// drawn inside this space as well.
  static const double gap = 32;

  /// Space between the divider on top of a pinned action bar and its
  /// button. Equal to [gap].
  static const double actionBarTopPadding = gap;

  /// The standard banner size (`AdSize.banner`), reserved up front.
  static const Size size = Size(320, 50);

  /// Key of the box that holds the ad. Tests measure it.
  static const Key areaKey = Key('banner-area');

  final AdsService ads;
  final SessionTracker? session;
  final bool hideInFirstSession;

  @override
  State<ContentBanner> createState() => _ContentBannerState();
}

class _ContentBannerState extends State<ContentBanner>
    with AutomaticKeepAliveClientMixin {
  @override
  bool get wantKeepAlive => true;

  @override
  Widget build(BuildContext context) {
    super.build(context);
    return ValueListenableBuilder<bool>(
      valueListenable: widget.ads.readiness,
      builder: (context, ready, _) {
        final show =
            ready &&
            !(widget.hideInFirstSession &&
                (widget.session?.isFirstSession ?? false));
        // The children never change, only the divider colour: swapping the
        // tree around BannerSlot would recreate it and request a second
        // banner.
        final divider = Divider(
          height: 1,
          color: show ? null : Colors.transparent,
        );
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: ContentBanner.gap),
            divider,
            SizedBox(
              key: ContentBanner.areaKey,
              width: ContentBanner.size.width,
              height: show ? ContentBanner.size.height : 0,
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeTop: true,
                removeRight: true,
                removeBottom: true,
                child: BannerSlot(
                  ads: widget.ads,
                  session: widget.session,
                  hideInFirstSession: widget.hideInFirstSession,
                  inline: true,
                ),
              ),
            ),
            divider,
            const SizedBox(height: ContentBanner.gap),
          ],
        );
      },
    );
  }
}
