import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/bump_on_change.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';
import 'package:recetas/ui/widgets/numeric_keypad.dart';

/// C03: Selector paso a paso (`− / número / +`) con saltito al cambiar, menos
/// atenuado al llegar al mínimo y entrada con teclado numérico al tocar el valor.
class AppStepper extends StatelessWidget {
  const AppStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.hint,
    this.min = 0,
    this.max = 9999,
    this.step = 1,
    this.allowKeypadInput = true,
    this.keypadTitle,
    this.keypadSuffix,
    this.valueColor,
    this.unitCaption,
    this.compact = false,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String? label;
  final String? hint;
  final int min;
  final int max;
  final int step;
  final bool allowKeypadInput;
  final String? keypadTitle;
  final String? keypadSuffix;
  final Color? valueColor;
  final String? unitCaption;
  final bool compact;

  bool get _canDecrement => value > min;
  bool get _canIncrement => value < max;

  void _decrement() {
    if (!_canDecrement) return;
    onChanged((value - step).clamp(min, max));
  }

  void _increment() {
    if (!_canIncrement) return;
    onChanged((value + step).clamp(min, max));
  }

  Future<void> _openKeypad(BuildContext context) async {
    if (!allowKeypadInput) return;
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: value,
      title: keypadTitle ?? label,
      suffix: keypadSuffix,
    );
    if (entered != null) {
      onChanged(entered.clamp(min, max));
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final l10n = context.l10n;
    final locale = context.localeCode;

    final buttonSize = compact ? 44.0 : AppSpacing.minTouch48;
    final numberFontSize = compact ? 20.0 : 28.0;
    final numberMinWidth = compact ? 40.0 : 64.0;
    final resolvedValueColor = valueColor ?? colors.onSurface;

    final rowControl = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        AnimatedOpacity(
          opacity: _canDecrement ? 1.0 : 0.35,
          duration: animations.quick,
          curve: animations.quickCurve,
          child: Pressable(
            onTap: _canDecrement ? _decrement : null,
            enabled: _canDecrement,
            effect: PressableEffect.scale,
            pressedScale: AppAnimations.pressedScaleStrong,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.surface,
            borderColor: colors.outline,
            semanticLabel: l10n.actionDecrease,
            child: SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Center(
                child: AppIcon(
                  Symbols.remove_rounded,
                  size: compact ? 20 : 24,
                  color: colors.onSurface,
                ),
              ),
            ),
          ),
        ),
        horizontalSpaceXs,
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: allowKeypadInput
              ? () {
                  AppHaptics.tap();
                  _openKeypad(context);
                }
              : null,
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minWidth: numberMinWidth,
              minHeight: buttonSize,
            ),
            child: Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6),
                child: BumpOnChange(
                  trigger: value,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        MoneyFormat.groupInt(value, locale: locale),
                        textAlign: TextAlign.center,
                        style: AppTextStyles.style(
                          size: numberFontSize,
                          weight: FontWeight.w800,
                          height: 1.0,
                          color: resolvedValueColor,
                          tabular: true,
                        ),
                      ),
                      if (unitCaption != null) ...[
                        verticalSpace(2),
                        Text(
                          unitCaption!,
                          textAlign: TextAlign.center,
                          style: AppTextStyles.style(
                            size: 12,
                            weight: FontWeight.w700,
                            height: 1.0,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
        horizontalSpaceXs,
        AnimatedOpacity(
          opacity: _canIncrement ? 1.0 : 0.35,
          duration: animations.quick,
          curve: animations.quickCurve,
          child: Pressable(
            onTap: _canIncrement ? _increment : null,
            enabled: _canIncrement,
            effect: PressableEffect.scale,
            pressedScale: AppAnimations.pressedScaleStrong,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.primary,
            borderColor: colors.outline,
            semanticLabel: l10n.actionIncrease,
            child: SizedBox(
              width: buttonSize,
              height: buttonSize,
              child: Center(
                child: AppIcon(
                  Symbols.add_rounded,
                  size: compact ? 20 : 24,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ],
    );

    final control = compact
        ? rowControl
        : Container(
            padding: const EdgeInsets.all(AppSpacing.xs4),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
              boxShadow: [tokens.hardShadow],
            ),
            child: rowControl,
          );

    if (label == null && hint == null) {
      return control;
    }

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (label != null) Text(label!, style: context.text.heading),
              if (hint != null) ...[
                verticalSpace(2),
                Text(hint!, style: context.text.help),
              ],
            ],
          ),
        ),
        horizontalSpaceM,
        control,
      ],
    );
  }
}
