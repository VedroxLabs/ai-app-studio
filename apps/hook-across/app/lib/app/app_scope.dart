import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/engine/engine.dart';
import '../features/share/share_channel.dart';
import '../features/storage/app_store.dart';

/// Everything a screen needs, created once by [StudioApp].
class AppScope {
  AppScope({
    required this.services,
    required this.store,
    required this.engine,
    required this.share,
  }) : adBreaks = AdBreaks(services);

  final StudioServices services;
  final AppStore store;
  final Engine engine;
  final ShareChannel share;
  final AdBreaks adBreaks;
}
