import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'ads_service.dart';

/// A fixed-height slot that shows a banner when ads are allowed.
///
/// Renders nothing when [enabled] is false. Use that on the first screen of
/// the first session, on splash screens, and on settings screens.
class BannerSlot extends StatefulWidget {
  const BannerSlot({super.key, required this.ads, this.enabled = true});

  final AdsService ads;
  final bool enabled;

  @override
  State<BannerSlot> createState() => _BannerSlotState();
}

class _BannerSlotState extends State<BannerSlot> {
  BannerAd? _banner;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    if (widget.enabled) {
      _banner = widget.ads.createBanner(
        onLoaded: () {
          if (mounted) setState(() => _loaded = true);
        },
      );
    }
  }

  @override
  void dispose() {
    _banner?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final banner = _banner;
    if (!widget.enabled || banner == null || !_loaded) {
      return const SizedBox.shrink();
    }
    return SafeArea(
      top: false,
      child: SizedBox(
        width: banner.size.width.toDouble(),
        height: banner.size.height.toDouble(),
        child: AdWidget(ad: banner),
      ),
    );
  }
}
