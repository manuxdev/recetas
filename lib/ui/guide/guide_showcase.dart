import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/guide/app_guide_tooltip.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:showcaseview/showcaseview.dart';

/// Wrapper fino sobre [Showcase.withWidget] con defaults Recetas.
class GuideShowcase extends StatelessWidget {
  const GuideShowcase({
    required this.showcaseKey,
    required this.title,
    required this.description,
    required this.child,
    this.isLast = false,
    this.targetBorderRadius,
    this.targetPadding = const EdgeInsets.all(4),
    super.key,
  });

  final GlobalKey showcaseKey;
  final String title;
  final String description;
  final Widget child;
  final bool isLast;
  final BorderRadius? targetBorderRadius;
  final EdgeInsets targetPadding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final radius = targetBorderRadius ?? AppRadius.cardBorder;

    return Showcase.withWidget(
      key: showcaseKey,
      scope: 'recetas',
      container: AppGuideTooltip(
        title: title,
        description: description,
        isLast: isLast,
      ),
      targetBorderRadius: radius,
      targetShapeBorder: RoundedRectangleBorder(borderRadius: radius),
      targetPadding: targetPadding,
      overlayColor: colors.outline,
      overlayOpacity: 0.55,
      disableBarrierInteraction: true,
      // Evita que el toque al highlight dispare la acción real (p. ej. Meter al horno).
      disableDefaultTargetGestures: true,
      child: child,
    );
  }
}
