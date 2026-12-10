import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/price_calculator/price_calculator_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S13: Calculadora bidireccional de precio de venta y ganancia esperada.
class PriceCalculatorView extends StackedView<PriceCalculatorViewModel> {
  const PriceCalculatorView({
    super.key,
    this.initialProductId,
    this.initialVersionId,
  });

  final String? initialProductId;
  final String? initialVersionId;

  @override
  PriceCalculatorViewModel viewModelBuilder(BuildContext context) =>
      getIt<PriceCalculatorViewModel>();

  @override
  void onViewModelReady(PriceCalculatorViewModel viewModel) => viewModel.init(
    initialProductId: initialProductId,
    initialVersionId: initialVersionId,
  );

  @override
  Widget builder(
    BuildContext context,
    PriceCalculatorViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final opt = viewModel.selected;

    Future<void> onSavePressed() async {
      if (opt == null) return;
      final ok = await viewModel.applyAsDefaultPrice();
      if (ok && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.calcPriceUpdatedSnack(opt.productName))),
        );
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(title: l10n.calcTitle, onBack: viewModel.goBack),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: viewModel.hasLoaded,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: true,
                  rowCount: 3,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: () => viewModel.load(
                  initialProductId: initialProductId,
                  initialVersionId: initialVersionId,
                ),
                child: opt == null
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.l16),
                        child: AppEmptyState(
                          framed: true,
                          icon: Symbols.calculate_rounded,
                          badgeColor: colors.secondaryContainer,
                          title: l10n.calcEmptyTitle,
                          description: l10n.calcEmptyBody,
                        ),
                      )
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
                                SectionLabel(l10n.calcPickRecipe),
                                verticalSpaceS,
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    for (final option in viewModel.options)
                                      AppChip(
                                        label: option.chipLabel,
                                        selected:
                                            option.versionId == opt.versionId,
                                        showCheckWhenSelected: true,
                                        onTap: () =>
                                            viewModel.selectOption(option),
                                      ),
                                  ],
                                ),
                                verticalSpaceM,
                                AppCard(
                                  backgroundColor: colors.secondaryContainer,
                                  padding: const EdgeInsets.all(14),
                                  child: Row(
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              l10n.calcCostPerUnit,
                                              style: AppTextStyles.style(
                                                size: 13,
                                                weight: FontWeight.w700,
                                                color:
                                                    colors.onSecondaryContainer,
                                              ),
                                            ),
                                            verticalSpace(2),
                                            Text(
                                              l10n.calcYieldNote(
                                                opt.versionCode,
                                                opt.expectedYield,
                                              ),
                                              style: context.text.help,
                                            ),
                                          ],
                                        ),
                                      ),
                                      horizontalSpaceS,
                                      Text(
                                        MoneyFormat.cup(
                                          opt.todayUnitCostCup,
                                          locale: locale,
                                        ),
                                        style: context.text.smallFigure,
                                      ),
                                    ],
                                  ),
                                ),
                                verticalSpaceL,
                                AppSegmentedControl<PriceCalcMode>(
                                  selected: viewModel.mode,
                                  expanded: true,
                                  onChanged: viewModel.setMode,
                                  options: [
                                    AppChipOption(
                                      value: PriceCalcMode.byMarginPct,
                                      label: l10n.calcModePct,
                                    ),
                                    AppChipOption(
                                      value: PriceCalcMode.byFinalPrice,
                                      label: l10n.calcModePrice,
                                    ),
                                  ],
                                ),
                                verticalSpaceM,
                                AppCard(
                                  padding: const EdgeInsets.fromLTRB(
                                    14,
                                    12,
                                    12,
                                    12,
                                  ),
                                  child:
                                      viewModel.mode ==
                                          PriceCalcMode.byMarginPct
                                      ? AppStepper(
                                          label: l10n.calcGainLabel,
                                          value: viewModel.marginPct,
                                          min: -50,
                                          max: 500,
                                          step: 5,
                                          keypadTitle: l10n.calcGainLabel,
                                          keypadSuffix: '%',
                                          unitCaption: '%',
                                          onChanged: viewModel.setMarginPct,
                                        )
                                      : AppStepper(
                                          label: l10n.calcPriceLabel,
                                          value: viewModel.targetPriceCup,
                                          min: 5,
                                          max: 999999,
                                          step: 5,
                                          keypadTitle: l10n.calcPriceLabel,
                                          keypadSuffix: 'CUP',
                                          unitCaption: 'CUP',
                                          onChanged:
                                              viewModel.setTargetPriceCup,
                                        ),
                                ),
                                verticalSpaceL,
                                AppCard(
                                  variant: AppCardVariant.hero,
                                  elevated: true,
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    16,
                                    18,
                                    16,
                                  ),
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      Text(
                                        l10n.calcSellAtLabel,
                                        style: AppTextStyles.style(
                                          size: 13,
                                          weight: FontWeight.w700,
                                          color: colors.onPrimary,
                                        ),
                                      ),
                                      verticalSpaceXs,
                                      AppRecalculatingFigure(
                                        value: viewModel.sellingPriceCup,
                                        suffix: 'CUP',
                                        style: AppTextStyles.style(
                                          size: 38,
                                          weight: FontWeight.w800,
                                          height: 1.0,
                                          letterSpacing: -1.2,
                                          color: colors.onPrimary,
                                          tabular: true,
                                        ),
                                      ),
                                      verticalSpaceM,
                                      Container(
                                        padding: const EdgeInsets.all(12),
                                        decoration: BoxDecoration(
                                          color: colors.surface,
                                          borderRadius: AppRadius.keyBorder,
                                          border: Border.all(
                                            color: colors.outline,
                                            width: tokens.borderWidth,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.stretch,
                                          children: [
                                            Row(
                                              mainAxisAlignment:
                                                  MainAxisAlignment
                                                      .spaceBetween,
                                              children: [
                                                Text(
                                                  '${l10n.calcYouEarnLabel} (${viewModel.marginPct}%)',
                                                  style: AppTextStyles.style(
                                                    size: 14,
                                                    weight: FontWeight.w700,
                                                    color: colors.onSurface,
                                                  ),
                                                ),
                                                MoneyPill(
                                                  amountCup:
                                                      viewModel.unitProfitCup,
                                                  outlined: false,
                                                ),
                                              ],
                                            ),
                                            verticalSpace(6),
                                            Text(
                                              l10n.calcPerBatch(
                                                opt.expectedYield,
                                                MoneyFormat.signedCup(
                                                  viewModel.batchProfitCup,
                                                  locale: locale,
                                                ),
                                              ),
                                              style: AppTextStyles.style(
                                                size: 13,
                                                weight: FontWeight.w700,
                                                color: viewModel.isLoss
                                                    ? colors.error
                                                    : tokens.onSuccessContainer,
                                                tabular: true,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      verticalSpaceS,
                                      if (viewModel.isLoss)
                                        Container(
                                          padding: const EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: colors.errorContainer,
                                            borderRadius: AppRadius.keyBorder,
                                            border: Border.all(
                                              color: colors.outline,
                                              width: tokens.borderWidth,
                                            ),
                                          ),
                                          child: Text(
                                            l10n.calcLossNote,
                                            style: AppTextStyles.style(
                                              size: 13,
                                              weight: FontWeight.w700,
                                              color: colors.onErrorContainer,
                                            ),
                                          ),
                                        )
                                      else if (viewModel.mode ==
                                          PriceCalcMode.byMarginPct)
                                        Text(
                                          l10n.calcRoundNote,
                                          style: AppTextStyles.style(
                                            size: 12,
                                            weight: FontWeight.w600,
                                            color: colors.onPrimary,
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          StickyBottomBar(
                            child: AppSavingButton(
                              status: viewModel.saveStatus,
                              idleLabel: l10n.calcUsePriceCta(
                                MoneyFormat.cup(
                                  viewModel.sellingPriceCup,
                                  locale: locale,
                                ),
                              ),
                              savingLabel: l10n.loadingSaving,
                              doneLabel: l10n.loadingSaved,
                              errorLabel: l10n.rateInvalid,
                              idleIcon: Symbols.check_rounded,
                              onPressed: onSavePressed,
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
}
