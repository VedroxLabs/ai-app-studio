import 'dart:async';

import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

import '../engine/modes.dart';

/// Sound effects (assets/audio, pre-rendered by asset-art).
enum Sfx {
  grab('sfx_grab.wav', 70),
  release('sfx_release.wav', 180),
  tuck('sfx_tuck.wav', 120),
  fall('sfx_fall.wav', 450),
  lanyardCatch('sfx_lanyard_catch.wav', 120),
  reel('sfx_reel.wav', 1000),
  gust('sfx_gust.wav', 1000),
  cradleRoll('sfx_cradle_roll.wav', 800),
  spanClear('sfx_span_clear.wav', 1200),
  star('sfx_star.wav', 500),
  keep('sfx_keep.wav', 562),
  share('sfx_share.wav', 750),
  delete('sfx_delete.wav', 160),
  uiTap('ui_tap.wav', 60),
  uiBack('ui_back.wav', 60),
  calibTick('calib_tick.wav', 30);

  const Sfx(this.file, this.clipMs);
  final String file;

  /// Clip length in ms (checked against the WAV in test/qa).
  final int clipMs;

  /// How long a low-latency player is kept before it is stopped
  /// (SoundPool reports no completion): clip length + margin.
  Duration get life => Duration(milliseconds: clipMs + 120);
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

/// A fixed set of preloaded low-latency players for one clip, used
/// round-robin. Nothing is created at play time, so the number of native
/// players is bounded; each start is stopped after [life] because
/// SoundPool players never report completion. When every voice is busy
/// the oldest one is cut and reused.
class Voices {
  Voices._(this._players, this.life)
    : _stops = List<Timer?>.filled(_players.length, null);

  final List<AudioPlayer> _players;
  final List<Timer?> _stops;
  final Duration life;
  int _next = 0;
  bool _disposed = false;

  int get count => _players.length;

  static Future<Voices?> create(
    String file, {
    required int count,
    required Duration life,
  }) async {
    final players = <AudioPlayer>[];
    try {
      for (var i = 0; i < count; i++) {
        final p = AudioPlayer()..audioCache = FlameAudio.audioCache;
        players.add(p);
        await p.setPlayerMode(PlayerMode.lowLatency);
        await p.setSource(AssetSource(file));
        await p.setReleaseMode(ReleaseMode.stop);
      }
      return Voices._(players, life);
    } catch (e) {
      debugPrint('voices $file failed: $e');
      for (final p in players) {
        p.dispose().catchError((Object _) {});
      }
      return null;
    }
  }

  void start(double volume) {
    if (_disposed) return;
    final i = _next;
    _next = (_next + 1) % _players.length;
    final p = _players[i];
    final busy = _stops[i]?.isActive ?? false;
    _stops[i]?.cancel();
    Future<void> go() async {
      if (busy) await p.stop();
      await p.setVolume(volume);
      await p.resume();
    }

    go().catchError((Object e) => debugPrint('voice failed: $e'));
    _stops[i] = Timer(life, () => p.stop().catchError((Object _) {}));
  }

  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;
    for (final t in _stops) {
      t?.cancel();
    }
    await Future.wait([
      for (final p in _players) p.dispose().catchError((Object _) {}),
    ]);
  }
}

/// flame_audio implementation. Every clip (plucks, chords, SFX, UI,
/// whistle) plays through preloaded low-latency [Voices] (Android
/// SoundPool); music uses [FlameAudio.bgm], which pauses itself when the
/// app goes to the background. A sound requested before its voices have
/// loaded plays on a one-shot player that is disposed after the clip.
/// Respects the Music / SFX settings and never throws.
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

  /// Whistle notes are 280 ms.
  static const Duration _whistleLife = Duration(milliseconds: 400);

  ScaleMode? _poolMode;
  final List<Voices?> _plucks = [];
  final List<Voices?> _chords = [];
  final Map<Sfx, Voices> _sfx = {};
  final Map<int, Voices> _whistles = {};
  bool _loaded = false;
  ScaleMode? _loopWanted;

  /// One-shot fallback players still alive (for tests).
  @visibleForTesting
  int oneShotsAlive = 0;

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
    for (final s in Sfx.values) {
      final v = await Voices.create(s.file, count: 2, life: s.life);
      if (v != null) _sfx[s] = v;
    }
    for (var i = 0; i < ScaleMode.whistleCount; i++) {
      final v = await Voices.create(
        ScaleMode.whistleFile(i),
        count: 1,
        life: _whistleLife,
      );
      if (v != null) _whistles[i] = v;
    }
  }

  Future<Voices?> _voices(String file) =>
      Voices.create(file, count: 3, life: _noteLife);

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
      final pl = await _voices(mode.pluckFile(d));
      final ch = await _voices(mode.chordFile(d));
      if (_poolMode != mode) {
        // Switched meanwhile: these belong to no list, free them.
        pl?.dispose().catchError((Object _) {});
        ch?.dispose().catchError((Object _) {});
        return;
      }
      _plucks.add(pl);
      _chords.add(ch);
    }
  }

  /// Plays [file] on [voices], or (not loaded yet) on a one-shot player
  /// that is disposed after [life].
  void _start(Voices? voices, String file, double volume, Duration life) {
    if (voices != null) {
      voices.start(volume);
      return;
    }
    oneShotsAlive++;
    FlameAudio.play(file, volume: volume).then(
      (player) {
        Timer(life, () {
          oneShotsAlive--;
          player.dispose().catchError((Object _) {});
        });
      },
      onError: (Object e) {
        oneShotsAlive--;
        debugPrint('sound $file failed: $e');
      },
    );
  }

  @override
  void pluck(ScaleMode mode, int degree, {bool chord = false}) {
    if (!sfxOn()) return;
    final d = degree.clamp(0, mode.noteCount - 1);
    final ready = _poolMode == mode && d < _plucks.length;
    _start(
      ready ? _plucks[d] : null,
      mode.pluckFile(d),
      _noteVolume,
      _noteLife,
    );
    if (chord) {
      final c = _poolMode == mode && d < _chords.length ? _chords[d] : null;
      _start(c, mode.chordFile(d), _chordVolume, _noteLife);
    }
  }

  @override
  void whistle(int index) {
    if (!musicOn()) return;
    final i = index.clamp(0, ScaleMode.whistleCount - 1);
    _start(
      _whistles[i],
      ScaleMode.whistleFile(i),
      _whistleVolume,
      _whistleLife,
    );
  }

  @override
  void play(Sfx sfx) {
    if (!sfxOn()) return;
    _start(_sfx[sfx], sfx.file, _sfxVolume, sfx.life);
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
