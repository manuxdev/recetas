import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/ui/screen/batch_detail/batch_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S27: Detalle de tanda — foto, calificación, ganancia hasta ahora, costo real,
/// barra de distribución de unidades, resumen de calidad + nota de voz y movimientos.
class BatchDetailView extends StackedView<BatchDetailViewModel> {
  const BatchDetailView({super.key, required this.batchId});

  final String batchId;

  @override
  void onViewModelReady(BatchDetailViewModel viewModel) {
    viewModel.init(batchId);
  }

  @override
  Widget builder(
    BuildContext context,
    BatchDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final detail = viewModel.detail;
    final batch = detail?.batch;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (batch == null)
              AppScreenHeader(
                title: l10n.batchDetailTitle,
                onBack: viewModel.goBack,
              ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: viewModel.hasLoaded && detail != null && batch != null,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: true,
                  rowCount: 4,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: detail == null || batch == null
                    ? const SizedBox.shrink()
                    : AppCroissantRefresh(
                        onRefresh: viewModel.load,
                        child: ListView(
                          padding: const EdgeInsets.only(
                            bottom: AppSpacing.xl20,
                          ),
                          children: [
                            _PhotoBannerHeader(
                              batch: batch,
                              onBack: viewModel.goBack,
                              onLogChanges: viewModel.openChanges,
                              onLogLoss: viewModel.openLogLoss,
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.l16,
                                AppSpacing.l16,
                                AppSpacing.l16,
                                0,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    batch.shortLabel,
                                    style: context.text.title,
                                  ),
                                  verticalSpace(2),
                                  Text(
                                    _bakedSubtitle(context, batch.startedAt),
                                    style: context.text.help,
                                  ),
                                  verticalSpaceM,
                                  _ProfitHeroCard(batch: batch, locale: locale),
                                  verticalSpaceM,
                                  _CostChangesSummaryRow(
                                    detail: detail,
                                    locale: locale,
                                    onTap: viewModel.openChanges,
                                  ),
                                  verticalSpaceL,
                                  _UnitDistributionSection(detail: detail),
                                  if (batch.qualityCheck != null) ...[
                                    verticalSpaceL,
                                    _QualitySummaryCard(
                                      qc: batch.qualityCheck!,
                                      isPlaying: viewModel.isPlayingVoice,
                                      progress: viewModel.voiceProgress,
                                      onTogglePlay: viewModel.toggleVoicePlay,
                                      onCreateVersion:
                                          viewModel.openCreateNewVersion,
                                    ),
                                  ],
                                  verticalSpaceL,
                                  Text(
                                    l10n.batchDetailMovementsTitle,
                                    style: context.text.heading,
                                  ),
                                  verticalSpaceS,
                                  if (detail.movements.isEmpty)
                                    AppCard(
                                      variant: AppCardVariant.low,
                                      child: Text(
                                        l10n.batchDetailMovementsEmpty,
                                        style: context.text.help,
                                      ),
                                    )
                                  else
                                    for (final move in detail.movements) ...[
                                      _MovementRowCard(
                                        movement: move,
                                        locale: locale,
                                        onTap:
                                            move.kind ==
                                                    BatchMovementKind
                                                        .homeSale &&
                                                move.saleGroupId != null
                                            ? () => viewModel.openMovement(move)
                                            : null,
                                      ),
                                      verticalSpaceS,
                                    ],
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            if (detail != null && batch != null)
              StickyBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.primary(
                            label: batch.availableAtHome > 0
                                ? l10n.batchDetailSellN(batch.availableAtHome)
                                : l10n.actionSell,
                            icon: Symbols.sell_rounded,
                            expanded: true,
                            onPressed: viewModel.openQuickSale,
                          ),
                        ),
                        horizontalSpaceS,
                        Expanded(
                          child: AppButton.secondary(
                            label: l10n.actionDeliver,
                            icon: Symbols.storefront_rounded,
                            expanded: true,
                            onPressed: viewModel.openDeliver,
                          ),
                        ),
                      ],
                    ),
                    verticalSpaceS,
                    AppButton.secondary(
                      expanded: true,
                      icon: Symbols.calculate_rounded,
                      label: l10n.batchDetailRecalcCostCta,
                      onPressed: viewModel.busy('batch_detail_recalc')
                          ? null
                          : () => _confirmRecalcCost(context, viewModel),
                    ),
                    verticalSpaceS,
                    AppButton.danger(
                      expanded: true,
                      icon: Symbols.delete_rounded,
                      label: l10n.batchDetailDeleteCta,
                      onPressed: viewModel.busy('batch_detail_delete')
                          ? null
                          : () => _confirmDeleteBatch(context, viewModel),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmRecalcCost(
    BuildContext context,
    BatchDetailViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      title: l10n.batchDetailRecalcCostTitle,
      message: l10n.batchDetailRecalcCostBody,
      cancelLabel: l10n.batchDetailRecalcCostKeep,
      confirmLabel: l10n.batchDetailRecalcCostConfirm,
    );
    if (!confirmed || !context.mounted) return;

    final newCost = await viewModel.recalculateCost();
    if (!context.mounted || newCost == null) return;
    final formatted = MoneyFormat.groupInt(
      newCost,
      locale: context.localeCode,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.batchDetailRecalcCostSnack(formatted))),
    );
  }

