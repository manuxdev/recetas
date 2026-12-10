import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

/// Controlador puro de entrada de dígitos para [NumericKeypad].
/// Expuesto para pruebas unitarias y de widgets directas.
class NumericKeypadController extends ValueNotifier<String> {
  NumericKeypadController({int initialValue = 0, this.maxDigits = 7})
    : super(initialValue > 0 ? initialValue.toString() : '');

  final int maxDigits;

  int get intValue => int.tryParse(value) ?? 0;

  void pressKey(String key) {
    if (key == 'del') {
      if (value.isNotEmpty) {
        value = value.substring(0, value.length - 1);
      }
      return;
    }
    if (value.length >= maxDigits) return;
    if (value.isEmpty || value == '0') {
      if (key == '00' || key == '0') {
        value = '';
      } else {
        value = key;
      }
      return;
    }
    final next = value + key;
    if (next.length <= maxDigits) {
      value = next;
    }
  }

  static String _formatInitialDecimal(double initialValue) {
    if (initialValue <= 0) return '';
    final rounded = (initialValue * 100).round() / 100.0;
    if ((rounded - rounded.roundToDouble()).abs() < 0.001) {
      return rounded.round().toString();
    }
    var raw = rounded.toStringAsFixed(2);
    while (raw.contains('.') && (raw.endsWith('0') || raw.endsWith('.'))) {
      raw = raw.substring(0, raw.length - 1);
    }
    return raw;
  }
}

/// Controlador puro de entrada decimal para [showDecimalKeypadSheet].
class DecimalKeypadController extends ValueNotifier<String> {
  DecimalKeypadController({double initialValue = 0, this.maxChars = 6})
    : super(NumericKeypadController._formatInitialDecimal(initialValue));

  final int maxChars;

  double get doubleValue => double.tryParse(value.replaceAll(',', '.')) ?? 0.0;

  void pressKey(String key) {
    if (key == 'del') {
      if (value.isNotEmpty) {
        value = value.substring(0, value.length - 1);
      }
      return;
    }
    if (value.length >= maxChars) return;
    if (key == ',' || key == '.') {
      if (value.contains('.')) return;
      value = value.isEmpty ? '0.' : '$value.';
      return;
    }
    if (value == '0') {
      value = key;
      return;
    }
    value = value + key;
  }

  String formatted(String locale) {
    final sep = locale.startsWith('es') ? ',' : '.';
    if (value.isEmpty) return '0';
    return value.replaceAll('.', sep);
  }
}

/// C11: Teclado numérico con teclas de 56 dp; soporta enteros (`00`) o decimales.
class NumericKeypad extends StatelessWidget {
  const NumericKeypad({
    super.key,
    required this.onKeyPressed,
    this.onSubmit,
    this.submitLabel,
    this.decimalSeparator,
  });

  final ValueChanged<String> onKeyPressed;
  final VoidCallback? onSubmit;
  final String? submitLabel;
  final String? decimalSeparator;

  List<String> get _resolvedKeys => [
    '1',
    '2',
    '3',
    '4',
    '5',
    '6',
    '7',
    '8',
    '9',
    decimalSeparator ?? '00',
    '0',
    'del',
  ];

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final keys = _resolvedKeys;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (var row = 0; row < 4; row++) ...[
          if (row > 0) verticalSpaceS,
          Row(
            children: [
              for (var col = 0; col < 3; col++) ...[
                if (col > 0) horizontalSpaceS,
                Expanded(
                  child: _KeypadKey(
                    keyCode: keys[row * 3 + col],
                    semanticLabel: keys[row * 3 + col] == 'del'
                        ? l10n.actionDelete
                        : keys[row * 3 + col],
                    backgroundColor:
                        (keys[row * 3 + col] == 'del' ||
                            keys[row * 3 + col] == '00' ||
                            keys[row * 3 + col] == ',' ||
                            keys[row * 3 + col] == '.')
                        ? tokens.background
                        : colors.surface,
                    onTap: () => onKeyPressed(keys[row * 3 + col]),
                  ),
                ),
              ],
            ],
          ),
        ],
        if (onSubmit != null) ...[
          verticalSpaceM,
          AppButton.primary(
            label: submitLabel ?? l10n.actionDone,
            onPressed: onSubmit,
            expanded: true,
          ),
        ],
      ],
    );
  }
}

