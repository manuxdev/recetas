import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/version_detail/version_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S42: Detalle de versión de receta con costo recalculado hoy, etapas e historial.
class VersionDetailView extends StackedView<VersionDetailViewModel> {
  const VersionDetailView({super.key, required this.versionId});

  final String versionId;

  @override
  VersionDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<VersionDetailViewModel>();

  @override
  void onViewModelReady(VersionDetailViewModel viewModel) =>
      viewModel.init(versionId);

  @override
  Widget builder(
    BuildContext context,
    VersionDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final stats = viewModel.stats;

    String formatDate(DateTime dt) =>
        '${dt.day.toString().padLeft(2, '0')}/${dt.month.toString().padLeft(2, '0')}';

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: stats == null
                  ? ''
                  : '${stats.product.name} ${stats.summary.code}',
              subtitle: stats == null
                  ? null
                  : l10n.verDetailCreatedOn(
                      stats.summary.title,
                      formatDate(stats.createdAt),
                    ),
              onBack: viewModel.goBack,
              trailing: stats == null
                  ? null
                  : AppIconButton(
                      icon: Symbols.edit_rounded,
                      semanticLabel: l10n.verDetailEditTooltip,
                      onPressed: viewModel.openEditVersion,
                    ),
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: viewModel.hasLoaded,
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
                child: stats == null
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.l16,
                                AppSpacing.xs4,
                                AppSpacing.l16,
                                AppSpacing.xl20,
                              ),
                              children: [
                                _CostTodayHeroCard(stats: stats),
                                verticalSpaceM,
                                AppSegmentedControl<VersionDetailTab>(
                                  selected: viewModel.tab,
                                  expanded: true,
                                  onChanged: viewModel.setTab,
                                  options: [
                                    AppChipOption(
                                      value: VersionDetailTab.recipe,
                                      label: l10n.verDetailTabRecipe,
                                    ),
                                    AppChipOption(
                                      value: VersionDetailTab.history,
                                      label: l10n.verDetailTabHistory,
                                    ),
                                  ],
                                ),
                                verticalSpaceM,
                                if (viewModel.tab == VersionDetailTab.recipe)
                                  _RecipeTabBody(stats: stats)
                                else
                                  _HistoryTabBody(
                                    stats: stats,
                                    formatDate: formatDate,
                                    colors: colors,
                                    tokens: tokens,
                                    locale: locale,
                                    onOpenBatch: viewModel.openBatchDetail,
                                  ),
                              ],
                            ),
                          ),
                          StickyBottomBar(
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                AppButton.primary(
                                  expanded: true,
                                  icon: Symbols.local_fire_department_rounded,
                                  label: l10n.verDetailBakeThisCta,
                                  onPressed: viewModel.bakeThisVersion,
                                ),
                                verticalSpaceS,
                                AppButton.secondary(
                                  expanded: true,
                                  icon: Symbols.edit_note_rounded,
                                  label: l10n.recordBatchCta,
                                  onPressed: viewModel.recordAlreadyBaked,
                                ),
                                verticalSpaceS,
                                AppButton.danger(
                                  expanded: true,
                                  icon: Symbols.delete_rounded,
                                  label: l10n.verDetailDeleteCta,
                                  onPressed: viewModel.busy(
                                        'version_detail_delete',
                                      )
                                      ? null
                                      : () => _confirmDeleteVersion(
                                          context,
                                          viewModel,
                                        ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _confirmDeleteVersion(
    BuildContext context,
    VersionDetailViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final confirmed = await showAppConfirmSheet(
      context,
      title: l10n.verDetailDeleteConfirmTitle,
      message: l10n.verDetailDeleteConfirmBody,
      cancelLabel: l10n.verDetailDeleteKeep,
      confirmLabel: l10n.verDetailDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final result = await viewModel.deleteVersion();
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    switch (result) {
      case DeleteRecipeVersionResult.deleted:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.verDetailDeletedSnack)),
        );
        viewModel.goBack();
      case DeleteRecipeVersionResult.hasBatches:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.verDetailDeleteHasBatches)),
        );
      case DeleteRecipeVersionResult.lastVersion:
        messenger.showSnackBar(
          SnackBar(content: Text(l10n.verDetailDeleteLastVersion)),
        );
      case DeleteRecipeVersionResult.notFound:
        break;
    }
  }
}

