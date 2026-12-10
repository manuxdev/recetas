import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

/// Píldora compacta de estado en el horno para Inicio (S10), con reloj vivo
/// calculado desde [endsAt].
class OvenStatusPill extends HookWidget {
  const OvenStatusPill({
    super.key,
    required this.stageLabel,
    required this.batchTitle,
    required this.endsAt,
    required this.onTap,
    this.pausedAt,
    this.nowProvider,
  });

  /// Si no es nulo, el reloj queda congelado en ese instante (horno en pausa).
  final DateTime? pausedAt;

  // Intervalo de refresco visual del reloj cada 1 s (no es animación).
  static const Duration _tickInterval = Duration(seconds: 1);

  final String stageLabel;
  final String batchTitle;
  final DateTime endsAt;
  final VoidCallback onTap;
  final DateTime Function()? nowProvider;

  Duration _computeRemaining() {
    final now = pausedAt ?? nowProvider?.call() ?? DateTime.now();
    final diff = endsAt.difference(now);
    return diff.isNegative ? Duration.zero : diff;
  }

  @override
  Widget build(BuildContext context) {
    final remaining = useState<Duration>(_computeRemaining());

    useEffect(() {
      remaining.value = _computeRemaining();
      if (pausedAt != null || remaining.value <= Duration.zero) return null;

      Timer? ticker;
      ticker = Timer.periodic(_tickInterval, (_) {
        if (!context.mounted) {
          ticker?.cancel();
          return;
        }
        final next = _computeRemaining();
        remaining.value = next;
        if (next <= Duration.zero) {
          ticker?.cancel();
        }
      });
      return ticker.cancel;
    }, [endsAt, pausedAt]);

    final colors = context.colors;
    final tokens = context.tokens;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      pressedScale: AppAnimations.pressedScaleTimer,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: tokens.navBand,
      semanticLabel: '$stageLabel · $batchTitle',
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 16, 8),
        child: Row(
          children: [
            Container(
              width: AppSpacing.minTouch48,
              height: AppSpacing.minTouch48,
              decoration: BoxDecoration(
                color: colors.primary,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppIcon(
                  Symbols.timer_rounded,
                  size: 26,
                  color: colors.onPrimary,
                ),
              ),
            ),
            horizontalSpaceM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    stageLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style(
                      size: 12,
                      weight: FontWeight.w700,
                      height: 1.25,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    batchTitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style(
                      size: 14,
                      weight: FontWeight.w700,
                      height: 1.25,
                      color: tokens.onNavBand,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpaceS,
            Text(
              QuantityFormat.mmss(remaining.value),
              style: AppTextStyles.style(
                size: 26,
                weight: FontWeight.w800,
                height: 1.0,
                color: tokens.onNavBand,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
