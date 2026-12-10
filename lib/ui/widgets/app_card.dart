import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

enum AppCardVariant {
  /// Tarjeta estándar de superficie blanca/oscura (radio 20).
  standard,

  /// Tarjeta héroe principal color mantequilla (radio 24, fondo primary).
  hero,

  /// Contenedor rebajado dentro de una tarjeta (`surfaceContainerLow`, radio 20).
  low,
}

/// Tarjeta con borde de 2 dp fiel al estilo Papel de panadería.
/// La sombra dura solo aparece cuando es apretable (`onTap != null`) o [elevated].
class AppCard extends StatelessWidget {
  const AppCard({
    super.key,
    required this.child,
    this.variant = AppCardVariant.standard,
    this.padding,
    this.onTap,
    this.elevated = false,
    this.backgroundColor,
    this.semanticLabel,
  });

  final Widget child;
  final AppCardVariant variant;
  final EdgeInsetsGeometry? padding;
  final VoidCallback? onTap;
  final bool elevated;
  final Color? backgroundColor;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    final isHero = variant == AppCardVariant.hero;
    final radius = isHero ? AppRadius.heroBorder : AppRadius.cardBorder;
    final resolvedBg =
        backgroundColor ??
        switch (variant) {
          AppCardVariant.standard => colors.surface,
          AppCardVariant.hero => colors.primary,
          AppCardVariant.low => colors.surfaceContainerLow,
        };
    final resolvedFg = isHero ? colors.onPrimary : colors.onSurface;
    final resolvedPadding =
        padding ?? EdgeInsets.all(isHero ? AppSpacing.xl20 : AppSpacing.l16);

    final inner = DefaultTextStyle.merge(
      style: TextStyle(color: resolvedFg),
      child: IconTheme.merge(
        data: IconThemeData(color: resolvedFg),
        child: Padding(padding: resolvedPadding, child: child),
      ),
    );

    if (onTap != null) {
      return Pressable(
        onTap: onTap,
        borderRadius: radius,
        backgroundColor: resolvedBg,
        borderColor: colors.outline,
        hasShadow: true,
        shadowOffset: isHero ? AppShadows.hardOffsetLg : AppShadows.hardOffset,
        semanticLabel: semanticLabel,
        child: inner,
      );
    }

    return Container(
      decoration: BoxDecoration(
        color: resolvedBg,
        borderRadius: radius,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
        boxShadow: elevated
            ? [isHero ? tokens.hardShadowLg : tokens.hardShadow]
            : null,
      ),
      child: inner,
    );
  }
}
