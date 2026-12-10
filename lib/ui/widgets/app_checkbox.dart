import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// Casilla cuadrada reutilizable con bordes de 2 dp y animación elástica del check.
/// Sigue la estética Papel de panadería descrita en S54.
class AppCheckbox extends StatelessWidget {
  const AppCheckbox({super.key, required this.checked, this.size = 28});

  final bool checked;
  final double size;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final anim = context.animations;

    return AnimatedContainer(
      width: size,
      height: size,
      alignment: Alignment.center,
      duration: anim.quick,
      curve: anim.quickCurve,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        color: checked ? tokens.chipSelectedBg : colors.surface,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: AnimatedScale(
        scale: checked ? 1.0 : 0.0,
        duration: anim.chipReveal,
        curve: anim.bounceCurve,
        child: AppIcon(
          Symbols.check_rounded,
          size: 20,
          color: tokens.chipSelectedFg,
        ),
      ),
    );
  }
}
