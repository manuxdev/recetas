import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';

/// Etiqueta de sección en mayúsculas (`11 / 800 · +1.2 · onSurfaceVariant`).
class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.color, this.textAlign});

  final String text;
  final Color? color;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      textAlign: textAlign,
      style: context.text.label.copyWith(
        color: color ?? context.colors.onSurfaceVariant,
      ),
    );
  }
}
