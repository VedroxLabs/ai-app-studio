/// Detection + conversion facade, with off-isolate processing for long
/// inputs (spec "Limits & performance").
library;

import 'dart:isolate';

import 'converter.dart';
import 'detector.dart';
import 'terms.dart';

export 'converter.dart';
export 'detector.dart';
export 'terms.dart';

class Engine {
  Engine(this.table) : _detector = Detector(table);

  /// Input limit in characters. Longer input is refused, never truncated.
  static const int maxChars = 50000;

  /// Inputs longer than this are processed off the UI isolate.
  static const int isolateThreshold = 10000;

  final TermTable table;
  final Detector _detector;
  late final Converter _toUk = Converter(table, Dialect.us);
  late final Converter _toUs = Converter(table, Dialect.uk);

  Detection detect(String text) => _detector.detect(text);

  /// Converts [text] written in [from] to the other dialect.
  Conversion convert(String text, Dialect from) =>
      (from == Dialect.us ? _toUk : _toUs).convert(text);

  /// [detect], in a background isolate when [text] is long.
  Future<Detection> detectAsync(String text) {
    if (text.length <= isolateThreshold) {
      return Future.value(detect(text));
    }
    final table = this.table;
    return Isolate.run(() => Detector(table).detect(text));
  }

  /// [convert], in a background isolate when [text] is long.
  Future<Conversion> convertAsync(String text, Dialect from) {
    if (text.length <= isolateThreshold) {
      return Future.value(convert(text, from));
    }
    final table = this.table;
    return Isolate.run(() => Converter(table, from).convert(text));
  }
}
