import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';

/// Encabezado de los pasos del flujo Hornear (S21–S23): botón circular atrás/cerrar,
/// etiqueta de paso y barra de 3 segmentos pastilla con borde de 2 dp.
class BakeStepHeader extends StatelessWidget {
  const BakeStepHeader({
    super.key,
    required this.stepLabel,
    required this.currentStep,
    required this.onLeadingPressed,
    this.totalSteps = 3,
    this.isClose = false,
  });

  final String stepLabel;
  final int currentStep;
  final int totalSteps;
  final VoidCallback onLeadingPressed;
  final bool isClose;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final l10n = context.l10n;

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m12,
        AppSpacing.xs4,
        AppSpacing.m12,
        AppSpacing.s8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              AppIconButton(
                icon: isClose
                    ? Symbols.close_rounded
                    : Symbols.arrow_back_rounded,
                semanticLabel: isClose ? l10n.actionClose : l10n.actionBack,
                onPressed: onLeadingPressed,
              ),
              horizontalSpaceS,
              Expanded(
                child: Text(
                  stepLabel,
                  style: AppTextStyles.style(
                    size: 14,
                    weight: FontWeight.w700,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceS,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xs4),
            child: Row(
              children: [
                for (var i = 1; i <= totalSteps; i++) ...[
                  if (i > 1) horizontalSpace(6),
                  Expanded(
                    child: AnimatedContainer(
                      duration: animations.quick,
                      curve: animations.quickCurve,
                      height: 10,
                      decoration: BoxDecoration(
                        color: i <= currentStep
                            ? colors.primary
                            : colors.surface,
                        borderRadius: AppRadius.pillBorder,
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