  Future<void> _confirmDeleteBatch(
    BuildContext context,
    BatchDetailViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      title: l10n.batchDetailDeleteConfirmTitle,
      message: l10n.batchDetailDeleteConfirmBody,
      cancelLabel: l10n.batchDetailDeleteKeep,
      confirmLabel: l10n.batchDetailDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final result = await viewModel.deleteBatch();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case DeleteBatchResult.deleted:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.batchDetailDeletedSnack)),
        );
        viewModel.goBack();
      case DeleteBatchResult.hasMovements:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.batchDetailDeleteHasMovements)),
        );
      case DeleteBatchResult.notFound:
        break;
    }
  }

  String _bakedSubtitle(BuildContext context, DateTime startedAt) {
    final l10n = context.l10n;
    final date = '${startedAt.day}/${startedAt.month}';
    final days = DateTime.now().difference(startedAt).inDays;
    final ago = days <= 0
        ? l10n.batchDetailAgoToday
        : l10n.batchDetailAgoDays(days);
    return l10n.batchDetailBakedOn(date, ago);
  }

  @override
  BatchDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<BatchDetailViewModel>();
}

class _PhotoBannerHeader extends StatelessWidget {
  const _PhotoBannerHeader({
    required this.batch,
    required this.onBack,
    required this.onLogChanges,
    required this.onLogLoss,
  });

  final Batch batch;
  final VoidCallback onBack;
  final VoidCallback onLogChanges;
  final VoidCallback onLogLoss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final qc = batch.qualityCheck;

    String ratingLabel(int r) => switch (r) {
      1 => l10n.batchDetailRating1,
      2 => l10n.batchDetailRating2,
      3 => l10n.batchDetailRating3,
      4 => l10n.batchDetailRating4,
      _ => l10n.batchDetailRating5,
    };

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Container(
          height: 164,
          width: double.infinity,
          decoration: BoxDecoration(
            color: tokens.photoStripeLight,
            border: Border(
              bottom: BorderSide(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
          ),
          child: _buildPhotoContent(context, qc?.photoPath),
        ),
        Positioned(
          left: AppSpacing.m12,
          top: AppSpacing.s8,
          child: AppIconButton(
            icon: Symbols.arrow_back_rounded,
            semanticLabel: l10n.actionBack,
            onPressed: onBack,
          ),
        ),
        Positioned(
          right: AppSpacing.m12,
          top: AppSpacing.s8,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AppIconButton(
                icon: Symbols.edit_note_rounded,
                semanticLabel: l10n.batchDetailLogChangesTooltip,
                onPressed: onLogChanges,
              ),
              horizontalSpaceS,
              AppIconButton(
                icon: Symbols.heart_broken_rounded,
                semanticLabel: l10n.batchDetailLogLossTooltip,
                onPressed: onLogLoss,
              ),
            ],
          ),
        ),
        if (qc != null)
          Positioned(
            right: AppSpacing.l16,
            bottom: -18,
            child: Transform.rotate(
              angle: -0.05,
              child: Container(
                height: 40,
                padding: const EdgeInsets.fromLTRB(8, 0, 12, 0),
                decoration: BoxDecoration(
                  color: colors.primary,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                  boxShadow: [tokens.hardShadow],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      FaceRating.iconFor(qc.rating),
                      size: 22,
                      color: colors.onPrimary,
                      filled: true,
                    ),
                    horizontalSpaceXs,
                    Text(
                      l10n.batchDetailRatingPill(
                        qc.rating,
                        ratingLabel(qc.rating),
                      ),
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildPhotoContent(BuildContext context, String? storedPath) {
    final photoPath = LocalMediaPath.resolve(storedPath);
    if (!kIsWeb && photoPath != null) {
      final file = File(photoPath);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => _buildPhotoFallback(context),
        );
      }
    }
    return _buildPhotoFallback(context);
  }

  Widget _buildPhotoFallback(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            Symbols.bakery_dining_rounded,
            size: 40,
            color: colors.onSurfaceVariant,
          ),
          verticalSpaceXs,
          Text(
            l10n.batchDetailPhotoPlaceholder(batch.batchNumber),
            style: context.text.help,
          ),
        ],
      ),
    );
  }
}