class _KeypadKey extends HookWidget {
  const _KeypadKey({
    required this.keyCode,
    required this.semanticLabel,
    required this.backgroundColor,
    required this.onTap,
  });

  final String keyCode;
  final String semanticLabel;
  final Color backgroundColor;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final highlighted = useState(false);
    final colors = context.colors;
    final isBackspace = keyCode == 'del';

    return Listener(
      onPointerDown: (_) => highlighted.value = true,
      onPointerUp: (_) => highlighted.value = false,
      onPointerCancel: (_) => highlighted.value = false,
      child: Pressable(
        onTap: onTap,
        effect: PressableEffect.scale,
        pressedScale: AppAnimations.pressedScale,
        hasShadow: false,
        borderRadius: AppRadius.keyBorder,
        backgroundColor: highlighted.value ? colors.primary : backgroundColor,
        borderColor: colors.outline,
        semanticLabel: semanticLabel,
        child: SizedBox(
          height: AppSpacing.keyHeight56,
          child: Center(
            child: isBackspace
                ? AppIcon(
                    Symbols.backspace_rounded,
                    size: 26,
                    color: highlighted.value
                        ? colors.onPrimary
                        : colors.onSurface,
                  )
                : Text(
                    keyCode,
                    style: AppTextStyles.style(
                      size: 24,
                      weight: FontWeight.w800,
                      height: 1.0,
                      color: highlighted.value
                          ? colors.onPrimary
                          : colors.onSurface,
                      tabular: true,
                    ),
                  ),
          ),
        ),
      ),
    );
  }
}

/// Abre C11 como hoja inferior modal y devuelve el entero confirmado, o `null`
/// si se cerró sin confirmar.
Future<int?> showNumericKeypadSheet(
  BuildContext context, {
  int initialValue = 0,
  String? title,
  String? suffix,
  num? usdRate,
  int maxDigits = 7,
  String Function(int value)? helperBuilder,
  String? confirmLabel,
}) {
  final animations = context.animations;
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetContext) {
      return _NumericKeypadSheetContent(
        initialValue: initialValue,
        title: title,
        suffix: suffix,
        usdRate: usdRate,
        maxDigits: maxDigits,
        helperBuilder: helperBuilder,
        confirmLabel: confirmLabel,
      );
    },
  );
}

/// Abre C11 como hoja inferior modal en modo decimal y devuelve el valor confirmado (> 0).
Future<double?> showDecimalKeypadSheet(
  BuildContext context, {
  double initialValue = 1,
  String? title,
  String? suffix,
  int maxChars = 6,
  String Function(double value)? helperBuilder,
  String? confirmLabel,
}) {
  final animations = context.animations;
  return showModalBottomSheet<double>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetContext) {
      return _DecimalKeypadSheetContent(
        initialValue: initialValue,
        title: title,
        suffix: suffix,
        maxChars: maxChars,
        helperBuilder: helperBuilder,
        confirmLabel: confirmLabel,
      );
    },
  );
}

class _KeypadSheetShell extends HookWidget {
  const _KeypadSheetShell({
    this.title,
    required this.displayValue,
    this.suffix,
    this.helperText,
    this.decimalSeparator,
    required this.onKeyPressed,
    required this.onSubmit,
    this.confirmLabel,
  });

  // Intervalo de parpadeo del cursor de texto (no es animación de transición).
  static const Duration _caretBlinkInterval = Duration(milliseconds: 550);

  final String? title;
  final String displayValue;
  final String? suffix;
  final String? helperText;
  final String? decimalSeparator;
  final ValueChanged<String> onKeyPressed;
  final VoidCallback onSubmit;
  final String? confirmLabel;

