import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

import '../engine/modes.dart';

/// Sound effects (assets/audio, pre-rendered by asset-art).
enum Sfx {
  grab('sfx_grab.wav'),
  release('sfx_release.wav'),
  tuck('sfx_tuck.wav'),
  fall('sfx_fall.wav'),
  lanyardCatch('sfx_lanyard_catch.wav'),
  reel('sfx_reel.wav'),
  gust('sfx_gust.wav'),
  cradleRoll('sfx_cradle_roll.wav'),
  spanClear('sfx_span_clear.wav'),
  star('sfx_star.wav'),
  keep('sfx_keep.wav'),
  share('sfx_share.wav'),
  delete('sfx_delete.wav'),
  uiTap('ui_tap.wav'),
  uiBack('ui_back.wav'),
  calibTick('calib_tick.wav');

  const Sfx(this.file);
  final String file;
}

/// All audio sits behind this one interface (docs/retro-audio.md, handoff
/// risk "keep audio behind one interface"), so a PCM-streaming backend can
/// replace [FlameGameAudio] if the latency check (spec AC 6) fails.
abstract class GameAudio {
  Future<void> preload();

  /// Loads the pluck and chord pools for [mode] (call before a span).
  Future<void> prepareMode(ScaleMode mode);

  /// A caught cable's note; [chord] adds the chord tone (clean catch).
  void pluck(ScaleMode mode, int degree, {bool chord = false});

  /// One title-whistle step (index = MIDI - 60).
  void whistle(int index);
  void play(Sfx sfx);

  /// Bass-and-drum loop of [mode].
  void startLoop(ScaleMode mode);
  void stopMusic();
  void pauseMusic();
  void resumeMusic();
}

class SilentAudio implements GameAudio {
  const SilentAudio();
  @override
  Future<void> preload() async {}
  @override
  Future<void> prepareMode(ScaleMode mode) async {}
  @override
  void pluck(ScaleMode mode, int degree, {bool chord = false}) {}
  @override
  void whistle(int index) {}
  @override
  void play(Sfx sfx) {}
  @override
  void startLoop(ScaleMode mode) {}
  @override
  void stopMusic() {}
  @override
  void pauseMusic() {}
  @override
  void resumeMusic() {}
}

/// flame_audio implementation. Notes are preloaded per mode into
/// low-latency [AudioPool]s (Android SoundPool); music uses
/// [FlameAudio.bgm], which pauses itself when the app goes to the
/// background. Respects the Music / SFX settings and never throws.
class FlameGameAudio implements GameAudio {
  FlameGameAudio({required this.musicOn, required this.sfxOn});

  final bool Function() musicOn;
  final bool Function() sfxOn;

  static const double _sfxVolume = 0.5;
  static const double _noteVolume = 0.8;
  static const double _chordVolume = 0.6;
  static const double _whistleVolume = 0.45;
  static const double _musicVolume = 0.5;

  /// Low-latency players do not report completion; stop them after this.
  static const Duration _noteLife = Duration(milliseconds: 480);

  ScaleMode? _poolMode;
  final List<AudioPool?> _plucks = [];
  final List<AudioPool?> _chords = [];
  bool _loaded = false;
  ScaleMode? _loopWanted;

  @override
  Future<void> preload() async {
    if (_loaded) return;
    _loaded = true;
    try {
      await FlameAudio.audioCache.loadAll([
        for (final s in Sfx.values) s.file,
        for (var i = 0; i < ScaleMode.whistleCount; i++)
          ScaleMode.whistleFile(i),
        for (final m in ScaleMode.values) m.loopFile,
      ]);
      await FlameAudio.bgm.initialize();
    } catch (e) {
      debugPrint('audio preload failed: $e');
    }
  }

  Future<AudioPool?> _pool(String file) async {
    try {
      return await AudioPool.create(
        source: AssetSource(file),
        audioCache: FlameAudio.audioCache,
        minPlayers: 1,
        maxPlayers: 3,
        playerMode: PlayerMode.lowLatency,
      );
    } catch (e) {
      debugPrint('pool $file failed: $e');
      return null;
    }
  }

  @override
  Future<void> prepareMode(ScaleMode mode) async {
    if (_poolMode == mode) return;
    for (final p in [..._plucks, ..._chords]) {
      p?.dispose().catchError((Object _) {});
    }
    _plucks.clear();
    _chords.clear();
    _poolMode = mode;
    for (var d = 0; d < mode.noteCount; d++) {
      _plucks.add(await _pool(mode.pluckFile(d)));
      _chords.add(await _pool(mode.chordFile(d)));
      if (_poolMode != mode) return; // switched meanwhile
    }
  }

  void _start(AudioPool? pool, String file, double volume) {
    if (pool == null) {
      FlameAudio.play(file, volume: volume).catchError((Object e) {
        debugPrint('note $file failed: $e');
        return AudioPlayer();
      });
      return;
    }
    pool.start(volume: volume).then((stop) {
      Timer(_noteLife, () => stop().catchError((Object _) {}));
    }, onError: (Object e) => debugPrint('note $file failed: $e'));
  }

  @override
  void pluck(ScaleMode mode, int degree, {bool chord = false}) {
    if (!sfxOn()) return;
    final d = degree.clamp(0, mode.noteCount - 1);
    final ready = _poolMode == mode && d < _plucks.length;
    _start(ready ? _plucks[d] : null, mode.pluckFile(d), _noteVolume);
    if (chord) {
      final c = _poolMode == mode && d < _chords.length ? _chords[d] : null;
      _start(c, mode.chordFile(d), _chordVolume);
    }
  }

  @override
  void whistle(int index) {
    if (!musicOn()) return;
    final i = index.clamp(0, ScaleMode.whistleCount - 1);
    FlameAudio.play(
      ScaleMode.whistleFile(i),
      volume: _whistleVolume,
    ).catchError((Object e) {
      debugPrint('whistle failed: $e');
      return AudioPlayer();
    });
  }

  @override
  void play(Sfx sfx) {
    if (!sfxOn()) return;
    FlameAudio.play(sfx.file, volume: _sfxVolume).catchError((Object e) {
      debugPrint('sfx ${sfx.file} failed: $e');
      return AudioPlayer();
    });
  }

  @override
  void startLoop(ScaleMode mode) {
    _loopWanted = mode;
    if (!musicOn()) return;
    FlameAudio.bgm
        .play(mode.loopFile, volume: _musicVolume)
        .catchError((Object e) => debugPrint('music failed: $e'));
  }

  @override
  void stopMusic() {
    _loopWanted = null;
    FlameAudio.bgm.stop().catchError((Object e) => debugPrint('$e'));
  }

  @override
  void pauseMusic() {
    FlameAudio.bgm.pause().catchError((Object e) => debugPrint('$e'));
  }

  @override
  void resumeMusic() {
    final m = _loopWanted;
    if (m == null || !musicOn()) return;
    if (FlameAudio.bgm.audioPlayer.source == null) {
      startLoop(m);
    } else {
      FlameAudio.bgm.resume().catchError((Object e) => debugPrint('$e'));
    }
  }
}
