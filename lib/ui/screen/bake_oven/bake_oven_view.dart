import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/bake_oven/bake_oven_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S23: Paso 3 de 3 del flujo Hornear — unidades esperadas, etapas de horno
/// y gastos extra antes de arrancar el temporizador.
class BakeOvenView extends StackedView<BakeOvenViewModel> {
  const BakeOvenView({
    super.key,
    required this.draft,
    this.previousBatchNumber,
    this.inheritedStages = false,
  });

  final NewBatchDraft draft;
  final int? previousBatchNumber;
  final bool inheritedStages;

  @override
  void onViewModelReady(BakeOvenViewModel viewModel) {
    viewModel.init(
      draft: draft,
      previousBatchNumber: previousBatchNumber,
      inheritedStages: inheritedStages,
    );
  }

  @override
  Widget builder(
    BuildContext context,
    BakeOvenViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final currentDraft = viewModel.draft;

    final customExtras = currentDraft.extraCosts
        .where(
          (e) => !BakeOvenViewModel.standardExtras.any((std) => std.id == e.id),
        )
        .toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BakeStepHeader(
              stepLabel: l10n.bakeStepIndicator(3, 3),
              currentStep: 3,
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
                  Text(l10n.bakeOvenTitle, style: context.text.title),
                  verticalSpaceM,
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeOvenYield,
                    title: l10n.guideBakeOvenYieldTitle,
                    description: l10n.guideBakeOvenYieldBody,
                    targetBorderRadius: AppRadius.cardBorder,
                    child: AppCard(
                      padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                      child: AppStepper(
                        label: l10n.bakeExpectedUnitsLabel,
                        hint: l10n.bakeExpectedUnitsHint(
                          (currentDraft.baseYield * currentDraft.multiplier)
                              .round(),
                        ),
                        min: 1,
                        value: currentDraft.expectedUnits,
                        onChanged: viewModel.setExpectedUnits,
                      ),
                    ),
                  ),
                  verticalSpaceL,
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          l10n.bakeOvenSectionTitle,
                          style: context.text.heading,
                        ),
                      ),
                      if (viewModel.inheritedStages &&
                          viewModel.previousBatchNumber != null)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              Symbols.history_rounded,
                              size: 18,
                              color: tokens.onSuccessContainer,
                            ),
                            horizontalSpaceXs,
                            Text(
                              l10n.bakeOvenSameAsBatch(
                                viewModel.previousBatchNumber!,
                              ),
                              style: AppTextStyles.style(
                                size: 13,
                                weight: FontWeight.w700,
                                color: tokens.onSuccessContainer,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                  verticalSpaceS,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < currentDraft.stages.length; i++) ...[
                        Builder(
                          builder: (context) {
                            final row = _OvenStageRow(
                              index: i + 1,
                              stage: currentDraft.stages[i],
                              onDec: () => viewModel.adjustStageMinutes(i, -1),
                              onInc: () => viewModel.adjustStageMinutes(i, 1),
                            );
                            if (i != 0) return row;
                            return GuideShowcase(
                              showcaseKey: GuideKeys.bakeOvenStages,
                              title: l10n.guideBakeOvenStagesTitle,
                              description: l10n.guideBakeOvenStagesBody,
                              targetBorderRadius: AppRadius.cardBorder,
                              child: row,
                            );
                          },
                        ),
                        verticalSpaceS,
                      ],
                    ],
                  ),
                  verticalSpaceS,
                  Text(l10n.bakeExtrasTitle, style: context.text.heading),
                  verticalSpaceS,
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeOvenExtras,
                    title: l10n.guideBakeOvenExtrasTitle,
                    description: l10n.guideBakeOvenExtrasBody,
                    targetBorderRadius: AppRadius.cardBorder,
                    child: Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        for (final item in BakeOvenViewModel.standardExtras)
                          _buildStandardExtraChip(context, viewModel, item),
                        for (final custom in customExtras)
                          AppChip(
                            label: '${custom.label} ${custom.amountCup}',
                            selected: true,
                            showCheckWhenSelected: true,
                            onTap: () => viewModel.toggleStandardExtra(
                              custom.id,
                              custom.label,
                              custom.amountCup,
                            ),
                          ),
                        _AddOtherChip(
                          label: l10n.bakeExtraOther,
                          onTap: () => _openAddExtraModal(context, viewModel),
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceL,
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: Column(
                      children: [
                        _SummaryRow(
                          label: l10n.bakeSummaryIngredients,
                          value: MoneyFormat.groupInt(
                            currentDraft.ingredientsCostCup,
                            locale: locale,
                          ),
                        ),
                        verticalSpace(6),
                        _SummaryRow(
                          label: l10n.bakeSummaryExtras,
                          value: MoneyFormat.groupInt(
                            currentDraft.extrasCostCup,
                            locale: locale,
                          ),
                        ),
                        const AppDivider(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.bakeSummaryTotal,
                              style: AppTextStyles.style(
                                size: 15,
                                weight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                            Text(
                              MoneyFormat.cup(
                                currentDraft.totalCostCup,
                                locale: locale,
                              ),
                              style: AppTextStyles.style(
                                size: 20,
                                weight: FontWeight.w800,
                                color: colors.onSurface,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                        verticalSpaceXs,
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              l10n.bakeSummaryPerUnitLabel(
                                currentDraft.expectedUnits,
                              ),
                              style: context.text.help,
                            ),
                            Text(
                              MoneyFormat.cupPerUnit(
                                currentDraft.estimatedUnitCostCup,
                                perUnitSuffix: l10n.perUnitSuffix,
                                locale: locale,
                              ),
                              style: AppTextStyles.style(
                                size: 14,
                                weight: FontWeight.w800,
                                color: colors.onSurface,
                                tabular: true,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            StickyBottomBar(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  GuideShowcase(
                    showcaseKey: GuideKeys.bakeOvenStart,
                    title: l10n.guideBakeOvenStartTitle,
                    description: l10n.guideBakeOvenStartBody,
                    isLast: true,
                    targetBorderRadius: AppRadius.pillBorder,
                    child: AppButton.primary(
                      label: l10n.bakeStartOvenCta(viewModel.firstStageMinutes),
                      icon: Symbols.local_fire_department_rounded,
                      expanded: true,
                      onPressed: viewModel.isBusy ? null : viewModel.startOven,
                    ),
                  ),
                  verticalSpaceS,
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      AppIcon(
                        Symbols.notifications_active_rounded,
                        size: 16,
                        color: colors.onSurfaceVariant,
                      ),
                      horizontalSpace(6),
                      Text(l10n.bakeAlarmNote, style: context.text.help),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildStandardExtraChip(
    BuildContext context,
    BakeOvenViewModel viewModel,
    ExtraCostCatalogItem item,
  ) {
    final l10n = context.l10n;
    final localizedName = switch (item.labelKey) {
      'gas' => l10n.bakeExtraGas,
      'power' => l10n.bakeExtraPower,
      'bags' => l10n.bakeExtraBags,
      _ => l10n.bakeExtraTransport,
    };
    return AppChip(
      label: '$localizedName ${item.defaultAmountCup}',
      selected: viewModel.isExtraSelected(item.id),
      showCheckWhenSelected: true,
      onTap: () => viewModel.toggleStandardExtra(
        item.id,
        localizedName,
        item.defaultAmountCup,
      ),
    );
  }

  Future<void> _openAddExtraModal(
    BuildContext context,
    BakeOvenViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final nameController = TextEditingController();
    var amount = 0;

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
                      label: l10n.bakeExtraOtherTitle,
                      hint: l10n.bakeExtraOtherHint,
                    ),
                    verticalSpaceM,
                    AppAmountField(
                      label: l10n.bakeExtraIngredientCostTitle,
                      value: amount,
                      onChanged: (v) => setModalState(() => amount = v),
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
      viewModel.addCustomExtra(label: nameController.text, amountCup: amount);
    }
    nameController.dispose();
  }

  @override
  BakeOvenViewModel viewModelBuilder(BuildContext context) =>
      getIt<BakeOvenViewModel>();
}

class _OvenStageRow extends StatelessWidget {
  const _OvenStageRow({
    required this.index,
    required this.stage,
    required this.onDec,
    required this.onInc,
  });

  final int index;
  final RecipeStage stage;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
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
                '$index',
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
          AppIconButton(
            icon: Symbols.remove_rounded,
            semanticLabel: l10n.actionDecrease,
            onPressed: stage.minutes > 1 ? onDec : null,
            iconSize: 20,
          ),
          SizedBox(
            width: 48,
            child: Column(
              children: [
                Text(
                  '${stage.minutes}',
                  style: AppTextStyles.style(
                    size: 20,
                    weight: FontWeight.w800,
                    height: 1.0,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
                Text(
                  l10n.bakeMinutesShort,
                  style: AppTextStyles.style(
                    size: 11,
                    weight: FontWeight.w400,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          AppIconButton(
            icon: Symbols.add_rounded,
            semanticLabel: l10n.actionIncrease,
            onPressed: onInc,
            iconSize: 20,
          ),
        ],
      ),
    );
  }
}

class _AddOtherChip extends StatelessWidget {
  const _AddOtherChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return AppDashedButton(
      label: label,
      expanded: false,
      minHeight: AppSpacing.minTouch48,
      horizontalPadding: 14,
      onTap: onTap,
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(label, style: context.text.body),
        Text(
          value,
          style: context.text.body.copyWith(
            fontFeatures: const [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
