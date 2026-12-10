import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

/// Pintor de borde discontinuo redondeado para acciones secundarias de agregar o vacíos.
class AppDashedBorderPainter extends CustomPainter {
  const AppDashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
    this.dash = 7.0,
    this.gap = 5.0,
  });

  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = Rect.fromLTWH(
      inset,
      inset,
      math.max(0, size.width - strokeWidth),
      math.max(0, size.height - strokeWidth),
    );
    final rrect = RRect.fromRectAndRadius(
      rect,
      Radius.circular(math.max(0, radius - inset)),
    );
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant AppDashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap;
  }
}

/// Botón transparente en pastilla con borde discontinuo 2 px para acciones de agregar.
class AppDashedButton extends StatelessWidget {
  const AppDashedButton({
    super.key,
    required this.label,
    required this.onTap,
    this.icon = Symbols.add_rounded,
    this.expanded = true,
    this.minHeight = AppSpacing.minTouch48,
    this.horizontalPadding = AppSpacing.l16,
    this.iconSize,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData icon;
  final bool expanded;
  final double minHeight;
  final double horizontalPadding;
  final double? iconSize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final resolvedIconSize = iconSize ?? (expanded ? 22.0 : 18.0);

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      pressedScale: AppAnimations.pressedScaleChip,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: Colors.transparent,
      borderColor: Colors.transparent,
      semanticLabel: label,
      child: CustomPaint(
        painter: AppDashedBorderPainter(
          color: colors.outline,
          radius: minHeight / 2,
          strokeWidth: tokens.borderWidth,
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: minHeight),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: horizontalPadding,
              vertical: 10,
            ),
            child: Row(
              mainAxisSize: expanded ? MainAxisSize.max : MainAxisSize.min,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                AppIcon(icon, size: resolvedIconSize, color: colors.onSurface),
                horizontalSpace(6),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Línea horizontal discontinua usada para marcas de mínimo en indicadores de nivel.
class AppDashedHorizontalLine extends StatelessWidget {
  const AppDashedHorizontalLine({
    super.key,
    required this.color,
    this.strokeWidth = 2.0,
    this.dash = 5.0,
    this.gap = 3.0,
  });

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      painter: _HorizontalDashPainter(
        color: color,
        strokeWidth: strokeWidth,
        dash: dash,
        gap: gap,
      ),
      child: SizedBox(height: strokeWidth, width: double.infinity),
    );
  }
}

class _HorizontalDashPainter extends CustomPainter {
  const _HorizontalDashPainter({
    required this.color,
    required this.strokeWidth,
    required this.dash,
    required this.gap,
  });

  final Color color;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final y = size.height / 2;
    var x = 0.0;
    while (x < size.width) {
      final end = math.min(x + dash, size.width);
      canvas.drawLine(Offset(x, y), Offset(end, y), paint);
      x += dash + gap;
    }
  }

  @override
  bool shouldRepaint(covariant _HorizontalDashPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.strokeWidth != strokeWidth ||
        oldDelegate.dash != dash ||
        oldDelegate.gap != gap;
  }
}
