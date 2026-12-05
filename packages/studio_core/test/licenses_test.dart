import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

// The licence text itself is tested in packages/studio_base.
void main() {
  // Runs first, in a fresh isolate: proves apps that only call
  // StudioBootstrap.run() (no registerStudioLicenses() in main) are covered.
  test('StudioBootstrap.run registers the Material Icons licence', () async {
    Future<int> count() async => (await LicenseRegistry.licenses.toList())
        .where((e) => e.packages.contains(materialIconsLicensePackage))
        .length;
    expect(await count(), 0);
    await StudioBootstrap(fakeStudioServices()).run();
    expect(await count(), 1);
  });

  test('studio_core re-exports studio_base for existing apps', () {
    final services = fakeStudioServices();
    expect(services, isA<StudioBaseServices>());
    expect(services.session, isA<FakeSessionTracker>());
    expect(services.analytics, isA<RecordingAnalyticsService>());
    expect(materialIconsLicenseText, isNotEmpty);
  });
}
