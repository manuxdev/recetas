import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// C14: Selector de calificación con 5 caras. La elegida crece con rebote, se
/// rellena en mantequilla con sombra dura y actualiza la frase inferior.
class FaceRating extends StatelessWidget {
  const FaceRating({super.key, required this.value, required this.onChanged})
    : assert(value >= 0 && value <= 5);

  /// Calificación seleccionada de 1 a 5 (0 indica ninguna todavía).
  final int value;
  final ValueChanged<int> onChanged;

  /// Devuelve el ícono de cara correspondiente a una calificación `1..5`.
  static IconData iconFor(num rating) {
    final index = (rating.round() - 1).clamp(0, _icons.length - 1);
    return _icons[index];
  }

  static const List<IconData> _icons = [
    Symbols.sentiment_very_dissatisfied_rounded,
    Symbols.sentiment_dissatisfied_rounded,
    Symbols.sentiment_neutral_rounded,
    Symbols.sentiment_satisfied_rounded,
    Symbols.sentiment_very_satisfied_rounded,
  ];

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final l10n = context.l10n;

    final labels = [
      l10n.ratingBad,
      l10n.ratingWeak,
      l10n.ratingNormal,
      l10n.ratingGood,
      l10n.ratingGreat,
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (var i = 0; i < 5; i++)
              _FaceOption(
                icon: _icons[i],
                label: labels[i],
                selected: value == i + 1,
                onTap: () => onChanged(i + 1),
              ),
          ],
        ),
        if (value >= 1 && value <= 5) ...[
          verticalSpaceM,
          AnimatedSwitcher(
            duration: animations.quick,
            switchInCurve: animations.quickCurve,
            switchOutCurve: animations.quickCurve,
            child: Text(
              labels[value - 1],
              key: ValueKey(value),
              textAlign: TextAlign.center,
              style: AppTextStyles.style(
                size: 18,
                weight: FontWeight.w800,
                height: 1.2,
                color: context.colors.onSurface,
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _FaceOption extends StatelessWidget {
  const _FaceOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final bg = selected ? colors.primary : colors.surface;
    final fg = selected ? colors.onPrimary : colors.onSurface;

    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: GestureDetector(
        onTap: () {
          AppHaptics.selection();
          onTap();
        },
        child: AnimatedScale(
          scale: (!animations.reduced && selected) ? 1.14 : 1.0,
          duration: animations.faceScale,
          curve: animations.bounceCurve,
          child: AnimatedContainer(
            duration: animations.quick,
            curve: animations.quickCurve,
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: bg,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
              boxShadow: selected ? [tokens.hardShadow] : const [],
            ),
            child: Center(
              child: AppIcon(icon, size: 32, color: fg, filled: selected),
            ),
          ),
        ),
      ),
    );
  }
}
