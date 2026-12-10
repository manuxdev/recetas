import 'package:flutter/material.dart';

/// Envoltorio compartido de íconos Material Symbols Rounded sin colores fijos.
class AppIcon extends StatelessWidget {
  const AppIcon(
    this.icon, {
    super.key,
    this.size = 24,
    this.color,
    this.filled = false,
    this.weight = 500,
    this.semanticLabel,
  });

  final IconData icon;
  final double size;
  final Color? color;
  final bool filled;
  final double weight;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return Icon(
      icon,
      size: size,
      color: color ?? IconTheme.of(context).color,
      fill: filled ? 1.0 : 0.0,
      weight: weight,
      opticalSize: size.clamp(20, 48),
      semanticLabel: semanticLabel,
    );
  }
}
