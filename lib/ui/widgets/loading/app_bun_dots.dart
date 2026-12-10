import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';

/// Bollitos de carga (L1, L3, L5): tres puntos circulares que saltan uno tras
/// otro cuando una acción tarda más de 300 ms. Se queda quieto si el teléfono
/// pide reducir movimiento.
class AppBunDots extends HookWidget {
  const AppBunDots({
    super.key,
    this.size = 10,
    this.gap = 6,
    this.jumpOffset = 6,
    this.color,
  });

  final double size;
  final double gap;
  final double jumpOffset;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final resolvedColor = color ?? context.colors.onSurface;
    final tick = useState(0);

    useEffect(() {
      if (animations.reduced) return null;
      final timer = Timer.periodic(AppAnimations.bunStepInterval, (_) {
        tick.value = (tick.value + 1) % 6;
      });
      return timer.cancel;
    }, [animations.reduced]);

    return SizedBox(
      height: size + jumpOffset,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) SizedBox(width: gap),
            Builder(
              builder: (context) {
                final jumping =
                    !animations.reduced && ((tick.value + i * 2) % 6) < 2;
                return AnimatedContainer(
                  duration: animations.bunBounce,
                  curve: animations.bounceCurve,
                  transform: Matrix4.translationValues(
                    0,
                    jumping ? -jumpOffset : 0,
                    0,
                  ),
                  width: size,
                  height: size,
                  decoration: BoxDecoration(
                    color: resolvedColor,
                    shape: BoxShape.circle,
                  ),
                );
              },
            ),
          ],
        ],
      ),
    );
  }
}
