// AC8 (pre-check boundaries 1 and 2): banned words never reach the UI.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const banned = ['float', 'tracker', 'increase', 'decrease'];

void expectClean(String what, String text) {
  final lower = text.toLowerCase();
  for (final w in banned) {
    expect(lower.contains(w), isFalse, reason: '"$w" found in $what');
  }
}

void main() {
  test('lib/strings.dart has none of the banned words', () {
    expectClean(
      'lib/strings.dart',
      File('lib/strings.dart').readAsStringSync(),
    );
  });

  test('assets/ has none of the banned words', () {
    final files = Directory('assets')
        .listSync(recursive: true)
        .whereType<File>()
        .toList();
    expect(files, isNotEmpty);
    for (final f in files) {
      expectClean(f.path, String.fromCharCodes(f.readAsBytesSync()));
    }
  });

  test('no Text literal outside lib/strings.dart', () {
    // All user-facing text goes through Strings: no Text('...') literals.
    final literal = RegExp(r'''Text\(\s*['"]''');
    for (final f in Directory('lib').listSync(recursive: true)) {
      if (f is! File || !f.path.endsWith('.dart')) continue;
      if (f.path.endsWith('strings.dart')) continue;
      expect(
        literal.hasMatch(f.readAsStringSync()),
        isFalse,
        reason: '${f.path} has a Text literal',
      );
    }
  });
}
