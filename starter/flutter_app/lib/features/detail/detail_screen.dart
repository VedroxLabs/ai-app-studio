import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../home/content_item.dart';

class DetailScreen extends StatelessWidget {
  const DetailScreen({super.key, required this.item, required this.services});

  final ContentItem item;
  final StudioServices services;

  @override
  Widget build(BuildContext context) {
    services.analytics.logScreen('detail');
    return Scaffold(
      appBar: AppBar(title: Text(item.title)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Text(item.body, style: Theme.of(context).textTheme.bodyLarge),
      ),
      bottomNavigationBar: BannerSlot(
        ads: services.ads,
        enabled: services.ads.isReady,
      ),
    );
  }
}
