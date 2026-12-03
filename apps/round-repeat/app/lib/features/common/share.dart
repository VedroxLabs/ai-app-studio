import 'dart:typed_data';

import 'package:share_plus/share_plus.dart';

/// Production [PngShare]: writes the PNG to the app's cache (share_plus does
/// this inside its own FileProvider) and opens the system share sheet. No
/// storage permission is involved; the user can pick "Save to Files/Drive".
Future<void> sharePng(Uint8List png, String fileName) async {
  await SharePlus.instance.share(
    ShareParams(
      files: [XFile.fromData(png, mimeType: 'image/png', name: fileName)],
      fileNameOverrides: [fileName],
    ),
  );
}
