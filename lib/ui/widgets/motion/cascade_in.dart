import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';

/// Anima un bloque al entrar en cascada (50 ms por índice), subiendo 18 dp
/// con fundido (solo fundido si el movimiento reducido está activo).
class CascadeIn extends HookWidget {
  const CascadeIn({
    super.key,
    required this.child,
    this.index = 0,
    this.active = true,
  });

  final Widget child;
  final int index;
  final bool active;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final shown = useState(false);

    useEffect(() {
      if (!active) {
        shown.value = false;
        return null;
      }
      final delay = animations.cascadeStep * index;
      if (delay == Duration.zero) {
        var cancelled = false;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!cancelled && context.mounted) {
            shown.value = true;
          }
        });
        return () => cancelled = true;
      }
      final timer = Timer(delay, () {
        if (context.mounted) {
          shown.value = true;
        }
      });
      return timer.cancel;
    }, [active, index, animations.cascadeStep]);

    final isVisible = animations.reduced ? active : shown.value;

    if (animations.reduced) {
      return AnimatedOpacity(
        opacity: isVisible ? 1 : 0,
        duration: animations.screenFade,
        curve: animations.standardCurve,
        child: child,
      );
    }

    return AnimatedOpacity(
      opacity: isVisible ? 1 : 0,
      duration: animations.screenFade,
      curve: animations.standardCurve,
      child: AnimatedContainer(
        duration: animations.screen,
        curve: animations.screenCurve,
        transform: Matrix4.translationValues(
          0,
          isVisible ? 0 : AppAnimations.cascadeSlideOffset,
          0,
        ),
        child: child,
      ),
    );
  }
}

/// Columna de conveniencia que envuelve cada hijo en un bloque [CascadeIn].
class StaggeredList extends StatelessWidget {
  const StaggeredList({
    super.key,
    required this.children,
    this.spacing = AppSpacing.m12,
    this.crossAxisAlignment = CrossAxisAlignment.stretch,
    this.active = true,
  });

  final List<Widget> children;
  final double spacing;
  final CrossAxisAlignment crossAxisAlignment;
  final bool active;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: crossAxisAlignment,
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var i = 0; i < children.length; i++) ...[
          if (i > 0) verticalSpace(spacing),
          CascadeIn(index: i, active: active, child: children[i]),
        ],
      ],
    );
  }
}
