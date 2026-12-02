import 'package:flame/game.dart';
import 'package:material_ui/material_ui.dart';
import 'package:studio_core/studio_core.dart';

import '../../game/level.dart';
import '../../game/studio_game.dart';

/// Hosts the game. No ads are shown here: never during gameplay.
class PlayScreen extends StatefulWidget {
  const PlayScreen({super.key, required this.level, required this.services});

  final Level level;
  final StudioServices services;

  @override
  State<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends State<PlayScreen> {
  late final StudioGame _game;
  GameResult? _result;
  int _score = 0;

  @override
  void initState() {
    super.initState();
    widget.services.analytics.logEvent('level_start', {
      'level': widget.level.id,
    });
    _game = StudioGame(
      level: widget.level,
      onFinished: (result, score) {
        widget.services.analytics.logEvent('level_end', {
          'level': widget.level.id,
          'result': result.name,
        });
        if (mounted) {
          setState(() {
            _result = result;
            _score = score;
          });
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final result = _result;
    return Scaffold(
      appBar: AppBar(title: Text(widget.level.name)),
      body: Stack(
        children: [
          GameWidget(game: _game),
          if (result != null)
            Center(
              child: Card(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        result == GameResult.won ? 'Level clear!' : 'Try again',
                        style: Theme.of(context).textTheme.headlineSmall,
                      ),
                      const SizedBox(height: 8),
                      Text('Score: $_score'),
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: () => Navigator.of(context).pop(),
                        child: const Text('Continue'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
