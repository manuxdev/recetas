import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/loading/app_bun_dots.dart';
import 'package:recetas/ui/widgets/motion/count_up_text.dart';

/// L5: Cifra que mantiene el número anterior visible al 40 % mientras
/// recalcula un precio/costo y muestra los bollitos al lado, sin quedar vacía.
class AppRecalculatingFigure extends StatelessWidget {
  const AppRecalculatingFigure({
    super.key,
    required this.value,
    this.isRecalculating = false,
    this.suffix,
    this.style,
    this.formatter,
  });

  final int value;
  final bool isRecalculating;
  final String? suffix;
  final TextStyle? style;
  final String Function(int value)? formatter;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final animations = context.animations;
    final locale = context.localeCode;
    final resolvedStyle =
        style ??
        AppTextStyles.style(
          size: 38,
          weight: FontWeight.w800,
          height: 1.0,
          letterSpacing: -1.2,
          color: colors.onSurface,
          tabular: true,
        );

    return Row(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        AnimatedOpacity(
          opacity: isRecalculating ? 0.4 : 1.0,
          duration: animations.quick,
          curve: animations.quickCurve,
          child: CountUpText(
            value: value,
            formatter:
                formatter ?? (v) => MoneyFormat.groupInt(v, locale: locale),
            style: resolvedStyle,
          ),
        ),
        if (suffix != null) ...[
          horizontalSpace(6),
          AnimatedOpacity(
            opacity: isRecalculating ? 0.4 : 1.0,
            duration: animations.quick,
            curve: animations.quickCurve,
            child: Text(
              suffix!,
              style: AppTextStyles.style(
                size: 15,
                weight: FontWeight.w800,
                color: resolvedStyle.color ?? colors.onSurface,
              ),
            ),
          ),
        ],
        if (isRecalculating) ...[
          horizontalSpaceS,
          AppBunDots(
            size: 7,
            gap: 4,
            jumpOffset: 5,
            color: resolvedStyle.color ?? colors.onSurface,
          ),
        ],
      ],
    );
  }
}
