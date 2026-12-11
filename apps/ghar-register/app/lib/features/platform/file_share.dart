import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Shares a file the app made (Hisaab card PNG, year PDF) through the system
/// chooser (compliance GR-7): the file is written to the app cache, handed
/// over through share_plus's FileProvider URI, and deleted afterwards. No
/// MediaStore, no storage permission, no specific messenger.
abstract class FileSharer {
  Future<void> shareFile(File file, {required String mimeType});
}

class SystemFileSharer implements FileSharer {
  @override
  Future<void> shareFile(File file, {required String mimeType}) async {
    await SharePlus.instance.share(
      ShareParams(files: [XFile(file.path, mimeType: mimeType)]),
    );
  }
}

/// Writes [bytes] to a cache file, shares it and always deletes it.
Future<void> shareBytes({
  required FileSharer sharer,
  required Future<Directory> Function() cacheDir,
  required Uint8List bytes,
  required String fileName,
  required String mimeType,
}) async {
  final dir = await cacheDir();
  final file = File('${dir.path}/$fileName');
  await file.writeAsBytes(bytes, flush: true);
  try {
    await sharer.shareFile(file, mimeType: mimeType);
  } catch (e) {
    debugPrint('Share failed: $e');
    rethrow;
  } finally {
    if (await file.exists()) await file.delete();
  }
}

Future<Directory> appCacheDir() => getTemporaryDirectory();
