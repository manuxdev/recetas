import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// Descriptor de destino en [HangingTagNavBar].
@immutable
class NavTabItem {
  const NavTabItem({
    required this.icon,
    required this.label,
    this.badgeCount = 0,
  });

  final IconData icon;
  final String label;
  final int badgeCount;
}

/// C01 (barra 2c "Etiqueta colgante"): banda chocolate donde la pestaña activa
/// sube como una etiqueta mantequilla inclinada −3° con perforación superior.
class HangingTagNavBar extends StatelessWidget {
  const HangingTagNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
  });

  static const double bandHeight = 76;
  static const double tagHeight = 96;
  static const double tagProtrusion = 28;

  /// Distancia inferior recomendada para botones flotantes sobre la barra 2c.
  /// En Android/iOS compensa `extendBody: true` evitando espacio extra.
  static double fabBottomOffset(
    BuildContext context, {
    bool activeTagOnRight = false,
  }) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final navBase = bottomPad >= bandHeight
        ? bottomPad
        : bottomPad + bandHeight;
    return navBase +
        (activeTagOnRight ? tagProtrusion + AppSpacing.xs4 : AppSpacing.m12);
  }

  /// Margen inferior de desplazamiento para listas sobre [HangingTagNavBar].
  static double scrollBottomClearance(
    BuildContext context, {
    bool hasFab = false,
  }) {
    final bottomPad = MediaQuery.paddingOf(context).bottom;
    final navBase = bottomPad >= bandHeight
        ? bottomPad
        : bottomPad + bandHeight;
    return navBase + tagProtrusion + (hasFab ? 76 : AppSpacing.l16);
  }

  final List<NavTabItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  @override
  Widget build(BuildContext context) {
    final tokens = context.tokens;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return ColoredBox(
      color: tokens.navBand,
      child: Padding(
        padding: EdgeInsets.only(bottom: bottomInset),
        child: SizedBox(
          height: bandHeight,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < items.length; i++)
                Expanded(
                  child: _HangingTagTab(
                    item: items[i],
                    active: i == currentIndex,
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HangingTagTab extends HookWidget {
  const _HangingTagTab({
    required this.item,
    required this.active,
    required this.onTap,
  });

  final NavTabItem item;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final tagController = useAnimationController(
      initialValue: active ? 1.0 : 0.0,
    );
    final labelController = useAnimationController(
      initialValue: active ? 0.0 : 1.0,
    );
    final isFirstBuild = useRef(true);

    useEffect(() {
      if (isFirstBuild.value) {
        isFirstBuild.value = false;
        return null;
      }
      final animations = context.animations;
      Timer? tagDelayTimer;
      Timer? labelDelayTimer;

      if (active) {
        // Ocultar enseguida el ícono/etiqueta crema de la pestaña recién elegida.
        labelController.animateTo(
          0.0,
          duration: animations.tagLabelHide,
          curve: animations.standardCurve,
        );
        // Subir la etiqueta mantequilla con rebote tras el retraso configurado.
        if (animations.tagDelay == Duration.zero) {
          tagController.animateTo(
            1.0,
            duration: animations.tagIn,
            curve: animations.bounceCurve,
          );
        } else {
          tagDelayTimer = Timer(animations.tagDelay, () {
            if (!context.mounted) return;
            tagController.animateTo(
              1.0,
              duration: animations.tagIn,
              curve: animations.bounceCurve,
            );
          });
        }
      } else {
        // La etiqueta saliente cae acelerando.
        tagController.animateTo(
          0.0,
          duration: animations.exit,
          curve: animations.exitCurve,
        );
        // El ícono/etiqueta crema regresa después del delay de salida.
        if (animations.tagLabelReturnDelay == Duration.zero) {
          labelController.animateTo(
            1.0,
            duration: animations.tagLabelReturn,
            curve: animations.standardCurve,
          );
        } else {
          labelDelayTimer = Timer(animations.tagLabelReturnDelay, () {
            if (!context.mounted) return;
            labelController.animateTo(
              1.0,
              duration: animations.tagLabelReturn,
              curve: animations.bounceCurve,
            );
          });
        }
      }

      return () {
        tagDelayTimer?.cancel();
        labelDelayTimer?.cancel();
      };
    }, [active]);

    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    return Semantics(
      button: true,
      selected: active,
      label: item.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.center,
          children: [
            // Ícono + etiqueta crema cuando la pestaña está inactiva
            Positioned.fill(
              child: AnimatedBuilder(
                animation: labelController,
                builder: (context, child) {
                  final v = labelController.value.clamp(0.0, 1.0);
                  final dy = animations.reduced ? 0.0 : (1.0 - v) * 14.0;
                  return Opacity(
                    opacity: v,
                    child: Transform.translate(
                      offset: Offset(0, dy),
                      child: child,
                    ),
                  );
                },
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        AppIcon(item.icon, size: 24, color: tokens.onNavBand),
                        if (item.badgeCount > 0)
                          Positioned(
                            top: -4,
                            right: -12,
                            child: Container(
                              constraints: const BoxConstraints(
                                minWidth: 18,
                                minHeight: 18,
                              ),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 4,
                              ),
                              decoration: BoxDecoration(
                                color: colors.tertiary,
                                borderRadius: AppRadius.pillBorder,
                                border: Border.all(
                                  color: colors.onPrimary,
                                  width: tokens.borderWidth,
                                ),
                              ),
                              child: Center(
                                child: Text(
                                  item.badgeCount > 99
                                      ? '99+'
                                      : '${item.badgeCount}',
                                  style: AppTextStyles.style(
                                    size: 10,
                                    weight: FontWeight.w800,
                                    height: 1.0,
                                    color: colors.onTertiary,
                                  ),
                                ),
                              ),
                            ),
                          ),
                      ],
                    ),
                    verticalSpaceXs,
                    Text(
                      item.label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.style(
                        size: 12,
                        weight: FontWeight.w700,
                        height: 1.1,
                        color: tokens.onNavBand,
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Etiqueta colgante mantequilla cuando la pestaña está activa
            Positioned(
              left: 2,
              right: 2,
              bottom: AppSpacing.s8,
              height: HangingTagNavBar.tagHeight,
              child: IgnorePointer(
                child: AnimatedBuilder(
                  animation: tagController,
                  builder: (context, child) {
                    final t = tagController.value;
                    if (t <= 0.001) return const SizedBox.shrink();

                    if (animations.reduced) {
                      return Opacity(
                        opacity: t.clamp(0.0, 1.0),
                        child: Transform.rotate(
                          alignment: Alignment.topCenter,
                          angle: AppRadius.navTagTiltRad,
                          child: child,
                        ),
                      );
                    }

                    final dy = (1.0 - t) * 110.0;
                    final angle =
                        (10 * math.pi / 180) * (1.0 - t) +
                        AppRadius.navTagTiltRad * t;
                    return Transform.translate(
                      offset: Offset(0, dy),
                      child: Transform.rotate(
                        alignment: Alignment.topCenter,
                        angle: angle,
                        child: child,
                      ),
                    );
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: AppRadius.navTagBorder,
                      border: Border.all(
                        color: colors.onPrimary,
                        width: tokens.borderWidth,
                      ),
                      boxShadow: [AppShadows.hard(colors.shadow)],
                    ),
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        Positioned(
                          top: AppSpacing.s8,
                          child: Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(
                              color: tokens.onNavBand,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: colors.onPrimary,
                                width: tokens.borderWidth,
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(
                            top: AppSpacing.m12,
                            left: 2,
                            right: 2,
                          ),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              AppIcon(
                                item.icon,
                                size: 26,
                                color: colors.onPrimary,
                                filled: true,
                              ),
                              verticalSpaceXs,
                              Text(
                                item.label,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: AppTextStyles.style(
                                  size: 12,
                                  weight: FontWeight.w800,
                                  height: 1.1,
                                  color: colors.onPrimary,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
