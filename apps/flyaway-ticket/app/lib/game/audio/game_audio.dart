import 'package:flame_audio/flame_audio.dart';
import 'package:flutter/foundation.dart';

/// Sound effects (assets/audio, rendered by scripts/chiptune.py from
/// apps/flyaway-ticket/audio/sounds.json).
enum Sfx {
  flutter('sfx_flutter.wav'),
  gust('sfx_gust.wav'),
  laundrySnap('sfx_laundry_snap.wav'),
  jump('sfx_jump.wav'),
  drop('sfx_drop.wav'),
  vault('sfx_vault.wav'),
  lunge('sfx_lunge.wav'),
  stumble('sfx_stumble.wav'),
  caught('sfx_catch.wav'),
  splash('sfx_splash.wav'),
  escape('sfx_escape.wav'),
  star('sfx_star.wav'),
  uiTap('ui_tap.wav'),
  uiBack('ui_back.wav');

  const Sfx(this.file);
  final String file;
}

/// Music intensity: one tune at three tempos (spec "Audio").
enum Tempo {
  calm('music_chase_120.wav', 16.0),
  close('music_chase_135.wav', 32 * 60 / 135),
  closer('music_chase_150.wav', 12.8);

  const Tempo(this.file, this.loopSeconds);
  final String file;

  /// Length of one 8-bar loop.
  final double loopSeconds;

  /// From the true gap: far, within 10 m, within 4 m.
  static Tempo forGap(double metres) =>
      metres < 4 ? closer : (metres < 10 ? close : calm);
}

/// Decides when the music changes tempo: only on a loop boundary, so the
/// switch is always on the downbeat. Pure logic, unit-tested.
class MusicSequencer {
  Tempo current = Tempo.calm;
  Tempo wanted = Tempo.calm;
  double _inLoop = 0;

  void reset() {
    current = Tempo.calm;
    wanted = Tempo.calm;
    _inLoop = 0;
  }

  /// Advances the clock. Returns the tempo to switch to on a boundary,
  /// else null.
  Tempo? tick(double dt) {
    _inLoop += dt;
    if (_inLoop < current.loopSeconds) return null;
    _inLoop -= current.loopSeconds;
    if (wanted == current) return null;
    current = wanted;
    _inLoop = 0;
    return current;
  }
}

/// Audio behind one interface (docs/retro-audio.md: flame_audio playing
/// pre-rendered WAVs). Tests use [SilentAudio].
abstract class GameAudio {
  Future<void> preload();
  void play(Sfx sfx);
  void startMusic();
  void stopMusic();
  void pauseMusic();
  void resumeMusic();

  /// Called every frame during a chase with the true gap.
  void chaseTick(double dt, double gapMetres);
}

class SilentAudio implements GameAudio {
  const SilentAudio();
  @override
  Future<void> preload() async {}
  @override
  void play(Sfx sfx) {}
  @override
  void startMusic() {}
  @override
  void stopMusic() {}
  @override
  void pauseMusic() {}
  @override
  void resumeMusic() {}
  @override
  void chaseTick(double dt, double gapMetres) {}
}

/// flame_audio implementation. Respects the Music and SFX settings through
/// [musicOn] and [sfxOn] and never throws: a missing audio device must not
/// stop the game.
class FlameGameAudio implements GameAudio {
  FlameGameAudio({required this.musicOn, required this.sfxOn});

  final bool Function() musicOn;
  final bool Function() sfxOn;

  static const double _sfxVolume = 0.5;
  static const double _musicVolume = 0.35;

  final MusicSequencer _seq = MusicSequencer();
  final Map<Sfx, AudioPool> _pools = {};
  bool _loaded = false;
  bool _musicWanted = false;
  bool _playing = false;

  /// Short, frequent effects go through pools (SoundPool).
  static const List<Sfx> pooled = [Sfx.flutter, Sfx.jump, Sfx.uiTap];

  @override
  Future<void> preload() async {
    if (_loaded) return;
    _loaded = true;
    try {
      await FlameAudio.audioCache.loadAll([
        for (final s in Sfx.values) s.file,
        for (final t in Tempo.values) t.file,
      ]);
      await FlameAudio.bgm.initialize();
      for (final s in pooled) {
        _pools[s] = await FlameAudio.createPool(s.file, maxPlayers: 2);
      }
    } catch (e) {
      debugPrint('audio preload failed: $e');
    }
  }

  @override
  void play(Sfx sfx) {
    if (!sfxOn()) return;
    final pool = _pools[sfx];
    if (pool != null) {
      pool.start(volume: _sfxVolume).catchError((Object e) {
        debugPrint('sfx ${sfx.file} failed: $e');
        return () async {};
      });
      return;
    }
    FlameAudio.play(sfx.file, volume: _sfxVolume).catchError((Object e) {
      debugPrint('sfx ${sfx.file} failed: $e');
      return AudioPlayer();
    });
  }

  void _playTempo(Tempo t) {
    if (!musicOn()) return;
    _playing = true;
    FlameAudio.bgm
        .play(t.file, volume: _musicVolume)
        .catchError((Object e) => debugPrint('music failed: $e'));
  }

  @override
  void startMusic() {
    _musicWanted = true;
    _seq.reset();
    _playTempo(Tempo.calm);
  }

  @override
  void stopMusic() {
    _musicWanted = false;
    _playing = false;
    FlameAudio.bgm.stop().catchError((Object e) => debugPrint('$e'));
  }

  @override
  void pauseMusic() {
    _playing = false;
    FlameAudio.bgm.pause().catchError((Object e) => debugPrint('$e'));
  }

  @override
  void resumeMusic() {
    if (!_musicWanted || !musicOn()) return;
    _playing = true;
    if (FlameAudio.bgm.audioPlayer.source == null) {
      _playTempo(_seq.current);
    } else {
      FlameAudio.bgm.resume().catchError((Object e) => debugPrint('$e'));
    }
  }

  @override
  void chaseTick(double dt, double gapMetres) {
    if (!_playing) return;
    _seq.wanted = Tempo.forGap(gapMetres);
    final next = _seq.tick(dt);
    if (next != null) _playTempo(next);
  }
}
