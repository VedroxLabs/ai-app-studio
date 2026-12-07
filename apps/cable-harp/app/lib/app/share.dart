import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

import '../game/audio/wav.dart';
import '../game/engine/melody.dart';
import 'strings.dart';

/// Shares a melody as a WAV through the Android share sheet. The file is
/// mixed in Dart from the bundled note WAVs and handed to share_plus, which
/// writes it to the app cache; nothing is uploaded by us and no permission
/// is needed.
abstract class MelodySharer {
  Future<bool> share(Melody m);
}

class SystemMelodySharer implements MelodySharer {
  const SystemMelodySharer({this.bundle});

  final AssetBundle? bundle;

  /// Mixes [m] into WAV bytes from the bundled notes.
  static Future<Uint8List> wavBytes(Melody m, AssetBundle bundle) async {
    final clips = <String, PcmClip>{};
    for (final n in m.notes) {
      if (n.rest) continue;
      for (final f in [
        m.mode.pluckFile(n.degree),
        if (n.clean) m.mode.chordFile(n.degree),
      ]) {
        if (clips.containsKey(f)) continue;
        final data = await bundle.load('assets/audio/$f');
        clips[f] = Wav.decode(data.buffer.asUint8List());
      }
    }
    return MelodyMixer.mix(m, (f) => clips[f]!);
  }

  @override
  Future<bool> share(Melody m) async {
    try {
      final bytes = await wavBytes(m, bundle ?? rootBundle);
      final name =
          'cable-harp-${m.name.replaceAll(RegExp(r'[^A-Za-z0-9]+'), '-').toLowerCase()}.wav';
      final r = await SharePlus.instance.share(
        ShareParams(
          files: [XFile.fromData(bytes, mimeType: 'audio/wav', name: name)],
          fileNameOverrides: [name],
          subject: Strings.shareSubject,
        ),
      );
      return r.status != ShareResultStatus.unavailable;
    } catch (_) {
      return false;
    }
  }
}
