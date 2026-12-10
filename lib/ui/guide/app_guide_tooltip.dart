import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/guide/guide_coordinator.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:showcaseview/showcaseview.dart';

/// Tooltip custom estilo Papel de panadería para [Showcase.withWidget].
class AppGuideTooltip extends StatelessWidget {
  const AppGuideTooltip({
    super.key,
    required this.title,
    required this.description,
    required this.isLast,
  });

  final String title;
  final String description;
  final bool isLast;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;
    final width = (MediaQuery.sizeOf(context).width - 48).clamp(240.0, 320.0);

    return Material(
      color: Colors.transparent,
      child: Container(
        width: width,
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 12),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: colors.outline, width: tokens.borderWidth),
          boxShadow: [AppShadows.hard(colors.outline)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              title,
              style: AppTextStyles.style(
                size: 17,
                weight: FontWeight.w800,
                height: 1.25,
                color: colors.onSurface,
              ),
            ),
            verticalSpace(6),
            Text(
              description,
              style: AppTextStyles.style(
                size: 14,
                weight: FontWeight.w400,
                height: 1.4,
                color: colors.onSurfaceVariant,
              ),
            ),
            verticalSpaceM,
            Row(
              children: [
                if (!isLast)
                  AppButton.text(
                    label: l10n.guideSkip,
                    onPressed: () => getIt<GuideCoordinator>().skipActiveTour(),
                    compact: true,
                  ),
                const Spacer(),
                AppButton.primary(
                  label: isLast ? l10n.guideDone : l10n.guideNext,
                  onPressed: () =>
                      ShowcaseView.getNamed('recetas').next(force: true),
                  compact: true,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
