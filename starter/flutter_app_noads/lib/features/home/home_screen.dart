import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';

import '../../app/app_config.dart';
import '../../app/strings.dart';
import '../detail/detail_screen.dart';
import '../settings/settings_screen.dart';
import 'content_item.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.services});

  final StudioBaseServices services;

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

  void _open(ContentItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => DetailScreen(item: item, services: widget.services),
      ),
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
    );
  }
}
