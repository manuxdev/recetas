import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/supply_editor/supply_editor_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S52: Crear o editar un insumo con su unidad de compra, precio de referencia
/// y equivalencias en receta con ejemplo en vivo.
class SupplyEditorView extends StackedView<SupplyEditorViewModel> {
  const SupplyEditorView({super.key, this.supplyId});

  final String? supplyId;

  @override
  void onViewModelReady(SupplyEditorViewModel viewModel) {
    viewModel.init(supplyId);
  }

  @override
  Widget builder(
    BuildContext context,
    SupplyEditorViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: viewModel.isEditing
                  ? l10n.supplyEditTitleEdit
                  : l10n.supplyEditTitleNew,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.isLoading)
              const Expanded(child: AppScreenSkeleton(showHeroCard: false))
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    0,
                    AppSpacing.l16,
                    AppSpacing.xxl24,
                  ),
                  children: [
                    AppTextField(
                      controller: viewModel.nameController,
                      label: l10n.supplyEditNameLabel,
                      hint: l10n.supplyEditNameHint,
                      errorText: viewModel.nameError,
                      onChanged: (_) => viewModel.clearNameError(),
                    ),
                    verticalSpaceL,
                    Text(
                      l10n.supplyEditBuyUnitTitle,
                      style: context.text.heading,
                    ),
                    verticalSpaceS,
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        for (final unit in SupplyEditorViewModel.buyUnits)
                          AppChip(
                            label: unit,
                            selected: viewModel.buyUnit == unit,
                            onTap: () => viewModel.setBuyUnit(unit),
                          ),
                      ],
                    ),
                    verticalSpaceL,
                    AppAmountField(
                      label: l10n.supplyEditRefPriceLabel,
                      value: viewModel.priceCup,
                      usdRate: viewModel.usdRate,
                      helperText: l10n.supplyEditRefPriceHint,
                      keypadTitle: l10n.supplyEditKeypadPriceTitle(
                        viewModel.buyUnit,
                      ),
                      onChanged: viewModel.setPriceCup,
                    ),
                    verticalSpaceL,
                    Text(
                      l10n.supplyEditYieldsTitle,
                      style: context.text.heading,
                    ),
                    verticalSpace(4),
                    Text(
                      l10n.supplyEditYieldsHint(viewModel.buyUnit),
                      style: context.text.help,
                    ),
                    verticalSpaceS,
                    for (var i = 0; i < viewModel.conversions.length; i++) ...[
                      _ConversionEditorCard(
                        buyUnit: viewModel.buyUnit,
                        conversion: viewModel.conversions[i],
                        onDecrement: () =>
                            viewModel.adjustConversionQty(i, -0.5),
                        onIncrement: () =>
                            viewModel.adjustConversionQty(i, 0.5),
                        onTapQty: () async {
                          final conv = viewModel.conversions[i];
                          final entered = await showDecimalKeypadSheet(
                            context,
                            initialValue: conv.unitsPerBuyUnit,
                            title: l10n.supplyEditKeypadConvTitle(
                              conv.recipeUnit,
                              viewModel.buyUnit,
                            ),
                            suffix: conv.recipeUnit,
                          );
                          if (entered != null && entered > 0) {
                            viewModel.setConversionQty(i, entered);
                          }
                        },
                        onCycleUnit: () => viewModel.cycleRecipeUnit(i),
                        onRemove: () => viewModel.removeConversion(i),
                      ),
                      verticalSpaceS,
                    ],
                    AppDashedButton(
                      label: l10n.supplyEditAddConv,
                      onTap: viewModel.addConversion,
                    ),
                    verticalSpaceL,
                    // Caja oscura con cálculo en vivo del costo por unidad de receta.
                    Container(
                      padding: const EdgeInsets.all(AppSpacing.l16),
                      decoration: BoxDecoration(
                        color: tokens.navBand,
                        borderRadius: AppRadius.cardBorder,
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            l10n.supplyEditExampleHeader(
                              MoneyFormat.groupInt(
                                viewModel.priceCup,
                                locale: locale,
                              ),
                              viewModel.buyUnit,
                            ),
                            style: context.text.heading.copyWith(
                              color: colors.primary,
                            ),
                          ),
                          verticalSpaceXs,
                          if (viewModel.exampleUnitCosts.isEmpty)
                            Text(
                              l10n.supplyEditExampleEmpty,
                              style: context.text.help.copyWith(
                                color: tokens.onNavBand,
                              ),
                            )
                          else
                            for (final line in viewModel.exampleUnitCosts) ...[
                              Text(
                                '· ${l10n.supplyEditExampleLine(line.recipeUnit, MoneyFormat.groupInt(line.costCup, locale: locale))}',
                                style: context.text.body.copyWith(
                                  color: tokens.onNavBand,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                              verticalSpace(2),
                            ],
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            StickyBottomBar(
              child: AppButton.primary(
                label: l10n.supplyEditSaveCta,
                expanded: true,
                onPressed: viewModel.isSaving
                    ? null
                    : () => viewModel.save(
                        emptyNameError: l10n.supplyEditNameRequired,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  SupplyEditorViewModel viewModelBuilder(BuildContext context) =>
      getIt<SupplyEditorViewModel>();
}

class _ConversionEditorCard extends StatelessWidget {
  const _ConversionEditorCard({
    required this.buyUnit,
    required this.conversion,
    required this.onDecrement,
    required this.onIncrement,
    required this.onTapQty,
    required this.onCycleUnit,
    required this.onRemove,
  });

  final String buyUnit;
  final EditableSupplyConversion conversion;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onTapQty;
  final VoidCallback onCycleUnit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.m12,
        AppSpacing.s8,
        AppSpacing.s8,
        AppSpacing.s8,
      ),
      child: Row(
        children: [
          Text(l10n.supplyEditConvPrefix(buyUnit), style: context.text.heading),
          horizontalSpaceS,
          AppIconButton(
            icon: Symbols.remove_rounded,
            semanticLabel: l10n.actionDecrease,
            size: 40,
            iconSize: 20,
            onPressed: onDecrement,
          ),
          horizontalSpaceXs,
          GestureDetector(
            onTap: AppHaptics.wrap(onTapQty),
            child: Container(
              constraints: const BoxConstraints(minWidth: 54, minHeight: 40),
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: AppRadius.cardBorder,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                QuantityFormat.decimal(
                  conversion.unitsPerBuyUnit,
                  locale: locale,
                ),
                style: context.text.heading.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
          horizontalSpaceXs,
          AppIconButton(
            icon: Symbols.add_rounded,
            semanticLabel: l10n.actionIncrease,
            size: 40,
            iconSize: 20,
            onPressed: onIncrement,
          ),
          horizontalSpaceS,
          Expanded(
            child: AppChip(
              label: conversion.recipeUnit,
              selected: true,
              onTap: onCycleUnit,
            ),
          ),
          AppIconButton(
            icon: Symbols.close_rounded,
            semanticLabel: l10n.supplyEditRemoveConvTooltip,
            outlined: false,
            size: 40,
            iconSize: 20,
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}
