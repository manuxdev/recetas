import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';

/// Barra inferior fija con borde superior de 2 dp y fondo del sistema para
/// resumir el costo y fijar el botón principal de los pasos de flujo.
class StickyBottomBar extends StatelessWidget {
  const StickyBottomBar({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.l16,
      AppSpacing.m12,
      AppSpacing.l16,
      AppSpacing.l16,
    ),
  });

  final Widget child;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: tokens.background,
        border: Border(
          top: BorderSide(color: colors.outline, width: tokens.borderWidth),
        ),
      ),
      child: SafeArea(
        top: false,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
