import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/ui/screen/oven_timer/oven_timer_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S24: Temporizador de horno a pantalla completa con transición a pantalla
/// amarilla "¡Listo!" al terminar todas las etapas.
class OvenTimerView extends StackedView<OvenTimerViewModel> {
  const OvenTimerView({super.key, required this.batchId});

  final String batchId;

  @override
  void onViewModelReady(OvenTimerViewModel viewModel) {
    viewModel.init(batchId);
  }

  @override
  Widget builder(
    BuildContext context,
    OvenTimerViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final batch = viewModel.batch;

    if (batch == null) {
      return Scaffold(
        backgroundColor: tokens.navBand,
        body: Center(child: AppBunDots(size: 12, color: colors.primary)),
      );
    }

    final finished = viewModel.isFinished;
    final bg = finished ? colors.primary : tokens.navBand;
    final fg = finished ? colors.onPrimary : tokens.onNavBand;

    return AnimatedContainer(
      duration: animations.ringTransition,
      curve: animations.standardCurve,
      color: bg,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.m12,
                  AppSpacing.xs4,
                  AppSpacing.l16,
                  AppSpacing.s8,
                ),
                child: Row(
                  children: [
                    AppIconButton(
                      icon: Symbols.keyboard_arrow_down_rounded,
                      semanticLabel: l10n.actionMinimize,
                      backgroundColor: Colors.transparent,
                      foregroundColor: fg,
                      outlined: true,
                      onPressed: viewModel.minimize,
                    ),
                    horizontalSpaceS,
                    Expanded(
                      child: Text(
                        l10n.bakeBatchSubtitle(
                          batch.productName,
                          batch.versionCode,
                          batch.batchNumber,
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ),
                    if (!finished) ...[
                      horizontalSpaceS,
                      _PauseToggle(
                        paused: viewModel.isPaused,
                        onTap: viewModel.togglePause,
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: AnimatedSwitcher(
                  duration: animations.screen,
                  switchInCurve: animations.bounceCurve,
                  switchOutCurve: animations.exitCurve,
                  child: finished
                      ? _buildFinishedBody(context, viewModel, batch)
                      : _buildRunningBody(context, viewModel, batch),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRunningBody(
    BuildContext context,
    OvenTimerViewModel viewModel,
    Batch batch,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final stage = batch.currentStage;
    final stages = batch.stages;
    final hasNext = batch.currentStageIndex + 1 < stages.length;
    final nextStage = hasNext ? stages[batch.currentStageIndex + 1] : null;
    final paused = viewModel.isPaused;

    return Padding(
      key: const ValueKey('timer_running'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl20,
        AppSpacing.m12,
        AppSpacing.xl20,
        AppSpacing.xxl24,
      ),
      child: Column(
        children: [
          Wrap(
            spacing: 6,
            runSpacing: 6,
            alignment: WrapAlignment.center,
            children: [
              for (var i = 0; i < stages.length; i++)
                _StageBadge(
                  label: stages[i].name,
                  active: i == batch.currentStageIndex,
                  done: i < batch.currentStageIndex,
                ),
            ],
          ),
          verticalSpaceL,
          OvenConicRing(
            progress: viewModel.progress,
            remaining: viewModel.remaining,
            stageName: paused
                ? l10n.timerPausedLabel
                : (stage?.name ?? l10n.actionBake),
            temperatureNote: stage?.temperatureNote ?? '',
            motionNonce: viewModel.motionNonce,
            animateFromRemaining: viewModel.animateFromRemaining,
            animateFromProgress: viewModel.animateFromProgress,
            paused: paused,
          ),
          verticalSpaceL,
          Text(
            nextStage != null
                ? l10n.timerNextStagePrefix(nextStage.name, nextStage.minutes)
                : l10n.timerLastStageHint,
            textAlign: TextAlign.center,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w400,
              color: colors.secondaryContainer,
            ),
          ),
          const Spacer(),
          Row(
            children: [
              Expanded(
                child: Stack(
                  clipBehavior: Clip.none,
                  alignment: Alignment.center,
                  children: [
                    Pressable(
                      onTap: () => viewModel.addMinutes(5),
                      effect: PressableEffect.scale,
                      pressedScale: AppAnimations.pressedScaleTimer,
                      hasShadow: false,
                      borderRadius: AppRadius.pillBorder,
                      backgroundColor: Colors.transparent,
                      borderColor: tokens.onNavBand,
                      semanticLabel: l10n.actionAddFiveMin,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(
                          minHeight: AppSpacing.keyHeight56,
                          minWidth: double.infinity,
                        ),
                        child: Center(
                          child: Text(
                            l10n.actionAddFiveMin,
                            style: AppTextStyles.style(
                              size: 16,
                              weight: FontWeight.w800,
                              color: tokens.onNavBand,
                            ),
                          ),
                        ),
                      ),
                    ),
                    // El “+5 min” sube desde el botón, lejos de los números.
                    if (viewModel.motionNonce > 0 &&
                        viewModel.lastAddedMinutes != null)
                      Positioned(
                        top: -44,
                        child: TimerAddBurst(
                          key: ValueKey('burst_${viewModel.motionNonce}'),
                          label: l10n.timerAddedMinutes(
                            viewModel.lastAddedMinutes!,
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              horizontalSpace(10),
              Expanded(
                child: Pressable(
                  onTap: viewModel.finishStageNow,
                  effect: PressableEffect.scale,
                  pressedScale: AppAnimations.pressedScaleTimer,
                  hasShadow: false,
                  borderRadius: AppRadius.pillBorder,
                  backgroundColor: colors.primary,
                  borderColor: colors.primary,
                  semanticLabel: l10n.actionFinishNow,
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      minHeight: AppSpacing.keyHeight56,
                    ),
                    child: Center(
                      child: Text(
                        l10n.actionFinishNow,
                        style: AppTextStyles.style(
                          size: 16,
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
          verticalSpaceM,
          Wrap(
            alignment: WrapAlignment.center,
            spacing: AppSpacing.s8,
            children: [
              _TimerTextAction(
                icon: Symbols.edit_note_rounded,
                label: l10n.timerLogChangeCta,
                color: tokens.onNavBand,
                onPressed: AppHaptics.wrap(viewModel.openLogChange),
              ),
              _TimerTextAction(
                icon: Symbols.cancel_rounded,
                label: l10n.timerCancelCta,
                color: colors.secondaryContainer,
                onPressed: AppHaptics.wrap(
                  () => _confirmCancel(context, viewModel, batch),
                ),
              ),
            ],
          ),
          verticalSpaceXs,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(
                paused
                    ? Symbols.notifications_paused_rounded
                    : Symbols.notifications_active_rounded,
                size: 16,
                color: colors.secondaryContainer,
              ),
              horizontalSpace(6),
              Text(
                paused ? l10n.timerPausedNotice : l10n.timerBackgroundNotice,
                style: AppTextStyles.style(
                  size: 13,
                  weight: FontWeight.w400,
                  color: colors.secondaryContainer,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _confirmCancel(
    BuildContext context,
    OvenTimerViewModel viewModel,
    Batch batch,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      title: l10n.timerCancelConfirmTitle,
      message: l10n.timerCancelConfirmBody(batch.shortLabel),
      cancelLabel: l10n.timerCancelKeep,
      confirmLabel: l10n.timerCancelConfirm,
    );
    if (!confirmed || !context.mounted) return;
    final cancelled = await viewModel.cancelBatch();
    if (!cancelled || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.timerCancelledSnack)));
    viewModel.minimize();
  }

  Widget _buildFinishedBody(
    BuildContext context,
    OvenTimerViewModel viewModel,
    Batch batch,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    return Padding(
      key: const ValueKey('timer_finished'),
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.xl20,
        AppSpacing.m12,
        AppSpacing.xl20,
        AppSpacing.xxl24,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BounceIn(
            visible: true,
            child: Container(
              width: 140,
              height: 140,
              decoration: BoxDecoration(
                color: colors.surface,
                shape: BoxShape.circle,
                border: Border.all(
                  color: colors.onPrimary,
                  width: tokens.borderWidth,
                ),
                boxShadow: [AppShadows.hardLg(colors.onPrimary)],
              ),
              child: Center(
                child: AppIcon(
                  Symbols.notifications_active_rounded,
                  size: 72,
                  color: colors.onPrimary,
                  filled: true,
                ),
              ),
            ),
          ),
          verticalSpaceL,
          Text(
            l10n.timerFinishedHeadline,
            textAlign: TextAlign.center,
            style: AppTextStyles.style(
              size: 52,
              weight: FontWeight.w800,
              height: 1.0,
              letterSpacing: -1.8,
              color: colors.onPrimary,
            ),
          ),
          verticalSpaceS,
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 260),
            child: Text(
              l10n.timerFinishedBody(batch.batchNumber),
              textAlign: TextAlign.center,
              style: AppTextStyles.style(
                size: 17,
                weight: FontWeight.w400,
                height: 1.4,
                color: colors.onPrimary,
              ),
            ),
          ),
          verticalSpaceXxxl,
          AppButton.secondary(
            label: l10n.actionReviewNow,
            icon: Symbols.rate_review_rounded,
            expanded: true,
            onPressed: viewModel.goToQualityCheck,
          ),
          verticalSpace(10),
          Pressable(
            onTap: () => viewModel.addMinutes(2),
            effect: PressableEffect.scale,
            pressedScale: AppAnimations.pressedScaleTimer,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: Colors.transparent,
            borderColor: colors.onPrimary,
            semanticLabel: l10n.actionAddTwoMin,
            child: ConstrainedBox(
              constraints: const BoxConstraints(
                minHeight: AppSpacing.buttonHeight52,
              ),
              child: Center(
                child: Text(
                  l10n.actionAddTwoMin,
                  style: AppTextStyles.style(
                    size: 16,
                    weight: FontWeight.w700,
                    color: colors.onPrimary,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  OvenTimerViewModel viewModelBuilder(BuildContext context) =>
      getIt<OvenTimerViewModel>();
}

/// Acción de texto secundaria bajo los botones del temporizador.
class _TimerTextAction extends StatelessWidget {
  const _TimerTextAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onPressed,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return TextButton.icon(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: color,
        minimumSize: const Size(48, 44),
      ),
      icon: AppIcon(icon, size: 18, color: color),
      label: Text(
        label,
        style: AppTextStyles.style(
          size: 14,
          weight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

/// Píldora «Pausar / Seguir» en la cabecera; se rellena mientras está en pausa.
class _PauseToggle extends StatelessWidget {
  const _PauseToggle({required this.paused, required this.onTap});

  final bool paused;
  final Future<void> Function() onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final fg = paused ? colors.onPrimary : tokens.onNavBand;
    final label = paused ? l10n.actionResumeTimer : l10n.actionPauseTimer;

    return Pressable(
      onTap: AppHaptics.wrap(onTap),
      effect: PressableEffect.scale,
      pressedScale: AppAnimations.pressedScaleTimer,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: paused ? colors.primary : Colors.transparent,
      borderColor: paused ? colors.primary : tokens.onNavBand,
      semanticLabel: label,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l16),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIcon(
                paused ? Symbols.play_arrow_rounded : Symbols.pause_rounded,
                size: 22,
                color: fg,
                filled: true,
              ),
              horizontalSpaceS,
              Text(
                label,
                style: AppTextStyles.style(
                  size: 16,
                  weight: FontWeight.w800,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StageBadge extends StatelessWidget {
  const _StageBadge({
    required this.label,
    required this.active,
    required this.done,
  });

  final String label;
  final bool active;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final bg = active ? colors.primary : Colors.transparent;
    final fg = active ? colors.onPrimary : tokens.onNavBand;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: tokens.onNavBand, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            done
                ? Symbols.check_rounded
                : (active
                      ? Symbols.local_fire_department_rounded
                      : Symbols.schedule_rounded),
            size: 16,
            color: fg,
          ),
          horizontalSpace(6),
          Text(
            label,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
