import 'dart:async';

import 'support/harness.dart';

/// Every test file gets a fresh temporary data folder, so no test needs
/// path_provider's platform plugin.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  useTempDataDirectory();
  await testMain();
}
