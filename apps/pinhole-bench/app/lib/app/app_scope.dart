import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/countdown/countdown_controller.dart';
import '../features/engine/content.dart';
import '../features/platform/device.dart';
import '../features/storage/app_store.dart';

/// Everything a screen needs, created once by StudioApp.
class AppScope {
  AppScope({
    required this.services,
    required this.store,
    required this.content,
    required this.clock,
    required this.haptics,
    required this.screen,
    required this.reminders,
  }) : adBreaks = AdBreaks(services) {
    countdown = CountdownController(
      store: store,
      clock: clock,
      haptics: haptics,
      screen: screen,
      onFrameCompleted: adBreaks.recordCompletedFrame,
    );
  }

  final StudioServices services;
  final AppStore store;
  final Content content;
  final Clock clock;
  final Haptics haptics;
  final ScreenAwake screen;
  final ReminderScheduler reminders;
  final AdBreaks adBreaks;
  late final CountdownController countdown;

  void dispose() => countdown.dispose();
}
