import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/version_editor/version_editor_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';
import 'package:stacked_services/stacked_services.dart';

/// S43: Editor de versión de receta con cantidades decimales y clonado S26.
class VersionEditorView extends StackedView<VersionEditorViewModel> {
  const VersionEditorView({
    super.key,
    required this.productId,
    this.baseVersionId,
    this.isInitialVersion = false,
  });

  final String productId;
  final String? baseVersionId;
  final bool isInitialVersion;

  @override
  VersionEditorViewModel viewModelBuilder(BuildContext context) =>
      getIt<VersionEditorViewModel>();

  @override
  void onViewModelReady(VersionEditorViewModel viewModel) {
    final l10n = StackedService.navigatorKey?.currentContext?.l10n;
    viewModel.init(
      productId: productId,
      baseVersionId: baseVersionId,
      isInitialVersion: isInitialVersion,
      defaultStageName: l10n?.verEditStageDefaultName ?? 'Hornear',
      defaultStageTemp:
          l10n?.verEditStageDefaultTemp ?? '180° · bandeja del medio',
    );
  }

  @override
  Widget builder(
    BuildContext context,
    VersionEditorViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final prod = viewModel.product;

    Future<void> editRowQuantity(EditableIngredientRow row) async {
      final qty = await showDecimalKeypadSheet(
        context,
        initialValue: row.quantity,
        title: l10n.verEditKeypadQuestion(row.supply.name.toLowerCase()),
        suffix: row.unit,
        helperBuilder: (val) {
          final estCup = SupplyCostMath.lineCostCup(
            quantity: val,
            recipeUnit: row.unit,
            buyUnit: row.supply.buyUnit,
            buyUnitPriceCup: row.supply.lastPriceCup,
            customConversions: row.customConversions,
          );
          return l10n.verEditKeypadPriceHelper(
            MoneyFormat.groupInt(estCup, locale: locale),
          );
        },
      );
      if (qty != null && qty > 0) {
        viewModel.updateRowQuantity(row.rowId, qty);
      }
    }

    Future<void> openAddSupplySheet() async {
      final animations = context.animations;
      final selected = await showModalBottomSheet<Supply>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: tokens.scrim,
        sheetAnimationStyle: AnimationStyle(
          duration: animations.sheetIn,
          reverseDuration: animations.sheetOut,
        ),
        builder: (sheetCtx) {
          return _SupplyPickerSheet(
            supplies: viewModel.supplies,
            onCreateNew: () async {
              Navigator.of(sheetCtx).pop();
              final input = await showNewSupplySheet(context);
              if (input != null) {
                await viewModel.createAndAddSupply(input);
              }
            },
          );
        },
      );
      if (selected != null) {
        viewModel.addSupplyIngredient(selected);
      }
    }

    Future<void> editStage(int idx, RecipeStage stage) async {
      final animations = context.animations;
      await showModalBottomSheet<void>(
        context: context,
        isScrollControlled: true,
        useSafeArea: true,
        backgroundColor: Colors.transparent,
        barrierColor: tokens.scrim,
        sheetAnimationStyle: AnimationStyle(
          duration: animations.sheetIn,
          reverseDuration: animations.sheetOut,
        ),
        builder: (sheetCtx) => _StageEditorSheetBody(
          stage: stage,
          canDelete: viewModel.stages.length > 1,
          onSave: (name, temp) {
            viewModel.updateStageInfo(idx, name: name, temperatureNote: temp);
            Navigator.of(sheetCtx).pop();
          },
          onDelete: () {
            viewModel.removeStage(idx);
            Navigator.of(sheetCtx).pop();
          },
        ),
      );
    }

