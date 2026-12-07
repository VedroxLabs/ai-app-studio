import 'package:flyaway_ticket/game/audio/game_audio.dart';

/// Records audio calls (tests for the toggles and background pause).
class RecordingAudio implements GameAudio {
  final List<String> calls = [];
  @override
  Future<void> preload() async => calls.add('preload');
  @override
  void play(Sfx sfx) => calls.add('play:${sfx.name}');
  @override
  void startMusic() => calls.add('startMusic');
  @override
  void stopMusic() => calls.add('stopMusic');
  @override
  void pauseMusic() => calls.add('pauseMusic');
  @override
  void resumeMusic() => calls.add('resumeMusic');
  @override
  void chaseTick(double dt, double gapMetres) {}
}
