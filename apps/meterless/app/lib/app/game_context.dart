import 'package:flutter/services.dart';
import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/audio/sfx.dart';
import '../features/progress/progress_store.dart';
import '../game/content.dart';

/// What every screen needs, created once at start-up.
class GameContext {
  GameContext({
    required this.services,
    required this.store,
    required this.content,
    Sfx? sfx,
    DateTime Function()? clock,
  }) : adBreaks = AdBreaks(services),
       sfx = sfx ?? const SilentSfx(),
       clock = clock ?? DateTime.now;

  final StudioServices services;
  final ProgressStore store;
  final Content content;
  final AdBreaks adBreaks;
  final Sfx sfx;

  /// Local time (the daily roll is seeded by the local date).
  final DateTime Function() clock;

  void tick() {
    if (store.haptics) HapticFeedback.selectionClick();
  }
}
