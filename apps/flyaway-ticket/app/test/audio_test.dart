// AC 12: every sound the game plays exists as a WAV in the chiptune.py
// format; music switches tempo only on loop boundaries; Music and SFX
// toggles and background pause are covered in app/screens_test.dart.
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:flyaway_ticket/game/audio/game_audio.dart';

({int rate, int bits, int channels, double seconds}) wav(String path) {
  final b = ByteData.sublistView(File(path).readAsBytesSync());
  expect(String.fromCharCodes(b.buffer.asUint8List(0, 4)), 'RIFF');
  final channels = b.getUint16(22, Endian.little);
  final rate = b.getUint32(24, Endian.little);
  final bits = b.getUint16(34, Endian.little);
  final dataLen = b.getUint32(40, Endian.little);
  return (
    rate: rate,
    bits: bits,
    channels: channels,
    seconds: dataLen / (rate * channels * bits / 8),
  );
}

void main() {
  test('every Sfx and music file is bundled: 8-bit 22.05 kHz mono', () {
    final files = [
      for (final s in Sfx.values) s.file,
      for (final t in Tempo.values) t.file,
    ];
    for (final f in files) {
      final w = wav('assets/audio/$f');
      expect(w.rate, 22050, reason: f);
      expect(w.bits, 8, reason: f);
      expect(w.channels, 1, reason: f);
    }
    // Nothing bundled that the game never plays.
    final bundled = Directory('assets/audio')
        .listSync()
        .map((e) => e.uri.pathSegments.last)
        .toSet();
    expect(bundled, files.toSet());
  });

  test('one tune at three tempos; loop lengths match the WAVs', () {
    for (final t in Tempo.values) {
      final w = wav('assets/audio/${t.file}');
      expect(w.seconds, closeTo(t.loopSeconds, 0.05), reason: t.file);
    }
    expect(Tempo.forGap(20), Tempo.calm);
    expect(Tempo.forGap(9.9), Tempo.close);
    expect(Tempo.forGap(3.9), Tempo.closer);
  });

  test('tempo changes only on a loop boundary', () {
    final seq = MusicSequencer();
    seq.wanted = Tempo.closer;
    var t = 0.0;
    Tempo? switched;
    double? at;
    while (t < 40 && switched == null) {
      switched = seq.tick(0.05);
      t += 0.05;
      if (switched != null) at = t;
    }
    expect(switched, Tempo.closer);
    expect(at, closeTo(Tempo.calm.loopSeconds, 0.06));
    // Wanting the same tempo never restarts it.
    seq.wanted = Tempo.closer;
    for (var i = 0; i < 1000; i++) {
      expect(seq.tick(0.05), isNull);
    }
  });

  test('SilentAudio is a no-op', () async {
    const a = SilentAudio();
    await a.preload();
    a
      ..play(Sfx.caught)
      ..startMusic()
      ..chaseTick(0.016, 3)
      ..pauseMusic()
      ..resumeMusic()
      ..stopMusic();
  });
}
