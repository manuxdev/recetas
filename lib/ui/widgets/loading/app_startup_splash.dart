import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/loading/app_bun_dots.dart';

/// L1: Marca mantequilla con insignia chocolate de 120x120 centrada con exactitud
/// para enlazar sin saltos con el LaunchScreen nativo. Si la inicialización
/// supera los 600 ms, muestra bollitos debajo sin desplazar la insignia.
class AppStartupSplash extends HookWidget {
  const AppStartupSplash({
    super.key,
    this.isReady = false,
    this.showDotsAfter = AppAnimations.splashDotsDelay,
  });

  final bool isReady;
  final Duration showDotsAfter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final showDots = useState(false);

    final iconController = useAnimationController(
      duration: animations.splashIcon,
    );

    useEffect(() {
      if (animations.reduced) {
        iconController.value = 1.0;
        return null;
      }
      iconController.forward(from: 0.0);
      return null;
    }, [animations.reduced, animations.splashIcon]);

    useEffect(() {
      if (isReady) {
        showDots.value = false;
        return null;
      }
      final timer = Timer(showDotsAfter, () {
        if (context.mounted) {
          showDots.value = true;
        }
      });
      return timer.cancel;
    }, [isReady, showDotsAfter]);

    final badge = Container(
      width: 120,
      height: 120,
      decoration: BoxDecoration(
        color: tokens.navBand,
        borderRadius: BorderRadius.circular(34),
      ),
      child: Center(
        child: AppIcon(
          Symbols.bakery_dining_rounded,
          size: 68,
          color: colors.primary,
        ),
      ),
    );

    return ColoredBox(
      color: colors.primary,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Center(
            child: AnimatedBuilder(
              animation: iconController,
              builder: (context, child) {
                if (animations.reduced) return child!;
                final t = iconController.value;
                final pulse = math.sin(t * math.pi);
                final scale = 1.0 + (0.08 * pulse);
                final angle = (-5.0 * math.pi / 180.0) * pulse;
                return Transform.scale(
                  scale: scale,
                  child: Transform.rotate(angle: angle, child: child),
                );
              },
              child: badge,
            ),
          ),
          Transform.translate(
            offset: const Offset(0, 92),
            child: AnimatedOpacity(
              opacity: showDots.value ? 1.0 : 0.0,
              duration: animations.quick,
              curve: animations.quickCurve,
              child: SizedBox(
                height: 24,
                child: showDots.value
                    ? AppBunDots(
                        size: 14,
                        gap: 8,
                        jumpOffset: 10,
                        color: colors.onPrimary,
                      )
                    : const SizedBox.shrink(),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
