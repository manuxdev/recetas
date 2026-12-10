import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/batches/batches_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S20: Listado de tandas agrupado por urgencia (En el horno, Falta revisar,
/// Terminadas) con filtros por producto y botón flotante Hornear.
class BatchesView extends StackedView<BatchesViewModel> {
  const BatchesView({super.key});

  @override
  void onViewModelReady(BatchesViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    BatchesViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final navClearance = HangingTagNavBar.scrollBottomClearance(
      context,
      hasFab: true,
    );
    final fabBottom = HangingTagNavBar.fabBottomOffset(context);

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              GuideShowcase(
                showcaseKey: GuideKeys.bakeHeader,
                title: l10n.guideBakeHeaderTitle,
                description: l10n.guideBakeHeaderBody,
                targetBorderRadius: AppRadius.cardBorder,
                child: AppScreenHeader(title: l10n.tabBatches),
              ),
              if (viewModel.hasAnyBatches &&
                  viewModel.productFilters.isNotEmpty)
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    0,
                    AppSpacing.l16,
                    AppSpacing.s8,
                  ),
                  child: Row(
                    children: [
                      AppChip(
                        label: l10n.batchesFilterAll,
                        selected: viewModel.selectedProductId == null,
                        onTap: () => viewModel.selectProductFilter(null),
                      ),
                      for (final filter in viewModel.productFilters) ...[
                        horizontalSpaceS,
                        AppChip(
                          label: filter.$2,
                          selected: viewModel.selectedProductId == filter.$1,
                          onTap: () => viewModel.selectProductFilter(filter.$1),
                        ),
                      ],
                    ],
                  ),
                ),
              Expanded(
                child: AppCroissantRefresh(
                  onRefresh: viewModel.load,
                  child: !viewModel.hasAnyBatches
                      ? SingleChildScrollView(
                          padding: EdgeInsets.only(bottom: navClearance),
                          child: GuideShowcase(
                            showcaseKey: GuideKeys.bakeFirstBatch,
                            title: l10n.guideBakeListTitle,
                            description: l10n.guideBakeListBody,
                            targetBorderRadius: AppRadius.cardBorder,
                            child: AppEmptyState(
                              icon: Symbols.local_fire_department_rounded,
                              badgeColor: colors.primary,
                              title: l10n.emptyBatchesTitle,
                              description: l10n.emptyBatchesBody,
                              actionLabel: l10n.emptyBatchesCta,
                              actionIcon: Symbols.local_fire_department_rounded,
                              onAction: viewModel.openBakeFlow,
                            ),
                          ),
                        )
                      : ListView(
                          padding: EdgeInsets.fromLTRB(
                            AppSpacing.l16,
                            AppSpacing.xs4,
                            AppSpacing.l16,
                            navClearance,
                          ),
                          children: [
                            if (viewModel.bakingBatches.isNotEmpty) ...[
                              Text(
                                l10n.batchesSectionOven,
                                style: context.text.heading,
                              ),
                              verticalSpaceS,
                              for (
                                var i = 0;
                                i < viewModel.bakingBatches.length;
                                i++
                              ) ...[
                                _maybeGuideBatch(
                                  context,
                                  isFirst: i == 0,
                                  child: TimerCard(
                                    stageLabel: l10n.timerStagePill(
                                      viewModel
                                              .bakingBatches[i]
                                              .currentStageIndex +
                                          1,
                                      viewModel.bakingBatches[i].stages.isEmpty
                                          ? 1
                                          : viewModel
                                                .bakingBatches[i]
                                                .stages
                                                .length,
                                      viewModel
                                              .bakingBatches[i]
                                              .currentStage
                                              ?.name ??
                                          l10n.actionBake,
                                    ),
                                    batchTitle:
                                        viewModel.bakingBatches[i].isPaused
                                        ? '${viewModel.bakingBatches[i].shortLabel} · ${l10n.timerPausedLabel}'
                                        : viewModel.bakingBatches[i].shortLabel,
                                    pausedAt: viewModel
                                        .bakingBatches[i]
                                        .stagePausedAt,
                                    endsAt:
                                        viewModel
                                            .bakingBatches[i]
                                            .stageEndsAt ??
                                        DateTime.now(),
                                    totalDuration: Duration(
                                      minutes:
                                          viewModel
                                              .bakingBatches[i]
                                              .currentStage
                                              ?.minutes ??
                                          10,
                                    ),
                                    onReview: () => viewModel.openOvenTimer(
                                      viewModel.bakingBatches[i],
                                    ),
                                    onTap: () => viewModel.openOvenTimer(
                                      viewModel.bakingBatches[i],
                                    ),
                                  ),
                                ),
                                verticalSpaceM,
                              ],
                            ] else if (viewModel
                                .pendingQcBatches
                                .isNotEmpty) ...[
                              Row(
                                children: [
                                  Text(
                                    l10n.batchesSectionReview,
                                    style: context.text.heading,
                                  ),
                                  horizontalSpaceS,
                                  _CountBadge(
                                    count: viewModel.pendingQcBatches.length,
                                  ),
                                ],
                              ),
                              verticalSpaceS,
                              for (
                                var i = 0;
                                i < viewModel.pendingQcBatches.length;
                                i++
                              ) ...[
                                _maybeGuideBatch(
                                  context,
                                  isFirst: i == 0,
                                  child: _PendingQcRow(
                                    batch: viewModel.pendingQcBatches[i],
                                    onReview: () => viewModel.openQualityCheck(
                                      viewModel.pendingQcBatches[i],
                                    ),
                                  ),
                                ),
                                verticalSpaceM,
                              ],
                            ] else if (viewModel
                                .completedBatches
                                .isNotEmpty) ...[
                              Text(
                                l10n.batchesSectionDone,
                                style: context.text.heading,
                              ),
                              verticalSpaceS,
                              for (
                                var i = 0;
                                i < viewModel.completedBatches.length;
                                i++
                              ) ...[
                                _maybeGuideBatch(
                                  context,
                                  isFirst: i == 0,
                                  child: _CompletedBatchRow(
                                    batch: viewModel.completedBatches[i],
                                    onTap: () => viewModel.openBatchDetail(
                                      viewModel.completedBatches[i],
                                    ),
                                  ),
                                ),
                                verticalSpaceS,
                              ],
                            ],
                            // Secciones restantes sin highlight de guía
                            if (viewModel.bakingBatches.isNotEmpty &&
                                viewModel.pendingQcBatches.isNotEmpty) ...[
                              Row(
                                children: [
                                  Text(
                                    l10n.batchesSectionReview,
                                    style: context.text.heading,
                                  ),
                                  horizontalSpaceS,
                                  _CountBadge(
                                    count: viewModel.pendingQcBatches.length,
                                  ),
                                ],
                              ),
                              verticalSpaceS,
                              for (final batch
                                  in viewModel.pendingQcBatches) ...[
                                _PendingQcRow(
                                  batch: batch,
                                  onReview: () =>
                                      viewModel.openQualityCheck(batch),
                                ),
                                verticalSpaceM,
                              ],
                            ],
                            if ((viewModel.bakingBatches.isNotEmpty ||
                                    viewModel.pendingQcBatches.isNotEmpty) &&
                                viewModel.completedBatches.isNotEmpty) ...[
                              Text(
                                l10n.batchesSectionDone,
                                style: context.text.heading,
                              ),
                              verticalSpaceS,
                              for (final batch
                                  in viewModel.completedBatches) ...[
                                _CompletedBatchRow(
                                  batch: batch,
                                  onTap: () => viewModel.openBatchDetail(batch),
                                ),
                                verticalSpaceS,
                              ],
                            ],
                          ],
                        ),
                ),
              ),
            ],
          ),
          if (viewModel.hasAnyBatches)
            Positioned(
              right: AppSpacing.l16,
              bottom: fabBottom,
              child: GuideShowcase(
                showcaseKey: GuideKeys.bakeFab,
                title: l10n.guideBakeFabTitle,
                description: l10n.guideBakeFabBody,
                targetBorderRadius: AppRadius.pillBorder,
                child: AppButton.primary(
                  label: l10n.actionBake,
                  icon: Symbols.local_fire_department_rounded,
                  onPressed: viewModel.openBakeFlow,
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _maybeGuideBatch(
    BuildContext context, {
    required bool isFirst,
    required Widget child,
  }) {
    if (!isFirst) return child;
    final l10n = context.l10n;
    return GuideShowcase(
      showcaseKey: GuideKeys.bakeFirstBatch,
      title: l10n.guideBakeListTitle,
      description: l10n.guideBakeListBody,
      targetBorderRadius: AppRadius.cardBorder,
      child: child,
    );
  }

  @override
  BatchesViewModel viewModelBuilder(BuildContext context) =>
      getIt<BatchesViewModel>();
}

class _CountBadge extends StatelessWidget {
  const _CountBadge({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      constraints: const BoxConstraints(minWidth: 22, minHeight: 22),
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: colors.tertiary,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(
          color: colors.outline,
          width: context.tokens.borderWidth,
        ),
      ),
      child: Center(
        child: Text(
          '$count',
          style: AppTextStyles.style(
            size: 11,
            weight: FontWeight.w800,
            color: colors.onTertiary,
          ),
        ),
      ),
    );
  }
}

class _PendingQcRow extends StatelessWidget {
  const _PendingQcRow({required this.batch, required this.onReview});

  final Batch batch;
  final VoidCallback onReview;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final l10n = context.l10n;
    final finishedAt = batch.finishedBakingAt ?? batch.startedAt;
    final minsAgo = DateTime.now()
        .difference(finishedAt)
        .inMinutes
        .clamp(1, 999);

    return AppCard(
      backgroundColor: colors.tertiary,
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batch.shortLabel,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onTertiary,
                  ),
                ),
                Text(
                  l10n.batchesFinishedAgo(minsAgo, batch.expectedUnits),
                  style: AppTextStyles.style(
                    size: 13,
                    weight: FontWeight.w400,
                    color: colors.onTertiary,
                  ),
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          AppButton.secondary(
            label: l10n.actionReview,
            compact: true,
            onPressed: onReview,
          ),
        ],
      ),
    );
  }
}

class _CompletedBatchRow extends StatelessWidget {
  const _CompletedBatchRow({required this.batch, required this.onTap});

  final Batch batch;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;
    final locale = context.localeCode;
    final unitCostText = MoneyFormat.groupInt(
      batch.unitCostCup,
      locale: locale,
    );
    final stockLabel = batch.availableAtHome > 0
        ? l10n.batchesStatusAtHome(batch.availableAtHome)
        : l10n.batchesStatusSoldOut;

    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(10, 10, 12, 10),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: tokens.photoStripeLight,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                Symbols.bakery_dining_rounded,
                size: 26,
                color: colors.onSurfaceVariant,
              ),
            ),
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  batch.shortLabel,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  l10n.batchesRowSummary(batch.goodUnits, unitCostText),
                  style: context.text.help,
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              MoneyPill(amountCup: batch.realizedProfitCup, outlined: false),
              Text(
                stockLabel,
                style: AppTextStyles.style(
                  size: 11,
                  weight: FontWeight.w400,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
