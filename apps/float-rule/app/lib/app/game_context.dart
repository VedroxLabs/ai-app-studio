import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/progress/progress_store.dart';
import '../game/level_catalog.dart';
import '../game/stitch_palette.dart';

/// What every screen needs, created once at start-up.
class GameContext {
  GameContext({
    required this.services,
    required this.store,
    required this.catalog,
  }) : adBreaks = AdBreaks(services: services, store: store);

  final StudioServices services;
  final ProgressStore store;
  final LevelCatalog catalog;
  final AdBreaks adBreaks;

  StitchPalette get palette =>
      store.colourBlind ? StitchPalette.colourBlind : StitchPalette.standard;
}
