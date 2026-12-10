import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/recipe_ready/recipe_ready_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S46: Resumen de costo real y selector conectado de precio sugerido por margen.
class RecipeReadyView extends StackedView<RecipeReadyViewModel> {
  const RecipeReadyView({super.key, required this.versionId});

  final String versionId;

  @override
  RecipeReadyViewModel viewModelBuilder(BuildContext context) =>
      getIt<RecipeReadyViewModel>();

  @override
  void onViewModelReady(RecipeReadyViewModel viewModel) =>
      viewModel.init(versionId);

  @override
  Widget builder(
    BuildContext context,
    RecipeReadyViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final stats = viewModel.stats;

    Future<void> openUnitKeypad() async {
      final picked = await showNumericKeypadSheet(
        context,
        initialValue: viewModel.unitPriceCup,
        title: l10n.recipeReadyKeypadUnitTitle,
        suffix: 'CUP',
        helperBuilder: (v) {
          final profit = v - viewModel.costUnit;
          return '${l10n.recipeReadyEarnPerUnit}: ${MoneyFormat.signedCup(profit, locale: locale)}';
        },
      );
      if (picked != null && picked > 0) {
        viewModel.setCustomUnitPrice(picked);
      }
    }

    Future<void> openBatchKeypad() async {
      final picked = await showNumericKeypadSheet(
        context,
        initialValue: viewModel.batchPriceCup,
        title: l10n.recipeReadyKeypadBatchTitle,
        suffix: 'CUP',
        helperBuilder: (v) {
          final perUnit = (v / math.max(1, viewModel.expectedYield)).round();
          return '${MoneyFormat.groupInt(perUnit, locale: locale)} c/u';
        },
      );
      if (picked != null && picked > 0) {
        viewModel.setCustomBatchPrice(picked);
      }
    }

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
                  : l10n.recipeReadySubtitle(stats.summary.expectedYield),
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy && !viewModel.hasLoaded,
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
                                _CostSummaryCard(
                                  stats: stats,
                                  showBreakdown: viewModel.showBreakdown,
                                  onToggleBreakdown: viewModel.toggleBreakdown,
                                ),
                                verticalSpaceM,
                                _SuggestedPriceHeroCard(
                                  viewModel: viewModel,
                                  animations: animations,
                                  colors: colors,
                                  tokens: tokens,
                                  locale: locale,
                                  onEditUnit: openUnitKeypad,
                                  onEditBatch: openBatchKeypad,
                                ),
                              ],
                            ),
                          ),
                          StickyBottomBar(
                            child: AppSavingButton(
                              status: viewModel.saveStatus,
                              idleLabel: l10n.recipeReadySellCta(
                                MoneyFormat.groupInt(
                                  viewModel.unitPriceCup,
                                  locale: locale,
                                ),
                              ),
                              savingLabel: l10n.loadingSaving,
                              doneLabel: l10n.loadingSaved,
                              errorLabel: l10n.rateInvalid,
                              idleIcon: Symbols.sell_rounded,
                              onPressed: viewModel.confirmSellingPrice,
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

class _CostSummaryCard extends StatelessWidget {
  const _CostSummaryCard({
    required this.stats,
    required this.showBreakdown,
    required this.onToggleBreakdown,
  });

  final VersionFullStats stats;
  final bool showBreakdown;
  final VoidCallback onToggleBreakdown;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final maxLine = [
      ...stats.ingredients.map((e) => e.lineCostCup),
      stats.estimatedExtrasCostCup,
      1,
    ].reduce((a, b) => a > b ? a : b);

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.recipeReadyCostCardTitle,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w700,
              color: colors.onSurface,
            ),
          ),
          verticalSpaceS,
          Row(
            children: [
              Expanded(
                child: _CostBox(
                  label: l10n.recipeReadyPerUnitLabel,
                  amount: MoneyFormat.groupInt(
                    stats.todayUnitCostCup,
                    locale: locale,
                  ),
                  caption: 'CUP c/u',
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: _CostBox(
                  label: l10n.recipeReadyPerBatchLabel,
                  amount: MoneyFormat.groupInt(
                    stats.todayBatchCostCup,
                    locale: locale,
                  ),
                  caption: l10n.recipeReadyBatchUnitsCaption(
                    stats.summary.expectedYield,
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceS,
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: AppHaptics.wrap(onToggleBreakdown),
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 40),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedRotation(
                    turns: showBreakdown ? 0.5 : 0,
                    duration: animations.quick,
                    curve: animations.bounceCurve,
                    child: AppIcon(
                      Symbols.expand_more_rounded,
                      size: 20,
                      color: colors.onSurface,
                    ),
                  ),
                  horizontalSpace(4),
                  Text(
                    showBreakdown
                        ? l10n.recipeReadyHideBreakdown
                        : l10n.recipeReadyShowBreakdown,
                    style: AppTextStyles.style(
                      size: 14,
                      weight: FontWeight.w800,
                      color: colors.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (showBreakdown) ...[
            verticalSpaceS,
            for (final ing in stats.ingredients) ...[
              _BreakdownLine(
                name: ing.supplyName,
                qty: QuantityFormat.quantityWithUnit(
                  ing.quantity,
                  ing.unit,
                  locale: locale,
                ),
                cost: MoneyFormat.groupInt(ing.lineCostCup, locale: locale),
                ratio: (ing.lineCostCup / maxLine).clamp(0.05, 1.0),
                barColor: tokens.navBand,
              ),
              verticalSpace(6),
            ],
            _BreakdownLine(
              name: l10n.recipeReadyExtrasRow,
              qty: '',
              cost: MoneyFormat.groupInt(
                stats.estimatedExtrasCostCup,
                locale: locale,
              ),
              ratio: (stats.estimatedExtrasCostCup / maxLine).clamp(0.05, 1.0),
              barColor: colors.secondaryContainer,
            ),
            verticalSpace(4),
            Text(l10n.recipeReadyExtrasCaption, style: context.text.help),
          ],
        ],
      ),
    );
  }
}

class _CostBox extends StatelessWidget {
  const _CostBox({
    required this.label,
    required this.amount,
    required this.caption,
  });

  final String label;
  final String amount;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: tokens.background,
        borderRadius: AppRadius.keyBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: context.text.help),
          Text(
            amount,
            style: AppTextStyles.style(
              size: 26,
              weight: FontWeight.w800,
              height: 1.1,
              letterSpacing: -0.6,
              color: colors.onSurface,
              tabular: true,
            ),
          ),
          Text(caption, style: context.text.help),
        ],
      ),
    );
  }
}

