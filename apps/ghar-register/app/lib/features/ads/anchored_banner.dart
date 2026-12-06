import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

/// The anchored banner of Aaj and Vendors (spec "Ads", compliance GR-4):
/// a [ContentBanner] placed below the scrolling list, outside it, so the
/// banner never sits inside or on top of the tap rows. ContentBanner's
/// 32 dp gaps keep every −/+/Didn't come/Leave control ≥ 24 dp away.
///
/// Nothing at all (not even the gaps) while ads are off or during the first
/// session: no ad of any kind in the first session.
class AnchoredBanner extends StatelessWidget {
  const AnchoredBanner({super.key, required this.services});

  final StudioServices services;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: services.ads.readiness,
      builder: (context, ready, _) {
        if (!ready || services.session.isFirstSession) {
          return const SizedBox.shrink();
        }
        return ContentBanner(
          ads: services.ads,
          session: services.session,
          hideInFirstSession: true,
        );
      },
    );
  }
}
