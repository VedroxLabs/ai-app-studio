import 'dart:typed_data';

import 'package:studio_core/studio_core.dart';

import '../storage/app_store.dart';

/// Hands a finished PNG to the system share sheet.
typedef PngShare = Future<void> Function(Uint8List png, String fileName);

/// Everything the screens need, passed down from [StudioApp].
class AppDeps {
  const AppDeps({
    required this.services,
    required this.store,
    required this.share,
  });

  final StudioServices services;
  final AppStore store;
  final PngShare share;
}
