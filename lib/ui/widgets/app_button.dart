import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

enum AppButtonVariant {
  /// Acción principal color mantequilla con sombra dura.
  primary,

  /// Acción secundaria en superficie con contorno de 2 dp y sombra dura.
  secondary,

  /// Acción destructiva roja con texto blanco y sombra dura.
  danger,

  /// Enlace de texto subrayado sin borde ni sombra.
  text,
}

/// C02: Botón pastilla que se hunde 3 dp sobre su sombra dura en 90 ms.
/// Usa `minHeight` (52 dp) en lugar de altura fija para respetar el escalado de fuente.
class AppButton extends StatelessWidget {
  const AppButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = AppButtonVariant.primary,
    this.icon,
    this.expanded = false,
    this.compact = false,
  });

  const AppButton.primary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.compact = false,
  }) : variant = AppButtonVariant.primary;

  const AppButton.secondary({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.compact = false,
  }) : variant = AppButtonVariant.secondary;

  const AppButton.danger({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.compact = false,
  }) : variant = AppButtonVariant.danger;

  const AppButton.text({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.expanded = false,
    this.compact = false,
  }) : variant = AppButtonVariant.text;

  final String label;
  final VoidCallback? onPressed;
  final AppButtonVariant variant;
  final IconData? icon;
  final bool expanded;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;

    if (variant == AppButtonVariant.text) {
      final fg = enabled ? colors.onSurface : colors.onSurfaceVariant;
      final content = ConstrainedBox(
        constraints: const BoxConstraints(
          minHeight: AppSpacing.minTouch48,
          minWidth: AppSpacing.minTouch48,
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: AppSpacing.m12,
          ),
          child: Row(
            mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                AppIcon(icon!, size: 20, color: fg),
                horizontalSpace(6),
              ],
              Flexible(
                child: Text(
                  label,
                  textAlign: TextAlign.center,
                  style: context.text.button.copyWith(
                    color: fg,
                    decoration: TextDecoration.underline,
                    decorationColor: fg,
                    decorationThickness: 2,
                  ),
                ),
              ),
            ],
          ),
        ),
      );

      return Opacity(
        opacity: enabled ? 1 : 0.45,
        child: Pressable(
          onTap: onPressed,
          enabled: enabled,
          effect: PressableEffect.scale,
          hasShadow: false,
          borderRadius: AppRadius.pillBorder,
          semanticLabel: label,
          child: content,
        ),
      );
    }

    final (bg, fg, weight) = switch (variant) {
      AppButtonVariant.primary => (
        colors.primary,
        colors.onPrimary,
        FontWeight.w800,
      ),
      AppButtonVariant.secondary => (
        colors.surface,
        colors.onSurface,
        FontWeight.w700,
      ),
      AppButtonVariant.danger => (
        colors.error,
        colors.onError,
        FontWeight.w800,
      ),
      AppButtonVariant.text => (
        Colors.transparent,
        colors.onSurface,
        FontWeight.w800,
      ),
    };

    final minHeight = compact
        ? AppSpacing.minTouch48
        : AppSpacing.buttonHeight52;
    final horizontalPadding = compact ? AppSpacing.l16 : 22.0;

    final inner = ConstrainedBox(
      constraints: BoxConstraints(
        minHeight: minHeight,
        minWidth: expanded ? double.infinity : AppSpacing.minTouch48,
      ),
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: horizontalPadding,
          vertical: AppSpacing.m12,
        ),
        child: Row(
          mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              AppIcon(icon!, size: 22, color: fg),
              horizontalSpaceS,
            ],
            Flexible(
              child: Text(
                label,
                textAlign: TextAlign.center,
                style: AppTextStyles.style(
                  size: compact ? 15 : 16,
                  weight: weight,
                  height: 1.2,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Pressable(
        onTap: onPressed,
        enabled: enabled,
        effect: PressableEffect.sink,
        borderRadius: AppRadius.pillBorder,
        backgroundColor: bg,
        borderColor: colors.outline,
        hasShadow: enabled,
        semanticLabel: label,
        child: inner,
      ),
    );
  }
}

/// C02: Botón circular de ícono de 48 dp (`scale(.90)` al presionar).
class AppIconButton extends StatelessWidget {
  const AppIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    required this.semanticLabel,
    this.backgroundColor,
    this.foregroundColor,
    this.outlined = true,
    this.size = AppSpacing.minTouch48,
    this.iconSize = 24,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String semanticLabel;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final bool outlined;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = onPressed != null;
    final bg =
        backgroundColor ?? (outlined ? colors.surface : Colors.transparent);
    final fg = foregroundColor ?? colors.onSurface;

    return Tooltip(
      message: semanticLabel,
      child: Opacity(
        opacity: enabled ? 1 : 0.35,
        child: Pressable(
          onTap: onPressed,
          enabled: enabled,
          effect: PressableEffect.scale,
          pressedScale: AppAnimations.pressedScaleIcon,
          hasShadow: false,
          borderRadius: AppRadius.pillBorder,
          backgroundColor: bg,
          borderColor: outlined ? colors.outline : null,
          semanticLabel: semanticLabel,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: AppIcon(icon, size: iconSize, color: fg),
            ),
          ),
        ),
      ),
    );
  }
}

/// C02: Botón de acción rápida (64x58) + etiqueta 13/700 para la pantalla Inicio.
class QuickActionButton extends StatelessWidget {
  const QuickActionButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onPressed,
    this.primary = false,
  });

  final IconData icon;
  final String label;
  final VoidCallback? onPressed;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final bg = primary ? colors.primary : colors.surface;
    final fg = primary ? colors.onPrimary : colors.onSurface;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Pressable(
          onTap: onPressed,
          effect: PressableEffect.sink,
          borderRadius: AppRadius.pillBorder,
          backgroundColor: bg,
          borderColor: colors.outline,
          hasShadow: onPressed != null,
          semanticLabel: label,
          child: SizedBox(
            width: 64,
            height: 58,
            child: Center(child: AppIcon(icon, size: 28, color: fg)),
          ),
        ),
        verticalSpace(6),
        GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onPressed == null
              ? null
              : () {
                  AppHaptics.tap();
                  onPressed!();
                },
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w700,
              height: 1.2,
              color: colors.onSurface,
            ),
          ),
        ),
      ],
    );
  }
}
