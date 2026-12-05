import 'dart:convert';
import 'dart:io';

import 'package:hook_across/features/engine/engine.dart';

/// The shipped term table, read straight from assets/terms.json.
final TermTable table = TermTable.fromJson(
  jsonDecode(File('assets/terms.json').readAsStringSync())
      as Map<String, dynamic>,
);

final Engine engine = Engine(table);

String examplePattern() =>
    File('assets/example_pattern.txt').readAsStringSync();

String toUs(String uk) => engine.convert(uk, Dialect.uk).output;
String toUk(String us) => engine.convert(us, Dialect.us).output;
