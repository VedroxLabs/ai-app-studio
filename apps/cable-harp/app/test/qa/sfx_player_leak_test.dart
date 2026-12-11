// QA gate appendix (D1): every native audio player the game creates for a
// sound effect must be released again. Counts audioplayers' platform calls.
import 'dart:io';

import 'package:cable_harp/game/audio/game_audio.dart';
import 'package:cable_harp/game/audio/wav.dart';
import 'package:cable_harp/game/engine/modes.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final created = <String>{};
  final released = <String>{};
  final started = <String>[];

  setUp(() {
    created.clear();
    released.clear();
    started.clear();
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers'),
      (call) async {
        final id = (call.arguments as Map?)?['playerId'] as String?;
        if (call.method == 'create' && id != null) {
          created.add(id);
          messenger.setMockMethodCallHandler(
            MethodChannel('xyz.luan/audioplayers/events/$id'),
            (_) async => null,
          );
        }
        if (call.method.startsWith('setSource') && id != null) {
          Future<void>.delayed(Duration.zero, () {
            messenger.handlePlatformMessage(
              'xyz.luan/audioplayers/events/$id',
              const StandardMethodCodec().encodeSuccessEnvelope({
                'event': 'audio.onPrepared',
                'value': true,
              }),
              (_) {},
            );
          });
        }
        if (call.method == 'resume' && id != null) started.add(id);
        if ((call.method == 'dispose' || call.method == 'release') &&
            id != null) {
          released.add(id);
        }
        return call.method == 'getDuration' ? 300 : null;
      },
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('xyz.luan/audioplayers.global'),
      (_) async => null,
    );
    messenger.setMockMethodCallHandler(
      const MethodChannel('plugins.flutter.io/path_provider'),
      (_) async => '/tmp',
    );
  });

  test('sound effects do not leak native players', () async {
    final audio = FlameGameAudio(musicOn: () => true, sfxOn: () => true);
    await audio.prepareMode(ScaleMode.pentatonic);
    final pooled = created.length;
    // 50 catches: grab + release sound each, as CableHarpGame plays them.
    for (var i = 0; i < 50; i++) {
      audio.play(Sfx.grab);
      audio.play(Sfx.release);
      await Future<void>.delayed(const Duration(milliseconds: 20));
    }
    await Future<void>.delayed(const Duration(seconds: 3));
    final sfxPlayers = created.length - pooled;
    final stillHeld = created.difference(released).length - pooled;
    // ignore: avoid_print
    print(
      'pool players $pooled, sfx players created $sfxPlayers, '
      'sfx players never released $stillHeld',
    );
    expect(
      stillHeld,
      lessThanOrEqualTo(Sfx.values.length),
      reason: 'one player per catch sound is created and never released',
    );
  });

  test(
    'preloaded SFX, UI and whistle create no players at play time',
    () async {
      final audio = FlameGameAudio(musicOn: () => true, sfxOn: () => true);
      await audio.preload();
      await audio.prepareMode(ScaleMode.pentatonic);
      final pooled = created.length;
      expect(pooled, greaterThan(0));
      for (var i = 0; i < 50; i++) {
        audio.play(Sfx.grab);
        audio.play(Sfx.release);
        audio.play(Sfx.uiTap);
        audio.whistle(i % ScaleMode.whistleCount);
        audio.pluck(ScaleMode.pentatonic, i % 5, chord: true);
        await Future<void>.delayed(const Duration(milliseconds: 20));
      }
      await Future<void>.delayed(const Duration(seconds: 2));
      expect(created.length, pooled, reason: 'no player created at play time');
      expect(started.length, 300, reason: 'every sound actually started');
      expect(audio.oneShotsAlive, 0);
    },
  );

  test('a catch before the pools load does not leak', () async {
    final audio = FlameGameAudio(musicOn: () => true, sfxOn: () => true);
    // Pluck + chord + SFX before prepareMode / preload have run.
    for (var i = 0; i < 20; i++) {
      audio.pluck(ScaleMode.dorian, i % 5, chord: true);
      audio.play(Sfx.grab);
      audio.whistle(i);
    }
    await Future<void>.delayed(const Duration(seconds: 2));
    expect(created.difference(released), isEmpty);
    expect(audio.oneShotsAlive, 0);
  });

  test('Sfx clip lengths match the WAV assets', () {
    for (final s in Sfx.values) {
      final c = Wav.decode(File('assets/audio/${s.file}').readAsBytesSync());
      final ms = c.samples.length * 1000 / c.sampleRate;
      expect((ms - s.clipMs).abs(), lessThan(5), reason: s.file);
    }
  });
}
