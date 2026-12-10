import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';

/// Separador sutil de 2 dp dentro de tarjetas (`outlineVariant`).
class AppDivider extends StatelessWidget {
  const AppDivider({super.key, this.height = AppSpacing.l16});

  final double height;

  @override
  Widget build(BuildContext context) {
    return Divider(
      height: height,
      thickness: context.tokens.borderWidth,
      color: context.colors.outlineVariant,
    );
  }
}
