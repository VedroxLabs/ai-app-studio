import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

/// Saving and opening files without any storage permission: the Storage
/// Access Framework (ACTION_CREATE_DOCUMENT / ACTION_OPEN_DOCUMENT, see
/// MainActivity.kt) or the system share sheet.
class FileExport {
  const FileExport();

  static const _channel = MethodChannel('host_folio/files');

  /// Lets the user pick where to save. True when written.
  Future<bool> saveDocument(
    String name,
    String mimeType,
    Uint8List bytes,
  ) async {
    final ok = await _channel.invokeMethod<bool>('createDocument', {
      'name': name,
      'mime': mimeType,
      'bytes': bytes,
    });
    return ok ?? false;
  }

  /// Lets the user pick a file to open. Null when cancelled.
  Future<Uint8List?> openDocument() =>
      _channel.invokeMethod<Uint8List>('openDocument');

  /// Opens the share sheet with a file.
  Future<void> shareFile(String name, String mimeType, Uint8List bytes) async {
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile.fromData(bytes, name: name, mimeType: mimeType)],
        fileNameOverrides: [name],
      ),
    );
  }

  /// Opens the share sheet with text (Guest codes).
  Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }
}
