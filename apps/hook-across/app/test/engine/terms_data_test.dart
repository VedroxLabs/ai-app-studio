import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';

import '../support/table.dart';

void main() {
  test('glossary has at least 60 rows', () {
    expect(table.glossary.length, greaterThanOrEqualTo(60));
  });

  test('at least 15 hook sizes', () {
    expect(table.hooks.length, greaterThanOrEqualTo(15));
  });

  test('every category has glossary rows', () {
    for (final c in TermCategory.values) {
      expect(table.glossary.where((r) => r.category == c), isNotEmpty);
    }
  });

  test('ids are unique', () {
    final ids = table.glossary.map((r) => r.id).toList();
    expect(ids.toSet().length, ids.length);
  });

  test('no form is listed twice on either side', () {
    expect(Converter(table, Dialect.uk).duplicates, isEmpty);
    expect(Converter(table, Dialect.us).duplicates, isEmpty);
  });

  test('converting entries pair up one-to-one', () {
    for (final e in table.entries.where(
      (e) => e.convert && e.ambiguous == null,
    )) {
      expect(e.uk.length, e.us.length, reason: e.id);
    }
  });

  test('detection lists match the spec', () {
    expect(table.detectUs, [
      'sc',
      'single crochet',
      'hdc',
      'half double crochet',
      'skip',
      'yo',
      'yarn over',
      'gauge',
      'bind off',
      'stockinette',
    ]);
    expect(table.detectUk, [
      'htr',
      'half treble',
      'miss',
      'yrh',
      'yarn round hook',
      'tension',
      'cast off',
      'stocking stitch',
    ]);
    expect(table.detectShared, [
      'dc',
      'tr',
      'dtr',
      'ch',
      'ss',
      'sl st',
      'treble',
      'double crochet',
    ]);
  });

  test('moss stitch is glossary-only', () {
    final moss = table.entries.singleWhere((e) => e.id == 'moss');
    expect(moss.convert, isFalse);
  });

  test('every row has a note in our own words, except plain hook sizes', () {
    for (final r in table.glossary.where(
      (r) => r.category != TermCategory.hooks,
    )) {
      expect(r.note.trim(), isNotEmpty, reason: r.id);
    }
  });

  test('search matches UK, US and note text', () {
    final rows = table.glossary;
    expect(
      rows.where((r) => r.matches('htr')).map((r) => r.id),
      contains('htr_hdc'),
    );
    expect(
      rows.where((r) => r.matches('HDC')).map((r) => r.id),
      contains('htr_hdc'),
    );
    expect(
      rows.where((r) => r.matches('H-8')).map((r) => r.id),
      contains('hook_5'),
    );
  });
}