    Future<void> handleSave() async {
      if (viewModel.rows.isEmpty) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.verEditNeedIngredient)));
        return;
      }
      await viewModel.saveRecipe(
        fallbackTitle: prod?.name ?? l10n.verEditStageDefaultName,
      );
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: prod == null
                  ? ''
                  : '${prod.name} · ${viewModel.headerCode}',
              subtitle: prod == null
                  ? null
                  : (viewModel.isInitialVersion
                        ? l10n.verEditNewRecipeSub(prod.name)
                        : null),
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy && !viewModel.hasLoaded,
                hasData: viewModel.hasLoaded,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: false,
                  rowCount: 4,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: () => viewModel.load(
                  defaultStageName: l10n.verEditStageDefaultName,
                  defaultStageTemp: l10n.verEditStageDefaultTemp,
                ),
                child: Column(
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
                          if (viewModel.willCreateNewVersion) ...[
                            AppCard(
                              backgroundColor: colors.secondaryContainer,
                              padding: const EdgeInsets.all(14),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppIcon(
                                    Symbols.fork_right_rounded,
                                    size: 22,
                                    color: colors.onSecondaryContainer,
                                  ),
                                  horizontalSpaceS,
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          l10n.verEditCloneBannerTitle,
                                          style: AppTextStyles.style(
                                            size: 15,
                                            weight: FontWeight.w800,
                                            color: colors.onSecondaryContainer,
                                          ),
                                        ),
                                        verticalSpace(2),
                                        Text(
                                          l10n.verEditCloneBannerBody,
                                          style: context.text.help,
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceM,
                          ],
                          _VersionTitleField(
                            initialValue: viewModel.title,
                            onChanged: viewModel.setTitle,
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.verDetailIngredientsTitle,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          if (viewModel.rows.isNotEmpty)
                            AppCard(
                              padding: const EdgeInsets.symmetric(vertical: 4),
                              child: Column(
                                children: [
                                  for (
                                    var i = 0;
                                    i < viewModel.rows.length;
                                    i++
                                  ) ...[
                                    if (i > 0) const AppDivider(),
                                    _EditableIngredientTile(
                                      row: viewModel.rows[i],
                                      onTapQty: () =>
                                          editRowQuantity(viewModel.rows[i]),
                                      onTapUnit: () => viewModel.cycleRowUnit(
                                        viewModel.rows[i].rowId,
                                      ),
                                      onRemove: () {
                                        final removed = viewModel.removeRow(
                                          viewModel.rows[i].rowId,
                                        );
                                        if (removed != null &&
                                            context.mounted) {
                                          showUndoSnack(
                                            context,
                                            message: l10n.verEditRemovedSnack(
                                              removed.$1.supply.name,
                                            ),
                                            onUndo: () => viewModel.restoreRow(
                                              removed.$1,
                                              removed.$2,
                                            ),
                                          );
                                        }
                                      },
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          verticalSpaceS,
                          AppDashedButton(
                            label: l10n.verEditAddIngredient,
                            onTap: openAddSupplySheet,
                          ),
                          verticalSpaceL,
                          AppCard(
                            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                            child: AppStepper(
                              label: l10n.verEditYieldTitle,
                              hint: l10n.verEditYieldHint,
                              value: viewModel.expectedYield,
                              min: 1,
                              max: 9999,
                              keypadTitle: l10n.verEditYieldTitle,
                              unitCaption: prod?.unitName,
                              onChanged: viewModel.setExpectedYield,
                            ),
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.verDetailOvenTitle,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          for (var i = 0; i < viewModel.stages.length; i++) ...[
                            _EditableStageCard(
                              index: i + 1,
                              stage: viewModel.stages[i],
                              onTapInfo: () =>
                                  editStage(i, viewModel.stages[i]),
                              onDec: () => viewModel.adjustStageMinutes(i, -1),
                              onInc: () => viewModel.adjustStageMinutes(i, 1),
                            ),
                            verticalSpaceS,
                          ],
                          AppDashedButton(
                            label: l10n.verEditAddStage,
                            onTap: () => viewModel.addStage(
                              name: l10n.verEditStageDefaultName,
                              temperatureNote: l10n.verEditStageDefaultTemp,
                            ),
                          ),
                        ],
                      ),
                    ),
                    StickyBottomBar(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    l10n.verEditLiveCostPrefix,
                                    style: context.text.help,
                                  ),
                                  Row(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.baseline,
                                    textBaseline: TextBaseline.alphabetic,
                                    children: [
                                      Text(
                                        MoneyFormat.groupInt(
                                          viewModel.liveUnitCostCup,
                                          locale: locale,
                                        ),
                                        style: AppTextStyles.style(
                                          size: 28,
                                          weight: FontWeight.w800,
                                          height: 1.05,
                                          letterSpacing: -0.6,
                                          color: colors.onSurface,
                                          tabular: true,
                                        ),
                                      ),
                                      horizontalSpace(6),
                                      Text(
                                        'CUP c/u',
                                        style: AppTextStyles.style(
                                          size: 14,
                                          weight: FontWeight.w700,
                                          color: colors.onSurface,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              Text(
                                l10n.verEditLiveBatchCost(
                                  MoneyFormat.groupInt(
                                    viewModel.liveBatchCostCup,
                                    locale: locale,
                                  ),
                                ),
                                textAlign: TextAlign.right,
                                style: context.text.help.copyWith(
                                  fontFeatures: const [
                                    FontFeature.tabularFigures(),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceM,
                          AppSavingButton(
                            status: viewModel.saveStatus,
                            idleLabel: l10n.verEditSaveCta,
                            savingLabel: l10n.loadingSaving,
                            doneLabel: l10n.loadingSaved,
                            errorLabel: l10n.verEditNeedIngredient,
                            idleIcon: Symbols.check_rounded,
                            onPressed: handleSave,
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
}

class _VersionTitleField extends HookWidget {
  const _VersionTitleField({
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = useTextEditingController(text: initialValue);
    useEffect(() {
      if (controller.text != initialValue && initialValue.isNotEmpty) {
        controller.text = initialValue;
      }
      return null;
    }, [initialValue]);

    return AppTextField(
      controller: controller,
      label: l10n.verEditTitleLabel,
      hint: l10n.verEditTitleHint,
      onChanged: onChanged,
    );
  }
}

class _EditableIngredientTile extends StatelessWidget {
  const _EditableIngredientTile({
    required this.row,
    required this.onTapQty,
    required this.onTapUnit,
    required this.onRemove,
  });

  final EditableIngredientRow row;
  final VoidCallback onTapQty;
  final VoidCallback onTapUnit;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 6, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.supply.name,
                  style: AppTextStyles.style(
                    size: 16,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  '${MoneyFormat.groupInt(row.lineCostCup, locale: locale)} CUP',
                  style: context.text.help,
                ),
              ],
            ),
          ),
          Pressable(
            onTap: onTapQty,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.surfaceContainerLow,
            borderColor: colors.outline,
            child: Container(
              constraints: const BoxConstraints(minWidth: 68, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 12),
              alignment: Alignment.center,
              child: Text(
                QuantityFormat.decimal(row.quantity, locale: locale),
                style: AppTextStyles.style(
                  size: 16,
                  weight: FontWeight.w800,
                  color: colors.onSurface,
                  tabular: true,
                ),
              ),
            ),
          ),
          horizontalSpace(6),
          Pressable(
            onTap: onTapUnit,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.surface,
            borderColor: colors.outline,
            child: Container(
              constraints: const BoxConstraints(minWidth: 56, minHeight: 44),
              padding: const EdgeInsets.symmetric(horizontal: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    row.unit,
                    style: AppTextStyles.style(
                      size: 14,
                      weight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                  horizontalSpace(2),
                  AppIcon(
                    Symbols.unfold_more_rounded,
                    size: 16,
                    color: colors.onSurface,
                  ),
                ],
              ),
            ),
          ),
          AppIconButton(
            icon: Symbols.remove_circle_outline_rounded,
            outlined: false,
            foregroundColor: colors.onSurfaceVariant,
            semanticLabel: '${row.supply.name} - ${tokens.borderWidth}',
            onPressed: onRemove,
          ),
        ],
      ),
    );
  }
}

class _EditableStageCard extends StatelessWidget {
  const _EditableStageCard({
    required this.index,
    required this.stage,
    required this.onTapInfo,
    required this.onDec,
    required this.onInc,
  });

  final int index;
  final RecipeStage stage;
  final VoidCallback onTapInfo;
  final VoidCallback onDec;
  final VoidCallback onInc;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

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
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: AppHaptics.wrap(onTapInfo),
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
          ),
          AppIconButton(
            icon: Symbols.remove_rounded,
            size: 44,
            iconSize: 20,
            semanticLabel: l10n.actionDecrease,
            onPressed: onDec,
          ),
          SizedBox(
            width: 44,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${stage.minutes}',
                  style: AppTextStyles.style(
                    size: 19,
                    weight: FontWeight.w800,
                    height: 1.0,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
                Text('min', style: context.text.help),
              ],
            ),
          ),
          AppIconButton(
            icon: Symbols.add_rounded,
            size: 44,
            iconSize: 20,
            semanticLabel: l10n.actionIncrease,
            onPressed: onInc,
          ),
        ],
      ),
    );
  }
}

class _SupplyPickerSheet extends StatelessWidget {
  const _SupplyPickerSheet({required this.supplies, required this.onCreateNew});

  final List<Supply> supplies;
  final VoidCallback onCreateNew;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.sheetBorder,
        border: Border(
          top: BorderSide(color: colors.outline, width: tokens.borderWidth),
          left: BorderSide(color: colors.outline, width: tokens.borderWidth),
          right: BorderSide(color: colors.outline, width: tokens.borderWidth),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l16,
        AppSpacing.m12,
        AppSpacing.l16,
        MediaQuery.paddingOf(context).bottom + AppSpacing.l16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            verticalSpaceM,
            Text(l10n.verEditPickSupplyTitle, style: context.text.title),
            verticalSpaceM,
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                for (final s in supplies)
                  AppChip(
                    label:
                        '${s.name} (${MoneyFormat.groupInt(s.lastPriceCup, locale: locale)}/${s.buyUnit})',
                    selected: false,
                    onTap: () => Navigator.of(context).pop(s),
                  ),
              ],
            ),
            verticalSpaceL,
            AppButton.primary(
              label: l10n.verEditCreateSupplyCta,
              icon: Symbols.add_rounded,
              expanded: true,
              onPressed: onCreateNew,
            ),
          ],
        ),
      ),
    );
  }
}

