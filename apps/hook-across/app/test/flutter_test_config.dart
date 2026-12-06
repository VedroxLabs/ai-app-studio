import 'dart:async';

import 'support/harness.dart';

/// Every test file gets a temporary folder for saved pattern bodies, so no
/// test needs path_provider's platform plugin.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  useTempPatternsDirectory();
  await testMain();
}
