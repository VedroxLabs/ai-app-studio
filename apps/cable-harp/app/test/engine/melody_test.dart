// AC 4 and AC 7: melodies are note events from play (or seeded phrases),
// Keep caps at 20, replay matches the run's events, Share WAV is a
// standard WAV of at most 30 s mixed from the bundled notes.
import 'dart:typed_data';

import 'package:cable_harp/app/share.dart';
import 'package:cable_harp/features/progress/progress_store.dart';
import 'package:cable_harp/game/audio/game_audio.dart';
import 'package:cable_harp/game/audio/melody_player.dart';
import 'package:cable_harp/game/audio/wav.dart';
import 'package:cable_harp/game/engine/melody.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:fake_async/fake_async.dart';
import 'package:flutter_test/flutter_test.dart';

import '../support/disk_bundle.dart';
import '../support/helpers.dart';

int le32(Uint8List b, int o) =>
    ByteData.sublistView(b).getUint32(o, Endian.little);
int le16(Uint8List b, int o) =>
    ByteData.sublistView(b).getUint16(o, Endian.little);

void main() {
  setUp(freshPrefs);

  test('JSON round trip keeps every note event', () {
    final m = sampleMelody();
    final back = Melody.fromJson(m.toJson());
    expect(back.notes, m.notes);
    expect(back.mode, m.mode);
    expect(back.name, m.name);
    expect(back.noteCount, 3);
  });

  test('Keep caps at 20 melodies; rename and delete persist', () async {
    final store = await ProgressStore.load();
    for (var i = 0; i < 20; i++) {
      expect(await store.keepMelody(sampleMelody('m$i')), isTrue);
    }
    expect(store.melodiesFull, isTrue);
    expect(await store.keepMelody(sampleMelody('extra')), isFalse);
    expect(store.melodies.length, 20);
    await store.renameMelody(3, 'Harbour lights');
    await store.deleteMelody(0);
    final again = await ProgressStore.load();
    expect(again.melodies.length, 19);
    expect(again.melodies[2].name, 'Harbour lights');
    expect(again.melodies.first.notes, sampleMelody().notes);
  });

  test('replay plays exactly the run\'s note events, in order', () {
    final audio = RecordingAudio();
    final m = sampleMelody();
    fakeAsync((async) {
      final p = MelodyPlayer(audio)..play(m);
      async.elapse(const Duration(seconds: 10));
      expect(p.current.value, -1);
      p.dispose();
    });
    expect(audio.plucks, [
      (ScaleMode.pentatonic, 4, false),
      (ScaleMode.pentatonic, 6, true),
      (ScaleMode.pentatonic, 9, false),
    ]);
  });

  test('replay keeps the run\'s timing, shortening only long hangs', () {
    final m = Melody(
      mode: ScaleMode.pentatonic,
      name: 'x',
      notes: const [
        NoteEvent(t: 1, degree: 1),
        NoteEvent(t: 1.5, degree: 2),
        NoteEvent(t: 9, degree: 3),
      ],
    );
    final t = m.playTimes();
    expect(t[1] - t[0], closeTo(0.5, 1e-9));
    expect(t[2] - t[1], closeTo(2 * 60 / 92, 1e-9));
  });

  test('the title whistle plays a melody one octave above its plucks', () {
    final audio = RecordingAudio();
    final m = sampleMelody();
    fakeAsync((async) {
      final p = MelodyPlayer(audio)..play(m, whistled: true);
      async.elapse(const Duration(seconds: 10));
      p.dispose();
    });
    expect(audio.whistles, [
      for (final n in m.notes.where((n) => !n.rest))
        m.mode.midi(n.degree) + 12 - 60,
    ]);
    expect(audio.plucks, isEmpty);
  });

  test('seeded phrases are generated, in key, and differ by seed', () {
    final a = Melody.seeded(1);
    final b = Melody.seeded(2);
    expect(a.notes.map((n) => n.degree), isNot(b.notes.map((n) => n.degree)));
    expect(Melody.seeded(1).notes, a.notes);
    for (final n in a.notes) {
      expect(a.mode.inScale(a.mode.midi(n.degree)), isTrue);
    }
  });

  test(
    'Share WAV: standard 16-bit mono PCM, mixed from the note WAVs',
    () async {
      final bytes = await SystemMelodySharer.wavBytes(
        sampleMelody(),
        DiskBundle(),
      );
      expect(String.fromCharCodes(bytes, 0, 4), 'RIFF');
      expect(String.fromCharCodes(bytes, 8, 12), 'WAVE');
      expect(le16(bytes, 20), 1); // PCM
      expect(le16(bytes, 22), 1); // mono
      expect(le32(bytes, 24), 22050);
      expect(le16(bytes, 34), 16);
      expect(le32(bytes, 4), bytes.length - 8);
      final clip = Wav.decode(bytes);
      final seconds = clip.samples.length / clip.sampleRate;
      expect(seconds, inInclusiveRange(2.0, 30.0));
      // Sound exactly where the first note starts (0.25 s lead).
      var energy = 0.0;
      for (var i = (0.26 * 22050).round(); i < (0.4 * 22050).round(); i++) {
        energy += clip.samples[i].abs();
      }
      expect(energy, greaterThan(10));
    },
  );

  test('Share WAV never runs past 30 s', () async {
    final long = Melody(
      mode: ScaleMode.mixolydian,
      name: 'long',
      notes: [
        for (var i = 0; i < 120; i++)
          NoteEvent(t: i * 1.2, degree: i % 21, clean: i.isEven),
      ],
    );
    final bytes = await SystemMelodySharer.wavBytes(long, DiskBundle());
    final clip = Wav.decode(bytes);
    expect(clip.samples.length / clip.sampleRate, lessThanOrEqualTo(30.0));
  });

  test('every pluck, chord and whistle file the game asks for exists', () {
    final audio = <String>{
      for (final m in ScaleMode.values)
        for (var d = 0; d < m.noteCount; d++) ...[
          m.pluckFile(d),
          m.chordFile(d),
        ],
      for (var i = 0; i < ScaleMode.whistleCount; i++) ScaleMode.whistleFile(i),
      for (final m in ScaleMode.values) m.loopFile,
      for (final s in Sfx.values) s.file,
    };
    for (final f in audio) {
      expect(DiskBundle().load('assets/audio/$f'), completes, reason: f);
    }
  });
}
