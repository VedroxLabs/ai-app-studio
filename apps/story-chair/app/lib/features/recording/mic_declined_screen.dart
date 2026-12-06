import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';

/// Screen 7 [SC-4]: one calm explanation, "Open settings", "Back". The rest
/// of the app keeps working. No ad.
class MicDeclinedScreen extends StatelessWidget {
  const MicDeclinedScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(s.micDeclinedTitle)),
      body: PageBody(
        children: [
          Text(s.micDeclinedBody, style: Theme.of(context).textTheme.bodyLarge),
          gap24,
          BigButton(
            label: s.openSettings,
            primary: true,
            onPressed: () => AppScope.depsOf(context).mic.openSettings(),
          ),
          gap16,
          BigButton(
            label: s.back,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}
