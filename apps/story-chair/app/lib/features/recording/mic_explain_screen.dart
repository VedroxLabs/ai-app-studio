import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../theme/bv_palette.dart';
import '../common/widgets.dart';
import '../core/app_scope.dart';

/// Screen 4 [SC-2]: full screen, no timer, no ad. Pops true for Continue,
/// false for Not now; Back counts as Not now.
class MicExplainScreen extends StatelessWidget {
  const MicExplainScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = Strings.of(context);
    AppScope.servicesOf(context).analytics.logScreen('mic_explain');
    return Scaffold(
      appBar: AppBar(title: Text(s.micExplainTitle)),
      body: PageBody(
        children: [
          const Center(
            child: GlyphIcon(
              Glyph.speak,
              key: Key('mic-explain-glyph'),
              size: 72,
              color: BvPalette.deepMaroon,
            ),
          ),
          gap24,
          Text(
            s.micExplainBody,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          gap16,
          Text(s.privacyLine),
          gap24,
          BigButton(
            label: s.continueLabel,
            primary: true,
            onPressed: () => Navigator.of(context).pop(true),
          ),
          gap16,
          BigButton(
            label: s.notNow,
            onPressed: () => Navigator.of(context).pop(false),
          ),
        ],
      ),
    );
  }
}
