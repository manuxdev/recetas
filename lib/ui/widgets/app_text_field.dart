import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';
import 'package:recetas/ui/widgets/numeric_keypad.dart';

/// Campo de texto compartido con estilo global de `InputDecorationTheme`
/// (`surfaceContainerLow`, borde 2 dp, radio 16).
class AppTextField extends StatelessWidget {
  const AppTextField({
    super.key,
    this.controller,
    this.label,
    this.hint,
    this.helperText,
    this.errorText,
    this.prefixIcon,
    this.suffixIcon,
    this.maxLines = 1,
    this.textCapitalization = TextCapitalization.sentences,
    this.textInputAction,
    this.keyboardType,
    this.onChanged,
    this.onSubmitted,
    this.enabled = true,
  });

  final TextEditingController? controller;
  final String? label;
  final String? hint;
  final String? helperText;
  final String? errorText;
  final Widget? prefixIcon;
  final Widget? suffixIcon;
  final int maxLines;
  final TextCapitalization textCapitalization;
  final TextInputAction? textInputAction;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: context.text.heading),
          verticalSpaceS,
        ],
        TextField(
          controller: controller,
          enabled: enabled,
          maxLines: maxLines,
          textCapitalization: textCapitalization,
          textInputAction: textInputAction,
          keyboardType: keyboardType,
          onChanged: onChanged,
          onSubmitted: onSubmitted,
          onTapOutside: (_) => FocusManager.instance.primaryFocus?.unfocus(),
          style: context.text.body,
          decoration: InputDecoration(
            hintText: hint,
            helperText: helperText,
            errorText: errorText,
            prefixIcon: prefixIcon,
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}

/// Campo numérico/monetario que abre la hoja de teclado propio [NumericKeypad]
/// en lugar del teclado del sistema (regla del producto: todo número usa keypad).
class AppAmountField extends StatelessWidget {
  const AppAmountField({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.suffix = 'CUP',
    this.usdRate,
    this.helperText,
    this.keypadTitle,
    this.maxDigits = 7,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String? label;
  final String? suffix;
  final num? usdRate;
  final String? helperText;
  final String? keypadTitle;
  final int maxDigits;

  Future<void> _openKeypad(BuildContext context) async {
    final result = await showNumericKeypadSheet(
      context,
      initialValue: value,
      title: keypadTitle ?? label,
      suffix: suffix,
      usdRate: usdRate,
      maxDigits: maxDigits,
    );
    if (result != null) {
      onChanged(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;

    final resolvedHelper =
        helperText ??
        (usdRate != null
            ? MoneyFormat.approxUsd(value, rate: usdRate!, locale: locale)
            : null);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (label != null) ...[
          Text(label!, style: context.text.heading),
          verticalSpaceS,
        ],
        Pressable(
          onTap: () => _openKeypad(context),
          effect: PressableEffect.sink,
          borderRadius: AppRadius.cardBorder,
          backgroundColor: colors.surface,
          borderColor: colors.outline,
          hasShadow: true,
          semanticLabel: label ?? suffix,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.keyHeight56,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.l16,
                vertical: AppSpacing.m12,
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      MoneyFormat.groupInt(value, locale: locale),
                      style: AppTextStyles.style(
                        size: 32,
                        weight: FontWeight.w800,
                        height: 1.05,
                        letterSpacing: -0.8,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                  ),
                  if (suffix != null)
                    Text(
                      suffix!,
                      style: context.text.button.copyWith(
                        color: colors.onSurface,
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        if (resolvedHelper != null) ...[
          verticalSpace(6),
          Text(resolvedHelper, style: context.text.help),
        ],
      ],
    );
  }
}
