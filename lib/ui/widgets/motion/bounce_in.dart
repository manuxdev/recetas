import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';

/// Escala y opcionalmente rota un widget al aparecer usando la curva con
/// rebote de [AppAnimations], cayendo a solo opacidad con movimiento reducido.
class BounceIn extends StatelessWidget {
  const BounceIn({
    super.key,
    required this.visible,
    required this.child,
    this.duration,
    this.rotationTurnsWhenHidden = 0,
  });

  final bool visible;
  final Widget child;
  final Duration? duration;
  final double rotationTurnsWhenHidden;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final effectiveDuration =
        duration ?? (visible ? animations.bounceIn : animations.exit);
    final curve = visible ? animations.bounceCurve : animations.exitCurve;

    if (animations.reduced) {
      return AnimatedOpacity(
        opacity: visible ? 1 : 0,
        duration: effectiveDuration,
        curve: animations.standardCurve,
        child: child,
      );
    }

    return AnimatedScale(
      scale: visible ? 1 : 0,
      duration: effectiveDuration,
      curve: curve,
      child: rotationTurnsWhenHidden == 0
          ? child
          : AnimatedRotation(
              turns: visible ? 0 : rotationTurnsWhenHidden,
              duration: effectiveDuration,
              curve: curve,
              child: child,
            ),
    );
  }
}
