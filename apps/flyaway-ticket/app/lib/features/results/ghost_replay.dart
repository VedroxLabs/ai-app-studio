import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../app/strings.dart';
import '../../game/engine/chase_sim.dart';
import '../../game/engine/tuning.dart';
import '../../game/engine/wind.dart';
import '../../theme/ft_palette.dart';

/// The gust-ghost replay (spec screen 4): the last [window] seconds of an
/// escaped chase, side on. The ticket's real flight and Tove's run play
/// back; tells that played out of Tove's sight are ringed. [slow] plays at
/// 0.5x and labels every tell (the rewarded Slow-mo ghost).
class GhostReplay extends StatefulWidget {
  const GhostReplay({
    super.key,
    required this.sim,
    this.slow = false,
    this.window = 20,
  });

  final ChaseSim sim;
  final bool slow;
  final double window;

  static const double height = 120;

  @override
  State<GhostReplay> createState() => _GhostReplayState();
}

class _GhostReplayState extends State<GhostReplay>
    with SingleTickerProviderStateMixin {
  late final AnimationController _anim;
  late final _GhostData _data = _GhostData(widget.sim, widget.window);

  @override
  void initState() {
    super.initState();
    final seconds = _data.span / (widget.slow ? 0.5 : 1.0);
    _anim = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: (seconds * 1000).round()),
    )..forward();
  }

  @override
  void dispose() {
    _anim.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label:
          '${Strings.ghostTitle}. ${Strings.ghostMissed(_data.missed.length)}',
      child: SizedBox(
        key: Key(widget.slow ? 'ghost-slow' : 'ghost'),
        height: GhostReplay.height,
        width: double.infinity,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: AnimatedBuilder(
            animation: _anim,
            builder: (c, _) => CustomPaint(
              painter: _GhostPainter(_data, _anim.value, widget.slow),
            ),
          ),
        ),
      ),
    );
  }
}

class _GhostData {
  _GhostData(this.sim, double window) {
    end = sim.endTime;
    start = math.max(Tuning.introSeconds, end - window);
    var lo = double.infinity, hi = -double.infinity;
    for (var t = start; t <= end; t += 0.1) {
      lo = math.min(lo, math.min(sim.path.xAt(t), sim.toveXAt(t)));
      hi = math.max(hi, math.max(sim.path.xAt(t), sim.toveXAt(t)));
    }
    minX = lo - 24;
    maxX = math.max(hi + 24, minX + 160);
    gusts = [
      for (final g in sim.plan.gusts)
        if (g.end >= start && g.tellStart <= end) g,
    ];
    missed = sim.missedTells();
  }

  final ChaseSim sim;
  late final double start;
  late final double end;
  late final double minX;
  late final double maxX;
  late final List<Gust> gusts;
  late final List<Gust> missed;

  double get span => math.max(0.1, end - start);
}

class _GhostPainter extends CustomPainter {
  _GhostPainter(this.d, this.progress, this.slow);

  final _GhostData d;
  final double progress;
  final bool slow;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = FtPalette.ink);
    double sx(double x) => (x - d.minX) / (d.maxX - d.minX) * size.width;
    double sy(double y) => y / Tuning.fieldHeight * size.height;

    // Lanes.
    final lane = Paint()
      ..color = FtPalette.violetMid
      ..strokeWidth = 1;
    for (final y in Tuning.laneFeet) {
      canvas.drawLine(Offset(0, sy(y)), Offset(size.width, sy(y)), lane);
    }
    // River line.
    final rx = sx(d.sim.chase.riverX);
    if (rx < size.width) {
      canvas.drawRect(
        Rect.fromLTRB(rx, sy(150), size.width, size.height),
        Paint()..color = FtPalette.tealDark,
      );
    }

    final now = d.start + d.span * progress;

    // Tells: ringed when missed; labelled in slow-mo.
    for (final g in d.gusts) {
      final x = sx(g.tellX);
      final y = sy(switch (g.kind.index) {
        0 => 96.0,
        1 => 48.0,
        2 => 108.0,
        _ => 150.0,
      });
      final missed = d.missed.contains(g);
      final shown = now >= g.tellStart;
      final p = Paint()
        ..color = missed ? FtPalette.ticketPink : FtPalette.skyTeal
        ..style = PaintingStyle.stroke
        ..strokeWidth = shown ? 2 : 1;
      canvas.drawCircle(Offset(x, y), missed ? 7 : 4, p);
      if (slow && shown) {
        final tp = TextPainter(
          text: TextSpan(
            text: Strings.tellLabel(g.kind),
            style: const TextStyle(color: FtPalette.lampCream, fontSize: 9),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, Offset(x - tp.width / 2, y - 18));
      }
    }

    // Trails up to now.
    final ticket = Path();
    final tove = Path();
    var first = true;
    for (var t = d.start; t <= now; t += 0.1) {
      final tx = sx(d.sim.path.xAt(t));
      final ty = sy(d.sim.path.yAt(t));
      final vx = sx(d.sim.toveXAt(t));
      if (first) {
        ticket.moveTo(tx, ty);
        tove.moveTo(vx, sy(Tuning.laneFeet[0] - 12));
        first = false;
      } else {
        ticket.lineTo(tx, ty);
        tove.lineTo(vx, sy(Tuning.laneFeet[0] - 12));
      }
    }
    canvas.drawPath(
      ticket,
      Paint()
        ..color = FtPalette.ticketPink
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.5,
    );
    canvas.drawPath(
      tove,
      Paint()
        ..color = FtPalette.skyTeal.withValues(alpha: 0.6)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1,
    );
    canvas.drawRect(
      Rect.fromCenter(
        center: Offset(sx(d.sim.path.xAt(now)), sy(d.sim.path.yAt(now))),
        width: 8,
        height: 5,
      ),
      Paint()..color = FtPalette.ticketPink,
    );
    canvas.drawCircle(
      Offset(sx(d.sim.toveXAt(now)), sy(Tuning.laneFeet[0] - 12)),
      3,
      Paint()..color = FtPalette.skyTeal,
    );
  }

  @override
  bool shouldRepaint(_GhostPainter old) =>
      old.progress != progress || old.slow != slow;
}
