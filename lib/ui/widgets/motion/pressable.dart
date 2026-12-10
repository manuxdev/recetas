import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';

enum PressableEffect {
  /// Se hunde 3 dp sobre su sombra dura (botones, acciones rápidas, tarjetas).
  sink,

  /// Se encoge levemente al presionar (botones de ícono, teclas, chips).
  scale,
}

/// Envoltorio táctil reutilizable con la duración de pulsación de [AppAnimations].
class Pressable extends HookWidget {
  const Pressable({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.effect = PressableEffect.sink,
    this.shadowOffset = AppShadows.hardOffset,
    this.pressedScale = AppAnimations.pressedScale,
    this.borderRadius,
    this.backgroundColor,
    this.borderColor,
    this.borderWidth,
    this.hasShadow = true,
    this.semanticLabel,
    this.semanticButton = true,
    this.enabled = true,
    this.haptic = HapticStyle.light,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final PressableEffect effect;
  final Offset shadowOffset;
  final double pressedScale;
  final BorderRadiusGeometry? borderRadius;
  final Color? backgroundColor;
  final Color? borderColor;
  final double? borderWidth;
  final bool hasShadow;
  final String? semanticLabel;
  final bool semanticButton;
  final bool enabled;
  final HapticStyle haptic;

  @override
  Widget build(BuildContext context) {
    final pressed = useState(false);
    final animations = context.animations;
    final tokens = context.tokens;
    final colors = context.colors;
    final isInteractive = enabled && (onTap != null || onLongPress != null);

    void setPressed(bool value) {
      if (!isInteractive && value) return;
      if (pressed.value != value) {
        pressed.value = value;
      }
    }

    final showContainer =
        backgroundColor != null ||
        borderColor != null ||
        (effect == PressableEffect.sink && hasShadow);

    final effectiveShadow =
        effect == PressableEffect.sink && hasShadow && !pressed.value;

    Widget content = child;

    if (showContainer) {
      content = AnimatedContainer(
        duration: animations.press,
        curve: animations.pressCurve,
        decoration: BoxDecoration(
          color: backgroundColor,
          borderRadius: borderRadius,
          border: borderColor != null
              ? Border.all(
                  color: borderColor!,
                  width: borderWidth ?? tokens.borderWidth,
                )
              : null,
          boxShadow: effectiveShadow
              ? [AppShadows.hard(colors.shadow, offset: shadowOffset)]
              : const [],
        ),
        child: content,
      );
    }

    if (!animations.reduced) {
      if (effect == PressableEffect.sink) {
        final offset = pressed.value ? shadowOffset : Offset.zero;
        content = AnimatedContainer(
          duration: animations.press,
          curve: animations.pressCurve,
          transform: Matrix4.translationValues(offset.dx, offset.dy, 0),
          child: content,
        );
      } else {
        content = AnimatedScale(
          scale: pressed.value ? pressedScale : 1.0,
          duration: animations.press,
          curve: animations.pressCurve,
          child: content,
        );
      }
    }

    return Semantics(
      button: semanticButton,
      enabled: isInteractive,
      label: semanticLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: isInteractive ? (_) => setPressed(true) : null,
        onTapUp: isInteractive ? (_) => setPressed(false) : null,
        onTapCancel: isInteractive ? () => setPressed(false) : null,
        onTap: isInteractive
            ? () {
                AppHaptics.trigger(haptic);
                onTap?.call();
              }
            : null,
        onLongPress: isInteractive
            ? () {
                AppHaptics.trigger(haptic);
                onLongPress?.call();
              }
            : null,
        child: content,
      ),
    );
  }
}
