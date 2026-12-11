import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';
import 'package:studio_core/testing.dart';

Widget _host(Widget child) => MaterialApp(home: Scaffold(body: child));

void main() {
  testWidgets('StudioSettingsTiles defaults to English labels', (tester) async {
    await tester.pumpWidget(
      _host(StudioSettingsTiles(services: fakeStudioServices(), appName: 'T')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Privacy policy'), findsOneWidget);
    expect(find.text('Open-source licences'), findsOneWidget);
  });

  testWidgets('StudioSettingsTiles passes custom labels through', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(
        StudioSettingsTiles(
          services: fakeStudioServices(),
          appName: 'T',
          labels: StudioSettingsLabels.hindi,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('गोपनीयता नीति'), findsOneWidget);
    expect(find.text('ओपन-सोर्स लाइसेंस'), findsOneWidget);
    expect(find.text('Privacy policy'), findsNothing);
  });
}
