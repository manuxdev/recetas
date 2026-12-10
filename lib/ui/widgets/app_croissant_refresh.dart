import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/domain/repository/device/repositories.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// Pull-to-refresh panadero con croissant en medallón mantequilla:
/// rota suavemente mientras se mantiene jalado en el tope, y al soltar
/// hace un rebote elástico y gira rápido mientras recarga los datos.
class AppCroissantRefresh extends HookWidget {
  const AppCroissantRefresh({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  static const double triggerDistance = 76.0;
  static const double maxPullDistance = 112.0;

  final Future<void> Function() onRefresh;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final pullOffset = useState(0.0);
    final isRefreshing = useState(false);
    final pointerDown = useState(false);
    final crossedThreshold = useRef(false);

    final bounceController = useAnimationController(
      duration: animations.bounceIn == Duration.zero
          ? const Duration(milliseconds: 1)
          : animations.bounceIn,
    );
    final spinController = useAnimationController(
      duration: animations.refreshSpin == Duration.zero
          ? const Duration(milliseconds: 1)
          : animations.refreshSpin,
    );

    Future<void> triggerRefresh() async {
      if (isRefreshing.value) return;
      isRefreshing.value = true;
      pullOffset.value = 60.0;

      if (getIt.isRegistered<NotificationsRepository>()) {
        unawaited(
          getIt<NotificationsRepository>().playSound(BakerySound.doughPop),
        );
      }

      if (!animations.reduced) {
        bounceController.forward(from: 0.0);
        spinController.repeat();
      }

      try {
        await Future.wait([
          onRefresh(),
          if (!animations.reduced)
            Future<void>.delayed(const Duration(milliseconds: 450)),
        ]);
      } finally {
        if (context.mounted) {
          spinController.stop();
          spinController.reset();
          bounceController.reset();
          isRefreshing.value = false;
          pullOffset.value = 0.0;
        }
      }
    }

    final progress = (pullOffset.value / triggerDistance).clamp(0.0, 1.0);
    final visible = isRefreshing.value || pullOffset.value > 2.0;
    final topY = isRefreshing.value
        ? 14.0
        : (-56.0 + 76.0 * (pullOffset.value / maxPullDistance).clamp(0.0, 1.0));

    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Listener(
          onPointerDown: (_) {
            pointerDown.value = true;
            crossedThreshold.value = false;
          },
          onPointerUp: (_) {
            pointerDown.value = false;
            if (!isRefreshing.value) {
              if (pullOffset.value >= triggerDistance) {
                unawaited(triggerRefresh());
              } else if (pullOffset.value > 0) {
                pullOffset.value = 0.0;
              }
            }
          },
          onPointerCancel: (_) {
            pointerDown.value = false;
            if (!isRefreshing.value && pullOffset.value > 0) {
              pullOffset.value = 0.0;
            }
          },
          child: NotificationListener<ScrollNotification>(
            onNotification: (notification) {
              if (isRefreshing.value ||
                  notification.metrics.axis != Axis.vertical) {
                return false;
              }
              if (notification is ScrollUpdateNotification) {
                if (notification.metrics.pixels < 0) {
                  final next = (-notification.metrics.pixels).clamp(
                    0.0,
                    maxPullDistance,
                  );
                  if (pointerDown.value || next > 0) {
                    pullOffset.value = next;
                    if (next >= triggerDistance && !crossedThreshold.value) {
                      crossedThreshold.value = true;
                      AppHaptics.selection();
                    } else if (next < triggerDistance) {
                      crossedThreshold.value = false;
                    }
                  }
                } else if (pullOffset.value > 0 && pointerDown.value) {
                  pullOffset.value = 0.0;
                  crossedThreshold.value = false;
                }
              } else if (notification is OverscrollNotification &&
                  notification.overscroll < 0) {
                final next = (pullOffset.value - notification.overscroll).clamp(
                  0.0,
                  maxPullDistance,
                );
                pullOffset.value = next;
                if (next >= triggerDistance && !crossedThreshold.value) {
                  crossedThreshold.value = true;
                  AppHaptics.selection();
                }
              } else if (notification is ScrollEndNotification &&
                  !pointerDown.value) {
                if (pullOffset.value >= triggerDistance) {
                  unawaited(triggerRefresh());
                } else if (pullOffset.value > 0) {
                  pullOffset.value = 0.0;
                }
              }
              return false;
            },
            child: ScrollConfiguration(
              behavior: ScrollConfiguration.of(context).copyWith(
                physics: const AlwaysScrollableScrollPhysics(
                  parent: BouncingScrollPhysics(),
                ),
              ),
              child: child,
            ),
          ),
        ),
        Positioned(
          top: 0,
          child: IgnorePointer(
            child: AnimatedOpacity(
              opacity: visible ? 1.0 : 0.0,
              duration: animations.quick,
              curve: animations.quickCurve,
              child: AnimatedContainer(
                duration: pointerDown.value ? Duration.zero : animations.quick,
                curve: animations.bounceCurve,
                transform: Matrix4.translationValues(0, topY, 0),
                child: AnimatedBuilder(
                  animation: Listenable.merge([
                    bounceController,
                    spinController,
                  ]),
                  builder: (context, iconBadge) {
                    final pullScale = isRefreshing.value
                        ? 1.0
                        : (0.55 + 0.45 * progress);
                    final releaseBounce =
                        isRefreshing.value && !animations.reduced
                        ? 0.24 * math.sin(bounceController.value * math.pi)
                        : 0.0;
                    final scale = pullScale + releaseBounce;

                    final dragAngle =
                        (-20.0 + 65.0 * progress) * math.pi / 180.0;
                    final spinAngle = isRefreshing.value && !animations.reduced
                        ? (45.0 * math.pi / 180.0) +
                              (spinController.value * 2 * math.pi)
                        : dragAngle;

                    return Transform.scale(
                      scale: scale,
                      child: Transform.rotate(
                        angle: spinAngle,
                        child: iconBadge,
                      ),
                    );
                  },
                  child: Container(
                    width: 48,
                    height: 48,
                    decoration: BoxDecoration(
                      color: colors.primary,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                      boxShadow: [tokens.hardShadow],
                    ),
                    child: Center(
                      child: AppIcon(
                        Symbols.bakery_dining_rounded,
                        size: 26,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