class _BreakdownLine extends StatelessWidget {
  const _BreakdownLine({
    required this.name,
    required this.qty,
    required this.cost,
    required this.ratio,
    required this.barColor,
  });

  final String name;
  final String qty;
  final String cost;
  final double ratio;
  final Color barColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    name,
                    style: AppTextStyles.style(
                      size: 14,
                      weight: FontWeight.w600,
                      color: colors.onSurface,
                    ),
                  ),
                  if (qty.isNotEmpty) Text(qty, style: context.text.help),
                ],
              ),
              verticalSpace(3),
              ClipRRect(
                borderRadius: AppRadius.pillBorder,
                child: Container(
                  height: 6,
                  color: colors.surfaceContainerLow,
                  alignment: Alignment.centerLeft,
                  child: FractionallySizedBox(
                    widthFactor: ratio,
                    child: Container(color: barColor),
                  ),
                ),
              ),
            ],
          ),
        ),
        horizontalSpaceS,
        SizedBox(
          width: 56,
          child: Text(
            cost,
            textAlign: TextAlign.right,
            style: AppTextStyles.style(
              size: 14,
              weight: FontWeight.w800,
              color: colors.onSurface,
              tabular: true,
            ),
          ),
        ),
      ],
    );
  }
}

class _SuggestedPriceHeroCard extends StatelessWidget {
  const _SuggestedPriceHeroCard({
    required this.viewModel,
    required this.animations,
    required this.colors,
    required this.tokens,
    required this.locale,
    required this.onEditUnit,
    required this.onEditBatch,
  });

  final RecipeReadyViewModel viewModel;
  final AppAnimations animations;
  final ColorScheme colors;
  final AppTokens tokens;
  final String locale;
  final VoidCallback onEditUnit;
  final VoidCallback onEditBatch;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final costUnit = viewModel.costUnit;
    final maxBar = math.max(viewModel.unitPriceCup, math.max(costUnit, 1));
    final costFlex = math.max(
      1,
      ((math.min(viewModel.unitPriceCup, costUnit) / maxBar) * 100).round(),
    );
    final gainFlex = ((viewModel.unitProfitCup.abs() / maxBar) * 100).round();

    final noteText = viewModel.isLoss
        ? l10n.recipeReadyLossWarning(
            MoneyFormat.groupInt(viewModel.unitProfitCup.abs(), locale: locale),
            MoneyFormat.groupInt(viewModel.minSafeUnitPriceCup, locale: locale),
          )
        : viewModel.isCustomEdited
        ? l10n.recipeReadyCustomNote(
            MoneyFormat.groupInt(
              viewModel.suggestedUnitPriceCup,
              locale: locale,
            ),
          )
        : l10n.recipeReadyAutoNote;

