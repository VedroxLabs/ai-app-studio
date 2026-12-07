import 'package:flutter/services.dart';
import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/progress/progress_store.dart';
import '../game/audio/game_audio.dart';
import '../game/content.dart';

/// What every screen needs, created once at start-up.
class GameContext {
  GameContext({
    required this.services,
    required this.store,
    required this.content,
    GameAudio? audio,
    DateTime Function()? clock,
  }) : audio = audio ?? const SilentAudio(),
       clock = clock ?? DateTime.now,
       adBreaks = AdBreaks(services, clock: clock);

  final StudioServices services;
  final ProgressStore store;
  final Content content;
  final GameAudio audio;
  final DateTime Function() clock;
  final AdBreaks adBreaks;

  void tick() {
    if (store.haptics) HapticFeedback.selectionClick();
    audio.play(Sfx.uiTap);
  }
}
