import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// C15: Estado vacío estándar que explica qué aparecerá y ofrece el primer paso.
class AppEmptyState extends StatelessWidget {
  const AppEmptyState({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.actionLabel,
    this.actionIcon,
    this.onAction,
    this.badgeColor,
    this.badgeForegroundColor,
    this.framed = false,
  });

  final IconData icon;
  final String title;
  final String description;
  final String? actionLabel;
  final IconData? actionIcon;
  final VoidCallback? onAction;
  final Color? badgeColor;
  final Color? badgeForegroundColor;

  /// Si es `true`, se encuadra en una tarjeta con borde sobre fondo `background`.
  final bool framed;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    final resolvedBadgeBg = badgeColor ?? colors.tertiary;
    final resolvedBadgeFg =
        badgeForegroundColor ??
        (resolvedBadgeBg == colors.primary
            ? colors.onPrimary
            : colors.onTertiary);

    final content = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Transform.rotate(
          angle: -8 * math.pi / 180,
          child: Container(
            width: 104,
            height: 104,
            decoration: BoxDecoration(
              color: resolvedBadgeBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
              boxShadow: framed ? null : [tokens.hardShadowLg],
            ),
            child: Center(
              child: AppIcon(icon, size: 52, color: resolvedBadgeFg),
            ),
          ),
        ),
        verticalSpaceL,
        Text(
          title,
          textAlign: TextAlign.center,
          style: AppTextStyles.style(
            size: 22,
            weight: FontWeight.w800,
            height: 1.2,
            color: colors.onSurface,
          ),
        ),
        verticalSpaceS,
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 280),
          child: Text(
            description,
            textAlign: TextAlign.center,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w400,
              height: 1.45,
              color: colors.onSurfaceVariant,
            ),
          ),
        ),
        if (actionLabel != null && onAction != null) ...[
          verticalSpaceXl,
          AppButton.primary(
            label: actionLabel!,
            icon: actionIcon,
            onPressed: onAction,
          ),
        ],
      ],
    );

    if (!framed) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.l16,
            vertical: AppSpacing.xxl24,
          ),
          child: content,
        ),
      );
    }

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.xl20,
        vertical: AppSpacing.xxl24,
      ),
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: content,
    );
  }
}