class _CostTodayHeroCard extends StatelessWidget {
  const _CostTodayHeroCard({required this.stats});

  final VersionFullStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final locale = context.localeCode;

    final margin = stats.product.defaultPriceCup - stats.todayUnitCostCup;
    final priceStr = MoneyFormat.groupInt(
      stats.product.defaultPriceCup,
      locale: locale,
    );
    final marginStr = MoneyFormat.signedNumber(margin, locale: locale);
    final note = stats.risenSupplyNames.isNotEmpty
        ? l10n.verDetailCostUpNote(
            stats.risenSupplyNames.join(', '),
            priceStr,
            marginStr,
          )
        : l10n.verDetailCostSteadyNote(priceStr, marginStr);

    return AppCard(
      variant: AppCardVariant.hero,
      elevated: true,
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.verDetailCostTodayLabel,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w700,
              color: colors.onPrimary,
            ),
          ),
          verticalSpaceXs,
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    MoneyFormat.groupInt(
                      stats.todayUnitCostCup,
                      locale: locale,
                    ),
                    style: context.text.heroFigure.copyWith(
                      color: colors.onPrimary,
                    ),
                  ),
                  horizontalSpace(6),
                  Text(
                    'CUP c/u',
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w800,
                      color: colors.onPrimary,
                    ),
                  ),
                ],
              ),
              if (stats.costDeltaCup != 0)
                MoneyPill(amountCup: -stats.costDeltaCup, suffix: ''),
            ],
          ),
          verticalSpaceS,
          Text(
            note,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w600,
              height: 1.35,
              color: colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeTabBody extends StatelessWidget {
  const _RecipeTabBody({required this.stats});

  final VersionFullStats stats;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(l10n.verDetailIngredientsTitle, style: context.text.heading),
            Text(
              l10n.verDetailYieldLabel(stats.summary.expectedYield),
              style: context.text.help,
            ),
          ],
        ),
        verticalSpaceS,
        AppCard(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Column(
            children: [
              for (var i = 0; i < stats.ingredients.length; i++) ...[
                if (i > 0) const AppDivider(),
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          stats.ingredients[i].supplyName,
                          style: AppTextStyles.style(
                            size: 16,
                            weight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        QuantityFormat.quantityWithUnit(
                          stats.ingredients[i].quantity,
                          stats.ingredients[i].unit,
                          locale: locale,
                        ),
                        style: AppTextStyles.style(
                          size: 15,
                          weight: FontWeight.w600,
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                      horizontalSpaceM,
                      SizedBox(
                        width: 64,
                        child: Text(
                          MoneyFormat.groupInt(
                            stats.ingredients[i].lineCostCup,
                            locale: locale,
                          ),
                          textAlign: TextAlign.right,
                          style: context.text.help.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        verticalSpaceL,
        Text(l10n.verDetailOvenTitle, style: context.text.heading),
        verticalSpaceS,
        for (final stage in stats.stages) ...[
          AppCard(
            padding: const EdgeInsets.fromLTRB(10, 10, 14, 10),
            child: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '${stage.index}',
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ),
                horizontalSpaceM,
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        stage.name,
                        style: AppTextStyles.style(
                          size: 16,
                          weight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      if (stage.temperatureNote.isNotEmpty)
                        Text(stage.temperatureNote, style: context.text.help),
                    ],
                  ),
                ),
                Text(
                  '${stage.minutes} min',
                  style: AppTextStyles.style(
                    size: 17,
                    weight: FontWeight.w800,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ),
          verticalSpaceS,
        ],
      ],
    );
  }
}

class _HistoryTabBody extends StatelessWidget {
  const _HistoryTabBody({
    required this.stats,
    required this.formatDate,
    required this.colors,
    required this.tokens,
    required this.locale,
    required this.onOpenBatch,
  });

  final VersionFullStats stats;
  final String Function(DateTime) formatDate;
  final ColorScheme colors;
  final AppTokens tokens;
  final String locale;
  final ValueChanged<String> onOpenBatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final history = stats.qualityHistory;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              l10n.prodDetailBatchesCount(stats.summary.batchCount),
              style: context.text.heading,
            ),
            Text(
              l10n.verDetailHistorySummary(
                QuantityFormat.decimal(
                  stats.summary.averageRating,
                  locale: locale,
                ),
                QuantityFormat.decimal(stats.defectivePercent, locale: locale),
              ),
              style: context.text.help,
            ),
          ],
        ),
        verticalSpaceS,
        if (history.isEmpty)
          AppCard(
            padding: const EdgeInsets.all(16),
            child: Text(
              l10n.verDetailHistoryEmpty,
              style: context.text.help,
              textAlign: TextAlign.center,
            ),
          )
        else
          for (final entry in history) ...[
            AppCard(
              onTap: () => onOpenBatch(entry.batchId),
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              l10n.verDetailBatchLabel(entry.batchNumber),
                              style: AppTextStyles.style(
                                size: 15,
                                weight: FontWeight.w800,
                                color: colors.onSurface,
                              ),
                            ),
                            Text(
                              '${formatDate(entry.completedAt)} · ${l10n.verDetailGoodUnits(entry.goodUnits)}',
                              style: context.text.help,
                            ),
                          ],
                        ),
                      ),
                      AppIcon(
                        FaceRating.iconFor(entry.rating),
                        size: 22,
                        color: colors.onSurface,
                      ),
                      horizontalSpace(4),
                      Text(
                        '${entry.rating}',
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                  if (entry.likedTags.isNotEmpty ||
                      entry.missedTags.isNotEmpty) ...[
                    verticalSpaceS,
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in entry.likedTags)
                          _TagPill(
                            icon: Symbols.check_rounded,
                            label: t,
                            bg: tokens.navBand,
                            fg: colors.primary,
                          ),
                        for (final m in entry.missedTags)
                          _TagPill(
                            icon: Symbols.add_rounded,
                            label: m,
                            bg: colors.tertiary,
                            fg: colors.onTertiary,
                          ),
                      ],
                    ),
                  ],
                  if (entry.nextChangeNote != null &&
                      entry.nextChangeNote!.trim().isNotEmpty) ...[
                    verticalSpaceS,
                    Text(
                      '«${entry.nextChangeNote!.trim()}»',
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w400,
                        height: 1.4,
                        color: colors.onSurface,
                      ),
                    ),
                  ],
                  if (entry.voiceDurationSec != null) ...[
                    verticalSpaceS,
                    Row(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: tokens.navBand,
                            shape: BoxShape.circle,
                          ),
                          child: Center(
                            child: AppIcon(
                              Symbols.play_arrow_rounded,
                              size: 18,
                              color: colors.primary,
                            ),
                          ),
                        ),
                        horizontalSpaceS,
                        Text(
                          l10n.verDetailVoiceLabel(entry.voiceDurationSec!),
                          style: AppTextStyles.style(
                            size: 13,
                            weight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
            verticalSpaceS,
          ],
      ],
    );
  }
}

class _TagPill extends StatelessWidget {
  const _TagPill({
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
    final tokens = context.tokens;
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(icon, size: 14, color: fg),
          horizontalSpace(3),
          Text(
            label,
            style: AppTextStyles.style(
              size: 12,
              weight: FontWeight.w700,
              color: fg,
            ),
          ),
        ],
      ),
    );
  }
}
