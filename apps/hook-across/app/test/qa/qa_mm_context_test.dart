// QA (attempt 2): D3 residuals (D8). Hook context must not leak across a
// sentence, or past a non-hook noun right next to the size.
import 'package:flutter_test/flutter_test.dart';

import '../support/table.dart';

void main() {
  test('D8: a sentence end stops a list of hook sizes', () {
    expect(
      toUs('Hooks: 4 mm, 5 mm and 6 mm. Eyes: 9 mm.'),
      'Hooks: 4 mm (G-6), 5 mm (H-8) and 6 mm (J-10). Eyes: 9 mm.',
    );
  });

  test('D8: a non-hook noun next to the size wins over a nearby "hook"', () {
    expect(
      toUs('Use a 4 mm hook to attach 9 mm safety eyes.'),
      'Use a 4 mm (G-6) hook to attach 9 mm safety eyes.',
    );
    expect(toUs('Hook 5mm; eyes 6mm'), 'Hook 5mm (H-8); eyes 6mm');
  });

  test('hook sizes in the same layouts still convert', () {
    expect(
      toUs('Hooks: 4 mm, 5 mm and 6 mm.'),
      'Hooks: 4 mm (G-6), 5 mm (H-8) and 6 mm (J-10).',
    );
    expect(
      toUs('You will need a 5 mm and a 6 mm hook.'),
      'You will need a 5 mm (H-8) and a 6 mm (J-10) hook.',
    );
    expect(
      toUs('Materials:\n4 mm hook\n9 mm safety eyes\n6 mm'),
      'Materials:\n4 mm (G-6) hook\n9 mm safety eyes\n6 mm (J-10)',
    );
  });
}
