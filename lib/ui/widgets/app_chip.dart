import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

enum AppChipVariant {
  /// Relleno chocolate al seleccionar (`chipSelectedBg` / `chipSelectedFg`),
  /// usado en filtros, medios de pago y etiquetas "qué gustó".
  chocolate,

  /// Relleno glaseado rosa (`tertiary` / `onTertiary`), usado en "qué faltó".
  glaze,
}

/// C04: Chip pastilla seleccionable con transición de relleno de 160 ms y
/// aparición lateral opcional del ícono de confirmación.
class AppChip extends StatelessWidget {
  const AppChip({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.icon,
    this.showCheckWhenSelected = false,
    this.selectedRevealIcon,
    this.variant = AppChipVariant.chocolate,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final IconData? icon;
  final bool showCheckWhenSelected;
  final IconData? selectedRevealIcon;
  final AppChipVariant variant;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final bg = selected
        ? (variant == AppChipVariant.glaze
              ? colors.tertiary
              : tokens.chipSelectedBg)
        : colors.surface;

    final fg = selected
        ? (variant == AppChipVariant.glaze
              ? colors.onTertiary
              : tokens.chipSelectedFg)
        : colors.onSurface;

    final revealIcon =
        selectedRevealIcon ??
        (variant == AppChipVariant.glaze
            ? Symbols.add_rounded
            : Symbols.check_rounded);

    final labelStyle = AppTextStyles.style(
      size: 15,
      weight: FontWeight.w700,
      height: 1.2,
      color: fg,
    );

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Pressable(
        onTap: onTap,
        effect: PressableEffect.scale,
        pressedScale: AppAnimations.pressedScaleChip,
        haptic: HapticStyle.selection,
        hasShadow: false,
        borderRadius: AppRadius.pillBorder,
        semanticButton: false,
        child: LayoutBuilder(
          builder: (context, constraints) {
            // Expanded pasa ancho fijo; Wrap pasa máximo holgado → tamaño intrínseco.
            final tightWidth = constraints.hasTightWidth;
            final leading = icon != null
                ? [AppIcon(icon!, size: 20, color: fg), horizontalSpace(6)]
                : showCheckWhenSelected
                ? [
                    AnimatedSize(
                      duration: animations.chipReveal,
                      curve: animations.bounceCurve,
                      alignment: Alignment.centerLeft,
                      child: selected
                          ? Padding(
                              padding: const EdgeInsets.only(right: 6),
                              child: AppIcon(revealIcon, size: 18, color: fg),
                            )
                          : const SizedBox.shrink(),
                    ),
                  ]
                : const <Widget>[];

            final labelText = Text(
              label,
              maxLines: 1,
              softWrap: false,
              style: labelStyle,
            );

            // Sin `alignment` cuando el ancho es holgado: si no, Container se
            // estira al máximo del Wrap y las pastillas parecen una lista.
            final row = Row(
              mainAxisSize: tightWidth ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ...leading,
                if (tightWidth)
                  Flexible(
                    child: FittedBox(fit: BoxFit.scaleDown, child: labelText),
                  )
                else
                  labelText,
              ],
            );

            return ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.minTouch48,
              ),
              child: AnimatedContainer(
                duration: animations.quick,
                curve: animations.quickCurve,
                width: tightWidth ? double.infinity : null,
                constraints: const BoxConstraints(minHeight: 44),
                padding: const EdgeInsets.symmetric(
                  horizontal: AppSpacing.l16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: bg,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: tightWidth ? Center(child: row) : row,
              ),
            );
          },
        ),
      ),
    );
  }
}

/// Descriptor de opción para [AppChipGroup] y [AppSegmentedControl].
@immutable
class AppChipOption<T> {
  const AppChipOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// C04: Grupo adaptable de chips con soporte para selección única o múltiple.
class AppChipGroup<T> extends StatelessWidget {
  const AppChipGroup.single({
    super.key,
    required this.options,
    required T? selected,
    required ValueChanged<T> onChanged,
    this.variant = AppChipVariant.chocolate,
    this.showCheckWhenSelected = false,
  }) : _isMulti = false,
       _singleValue = selected,
       _onSingleChanged = onChanged,
       _multiValues = const {},
       _onMultiChanged = null;

  const AppChipGroup.multi({
    super.key,
    required this.options,
    required Set<T> selected,
    required ValueChanged<Set<T>> onChanged,
    this.variant = AppChipVariant.chocolate,
    this.showCheckWhenSelected = true,
  }) : _isMulti = true,
       _singleValue = null,
       _onSingleChanged = null,
       _multiValues = selected,
       _onMultiChanged = onChanged;

  final List<AppChipOption<T>> options;
  final AppChipVariant variant;
  final bool showCheckWhenSelected;
  final bool _isMulti;
  final T? _singleValue;
  final ValueChanged<T>? _onSingleChanged;
  final Set<T> _multiValues;
  final ValueChanged<Set<T>>? _onMultiChanged;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.s8,
      runSpacing: AppSpacing.s8,
      children: [
        for (final opt in options)
          AppChip(
            label: opt.label,
            icon: opt.icon,
            variant: variant,
            showCheckWhenSelected: showCheckWhenSelected,
            selected: _isMulti
                ? _multiValues.contains(opt.value)
                : _singleValue == opt.value,
            onTap: () {
              if (_isMulti) {
                final next = Set<T>.from(_multiValues);
                if (!next.remove(opt.value)) {
                  next.add(opt.value);
                }
                _onMultiChanged!(next);
              } else {
                _onSingleChanged!(opt.value);
              }
            },
          ),
      ],
    );
  }
}

/// C04: Selector segmentado en pastilla (Semana/Mes, Auto/Claro/Oscuro) con
/// indicador chocolate deslizante.
class AppSegmentedControl<T> extends StatelessWidget {
  const AppSegmentedControl({
    super.key,
    required this.options,
    required this.selected,
    required this.onChanged,
    this.expanded = false,
  }) : assert(options.length >= 2);

  final List<AppChipOption<T>> options;
  final T selected;
  final ValueChanged<T> onChanged;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final selectedIndex = options
        .indexWhere((o) => o.value == selected)
        .clamp(0, options.length - 1);
    final count = options.length;
    final alignmentX = count <= 1
        ? 0.0
        : -1.0 + (2.0 * selectedIndex / (count - 1));

    final control = Container(
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: AnimatedAlign(
              alignment: Alignment(alignmentX, 0),
              duration: animations.segmentSlide,
              curve: animations.segmentCurve,
              child: FractionallySizedBox(
                widthFactor: 1 / count,
                heightFactor: 1,
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    color: tokens.chipSelectedBg,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
            ),
          ),
          Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            children: [
              for (var i = 0; i < count; i++)
                Expanded(
                  child: Semantics(
                    button: true,
                    selected: i == selectedIndex,
                    label: options[i].label,
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        AppHaptics.selection();
                        onChanged(options[i].value);
                      },
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(minHeight: 44),
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.m12,
                              vertical: 8,
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: animations.quick,
                              curve: animations.quickCurve,
                              style: AppTextStyles.style(
                                size: 14,
                                weight: FontWeight.w700,
                                height: 1.2,
                                color: i == selectedIndex
                                    ? tokens.chipSelectedFg
                                    : colors.onSurface,
                              ),
                              child: Text(
                                options[i].label,
                                textAlign: TextAlign.center,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ),
    );

    if (expanded) return control;
    return IntrinsicWidth(child: control);
  }
}