    return AppCard(
      variant: AppCardVariant.hero,
      elevated: true,
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.recipeReadySuggestedTitle,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w700,
                  color: colors.onPrimary,
                ),
              ),
              if (viewModel.isCustomEdited)
                AppButton.secondary(
                  label: l10n.recipeReadyResetSuggested(
                    MoneyFormat.groupInt(
                      viewModel.suggestedUnitPriceCup,
                      locale: locale,
                    ),
                  ),
                  icon: Symbols.restart_alt_rounded,
                  compact: true,
                  onPressed: viewModel.resetToSuggested,
                ),
            ],
          ),
          verticalSpaceM,
          Row(
            children: [
              for (final pct in [40, 60, 100]) ...[
                if (pct != 40) horizontalSpace(6),
                Expanded(
                  child: AppChip(
                    label: l10n.recipeReadyMarginChip(pct),
                    selected:
                        !viewModel.isCustomEdited && viewModel.marginPct == pct,
                    onTap: () => viewModel.selectMargin(pct),
                  ),
                ),
              ],
            ],
          ),
          verticalSpaceM,
          Row(
            children: [
              Expanded(
                child: _EditablePriceTile(
                  title: l10n.recipeReadyPerUnitLabel,
                  value: MoneyFormat.groupInt(
                    viewModel.unitPriceCup,
                    locale: locale,
                  ),
                  subtitle: 'CUP c/u',
                  onTap: onEditUnit,
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: _EditablePriceTile(
                  title: l10n.recipeReadyEntireBatchField,
                  value: MoneyFormat.groupInt(
                    viewModel.batchPriceCup,
                    locale: locale,
                  ),
                  subtitle: l10n.recipeReadyBatchUnitsCaption(
                    viewModel.expectedYield,
                  ),
                  onTap: onEditBatch,
                ),
              ),
            ],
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
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.recipeReadyEarnPerUnit,
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    MoneyPill(amountCup: viewModel.unitProfitCup),
                  ],
                ),
                verticalSpace(6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      l10n.recipeReadyEarnPerBatch,
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      '${MoneyFormat.signedNumber(viewModel.batchProfitCup, locale: locale)} CUP',
                      style: AppTextStyles.style(
                        size: 18,
                        weight: FontWeight.w800,
                        color: viewModel.isLoss
                            ? colors.onErrorContainer
                            : tokens.onSuccessContainer,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
                verticalSpaceS,
                ClipRRect(
                  borderRadius: AppRadius.pillBorder,
                  child: Container(
                    height: 10,
                    decoration: BoxDecoration(
                      color: tokens.background,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                      borderRadius: AppRadius.pillBorder,
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          flex: costFlex,
                          child: Container(color: colors.secondaryContainer),
                        ),
                        if (gainFlex > 0)
                          Expanded(
                            flex: gainFlex,
                            child: Container(
                              color: viewModel.isLoss
                                  ? colors.error
                                  : tokens.onSuccessContainer,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
                verticalSpace(4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(l10n.recipeReadyCostWord, style: context.text.help),
                    Text(
                      viewModel.isLoss
                          ? l10n.recipeReadyPctLoss(
                              viewModel.effectiveMarginPct.abs(),
                            )
                          : l10n.recipeReadyPctGain(
                              viewModel.effectiveMarginPct,
                            ),
                      style: context.text.help,
                    ),
                  ],
                ),
              ],
            ),
          ),
          verticalSpaceS,
          Text(
            noteText,
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w600,
              height: 1.4,
              color: viewModel.isLoss
                  ? colors.onErrorContainer
                  : colors.onPrimary,
            ),
          ),
        ],
      ),
    );
  }
}

class _EditablePriceTile extends StatelessWidget {
  const _EditablePriceTile({
    required this.title,
    required this.value,
    required this.subtitle,
    required this.onTap,
  });

  final String title;
  final String value;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: context.text.help),
          Row(
            children: [
              Expanded(
                child: Text(
                  value,
                  style: AppTextStyles.style(
                    size: 24,
                    weight: FontWeight.w800,
                    height: 1.1,
                    letterSpacing: -0.6,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
              ),
              AppIcon(Symbols.edit_rounded, size: 18, color: colors.onSurface),
            ],
          ),
          Text(subtitle, style: context.text.help),
        ],
      ),
    );
  }
}