  @override
  Widget build(BuildContext context) {
    final showCaret = useState(true);
    useEffect(() {
      final timer = Timer.periodic(_caretBlinkInterval, (_) {
        if (context.mounted) {
          showCaret.value = !showCaret.value;
        }
      });
      return timer.cancel;
    }, const []);

    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.sheetBorder,
        border: Border(
          top: BorderSide(color: colors.outline, width: tokens.borderWidth),
          left: BorderSide(color: colors.outline, width: tokens.borderWidth),
          right: BorderSide(color: colors.outline, width: tokens.borderWidth),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l16,
        10,
        AppSpacing.l16,
        MediaQuery.paddingOf(context).bottom + AppSpacing.l16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: AppRadius.pillBorder,
              ),
            ),
          ),
          if (title != null) ...[
            verticalSpaceM,
            Text(title!, style: context.text.heading),
          ],
          verticalSpaceM,
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.l16,
              vertical: AppSpacing.m12,
            ),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    displayValue,
                    style: AppTextStyles.style(
                      size: 36,
                      weight: FontWeight.w800,
                      height: 1.05,
                      letterSpacing: -1.0,
                      color: colors.onSurface,
                      tabular: true,
                    ),
                  ),
                ),
                horizontalSpace(2),
                AnimatedOpacity(
                  opacity: showCaret.value ? 1 : 0,
                  duration: animations.caretFade,
                  curve: animations.standardCurve,
                  child: Container(
                    width: 3,
                    height: 32,
                    decoration: BoxDecoration(
                      color: colors.onSurface,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
                if (suffix != null) ...[
                  horizontalSpaceS,
                  Text(
                    suffix!,
                    style: context.text.button.copyWith(
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ],
            ),
          ),
          if (helperText != null) ...[
            verticalSpace(6),
            Text(helperText!, style: context.text.help),
          ],
          verticalSpaceM,
          NumericKeypad(
            decimalSeparator: decimalSeparator,
            onKeyPressed: onKeyPressed,
            submitLabel: confirmLabel,
            onSubmit: onSubmit,
          ),
        ],
      ),
    );
  }
}

class _NumericKeypadSheetContent extends HookWidget {
  const _NumericKeypadSheetContent({
    required this.initialValue,
    this.title,
    this.suffix,
    this.usdRate,
    required this.maxDigits,
    this.helperBuilder,
    this.confirmLabel,
  });

  final int initialValue;
  final String? title;
  final String? suffix;
  final num? usdRate;
  final int maxDigits;
  final String Function(int value)? helperBuilder;
  final String? confirmLabel;

  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(
      () => NumericKeypadController(
        initialValue: initialValue,
        maxDigits: maxDigits,
      ),
      [initialValue, maxDigits],
    );
    useEffect(() => controller.dispose, [controller]);

    final locale = context.localeCode;

    return ValueListenableBuilder<String>(
      valueListenable: controller,
      builder: (context, _, _) {
        final currentInt = controller.intValue;
        final grouped = MoneyFormat.groupInt(currentInt, locale: locale);
        final helperText =
            helperBuilder?.call(currentInt) ??
            (usdRate != null
                ? MoneyFormat.approxUsd(
                    currentInt,
                    rate: usdRate!,
                    locale: locale,
                  )
                : null);

        return _KeypadSheetShell(
          title: title,
          displayValue: grouped,
          suffix: suffix,
          helperText: helperText,
          onKeyPressed: controller.pressKey,
          confirmLabel: confirmLabel,
          onSubmit: () => Navigator.of(context).pop(currentInt),
        );
      },
    );
  }
}

class _DecimalKeypadSheetContent extends HookWidget {
  const _DecimalKeypadSheetContent({
    required this.initialValue,
    this.title,
    this.suffix,
    required this.maxChars,
    this.helperBuilder,
    this.confirmLabel,
  });

  final double initialValue;
  final String? title;
  final String? suffix;
  final int maxChars;
  final String Function(double value)? helperBuilder;
  final String? confirmLabel;

  @override
  Widget build(BuildContext context) {
    final controller = useMemoized(
      () => DecimalKeypadController(
        initialValue: initialValue,
        maxChars: maxChars,
      ),
      [initialValue, maxChars],
    );
    useEffect(() => controller.dispose, [controller]);

    final locale = context.localeCode;
    final sep = locale.startsWith('es') ? ',' : '.';

    return ValueListenableBuilder<String>(
      valueListenable: controller,
      builder: (context, _, _) {
        final currentVal = controller.doubleValue;
        return _KeypadSheetShell(
          title: title,
          displayValue: controller.formatted(locale),
          suffix: suffix,
          helperText: helperBuilder?.call(currentVal),
          decimalSeparator: sep,
          onKeyPressed: controller.pressKey,
          confirmLabel: confirmLabel,
          onSubmit: () {
            if (currentVal > 0) {
              Navigator.of(context).pop(currentVal);
            }
          },
        );
      },
    );
  }
}
