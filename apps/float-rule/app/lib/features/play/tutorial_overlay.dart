import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/stitch_palette.dart';
import '../common/knit_widgets.dart';

/// One-rule tutorial card over the chart (levels 1-5, 21, 41, and the
/// help button).
class TutorialOverlay extends StatelessWidget {
  const TutorialOverlay({
    super.key,
    required this.tutorial,
    required this.palette,
    required this.onClose,
  });

  final Tutorial tutorial;
  final StitchPalette palette;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Positioned.fill(
      child: ColoredBox(
        color: const Color(0x99000000),
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              key: const Key('tutorial'),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(tutorial.title, style: text.titleLarge),
                    const SizedBox(height: 16),
                    DemoRow(tutorial: tutorial, palette: palette),
                    const SizedBox(height: 16),
                    Text(tutorial.body, style: text.bodyLarge),
                    const SizedBox(height: 20),
                    Align(
                      alignment: Alignment.centerRight,
                      child: FilledButton(
                        key: const Key('got-it'),
                        onPressed: onClose,
                        child: const Text(Strings.gotIt),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
