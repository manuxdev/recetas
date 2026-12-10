import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/count_up_text.dart';

/// C05: Cifra de dinero con signo, flecha direccional y color semántico (el
/// significado nunca depende solo del color) y conteo animado de 700 ms.
class SignedMoney extends StatelessWidget {
  const SignedMoney({
    super.key,
    required this.amountCup,
    this.usdRate,
    this.rateDate,
    this.caption,
    this.currency = 'CUP',
    this.animate = true,
  });

  final int amountCup;
  final num? usdRate;
  final String? rateDate;
  final String? caption;
  final String currency;
  final bool animate;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final isNegative = amountCup < 0;

    final badgeBg = isNegative
        ? colors.errorContainer
        : tokens.successContainer;
    final fg = isNegative ? colors.onErrorContainer : tokens.onSuccessContainer;

    final secondaryText =
        caption ??
        (usdRate != null
            ? (rateDate != null
                  ? context.l10n.usdRateCaption(
                      MoneyFormat.approxUsd(
                        amountCup,
                        rate: usdRate!,
                        locale: locale,
                        signed: true,
                      ),
                      MoneyFormat.groupInt(usdRate!.round(), locale: locale),
                      rateDate!,
                    )
                  : MoneyFormat.approxUsd(
                      amountCup,
                      rate: usdRate!,
                      locale: locale,
                      signed: true,
                    ))
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.xs4,
          children: [
            AnimatedContainer(
              duration: animations.quick,
              curve: animations.quickCurve,
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: badgeBg,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              ),
              child: Center(
                child: TweenAnimationBuilder<double>(
                  tween: Tween<double>(end: isNegative ? math.pi : 0),
                  duration: animations.bounceIn,
                  curve: animations.bounceCurve,
                  builder: (context, angle, child) {
                    return Transform.rotate(angle: angle, child: child);
                  },
                  child: AppIcon(
                    Symbols.arrow_upward_rounded,
                    size: 24,
                    color: fg,
                  ),
                ),
              ),
            ),
            FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  if (animate)
                    CountUpText(
                      value: amountCup,
                      formatter: (v) =>
                          MoneyFormat.signedNumber(v, locale: locale),
                      style: context.text.heroFigure.copyWith(color: fg),
                    )
                  else
                    Text(
                      MoneyFormat.signedNumber(amountCup, locale: locale),
                      style: context.text.heroFigure.copyWith(color: fg),
                    ),
                  horizontalSpace(6),
                  Text(
                    currency,
                    style: context.text.button.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (secondaryText != null) ...[
          verticalSpaceXs,
          Text(secondaryText, style: context.text.help),
        ],
      ],
    );
  }
}

/// C05: Pastilla compacta con monto firmado (`↑ +2.500 CUP` / `↓ −1.200 CUP`).
class MoneyPill extends StatelessWidget {
  const MoneyPill({
    super.key,
    required this.amountCup,
    this.suffix,
    this.outlined = true,
  });

  final int amountCup;
  final String? suffix;
  final bool outlined;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final isNegative = amountCup < 0;

    final bg = isNegative ? colors.errorContainer : tokens.successContainer;
    final fg = isNegative ? colors.onErrorContainer : tokens.onSuccessContainer;
    final label = suffix == null
        ? MoneyFormat.signedCup(amountCup, locale: locale)
        : '${MoneyFormat.signedNumber(amountCup, locale: locale)} $suffix';

    if (!outlined) {
      return Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            isNegative
                ? Symbols.arrow_downward_rounded
                : Symbols.arrow_upward_rounded,
            size: 18,
            color: fg,
          ),
          horizontalSpace(2),
          Text(
            label,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w800,
              color: fg,
              tabular: true,
            ),
          ),
        ],
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            isNegative
                ? Symbols.arrow_downward_rounded
                : Symbols.arrow_upward_rounded,
            size: 20,
            color: fg,
          ),
          horizontalSpace(6),
          Text(
            label,
            style: AppTextStyles.style(
              size: 17,
              weight: FontWeight.w800,
              color: fg,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}

/// Cifra en CUP sin signo animada (`2.500 CUP`).
class MoneyText extends StatelessWidget {
  const MoneyText({
    super.key,
    required this.amountCup,
    this.style,
    this.animate = true,
    this.showCurrency = true,
  });

  final int amountCup;
  final TextStyle? style;
  final bool animate;
  final bool showCurrency;

  @override
  Widget build(BuildContext context) {
    final locale = context.localeCode;
    final resolvedStyle = style ?? context.text.smallFigure;
    String fmt(int v) => showCurrency
        ? MoneyFormat.cup(v, locale: locale)
        : MoneyFormat.groupInt(v, locale: locale);

    if (!animate) {
      return Text(fmt(amountCup), style: resolvedStyle);
    }
    return CountUpText(value: amountCup, formatter: fmt, style: resolvedStyle);
  }
}
