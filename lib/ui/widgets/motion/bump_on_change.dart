import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';

/// Da un saltito breve de escala (1.25 -> 1.0) cuando cambia [trigger].
/// Se usa en el número del stepper al sumar o restar.
class BumpOnChange extends HookWidget {
  const BumpOnChange({
    super.key,
    required this.trigger,
    required this.child,
    this.bumpScale = 1.25,
  });

  final Object trigger;
  final Widget child;
  final double bumpScale;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final bumped = useState(false);
    final isFirstRender = useRef(true);

    useEffect(() {
      if (isFirstRender.value) {
        isFirstRender.value = false;
        return null;
      }
      if (animations.reduced) return null;

      bumped.value = true;
      final timer = Timer(animations.bump, () {
        if (context.mounted) {
          bumped.value = false;
        }
      });
      return timer.cancel;
    }, [trigger, animations.reduced, animations.bump]);

    if (animations.reduced) return child;

    return AnimatedScale(
      scale: bumped.value ? bumpScale : 1.0,
      duration: animations.quick,
      curve: animations.bounceCurve,
      child: child,
    );
  }
}
