import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

/// Minimum clear space between a banner and any button (accidental-click
/// policy). A divider is drawn inside this space as well.
const double bannerGap = 32;

/// Space between the divider on top of a pinned action bar and its button.
/// Equal to [bannerGap], so an in-content banner scrolling under the bar's
/// edge still keeps the full gap from the button.
const double actionBarTopPadding = bannerGap;

/// Size of the standard banner (`AdSize.banner`), reserved up front so the
/// layout does not jump when an ad loads.
const Size bannerSize = Size(320, 50);

/// A banner that lives at the end of a screen's scrolling content, never
/// pinned under action buttons.
///
/// It reserves the banner's 320 × 50 dp while ads are on, keeps [bannerGap]
/// plus a divider above and below, and stays alive when
/// scrolled out of view so the banner is not re-requested on every scroll.
/// [BannerSlot] itself waits for consent-gated ads readiness and, with
/// [hideInFirstSession], reads the session lazily.
class ContentBanner extends StatefulWidget {
  const ContentBanner({
    super.key,
    required this.services,
    this.hideInFirstSession = false,
  });

  final StudioServices services;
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
    final services = widget.services;
    return ValueListenableBuilder<bool>(
      valueListenable: services.ads.readiness,
      builder: (context, ready, _) {
        final show =
            ready &&
            !(widget.hideInFirstSession && services.session.isFirstSession);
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
            const SizedBox(height: bannerGap),
            divider,
            SizedBox(
              key: const Key('banner-area'),
              width: bannerSize.width,
              height: show ? bannerSize.height : 0,
              // Inline banner: system insets must not reach the 50 dp ad
              // area (gesture bar under edge-to-edge). BannerSlot also
              // lays out inline inside lists; this makes it explicit.
              child: MediaQuery.removePadding(
                context: context,
                removeLeft: true,
                removeTop: true,
                removeRight: true,
                removeBottom: true,
                child: BannerSlot(
                  ads: services.ads,
                  session: services.session,
                  hideInFirstSession: widget.hideInFirstSession,
                  inline: true,
                ),
              ),
            ),
            divider,
            const SizedBox(height: bannerGap),
          ],
        );
      },
    );
  }
}
