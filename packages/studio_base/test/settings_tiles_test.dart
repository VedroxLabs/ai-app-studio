import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_base/studio_base.dart';
import 'package:studio_base/testing.dart';

Widget _host(Widget child) => MaterialApp(
  home: Scaffold(body: ListView(children: [child])),
);

void main() {
  testWidgets('ads-free tiles: policy and licences, no privacy options', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        StudioBaseSettingsTiles(
          services: fakeStudioBaseServices(),
          appName: 'Test App',
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
    expect(find.text('Privacy options'), findsNothing);
  });

  testWidgets('privacy options tile appears only when required', (
    tester,
  ) async {
    var taps = 0;
    await tester.pumpWidget(
      _host(
        StudioBaseSettingsTiles(
          services: fakeStudioBaseServices(),
          appName: 'Test App',
          isPrivacyOptionsRequired: () async => true,
          onPrivacyOptions: () async => taps++,
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('Privacy options'));
    expect(taps, 1);
  });
}
