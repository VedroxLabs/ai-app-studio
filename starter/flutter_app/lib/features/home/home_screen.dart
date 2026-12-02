import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../detail/detail_screen.dart';
import '../settings/settings_screen.dart';
import 'content_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final StudioServices services;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Future<List<ContentItem>> _items;

  @override
  void initState() {
    super.initState();
    _items = ContentItem.loadAll(DefaultAssetBundle.of(context));
    widget.services.analytics.logScreen('home');
  }

  Future<void> _open(ContentItem item) async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(item: item, services: widget.services),
      ),
    );
    // Returning from a detail screen is a natural break.
    await widget.services.ads.maybeShowInterstitial(
      isFirstSession: widget.services.session.isFirstSession,
    );
  }

  @override
  Widget build(BuildContext context) {
    final services = widget.services;
    return Scaffold(
      appBar: AppBar(
        title: const Text(AppConfig.appName),
        actions: [
          IconButton(
            tooltip: Strings.settingsTitle,
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => SettingsScreen(services: services),
              ),
            ),
          ),
        ],
      ),
      body: FutureBuilder<List<ContentItem>>(
        future: _items,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text(Strings.loadError));
          }
          final items = snapshot.data;
          if (items == null) {
            return const Center(child: CircularProgressIndicator());
          }
          if (items.isEmpty) {
            return const Center(child: Text(Strings.emptyState));
          }
          return ListView.builder(
            itemCount: items.length,
            itemBuilder: (context, i) => ListTile(
              title: Text(items[i].title),
              onTap: () => _open(items[i]),
            ),
          );
        },
      ),
      // Policy: no ads on the first screen of the first session. BannerSlot
      // waits for ads readiness (consent-gated) itself and reads the session
      // lazily: home is built before StudioBootstrap starts the tracker, so
      // `enabled: !services.session.isFirstSession` would be read too early.
      bottomNavigationBar: BannerSlot(
        ads: services.ads,
        session: services.session,
        hideInFirstSession: true,
      ),
    );
  }
}
