import 'package:flutter_test/flutter_test.dart';
import 'package:baithak_voice/features/core/services.dart';
import 'package:baithak_voice/features/stories/story_card.dart';

void main() {
  testWidgets('picture card renders a 1080 x 1350 PNG', (tester) async {
    final bytes = await tester.runAsync(
      () => const CanvasCardRenderer().render(
        const CardData(
          question: 'What did the front door of your childhood home look like?',
          otherQuestion: 'आपके बचपन के घर का मुख्य दरवाज़ा कैसा दिखता था?',
          date: '7 December 2026',
          name: 'Kamla',
        ),
      ),
    );
    expect(bytes, isNotNull);
    expect(bytes!.sublist(0, 4), [0x89, 0x50, 0x4E, 0x47]);
    // PNG IHDR width and height.
    int be(int o) =>
        (bytes[o] << 24) |
        (bytes[o + 1] << 16) |
        (bytes[o + 2] << 8) |
        bytes[o + 3];
    expect(be(16), 1080);
    expect(be(20), 1350);
  });
}
