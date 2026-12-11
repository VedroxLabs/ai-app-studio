// QA (attempt 2): a second MainActivity must not lose saved patterns (D7).
//
// MainActivity is `singleTop` with `taskAffinity=""`. A share from another
// app (Chrome, a PDF reader) starts the target activity in the *sender's*
// task unless the sender adds FLAG_ACTIVITY_NEW_TASK, and `singleTop` only
// reuses an instance at the top of that task. So with Hook Across already
// open in its own task, a share usually creates a second MainActivity with
// its own FlutterEngine, its own shared_preferences cache and its own
// AppStore index, in the same process.
//
// Each AppStore writes its whole in-memory index on save, rename and delete.
// A save in one instance therefore drops a pattern saved by the other, and
// the next cold start deletes that pattern's body file as an orphan.
//
// Acceptance: either MainActivity is single-instance (launchMode singleTask
// or singleInstance, so shares arrive through onNewIntent), or AppStore
// re-reads and merges the stored index before every write. The test checks
// the manifest first; if the activity is not single-instance, it runs the
// two-engine scenario against AppStore.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hook_across/features/engine/engine.dart';
import 'package:hook_across/features/storage/app_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../support/harness.dart';
import '../support/table.dart';

bool _singleInstanceActivity() {
  final xml = File('android/app/src/main/AndroidManifest.xml')
      .readAsStringSync();
  final activity = RegExp(
    r'<activity\b[^>]*android:name="\.MainActivity"[^>]*>',
    dotAll: true,
  ).firstMatch(xml)!.group(0)!;
  final mode = RegExp(r'android:launchMode="(\w+)"')
      .firstMatch(activity)
      ?.group(1);
  return mode == 'singleTask' ||
      mode == 'singleInstance' ||
      mode == 'singleInstancePerTask';
}

/// A new engine in the same process: a fresh shared_preferences cache over
/// the same stored values, and a fresh AppStore over the same folder.
Future<AppStore> _newEngineStore() async {
  // ignore: invalid_use_of_visible_for_testing_member
  SharedPreferences.resetStatic();
  return AppStore.load();
}

Future<void> _save(AppStore s, String text) => s.save(
  title: text,
  conversion: engine.convert(text, Dialect.uk),
  detection: engine.detect(text),
);

void main() {
  setUp(resetPrefs);

  test('D7: two MainActivity instances cannot lose saved patterns', () async {
    if (_singleInstanceActivity()) {
      // One instance per process: shares arrive via onNewIntent. Covered by
      // app_test "shared text while running" and qa_share_intake_test.
      return;
    }
    final a = await _newEngineStore(); // the app, open in its own task
    await _save(a, 'X: 2 tr, miss 1');

    final b = await _newEngineStore(); // opened by a share from Chrome
    await _save(b, 'Y: 3 htr, miss 2');

    await _save(a, 'Z: dc in each st'); // back in the first instance
    await b.rename(b.patterns.first.id, 'Y renamed'); // and in the second

    final fresh = await _newEngineStore(); // next cold start
    final titles = fresh.patterns.map((p) => p.title).toSet();
    expect(
      titles,
      containsAll(['X: 2 tr, miss 1', 'Y renamed', 'Z: dc in each st']),
      reason: 'saved patterns lost: $titles',
    );
    for (final p in fresh.patterns) {
      expect(fresh.open(p.id), isNotNull, reason: '${p.title} has no body');
    }
  });
}
