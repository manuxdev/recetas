import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';

/// Anima el conteo de una cifra entera hasta su nuevo valor en 700 ms,
/// saltando directo cuando el sistema pide reducir movimiento.
class CountUpText extends StatelessWidget {
  const CountUpText({
    super.key,
    required this.value,
    required this.formatter,
    this.style,
    this.textAlign,
  });

  final int value;
  final String Function(int value) formatter;
  final TextStyle? style;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    if (animations.reduced) {
      return Text(formatter(value), style: style, textAlign: textAlign);
    }

    return TweenAnimationBuilder<double>(
      tween: Tween<double>(end: value.toDouble()),
      duration: animations.countUp,
      curve: animations.countUpCurve,
      builder: (context, animatedValue, _) {
        return Text(
          formatter(animatedValue.round()),
          style: style,
          textAlign: textAlign,
        );
      },
    );
  }
}
