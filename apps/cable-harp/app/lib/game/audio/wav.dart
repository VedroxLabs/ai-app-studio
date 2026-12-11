import 'dart:math' as math;
import 'dart:typed_data';

import '../engine/melody.dart';

/// Mono PCM samples in -1..1 at [sampleRate].
class PcmClip {
  PcmClip(this.samples, this.sampleRate);
  final Float32List samples;
  final int sampleRate;
}

/// Minimal WAV reader/writer for the studio's own pre-rendered notes
/// (8-bit unsigned or 16-bit signed PCM, mono). Pure Dart.
abstract final class Wav {
  static PcmClip decode(Uint8List bytes) {
    final b = ByteData.sublistView(bytes);
    if (bytes.length < 12 ||
        String.fromCharCodes(bytes, 0, 4) != 'RIFF' ||
        String.fromCharCodes(bytes, 8, 12) != 'WAVE') {
      throw const FormatException('not a WAV file');
    }
    var p = 12;
    var channels = 1;
    var rate = 22050;
    var bits = 8;
    while (p + 8 <= bytes.length) {
      final id = String.fromCharCodes(bytes, p, p + 4);
      final size = b.getUint32(p + 4, Endian.little);
      final body = p + 8;
      if (id == 'fmt ') {
        final format = b.getUint16(body, Endian.little);
        if (format != 1) throw const FormatException('not PCM');
        channels = b.getUint16(body + 2, Endian.little);
        rate = b.getUint32(body + 4, Endian.little);
        bits = b.getUint16(body + 14, Endian.little);
      } else if (id == 'data') {
        final end = math.min(bytes.length, body + size);
        final step = channels * (bits ~/ 8);
        final n = (end - body) ~/ step;
        final out = Float32List(n);
        for (var i = 0; i < n; i++) {
          final o = body + i * step;
          out[i] = bits == 8
              ? (bytes[o] - 128) / 128.0
              : b.getInt16(o, Endian.little) / 32768.0;
        }
        return PcmClip(out, rate);
      }
      p = body + size + (size & 1);
    }
    throw const FormatException('no data chunk');
  }

  /// 16-bit mono PCM WAV.
  static Uint8List encode16(Float32List samples, int sampleRate) {
    final n = samples.length;
    final out = ByteData(44 + n * 2);
    void str(int o, String s) {
      for (var i = 0; i < s.length; i++) {
        out.setUint8(o + i, s.codeUnitAt(i));
      }
    }

    str(0, 'RIFF');
    out.setUint32(4, 36 + n * 2, Endian.little);
    str(8, 'WAVE');
    str(12, 'fmt ');
    out.setUint32(16, 16, Endian.little);
    out.setUint16(20, 1, Endian.little);
    out.setUint16(22, 1, Endian.little);
    out.setUint32(24, sampleRate, Endian.little);
    out.setUint32(28, sampleRate * 2, Endian.little);
    out.setUint16(32, 2, Endian.little);
    out.setUint16(34, 16, Endian.little);
    str(36, 'data');
    out.setUint32(40, n * 2, Endian.little);
    for (var i = 0; i < n; i++) {
      final v = (samples[i].clamp(-1.0, 1.0) * 32767).round();
      out.setInt16(44 + i * 2, v, Endian.little);
    }
    return out.buffer.asUint8List();
  }
}

/// Mixes a melody from the same pre-rendered note WAVs the game plays
/// (spec: "Dart mix of the same note WAVs", no runtime synth) into one
/// 16-bit WAV of at most [maxSeconds].
abstract final class MelodyMixer {
  static const double maxSeconds = 30;

  /// [clip] returns the decoded clip for a file name (pluck_/chord_).
  static Uint8List mix(
    Melody m,
    PcmClip Function(String file) clip, {
    int sampleRate = 22050,
  }) {
    final times = m.playTimes();
    var end = 0.5;
    for (var i = 0; i < m.notes.length; i++) {
      if (!m.notes[i].rest) end = math.max(end, times[i] + 0.6);
    }
    final seconds = math.min(end, maxSeconds);
    final buf = Float32List((seconds * sampleRate).ceil());
    void add(PcmClip c, double at) {
      final start = (at * sampleRate).round();
      final ratio = c.sampleRate / sampleRate;
      for (var i = 0; start + i < buf.length; i++) {
        final s = (i * ratio).floor();
        if (s >= c.samples.length) break;
        buf[start + i] += c.samples[s];
      }
    }

    for (var i = 0; i < m.notes.length; i++) {
      final n = m.notes[i];
      if (n.rest || times[i] >= seconds) continue;
      add(clip(m.mode.pluckFile(n.degree)), times[i]);
      if (n.clean) add(clip(m.mode.chordFile(n.degree)), times[i]);
    }
    // Normalise only if the mix would clip.
    var peak = 0.0;
    for (final v in buf) {
      if (v.abs() > peak) peak = v.abs();
    }
    if (peak > 0.98) {
      final k = 0.98 / peak;
      for (var i = 0; i < buf.length; i++) {
        buf[i] *= k;
      }
    }
    return Wav.encode16(buf, sampleRate);
  }
}
