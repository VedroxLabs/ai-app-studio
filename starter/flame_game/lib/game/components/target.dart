import 'package:flame/components.dart';
import 'package:flame/events.dart';
import 'package:flutter/painting.dart';

/// A tappable target. Replace the placeholder circle with asset-art sprites.
class Target extends CircleComponent with TapCallbacks {
  Target({
    required super.position,
    required double radius,
    required this.lifetime,
    required this.onHit,
    required this.onExpired,
  }) : super(
         radius: radius,
         anchor: Anchor.center,
         paint: Paint()..color = const Color(0xFFFFC857),
       );

  final double lifetime;
  final void Function() onHit;
  final void Function() onExpired;
  double _age = 0;

  @override
  void update(double dt) {
    super.update(dt);
    _age += dt;
    if (_age >= lifetime) {
      removeFromParent();
      onExpired();
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    removeFromParent();
    onHit();
  }
}
