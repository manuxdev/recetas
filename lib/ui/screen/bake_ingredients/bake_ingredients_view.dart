import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/bake_ingredients/bake_ingredients_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S22: Paso 2 de 3 del flujo Hornear — ajustar escala, precios y costo en vivo.
class BakeIngredientsView extends StackedView<BakeIngredientsViewModel> {
  const BakeIngredientsView({
    super.key,
    required this.draft,
    this.previousBatchNumber,
    this.inheritedStages = false,
  });

  final NewBatchDraft draft;
  final int? previousBatchNumber;
  final bool inheritedStages;

  @override
  void onViewModelReady(BakeIngredientsViewModel viewModel) {
    viewModel.init(
      draft: draft,
      previousBatchNumber: previousBatchNumber,
      inheritedStages: inheritedStages,
    );
  }

  @override
  Widget builder(
    BuildContext context,
    BakeIngredientsViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final locale = context.localeCode;
    final currentDraft = viewModel.draft;

    final perUnitEstimated = currentDraft.expectedUnits > 0
        ? (currentDraft.ingredientsCostCup / currentDraft.expectedUnits).round()
        : 0;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BakeStepHeader(
              stepLabel: l10n.bakeStepIndicator(2, 3),
              currentStep: 2,
              onLeadingPressed: viewModel.goBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  AppSpacing.xs4,
                  AppSpacing.l16,
                  AppSpacing.xl20,
                ),
                children: [
                  Text(l10n.bakeIngredientsTitle, style: context.text.title),
                  verticalSpace(2),
                  Text(
                    l10n.bakeBatchSubtitle(
                      currentDraft.productName,
                      currentDraft.versionCode,
                      currentDraft.batchNumber,
                    ),
                    style: context.text.help,
                  ),
                  verticalSpaceM,
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeIngScale,
                    title: l10n.guideBakeIngScaleTitle,
                    description: l10n.guideBakeIngScaleBody,
                    targetBorderRadius: AppRadius.pillBorder,
                    child: Row(
                      children: [
                        for (
                          var i = 0;
                          i < BakeIngredientsViewModel.multiplierOptions.length;
                          i++
                        ) ...[
                          if (i > 0) horizontalSpaceS,
                          Expanded(
                            child: _MultiplierPill(
                              multiplier:
                                  BakeIngredientsViewModel.multiplierOptions[i],
                              expectedUnits:
                                  (currentDraft.baseYield *
                                          BakeIngredientsViewModel
                                              .multiplierOptions[i])
                                      .round(),
                              selected:
                                  currentDraft.multiplier ==
                                  BakeIngredientsViewModel.multiplierOptions[i],
                              onTap: () => viewModel.setMultiplier(
                                BakeIngredientsViewModel.multiplierOptions[i],
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                  verticalSpaceM,
                  Text(l10n.bakePricesHint, style: context.text.help),
                  verticalSpaceS,
                  AppCard(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Column(
                      children: [
                        for (
                          var i = 0;
                          i < currentDraft.ingredients.length;
                          i++
                        ) ...[
                          if (i > 0) const AppDivider(height: 2),
                          if (i == 0)
                            GuideShowcase(
                              showcaseKey: GuideKeys.bakeIngLine,
                              title: l10n.guideBakeIngLineTitle,
                              description: l10n.guideBakeIngLineBody,
                              targetBorderRadius: AppRadius.cardBorder,
                              child: _IngredientPriceRow(
                                line: currentDraft.ingredients[i],
                                multiplier: currentDraft.multiplier,
                                onEditPrice: () => _openPriceKeypad(
                                  context,
                                  viewModel,
                                  i,
                                  currentDraft.ingredients[i],
                                ),
                              ),
                            )
                          else
                            _IngredientPriceRow(
                              line: currentDraft.ingredients[i],
                              multiplier: currentDraft.multiplier,
                              onEditPrice: () => _openPriceKeypad(
                                context,
                                viewModel,
                                i,
                                currentDraft.ingredients[i],
                              ),
                            ),
                        ],
                      ],
                    ),
                  ),
                  verticalSpaceM,
                  AppDashedButton(
                    label: l10n.bakeAddExtraIngredient,
                    onTap: () => _openAddExtraDialog(context, viewModel),
                  ),
                  if (viewModel.stockPreview.isNotEmpty) ...[
                    verticalSpaceL,
                    _WarehouseDeductionCard(
                      lines: viewModel.stockPreview,
                      shortages: viewModel.shortageLines,
                    ),
                  ],
                ],
              ),
            ),
            StickyBottomBar(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeIngCost,
                    title: l10n.guideBakeIngCostTitle,
                    description: l10n.guideBakeIngCostBody,
                    targetBorderRadius: AppRadius.cardBorder,
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.bakeIngredientsCostLabel,
                                style: AppTextStyles.style(
                                  size: 13,
                                  weight: FontWeight.w700,
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  CountUpText(
                                    value: currentDraft.ingredientsCostCup,
                                    formatter: (v) =>
                                        MoneyFormat.groupInt(v, locale: locale),
                                    style: AppTextStyles.style(
                                      size: 28,
                                      weight: FontWeight.w800,
                                      height: 1.1,
                                      letterSpacing: -0.6,
                                      color: colors.onSurface,
                                      tabular: true,
                                    ),
                                  ),
                                  horizontalSpaceXs,
                                  Text(
                                    'CUP',
                                    style: AppTextStyles.style(
                                      size: 14,
                                      weight: FontWeight.w800,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.end,
                          children: [
                            Text(
                              l10n.bakeApproxUnitCost(
                                MoneyFormat.groupInt(
                                  perUnitEstimated,
                                  locale: locale,
                                ),
                              ),
                              style: context.text.help.copyWith(
                                color: colors.onSurface,
                              ),
                            ),
                            Text(
                              MoneyFormat.approxUsd(
                                currentDraft.ingredientsCostCup,
                                rate: viewModel.usdRate,
                                locale: locale,
                              ),
                              style: context.text.help,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceS,
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeIngContinue,
                    title: l10n.guideBakeIngContinueTitle,
                    description: l10n.guideBakeIngContinueBody,
                    targetBorderRadius: AppRadius.pillBorder,
                    child: AppButton.primary(
                      label: l10n.actionContinue,
                      icon: Symbols.arrow_forward_rounded,
                      expanded: true,
                      onPressed: viewModel.continueToOven,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPriceKeypad(
    BuildContext context,
    BakeIngredientsViewModel viewModel,
    int index,
    DraftIngredientLine line,
  ) async {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final newPrice = await showNumericKeypadSheet(
      context,
      initialValue: line.unitPriceCup,
      title: l10n.bakePriceModalTitle(line.supplyName),
      suffix: l10n.bakePriceModalSuffix(line.buyUnit),
      helperBuilder: (typed) {
        final prev = line.defaultPriceCup;
        final prevStr = MoneyFormat.groupInt(prev, locale: locale);
        if (prev <= 0 || typed == prev) {
          return l10n.bakePriceSame(prevStr);
        }
        final pct = (((typed - prev).abs() / prev) * 100).round();
        return typed > prev
            ? l10n.bakePriceUp(pct, prevStr)
            : l10n.bakePriceDown(pct, prevStr);
      },
    );
    if (newPrice != null) {
      viewModel.updateIngredientPrice(index, newPrice);
    }
  }

  Future<void> _openAddExtraDialog(
    BuildContext context,
    BakeIngredientsViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final nameController = TextEditingController();
    var extraCost = 0;

    final confirmed = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      barrierColor: context.tokens.scrim,
      builder: (sheetCtx) {
        final colors = sheetCtx.colors;
        final tokens = sheetCtx.tokens;
        return StatefulBuilder(
          builder: (ctx, setModalState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.viewInsetsOf(ctx).bottom,
              ),
              child: Container(
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.sheetBorder,
                  border: Border(
                    top: BorderSide(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                    left: BorderSide(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                    right: BorderSide(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                ),
                padding: const EdgeInsets.all(AppSpacing.xl20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    AppTextField(
                      controller: nameController,
                      label: l10n.bakeExtraIngredientName,
                      hint: l10n.bakeExtraIngredientHint,
                    ),
                    verticalSpaceM,
                    AppAmountField(
                      label: l10n.bakeExtraIngredientCostTitle,
                      value: extraCost,
                      onChanged: (v) => setModalState(() => extraCost = v),
                    ),
                    verticalSpaceL,
                    Row(
                      children: [
                        Expanded(
                          child: AppButton.secondary(
                            label: l10n.actionCancel,
                            expanded: true,
                            onPressed: () => Navigator.of(ctx).pop(false),
                          ),
                        ),
                        horizontalSpaceS,
                        Expanded(
                          child: AppButton.primary(
                            label: l10n.actionSave,
                            expanded: true,
                            onPressed: () => Navigator.of(ctx).pop(true),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (confirmed == true) {
      viewModel.addOneOffIngredient(
        name: nameController.text,
        totalCostCup: extraCost,
      );
    }
    nameController.dispose();
  }

  @override
  BakeIngredientsViewModel viewModelBuilder(BuildContext context) =>
      getIt<BakeIngredientsViewModel>();
}

class _MultiplierPill extends StatelessWidget {
  const _MultiplierPill({
    required this.multiplier,
    required this.expectedUnits,
    required this.selected,
    required this.onTap,
  });

  final double multiplier;
  final int expectedUnits;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final label = switch (multiplier) {
      0.5 => l10n.bakeMultiplierHalf,
      1.0 => l10n.bakeMultiplierOne,
      1.5 => l10n.bakeMultiplierOneHalf,
      _ => l10n.bakeMultiplierDouble,
    };

    final bg = selected ? tokens.chipSelectedBg : colors.surface;
    final fg = selected ? tokens.chipSelectedFg : colors.onSurface;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      pressedScale: AppAnimations.pressedScaleChip,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      semanticLabel: '$label ($expectedUnits ${l10n.unitShort})',
      child: AnimatedContainer(
        duration: animations.quick,
        curve: animations.quickCurve,
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.pillBorder,
          border: Border.all(color: colors.outline, width: tokens.borderWidth),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              label,
              style: AppTextStyles.style(
                size: 14,
                weight: FontWeight.w800,
                height: 1.1,
                color: fg,
              ),
            ),
            Text(
              l10n.unitsShortCount(expectedUnits),
              style: AppTextStyles.style(
                size: 11,
                weight: FontWeight.w400,
                height: 1.1,
                color: fg,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientPriceRow extends StatelessWidget {
  const _IngredientPriceRow({
    required this.line,
    required this.multiplier,
    required this.onEditPrice,
  });

  final DraftIngredientLine line;
  final double multiplier;
  final VoidCallback onEditPrice;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;
    final scaledQty = line.scaledQuantity(multiplier);
    final qtyText = scaledQty % 1 == 0
        ? scaledQty.toInt().toString()
        : scaledQty.toStringAsFixed(2).replaceAll('.', ',');
    final lineCost = MoneyFormat.cup(
      line.costForMultiplier(multiplier),
      locale: locale,
    );
    final priceChanged = line.unitPriceCup != line.defaultPriceCup;

    return AnimatedContainer(
      duration: context.animations.quick,
      color: priceChanged ? colors.surfaceContainerLow : colors.surface,
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  line.supplyName,
                  style: AppTextStyles.style(
                    size: 16,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  '$qtyText ${line.unit} · $lineCost',
                  style: context.text.help,
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          Pressable(
            onTap: onEditPrice,
            effect: PressableEffect.scale,
            pressedScale: AppAnimations.pressedScaleChip,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.surfaceContainerLow,
            borderColor: colors.outline,
            semanticLabel: '${line.supplyName} ${line.unitPriceCup}',
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 44),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 6, 10, 6),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      MoneyFormat.groupInt(line.unitPriceCup, locale: locale),
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                    Text(
                      '/${line.buyUnit}',
                      style: AppTextStyles.style(
                        size: 12,
                        weight: FontWeight.w600,
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    horizontalSpace(4),
                    AppIcon(
                      Symbols.edit_rounded,
                      size: 16,
                      color: colors.onSurface,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _WarehouseDeductionCard extends StatelessWidget {
  const _WarehouseDeductionCard({required this.lines, required this.shortages});

  final List<BatchStockPreviewLine> lines;
  final List<BatchStockPreviewLine> shortages;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (shortages.isNotEmpty) ...[
          AppCard(
            backgroundColor: colors.tertiary,
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    AppIcon(
                      Symbols.warning_rounded,
                      size: 20,
                      color: colors.onTertiary,
                    ),
                    horizontalSpaceS,
                    Expanded(
                      child: Text(
                        l10n.bakeIngShortageTitle,
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w800,
                          color: colors.onTertiary,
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
                      QuantityFormat.decimal(s.shortageBuyUnit, locale: locale),
                      s.buyUnit,
                    ),
                    style: AppTextStyles.style(
                      size: 13,
                      weight: FontWeight.w600,
                      color: colors.onTertiary,
                      tabular: true,
                    ),
                  ),
              ],
            ),
          ),
          verticalSpaceM,
        ],
        SectionLabel(l10n.bakeIngWarehouseTitle),
        verticalSpaceS,
        AppCard(
          variant: AppCardVariant.low,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            children: [
              for (var i = 0; i < lines.length; i++) ...[
                if (i > 0) const AppDivider(height: 1),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          lines[i].supplyName,
                          style: AppTextStyles.style(
                            size: 14,
                            weight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      Text(
                        l10n.bakeIngWarehouseLine(
                          QuantityFormat.decimal(
                            lines[i].deductBuyUnit,
                            locale: locale,
                          ),
                          lines[i].buyUnit,
                          QuantityFormat.decimal(
                            lines[i].afterStock,
                            locale: locale,
                          ),
                        ),
                        style: AppTextStyles.style(
                          size: 13,
                          weight: FontWeight.w700,
                          color: lines[i].hasShortage
                              ? colors.error
                              : (lines[i].isLowAfter
                                    ? colors.onSurfaceVariant
                                    : tokens.onSuccessContainer),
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
    );
  }
}
