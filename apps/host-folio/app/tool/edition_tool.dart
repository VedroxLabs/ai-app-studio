// Host Folio edition code signing tool (spec "Edition codes"; U4, HF-6 to
// HF-8). Pure Dart. Holds no key: the private key lives in a file the Founder
// keeps OUTSIDE the repository (F-19). Never commit a key file; the repo
// refuses *.hfkey / *.pem (scripts/validate_repo.py, .gitignore).
//
// Usage (from apps/host-folio/app):
//   dart run tool/edition_tool.dart keygen --out <dir outside the repo> [--test]
//   dart run tool/edition_tool.dart public --key <dir>/host-folio-edition.hfkey
//   dart run tool/edition_tool.dart issue --key <file> founding --number 47
//   dart run tool/edition_tool.dart issue --key <file> guest --number 47
//   dart run tool/edition_tool.dart issue --key <file> review
//   dart run tool/edition_tool.dart check-release '<EDITION_PUBLIC_KEY value>'
//
// `issue` refuses Founding numbers outside 1-300, any reuse, a third Guest
// code for a number and a sixth Review code. It appends numbers and dates only
// (never recipients) to issuance-log.csv next to the key. Copy that
// numbers-only log to studio/decisions/ when codes are issued.
import 'dart:convert';
import 'dart:io';

import 'package:host_folio/features/edition/edition_code.dart';

const keyFileName = 'host-folio-edition.hfkey';
const logFileName = 'issuance-log.csv';
const testKeysFile = 'tool/edition_test_keys.txt';

Never _fail(String message) {
  stderr.writeln(message);
  exit(2);
}

/// True when [path] is inside a git working tree (the studio repo or any
/// other): key files must never be created there.
bool insideRepo(String path) {
  var dir = Directory(File(path).absolute.path);
  if (!dir.existsSync()) dir = dir.parent;
  while (true) {
    if (Directory('${dir.path}/.git').existsSync() ||
        File('${dir.path}/.git').existsSync()) {
      return true;
    }
    final parent = dir.parent;
    if (parent.path == dir.path) return false;
    dir = parent;
  }
}

String? _opt(List<String> args, String name) {
  final i = args.indexOf(name);
  if (i < 0 || i + 1 >= args.length) return null;
  return args[i + 1];
}

/// The first argument that is neither an option nor an option's value.
String _positional(List<String> args) {
  for (var i = 0; i < args.length; i++) {
    if (args[i].startsWith('--')) {
      i++; // skip the value
      continue;
    }
    return args[i];
  }
  return '';
}

String _today() => DateTime.now().toUtc().toIso8601String().substring(0, 10);

Set<String> loadTestFingerprints([String path = testKeysFile]) {
  final f = File(path);
  if (!f.existsSync()) return {};
  return f
      .readAsLinesSync()
      .map((l) => l.trim())
      .where((l) => l.isNotEmpty && !l.startsWith('#'))
      .toSet();
}

Future<(EditionSigner, bool, File)> _loadKey(String? path) async {
  if (path == null) _fail('Missing --key <file>.');
  final file = File(path);
  if (!file.existsSync()) _fail('No key file at $path.');
  if (insideRepo(file.path)) {
    _fail('Refused: the key file is inside a git repository. Move it out.');
  }
  final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
  final seed = base64Decode(json['seed'] as String);
  return (await EditionSigner.fromSeed(seed), json['test'] == true, file);
}

Future<void> main(List<String> args) async {
  if (args.isEmpty) _fail('Commands: keygen, public, issue, check-release.');
  switch (args.first) {
    case 'keygen':
      final out = _opt(args, '--out') ?? _fail('Missing --out <dir>.');
      final isTest = args.contains('--test');
      final dir = Directory(out);
      if (insideRepo(dir.path)) {
        _fail(
          'Refused: $out is inside a git repository. Generate keys outside '
          'the repo (for tests: a temp dir).',
        );
      }
      dir.createSync(recursive: true);
      final keyFile = File('${dir.path}/$keyFileName');
      if (keyFile.existsSync()) _fail('Refused: ${keyFile.path} exists.');
      final (signer, seed) = await EditionSigner.generate();
      keyFile.writeAsStringSync(
        jsonEncode({
          'format': 'host-folio-edition-key',
          'test': isTest,
          'created': _today(),
          'seed': base64Encode(seed),
        }),
      );
      if (!Platform.isWindows) {
        await Process.run('chmod', ['600', keyFile.path]);
      }
      final log = File('${dir.path}/$logFileName');
      if (!log.existsSync()) log.writeAsStringSync('date,type,number,guest\n');
      final pk = await signer.publicKey(isTest: isTest);
      stdout.writeln(
        'Private key: ${keyFile.path} (keep offline, never commit)',
      );
      stdout.writeln('EDITION_PUBLIC_KEY=${pk.defineValue}');
      stdout.writeln('fingerprint: ${pk.fingerprint}');
      if (isTest) {
        stdout.writeln(
          'Test key. To make release builds refuse it, add the fingerprint '
          'to $testKeysFile.',
        );
      }
    case 'public':
      final (signer, isTest, _) = await _loadKey(_opt(args, '--key'));
      final pk = await signer.publicKey(isTest: isTest);
      stdout.writeln('EDITION_PUBLIC_KEY=${pk.defineValue}');
      stdout.writeln('fingerprint: ${pk.fingerprint}');
    case 'issue':
      final (signer, _, keyFile) = await _loadKey(_opt(args, '--key'));
      final logFile = File('${keyFile.parent.path}/$logFileName');
      final entries = logFile.existsSync()
          ? logFile
                .readAsLinesSync()
                .map(IssuanceEntry.parse)
                .whereType<IssuanceEntry>()
                .toList()
          : <IssuanceEntry>[];
      final issuer = EditionIssuer(signer, entries);
      final kind = _positional(args.skip(1).toList());
      final before = issuer.log.length;
      final number = int.tryParse(_opt(args, '--number') ?? '');
      try {
        final String out = switch (kind) {
          'founding' => await issuer.issueFounding(
            number ?? _fail('Missing --number.'),
            _today(),
          ),
          'guest' => await issuer.issueGuest(
            number ?? _fail('Missing --number.'),
            _today(),
          ),
          'review' => await issuer.issueReview(_today()),
          _ => _fail('issue founding|guest|review'),
        };
        if (!logFile.existsSync()) {
          logFile.writeAsStringSync('date,type,number,guest\n');
        }
        logFile.writeAsStringSync(
          issuer.log.skip(before).map((e) => '${e.toCsv()}\n').join(),
          mode: FileMode.append,
        );
        stdout.writeln(out);
      } on RangeError catch (e) {
        _fail(e.message.toString());
      } on StateError catch (e) {
        _fail(e.message);
      }
    case 'check-release':
      final value = args.length > 1 ? args[1] : '';
      final problem = releaseKeyProblem(value, loadTestFingerprints());
      if (problem != null) _fail('Release build refused: $problem');
      stdout.writeln('OK: real edition public key.');
    default:
      _fail('Unknown command ${args.first}.');
  }
}
