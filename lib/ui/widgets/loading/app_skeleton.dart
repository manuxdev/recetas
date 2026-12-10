import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/loading/app_load_error_card.dart';

/// L2: Regla global "< 300 ms nada; 300 ms–2 s esqueleto".
/// Evita mostrar esqueletos o indicadores fugaces en cargas rápidas locales y
/// presenta [AppLoadErrorCard] con reintento si ocurre un fallo.
class AppDelayedLoader extends HookWidget {
  const AppDelayedLoader({
    super.key,
    required this.isLoading,
    required this.hasData,
    required this.skeleton,
    required this.child,
    this.errorTitle,
    this.errorBody,
    this.onRetry,
    this.delay = AppAnimations.loadingGraceDelay,
  });

  final bool isLoading;
  final bool hasData;
  final Widget skeleton;
  final Widget child;
  final String? errorTitle;
  final String? errorBody;
  final VoidCallback? onRetry;
  final Duration delay;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final graceElapsed = useState(false);

    useEffect(() {
      if (!isLoading || hasData) {
        graceElapsed.value = false;
        return null;
      }
      final timer = Timer(delay, () {
        graceElapsed.value = true;
      });
      return timer.cancel;
    }, [isLoading, hasData, delay]);

    if (errorTitle != null && !hasData && !isLoading) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.l16),
          child: AppLoadErrorCard(
            title: errorTitle!,
            message: errorBody ?? '',
            onRetry: onRetry,
          ),
        ),
      );
    }

    if (hasData) {
      return child;
    }

    if (isLoading && !graceElapsed.value) {
      return const SizedBox.shrink();
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0.0, end: 1.0),
      duration: animations.screenFade,
      curve: animations.standardCurve,
      builder: (_, value, inner) => Opacity(opacity: value, child: inner),
      child: skeleton,
    );
  }
}

/// Bloque individual del esqueleto en tono kraft claro que late a 1,4 s.
class AppSkeletonBox extends HookWidget {
  const AppSkeletonBox({
    super.key,
    this.width,
    required this.height,
    this.borderRadius = AppRadius.pillBorder,
  });

  final double? width;
  final double height;
  final BorderRadius borderRadius;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final animations = context.animations;
    final controller = useAnimationController(
      duration: animations.skeletonPulse,
    );

    useEffect(() {
      if (animations.reduced) {
        controller.value = 1;
        return null;
      }
      controller.repeat(reverse: true);
      return controller.stop;
    }, [animations.reduced, animations.skeletonPulse]);

    final box = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: colors.outlineVariant,
        borderRadius: borderRadius,
      ),
    );

    if (animations.reduced) return box;

    return AnimatedBuilder(
      animation: controller,
      builder: (context, inner) {
        final opacity = 0.5 + (0.5 * controller.value);
        return Opacity(opacity: opacity, child: inner);
      },
      child: box,
    );
  }
}

/// Contenedor esqueleto en tono papel suave con borde `skeletonBorder` de 2 dp.
class AppSkeletonCard extends StatelessWidget {
  const AppSkeletonCard({
    super.key,
    required this.child,
    this.borderRadius = AppRadius.cardBorder,
    this.padding = const EdgeInsets.all(AppSpacing.l16),
  });

  final Widget child;
  final BorderRadius borderRadius;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: borderRadius,
        border: Border.all(
          color: tokens.skeletonBorder,
          width: tokens.borderWidth,
        ),
      ),
      child: child,
    );
  }
}

/// L2: Esqueleto completo estándar con tarjeta destacada + filas en lista.
class AppScreenSkeleton extends StatelessWidget {
  const AppScreenSkeleton({
    super.key,
    this.showHeroCard = true,
    this.rowCount = 4,
    this.padding = const EdgeInsets.all(AppSpacing.l16),
  });

  final bool showHeroCard;
  final int rowCount;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          if (showHeroCard) ...[
            AppSkeletonCard(
              borderRadius: AppRadius.heroBorder,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const AppSkeletonBox(width: 96, height: 12),
                  verticalSpaceM,
                  AppSkeletonBox(
                    width: 200,
                    height: 38,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  verticalSpaceM,
                  const AppSkeletonBox(width: 160, height: 12),
                ],
              ),
            ),
            verticalSpaceM,
          ],
          for (var i = 0; i < rowCount; i++) ...[
            if (i > 0) verticalSpaceS,
            AppSkeletonCard(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  const AppSkeletonBox(width: 40, height: 40),
                  horizontalSpaceM,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSkeletonBox(width: i.isEven ? 160 : 120, height: 12),
                        verticalSpace(6),
                        const AppSkeletonBox(width: 90, height: 10),
                      ],
                    ),
                  ),
                  horizontalSpaceS,
                  const AppSkeletonBox(width: 54, height: 14),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
