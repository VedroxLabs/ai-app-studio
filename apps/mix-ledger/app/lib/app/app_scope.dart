import 'package:studio_core/studio_core.dart';

import '../features/ads/ad_breaks.dart';
import '../features/reminders/reminders.dart';
import '../features/storage/app_settings.dart';
import '../features/storage/ledger_store.dart';

/// Everything a screen needs, created once by [StudioApp].
class AppScope {
  AppScope({
    required this.services,
    required this.store,
    required this.settings,
    this.reminders,
    DateTime Function()? clock,
    Duration Function()? monotonic,
  }) : adBreaks = AdBreaks(services),
       clock = clock ?? DateTime.now,
       monotonic = monotonic ?? _monotonic;

  static final Stopwatch _sinceStart = Stopwatch()..start();
  static Duration _monotonic() => _sinceStart.elapsed;

  final StudioServices services;
  final LedgerStore store;
  final AppSettings settings;

  /// Null while dump reminders are off (no notification permission yet).
  final Reminders? reminders;
  final AdBreaks adBreaks;
  final DateTime Function() clock;

  /// Monotonic time for the clip-test stopwatch (tests pass a fake).
  final Duration Function() monotonic;

  DateTime get today {
    final n = clock();
    return DateTime(n.year, n.month, n.day);
  }
}