class _ProfitHeroCard extends StatelessWidget {
  const _ProfitHeroCard({required this.batch, required this.locale});

  final Batch batch;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final profit = batch.realizedProfitCup;
    final isNeg = profit < 0;

    return AppCard(
      variant: AppCardVariant.hero,
      elevated: true,
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.batchDetailProfitSoFar,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w700,
              color: colors.onPrimary,
            ),
          ),
          verticalSpaceXs,
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: isNeg
                      ? colors.errorContainer
                      : tokens.successContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Center(
                  child: AppIcon(
                    isNeg
                        ? Symbols.arrow_downward_rounded
                        : Symbols.arrow_upward_rounded,
                    size: 20,
                    color: isNeg
                        ? colors.onErrorContainer
                        : tokens.onSuccessContainer,
                  ),
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Flexible(
                      child: Text(
                        MoneyFormat.signedNumber(profit, locale: locale),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: AppTextStyles.style(
                          size: 38,
                          weight: FontWeight.w800,
                          height: 1.0,
                          letterSpacing: -1.2,
                          color: colors.onPrimary,
                          tabular: true,
                        ),
                      ),
                    ),
                    horizontalSpaceXs,
                    Text(
                      'CUP',
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w800,
                        color: colors.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceM,
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: _HeroSubTile(
                    label: l10n.batchDetailCosted,
                    value: MoneyFormat.groupInt(
                      batch.totalCostCup,
                      locale: locale,
                    ),
                    footnote: l10n.batchDetailRealUnitCost(
                      MoneyFormat.groupInt(batch.unitCostCup, locale: locale),
                    ),
                  ),
                ),
                horizontalSpaceS,
                Expanded(
                  child: _HeroSubTile(
                    label: l10n.batchDetailCameIn,
                    value: MoneyFormat.groupInt(
                      batch.revenueCup,
                      locale: locale,
                    ),
                    footnote: l10n.batchDetailSoldCount(batch.soldUnits),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _HeroSubTile extends StatelessWidget {
  const _HeroSubTile({
    required this.label,
    required this.value,
    required this.footnote,
  });

  final String label;
  final String value;
  final String footnote;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.keyBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.help.copyWith(fontSize: 12)),
          verticalSpace(2),
          Text(
            value,
            style: AppTextStyles.style(
              size: 17,
              weight: FontWeight.w800,
              color: colors.onSurface,
              tabular: true,
            ),
          ),
          Text(
            footnote,
            style: AppTextStyles.style(
              size: 12,
              weight: FontWeight.w400,
              color: colors.onSurface,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _CostChangesSummaryRow extends StatelessWidget {
  const _CostChangesSummaryRow({
    required this.detail,
    required this.locale,
    required this.onTap,
  });

  final BatchDetail detail;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m12,
        vertical: AppSpacing.m12,
      ),
      child: Row(
        children: [
          AppIcon(
            Symbols.receipt_long_rounded,
            size: 22,
            color: colors.onSurface,
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.batchDetailCostSummaryTitle(
                    MoneyFormat.groupInt(
                      detail.batch.totalCostCup,
                      locale: locale,
                    ),
                    MoneyFormat.groupInt(
                      detail.realUnitCostCup,
                      locale: locale,
                    ),
                  ),
                  style: AppTextStyles.style(
                    size: 14,
                    weight: FontWeight.w800,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
                Text(
                  l10n.batchDetailCostSummarySub(
                    MoneyFormat.groupInt(
                      detail.baseUnitCostCup,
                      locale: locale,
                    ),
                    detail.changesCount,
                  ),
                  style: context.text.help,
                ),
              ],
            ),
          ),
          AppIcon(
            Symbols.chevron_right_rounded,
            size: 22,
            color: colors.onSurface,
          ),
        ],
      ),
    );
  }
}

class _UnitDistributionSection extends StatelessWidget {
  const _UnitDistributionSection({required this.detail});

  final BatchDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final batch = detail.batch;

    final sold = batch.soldUnits;
    final inPlaces = detail.unitsInPlaces;
    final atHome = batch.availableAtHome;
    final lost = batch.totalLostUnits;
    final denom = math.max(1, sold + inPlaces + atHome + lost);

    final segments = [
      (l10n.batchDetailSegSold, sold, tokens.onSuccessContainer),
      (l10n.batchDetailSegPlaces, inPlaces, colors.secondaryContainer),
      (l10n.batchDetailSegHome, atHome, colors.surface),
      (l10n.batchDetailSegLost, lost, colors.tertiary),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Text(
                l10n.batchDetailWhereTitle(batch.goodUnits),
                style: context.text.heading,
              ),
            ),
            Text(
              l10n.batchDetailWhereOf(batch.expectedUnits),
              style: context.text.help,
            ),
          ],
        ),
        verticalSpaceS,
        TweenAnimationBuilder<double>(
          key: ValueKey('bar_${batch.id}_$sold$inPlaces$atHome$lost'),
          tween: Tween(begin: 0.0, end: 1.0),
          duration: animations.progressFill,
          curve: animations.standardCurve,
          builder: (context, factor, _) {
            return Container(
              height: 26,
              decoration: BoxDecoration(
                color: colors.surface,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Row(
                children: [
                  for (final seg in segments)
                    if (seg.$2 > 0)
                      Expanded(
                        flex: math.max(1, (seg.$2 * 100 * factor).round()),
                        child: Container(
                          decoration: BoxDecoration(
                            color: seg.$3,
                            border: Border(
                              right: BorderSide(
                                color: colors.outline,
                                width: 1.5,
                              ),
                            ),
                          ),
                        ),
                      ),
                  if (factor < 1.0)
                    Expanded(
                      flex: math.max(1, (denom * 100 * (1.0 - factor)).round()),
                      child: const SizedBox.shrink(),
                    ),
                ],
              ),
            );
          },
        ),
        verticalSpaceS,
        Wrap(
          spacing: AppSpacing.l16,
          runSpacing: AppSpacing.s8,
          children: [
            for (final seg in segments)
              SizedBox(
                width: 148,
                child: Row(
                  children: [
                    Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: seg.$3,
                        borderRadius: BorderRadius.circular(5),
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                      ),
                    ),
                    horizontalSpaceS,
                    Expanded(
                      child: Text(
                        seg.$1,
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w400,
                          color: colors.onSurface,
                        ),
                      ),
                    ),
                    Text(
                      '${seg.$2}',
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _QualitySummaryCard extends StatelessWidget {
  const _QualitySummaryCard({
    required this.qc,
    required this.isPlaying,
    required this.progress,
    required this.onTogglePlay,
    required this.onCreateVersion,
  });

  final QualityCheck qc;
  final bool isPlaying;
  final double progress;
  final VoidCallback onTogglePlay;
  final VoidCallback onCreateVersion;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final hasNote =
        qc.nextChangeNote != null && qc.nextChangeNote!.trim().isNotEmpty;
    final voiceDur = qc.voiceNoteDurationSec;
    final bars = qc.voiceBars.isNotEmpty
        ? qc.voiceBars
        : const [10, 18, 24, 14, 26, 20, 12, 24, 28, 18, 14, 22];

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(l10n.batchDetailHowItWent, style: context.text.heading),
          if (qc.likedTags.isNotEmpty || qc.missedTags.isNotEmpty) ...[
            verticalSpaceS,
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: [
                for (final t in qc.likedTags)
                  _QcBadge(
                    icon: Symbols.check_rounded,
                    label: t,
                    bg: tokens.navBand,
                    fg: colors.primary,
                  ),
                for (final m in qc.missedTags)
                  _QcBadge(
                    icon: Symbols.add_rounded,
                    label: m,
                    bg: colors.tertiary,
                    fg: colors.onTertiary,
                  ),
              ],
            ),
          ],
          if (hasNote) ...[
            verticalSpaceM,
            Text(
              '«${qc.nextChangeNote!.trim()}»',
              style: AppTextStyles.style(
                size: 15,
                weight: FontWeight.w400,
                height: 1.4,
                color: colors.onSurface,
              ),
            ),
          ],
          if (voiceDur != null && voiceDur > 0) ...[
            verticalSpaceM,
            Container(
              padding: const EdgeInsets.fromLTRB(4, 4, 12, 4),
              decoration: BoxDecoration(
                color: tokens.background,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              ),
              child: Row(
                children: [
                  Pressable(
                    onTap: onTogglePlay,
                    effect: PressableEffect.scale,
                    hasShadow: false,
                    borderRadius: AppRadius.pillBorder,
                    backgroundColor: tokens.navBand,
                    semanticLabel: l10n.qcVoicePlay,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: Center(
                        child: AppIcon(
                          isPlaying
                              ? Symbols.pause_rounded
                              : Symbols.play_arrow_rounded,
                          size: 24,
                          color: colors.primary,
                          filled: true,
                        ),
                      ),
                    ),
                  ),
                  horizontalSpaceS,
                  Expanded(
                    child: SizedBox(
                      height: 28,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          for (var i = 0; i < bars.length; i++)
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 1,
                                ),
                                child: Container(
                                  height: bars[i].toDouble().clamp(6.0, 26.0),
                                  decoration: BoxDecoration(
                                    color: (i / bars.length) < progress
                                        ? colors.onSurface
                                        : colors.secondaryContainer,
                                    borderRadius: AppRadius.pillBorder,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ),
                  horizontalSpaceS,
                  Text(
                    '0:${(progress * voiceDur).floor().toString().padLeft(2, '0')} / 0:${voiceDur.toString().padLeft(2, '0')}',
                    style: AppTextStyles.style(
                      size: 12,
                      weight: FontWeight.w700,
                      color: colors.onSurface,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ),
          ],
          if (hasNote || qc.missedTags.isNotEmpty) ...[
            verticalSpaceS,
            Align(
              alignment: Alignment.centerLeft,
              child: AppButton.text(
                label: l10n.batchDetailCreateVersionCta,
                compact: true,
                onPressed: onCreateVersion,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _QcBadge extends StatelessWidget {
  const _QcBadge({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 15, color: fg),
          horizontalSpace(4),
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

class _MovementRowCard extends StatelessWidget {
  const _MovementRowCard({
    required this.movement,
    required this.locale,
    this.onTap,
  });

  final BatchMovement movement;
  final String locale;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final isLoss = movement.kind == BatchMovementKind.loss;

    final IconData icon = switch (movement.kind) {
      BatchMovementKind.homeSale => Symbols.payments_rounded,
      BatchMovementKind.settlement => Symbols.handshake_rounded,
      BatchMovementKind.delivery => Symbols.storefront_rounded,
      BatchMovementKind.loss => Symbols.heart_broken_rounded,
    };

    final dt = movement.timestamp;
    final whenText =
        '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';

    final String rightText;
    final Color rightColor;
    if (movement.amountCup == null) {
      rightText = '${movement.units} u';
      rightColor = colors.onSurface;
    } else if (movement.amountCup! < 0) {
      rightText = MoneyFormat.signedNumber(movement.amountCup!, locale: locale);
      rightColor = colors.onErrorContainer;
    } else {
      rightText = MoneyFormat.signedNumber(movement.amountCup!, locale: locale);
      rightColor = tokens.onSuccessContainer;
    }

    return AppCard(
      backgroundColor: isLoss ? colors.errorContainer : colors.surface,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                icon,
                size: 20,
                color: isLoss ? colors.onErrorContainer : colors.onSurface,
              ),
            ),
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.title,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  '$whenText · ${movement.subtitle}',
                  style: context.text.help,
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          Text(
            rightText,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w800,
              color: rightColor,
              tabular: true,
            ),
          ),
          if (onTap != null) ...[
            horizontalSpace(4),
            AppIcon(
              Symbols.chevron_right_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
  }
}
