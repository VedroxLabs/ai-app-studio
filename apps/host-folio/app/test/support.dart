import 'dart:convert';
import 'dart:io';

import 'package:host_folio/features/data/folio_controller.dart';
import 'package:host_folio/features/data/folio_store.dart';
import 'package:host_folio/features/data/models.dart';
import 'package:host_folio/features/edition/edition_code.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

/// "Today" in tests: the sample's 12 Oct and 14 Nov dinners are past, the
/// 3 Jan dinner is planned.
const testToday = Day(2026, 12, 6);

Future<FolioStore> memoryStore() async {
  sqfliteFfiInit();
  return FolioStore.open(
    databaseFactoryFfiNoIsolate,
    inMemoryDatabasePath,
    singleInstance: false,
  );
}

Future<FolioController> newController({
  EditionVerifier? verifier,
  Day today = testToday,
}) async {
  final c = FolioController(
    store: await memoryStore(),
    verifier: verifier,
    today: () => today,
  );
  await c.load();
  return c;
}

Map<String, dynamic> sampleJson() =>
    jsonDecode(File('assets/sample/sample_table.json').readAsStringSync())
        as Map<String, dynamic>;

Future<FolioController> sampleController({EditionVerifier? verifier}) async {
  final c = await newController(verifier: verifier);
  await c.finishWelcome(initials: 'EV', crest: 'ring', sample: sampleJson());
  return c;
}