class _StageEditorSheetBody extends HookWidget {
  const _StageEditorSheetBody({
    required this.stage,
    required this.canDelete,
    required this.onSave,
    required this.onDelete,
  });

  final RecipeStage stage;
  final bool canDelete;
  final void Function(String name, String temp) onSave;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final nameCtrl = useTextEditingController(text: stage.name);
    final tempCtrl = useTextEditingController(text: stage.temperatureNote);

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.sheetBorder,
        border: Border(
          top: BorderSide(color: colors.outline, width: tokens.borderWidth),
          left: BorderSide(color: colors.outline, width: tokens.borderWidth),
          right: BorderSide(color: colors.outline, width: tokens.borderWidth),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l16,
        AppSpacing.m12,
        AppSpacing.l16,
        MediaQuery.viewInsetsOf(context).bottom +
            MediaQuery.paddingOf(context).bottom +
            AppSpacing.l16,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: colors.secondaryContainer,
                borderRadius: AppRadius.pillBorder,
              ),
            ),
          ),
          verticalSpaceM,
          Text(l10n.verEditStageEditTitle, style: context.text.title),
          verticalSpaceM,
          AppTextField(controller: nameCtrl, label: l10n.verEditStageNameLabel),
          verticalSpaceM,
          AppTextField(controller: tempCtrl, label: l10n.verEditStageTempLabel),
          verticalSpaceL,
          AppButton.primary(
            label: l10n.actionSave,
            expanded: true,
            onPressed: () => onSave(nameCtrl.text, tempCtrl.text),
          ),
          if (canDelete) ...[
            verticalSpaceS,
            AppButton.danger(
              label: l10n.verEditRemoveStage,
              expanded: true,
              onPressed: onDelete,
            ),
          ],
        ],
      ),
    );
  }
}
