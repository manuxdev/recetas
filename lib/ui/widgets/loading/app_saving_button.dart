import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/loading/app_bun_dots.dart';
import 'package:recetas/ui/widgets/motion/bounce_in.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

/// Estado visual de [AppSavingButton] (L3).
enum AppSaveStatus { idle, saving, done, error }

/// L3: Botón de guardado con ancho estable. Muestra bollitos + texto solo si
/// la operación supera 300 ms, sello verde en éxito y sacudida en fallo.
class AppSavingButton extends HookWidget {
  const AppSavingButton({
    super.key,
    required this.status,
    required this.idleLabel,
    required this.savingLabel,
    required this.doneLabel,
    required this.errorLabel,
    this.idleIcon,
    required this.onPressed,
    this.graceDelay = AppAnimations.loadingGraceDelay,
  });

  final AppSaveStatus status;
  final String idleLabel;
  final String savingLabel;
  final String doneLabel;
  final String errorLabel;
  final IconData? idleIcon;
  final VoidCallback? onPressed;
  final Duration graceDelay;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final showDots = useState(false);

    final shakeController = useAnimationController(
      duration: animations.errorShake * 4,
    );
    final shakeValue = useAnimation(shakeController);

    useEffect(() {
      if (status != AppSaveStatus.saving) {
        showDots.value = false;
        return null;
      }
      final timer = Timer(graceDelay, () {
        showDots.value = true;
      });
      return timer.cancel;
    }, [status, graceDelay]);

    useEffect(() {
      if (status == AppSaveStatus.error && !animations.reduced) {
        shakeController.forward(from: 0);
      }
      return null;
    }, [status, animations.reduced]);

    final double offsetX;
    if (status == AppSaveStatus.error && !animations.reduced) {
      if (shakeValue < 0.25) {
        offsetX = 6 * (shakeValue / 0.25);
      } else if (shakeValue < 0.5) {
        offsetX = 6 - 12 * ((shakeValue - 0.25) / 0.25);
      } else if (shakeValue < 0.75) {
        offsetX = -6 + 10 * ((shakeValue - 0.5) / 0.25);
      } else {
        offsetX = 4 * (1 - ((shakeValue - 0.75) / 0.25));
      }
    } else {
      offsetX = 0;
    }

    final Color bg;
    final Color fg;
    final bool hasShadow;
    switch (status) {
      case AppSaveStatus.idle:
        bg = colors.primary;
        fg = colors.onPrimary;
        hasShadow = onPressed != null;
      case AppSaveStatus.saving:
        bg = colors.primary;
        fg = colors.onPrimary;
        hasShadow = false;
      case AppSaveStatus.done:
        bg = tokens.successContainer;
        fg = tokens.onSuccessContainer;
        hasShadow = false;
      case AppSaveStatus.error:
        bg = colors.error;
        fg = colors.onError;
        hasShadow = true;
    }

    final canTap =
        (status == AppSaveStatus.idle || status == AppSaveStatus.error) &&
        onPressed != null;

    final Widget content = switch (status) {
      AppSaveStatus.idle => Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (idleIcon != null) ...[
            AppIcon(idleIcon!, size: 22, color: fg),
            horizontalSpaceS,
          ],
          Flexible(
            child: Text(
              idleLabel,
              style: context.text.button.copyWith(color: fg),
            ),
          ),
        ],
      ),
      AppSaveStatus.saving => Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          if (showDots.value) ...[
            AppBunDots(size: 9, gap: 5, jumpOffset: 5, color: fg),
            horizontalSpaceS,
          ],
          Flexible(
            child: Text(
              showDots.value ? savingLabel : idleLabel,
              style: context.text.button.copyWith(color: fg),
            ),
          ),
        ],
      ),
      AppSaveStatus.done => Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BounceIn(
            visible: true,
            child: AppIcon(
              Symbols.check_circle_rounded,
              size: 24,
              color: fg,
              filled: true,
            ),
          ),
          horizontalSpaceS,
          Flexible(
            child: Text(
              doneLabel,
              style: context.text.button.copyWith(color: fg),
            ),
          ),
        ],
      ),
      AppSaveStatus.error => Row(
        mainAxisSize: MainAxisSize.min,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          AppIcon(Symbols.refresh_rounded, size: 22, color: fg),
          horizontalSpaceS,
          Flexible(
            child: Text(
              errorLabel,
              style: context.text.button.copyWith(color: fg),
            ),
          ),
        ],
      ),
    };

    return Transform.translate(
      offset: Offset(offsetX, 0),
      child: Opacity(
        opacity: (status == AppSaveStatus.idle && onPressed == null) ? 0.45 : 1,
        child: Pressable(
          onTap: canTap ? onPressed : null,
          enabled: canTap,
          effect: PressableEffect.sink,
          borderRadius: AppRadius.pillBorder,
          backgroundColor: bg,
          borderColor: colors.outline,
          hasShadow: hasShadow,
          semanticLabel: status == AppSaveStatus.error ? errorLabel : idleLabel,
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              minHeight: AppSpacing.keyHeight56,
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.xl20,
                vertical: AppSpacing.m12,
              ),
              child: Center(child: content),
            ),
          ),
        ),
      ),
    );
  }
}
