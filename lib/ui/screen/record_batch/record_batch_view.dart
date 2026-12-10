import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/ui/screen/record_batch/record_batch_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// Registra una tanda ya hecha fuera de la app (costo + almacén + unidades).
class RecordBatchView extends StackedView<RecordBatchViewModel> {
  const RecordBatchView({super.key, required this.draft});

  final NewBatchDraft draft;

  @override
  void onViewModelReady(RecordBatchViewModel viewModel) {
    viewModel.init(draft: draft);
  }

  @override
  Widget builder(
    BuildContext context,
    RecordBatchViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final d = viewModel.draft;
    final shortages = viewModel.shortageLines;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.recordBatchTitle,
              subtitle: l10n.bakeBatchSubtitle(
                d.productName,
                d.versionCode,
                d.batchNumber,
              ),
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: !viewModel.isReady
                  ? const AppDelayedLoader(
                      isLoading: true,
                      hasData: false,
                      skeleton: AppScreenSkeleton(
                        showHeroCard: false,
                        rowCount: 4,
                      ),
                      child: SizedBox.shrink(),
                    )
                  : SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.l16,
                        AppSpacing.xs4,
                        AppSpacing.l16,
                        AppSpacing.xl20,
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.recordBatchIntro,
                            style: AppTextStyles.style(
                              size: 15,
                              weight: FontWeight.w500,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          verticalSpaceL,
                          AppCard(
                            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                            child: AppStepper(
                              label: l10n.recordBatchGoodUnitsLabel,
                              hint: l10n.recordBatchGoodUnitsHint(
                                d.baseYield,
                              ),
                              min: 1,
                              value: viewModel.goodUnits,
                              onChanged: viewModel.setGoodUnits,
                            ),
                          ),
                          verticalSpaceM,
                          AppCard(
                            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                            child: AppStepper(
                              label: l10n.recordBatchDefectiveLabel,
                              hint: l10n.recordBatchDefectiveHint,
                              min: 0,
                              value: viewModel.defectiveUnits,
                              onChanged: viewModel.setDefectiveUnits,
                            ),
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.recordBatchCostTitle,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          AppCard(
                            padding: const EdgeInsets.all(14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                _CostRow(
                                  label: l10n.recordBatchTotalCostLabel,
                                  value: MoneyFormat.cup(
                                    d.totalCostCup,
                                    locale: locale,
                                  ),
                                  emphasize: true,
                                ),
                                verticalSpaceS,
                                _CostRow(
                                  label: l10n.recordBatchUnitCostLabel,
                                  value: MoneyFormat.cupPerUnit(
                                    viewModel.estimatedUnitCostCup,
                                    perUnitSuffix: l10n.perUnitSuffix,
                                    locale: locale,
                                  ),
                                ),
                                verticalSpaceXs,
                                Text(
                                  l10n.recordBatchScaleNote(
                                    QuantityFormat.decimal(
                                      d.multiplier,
                                      locale: locale,
                                    ),
                                    viewModel.totalMade,
                                  ),
                                  style: AppTextStyles.style(
                                    size: 13,
                                    weight: FontWeight.w500,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          if (shortages.isNotEmpty) ...[
                            verticalSpaceM,
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: colors.tertiaryContainer,
                                borderRadius: AppRadius.cardBorder,
                                border: Border.all(
                                  color: colors.outline,
                                  width: tokens.borderWidth,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      AppIcon(
                                        Symbols.warning_rounded,
                                        size: 20,
                                        color: colors.onTertiaryContainer,
                                      ),
                                      horizontalSpaceS,
                                      Expanded(
                                        child: Text(
                                          l10n.recordBatchShortageTitle,
                                          style: AppTextStyles.style(
                                            size: 14,
                                            weight: FontWeight.w800,
                                            color: colors.onTertiaryContainer,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  verticalSpace(6),
                                  for (final s in shortages)
                                    Text(
                                      l10n.bakeIngShortageLine(
                                        s.supplyName,
                                        QuantityFormat.decimal(
                                          s.shortageBuyUnit,
                                          locale: locale,
                                        ),
                                        s.buyUnit,
                                      ),
                                      style: AppTextStyles.style(
                                        size: 13,
                                        weight: FontWeight.w600,
                                        color: colors.onTertiaryContainer,
                                        tabular: true,
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                          if (viewModel.stockPreview.isNotEmpty) ...[
                            verticalSpaceL,
                            SectionLabel(l10n.recordBatchWarehouseTitle),
                            verticalSpaceS,
                            AppCard(
                              variant: AppCardVariant.low,
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Column(
                                children: [
                                  for (var i = 0;
                                      i < viewModel.stockPreview.length;
                                      i++) ...[
                                    if (i > 0) const AppDivider(height: 1),
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 8,
                                      ),
                                      child: Row(
                                        children: [
                                          Expanded(
                                            child: Text(
                                              viewModel
                                                  .stockPreview[i]
                                                  .supplyName,
                                              style: AppTextStyles.style(
                                                size: 14,
                                                weight: FontWeight.w700,
                                                color: colors.onSurface,
                                              ),
                                            ),
                                          ),
                                          Text(
                                            '−${QuantityFormat.decimal(viewModel.stockPreview[i].deductBuyUnit, locale: locale)} ${viewModel.stockPreview[i].buyUnit}',
                                            style: AppTextStyles.style(
                                              size: 14,
                                              weight: FontWeight.w700,
                                              color: colors.onSurface,
                                              tabular: true,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
            ),
            StickyBottomBar(
              child: AppButton.primary(
                expanded: true,
                icon: Symbols.check_rounded,
                label: l10n.recordBatchSaveCta,
                onPressed: viewModel.canSave
                    ? () => _onSave(context, viewModel)
                    : null,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onSave(
    BuildContext context,
    RecordBatchViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final batch = await viewModel.save();
    if (batch == null || !context.mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text(l10n.recordBatchSavedSnack)),
    );
    await viewModel.openSavedBatch(batch.id);
  }

  @override
  RecordBatchViewModel viewModelBuilder(BuildContext context) =>
      getIt<RecordBatchViewModel>();
}

class _CostRow extends StatelessWidget {
  const _CostRow({
    required this.label,
    required this.value,
    this.emphasize = false,
  });

  final String label;
  final String value;
  final bool emphasize;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: AppTextStyles.style(
              size: emphasize ? 15 : 14,
              weight: emphasize ? FontWeight.w800 : FontWeight.w600,
              color: colors.onSurface,
            ),
          ),
        ),
        Text(
          value,
          style: AppTextStyles.style(
            size: emphasize ? 18 : 15,
            weight: FontWeight.w800,
            color: colors.onSurface,
            tabular: true,
          ),
        ),
      ],
    );
  }
}
