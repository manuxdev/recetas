import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

/// C07: Tarjeta de temporizador de horno guiada por marca de tiempo [endsAt]
/// (nunca un contador persistido). Cambia a mantequilla al terminar.
class TimerCard extends HookWidget {
  const TimerCard({
    super.key,
    required this.stageLabel,
    required this.batchTitle,
    required this.endsAt,
    required this.totalDuration,
    this.onAddFiveMin,
    this.onFinishNow,
    this.onReview,
    this.doneTitle,
    this.doneSubtitle,
    this.pausedAt,
    this.onTap,
    this.nowProvider,
  });

  /// Toque en toda la tarjeta (p. ej. abrir el temporizador S24).
  final VoidCallback? onTap;

  /// Si no es nulo, el reloj queda congelado en ese instante (horno en pausa).
  final DateTime? pausedAt;

  // Intervalo de refresco visual del reloj cada 1 s (no es animación).
  static const Duration _tickInterval = Duration(seconds: 1);

  final String stageLabel;
  final String batchTitle;
  final DateTime endsAt;
  final Duration totalDuration;
  final VoidCallback? onAddFiveMin;
  final VoidCallback? onFinishNow;
  final VoidCallback? onReview;
  final String? doneTitle;
  final String? doneSubtitle;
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
    }, [endsAt, totalDuration, pausedAt]);

    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final isFinished = remaining.value <= Duration.zero;
    final totalSecs = totalDuration.inSeconds;
    final progress = totalSecs <= 0
        ? 1.0
        : (1.0 - (remaining.value.inSeconds / totalSecs)).clamp(0.0, 1.0);

    final bg = isFinished ? colors.primary : tokens.navBand;
    final fg = isFinished ? colors.onPrimary : tokens.onNavBand;

    final card = AnimatedContainer(
      duration: animations.bounceIn,
      curve: animations.standardCurve,
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.heroBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: isFinished
          ? _buildFinished(context, fg)
          : _buildRunning(context, fg, progress, remaining.value),
    );
    if (onTap == null) return card;
    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      pressedScale: AppAnimations.pressedScaleTimer,
      hasShadow: false,
      semanticLabel: '$stageLabel · $batchTitle',
      child: card,
    );
  }

  Widget _buildRunning(
    BuildContext context,
    Color fg,
    double progress,
    Duration remaining,
  ) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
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
                    style: AppTextStyles.style(
                      size: 13,
                      weight: FontWeight.w700,
                      height: 1.3,
                      color: colors.primary,
                    ),
                  ),
                  Text(
                    batchTitle,
                    style: AppTextStyles.style(
                      size: 16,
                      weight: FontWeight.w700,
                      height: 1.3,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
            horizontalSpaceS,
            Text(
              QuantityFormat.mmss(remaining),
              style: context.text.mediumFigure.copyWith(color: fg),
            ),
          ],
        ),
        verticalSpaceM,
        ClipRRect(
          borderRadius: AppRadius.pillBorder,
          child: SizedBox(
            height: 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                ColoredBox(color: tokens.timerTrack),
                FractionallySizedBox(
                  alignment: Alignment.centerLeft,
                  widthFactor: progress,
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: colors.primary,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        if (onAddFiveMin != null || onFinishNow != null) ...[
          verticalSpaceM,
          Row(
            children: [
              if (onAddFiveMin != null)
                Expanded(
                  child: Pressable(
                    onTap: onAddFiveMin,
                    effect: PressableEffect.scale,
                    pressedScale: AppAnimations.pressedScaleTimer,
                    hasShadow: false,
                    borderRadius: AppRadius.pillBorder,
                    backgroundColor: Colors.transparent,
                    borderColor: fg,
                    semanticLabel: l10n.actionAddFiveMin,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouch48,
                      ),
                      child: Center(
                        child: Text(
                          l10n.actionAddFiveMin,
                          style: AppTextStyles.style(
                            size: 15,
                            weight: FontWeight.w700,
                            color: fg,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              if (onAddFiveMin != null && onFinishNow != null) horizontalSpaceS,
              if (onFinishNow != null)
                Expanded(
                  child: Pressable(
                    onTap: onFinishNow,
                    effect: PressableEffect.scale,
                    pressedScale: AppAnimations.pressedScaleTimer,
                    hasShadow: false,
                    borderRadius: AppRadius.pillBorder,
                    backgroundColor: colors.primary,
                    borderColor: colors.primary,
                    semanticLabel: l10n.actionFinishNow,
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(
                        minHeight: AppSpacing.minTouch48,
                      ),
                      child: Center(
                        child: Text(
                          l10n.actionFinishNow,
                          style: AppTextStyles.style(
                            size: 15,
                            weight: FontWeight.w800,
                            color: colors.onPrimary,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }

  Widget _buildFinished(BuildContext context, Color fg) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Container(
              width: AppSpacing.minTouch48,
              height: AppSpacing.minTouch48,
              decoration: BoxDecoration(
                color: tokens.navBand,
                shape: BoxShape.circle,
              ),
              child: Center(
                child: AppIcon(
                  Symbols.notifications_active_rounded,
                  size: 26,
                  color: colors.primary,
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
                    doneTitle ?? l10n.timerDoneTitle,
                    style: AppTextStyles.style(
                      size: 20,
                      weight: FontWeight.w800,
                      height: 1.2,
                      color: fg,
                    ),
                  ),
                  Text(
                    doneSubtitle ?? '${l10n.timerDoneSubtitle} · $batchTitle',
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w400,
                      height: 1.35,
                      color: fg,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        if (onReview != null) ...[
          verticalSpaceM,
          AppButton.secondary(
            label: l10n.actionReview,
            onPressed: onReview,
            expanded: true,
            compact: true,
          ),
        ],
      ],
    );
  }
}
