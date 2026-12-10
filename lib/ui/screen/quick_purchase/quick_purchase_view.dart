import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/quick_purchase/quick_purchase_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S53: Registro rápido de compra de insumo con precio por unidad, variación
/// porcentual e impacto inmediato en la receta principal.
class QuickPurchaseView extends StackedView<QuickPurchaseViewModel> {
  const QuickPurchaseView({
    super.key,
    this.initialSupplyId,
    this.queuedSupplyIds,
  });

  final String? initialSupplyId;
  final List<String>? queuedSupplyIds;

  @override
  void onViewModelReady(QuickPurchaseViewModel viewModel) {
    viewModel.init(
      initialSupplyId: initialSupplyId,
      queuedSupplyIds: queuedSupplyIds,
    );
  }

  @override
  Widget builder(
    BuildContext context,
    QuickPurchaseViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final supply = viewModel.selectedSupply;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.purchaseTitle,
              subtitle: viewModel.isQueueMode
                  ? l10n.purchaseQueueProgress(
                      viewModel.queuePosition,
                      viewModel.queueTotal,
                    )
                  : null,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.isBusy && viewModel.supplies.isEmpty)
              const Expanded(
                child: AppDelayedLoader(
                  isLoading: true,
                  hasData: false,
                  skeleton: AppScreenSkeleton(showHeroCard: true, rowCount: 3),
                  child: SizedBox.shrink(),
                ),
              )
            else if (supply == null)
              Expanded(
                child: AppEmptyState(
                  icon: Symbols.shopping_basket_rounded,
                  badgeColor: colors.primary,
                  title: l10n.purchaseEmptyTitle,
                  description: l10n.purchaseEmptyBody,
                  actionLabel: l10n.suppliesAddNew,
                  actionIcon: Symbols.add_rounded,
                  onAction: () => _openNewSupply(context, viewModel),
                ),
              )
            else ...[
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    AppSpacing.xs4,
                    AppSpacing.l16,
                    AppSpacing.xl20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Text(l10n.purchaseWhatLabel, style: context.text.heading),
                      verticalSpaceS,
                      Wrap(
                        spacing: AppSpacing.s8,
                        runSpacing: AppSpacing.s8,
                        children: [
                          for (final s in viewModel.supplies)
                            _SupplyChoicePill(
                              label: s.name,
                              selected: s.id == supply.id,
                              onTap: () => viewModel.selectSupply(s.id),
                            ),
                          AppDashedButton(
                            label: l10n.purchaseOtherButton,
                            expanded: false,
                            minHeight: 44,
                            horizontalPadding: 14,
                            onTap: () => _openNewSupply(context, viewModel),
                          ),
                        ],
                      ),
                      verticalSpaceM,
                      GuideShowcase(
                        showcaseKey: GuideKeys.purchaseQty,
                        title: l10n.guidePurchaseQtyTitle,
                        description: l10n.guidePurchaseQtyBody,
                        targetBorderRadius: AppRadius.cardBorder,
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.purchaseHowMuchLabel,
                                      style: AppTextStyles.style(
                                        size: 15,
                                        weight: FontWeight.w700,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    Text(
                                      supply.buyUnit,
                                      style: context.text.help,
                                    ),
                                  ],
                                ),
                              ),
                              Pressable(
                                onTap: viewModel.quantity > 0.25
                                    ? () => viewModel.stepQuantity(-1)
                                    : null,
                                effect: PressableEffect.scale,
                                hasShadow: false,
                                borderRadius: AppRadius.pillBorder,
                                backgroundColor: colors.surfaceContainerLow,
                                borderColor: colors.outline,
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: AppIcon(
                                    Symbols.remove_rounded,
                                    size: 20,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                              horizontalSpaceS,
                              GestureDetector(
                                behavior: HitTestBehavior.opaque,
                                onTap: AppHaptics.wrap(
                                  () => _openQuantityKeypad(
                                    context,
                                    viewModel,
                                    supply,
                                  ),
                                ),
                                child: Container(
                                  constraints: const BoxConstraints(
                                    minWidth: 72,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 6,
                                  ),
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
                                      viewModel.quantity,
                                      locale: locale,
                                    ),
                                    style: AppTextStyles.style(
                                      size: 20,
                                      weight: FontWeight.w800,
                                      color: colors.onSurface,
                                      tabular: true,
                                    ),
                                  ),
                                ),
                              ),
                              horizontalSpaceS,
                              Pressable(
                                onTap: () => viewModel.stepQuantity(1),
                                effect: PressableEffect.scale,
                                hasShadow: false,
                                borderRadius: AppRadius.pillBorder,
                                backgroundColor: colors.surfaceContainerLow,
                                borderColor: colors.outline,
                                child: SizedBox(
                                  width: 42,
                                  height: 42,
                                  child: AppIcon(
                                    Symbols.add_rounded,
                                    size: 20,
                                    color: colors.onSurface,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      verticalSpaceS,
                      // Banner verde con la proyección en vivo de entrada al almacén.
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: tokens.successContainer,
                          borderRadius: AppRadius.cardBorder,
                          border: Border.all(color: colors.outline, width: 1.5),
                        ),
                        child: Row(
                          children: [
                            AppIcon(
                              Symbols.inventory_2_rounded,
                              size: 18,
                              color: tokens.onSuccessContainer,
                            ),
                            horizontalSpaceS,
                            Expanded(
                              child: Text(
                                l10n.purchaseStockPreview(
                                  QuantityFormat.decimal(
                                    viewModel.quantity,
                                    locale: locale,
                                  ),
                                  supply.buyUnit,
                                  QuantityFormat.decimal(
                                    viewModel.previewNewStock,
                                    locale: locale,
                                  ),
                                ),
                                style: AppTextStyles.style(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: tokens.onSuccessContainer,
                                  tabular: true,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      verticalSpaceM,
                      Text(
                        l10n.purchaseTotalPaidLabel,
                        style: context.text.heading,
                      ),
                      verticalSpaceS,
                      GuideShowcase(
                        showcaseKey: GuideKeys.purchaseTotal,
                        title: l10n.guidePurchaseTotalTitle,
                        description: l10n.guidePurchaseTotalBody,
                        targetBorderRadius: AppRadius.cardBorder,
                        child: _PurchaseAmountCard(
                          amountCup: viewModel.totalPaidCup,
                          onTap: () =>
                              _openPaidKeypad(context, viewModel, supply),
                        ),
                      ),
                      verticalSpace(6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          l10n.purchaseUsdPocketNote(
                            MoneyFormat.approxUsd(
                              viewModel.totalPaidCup,
                              rate: viewModel.usdRate,
                              locale: locale,
                            ),
                          ),
                          style: context.text.help,
                        ),
                      ),
                      verticalSpaceM,
                      _PurchaseResultHeroCard(
                        supply: supply,
                        unitPriceCup: viewModel.unitPriceCup,
                        deltaPct: viewModel.priceDeltaPct,
                        impact: viewModel.recipeImpact,
                        showSavedStamp: viewModel.showSavedStamp,
                      ),
                    ],
                  ),
                ),
              ),
              StickyBottomBar(
                child: GuideShowcase(
                  showcaseKey: GuideKeys.purchaseSave,
                  title: l10n.guidePurchaseSaveTitle,
                  description: l10n.guidePurchaseSaveBody,
                  isLast: true,
                  targetBorderRadius: AppRadius.pillBorder,
                  child: AppButton.primary(
                    label: l10n.purchaseSaveCta,
                    icon: Symbols.shopping_basket_rounded,
                    expanded: true,
                    onPressed:
                        (viewModel.quantity > 0 &&
                            viewModel.totalPaidCup > 0 &&
                            !viewModel.busy('purchase_save'))
                        ? () => _handleSave(context, viewModel)
                        : null,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openNewSupply(
    BuildContext context,
    QuickPurchaseViewModel viewModel,
  ) async {
    final created = await showNewSupplySheet(
      context,
      usdRate: viewModel.usdRate,
    );
    if (created != null) {
      await viewModel.addNewSupply(
        name: created.name,
        buyUnit: created.buyUnit,
        initialPriceCup: created.initialPriceCup,
      );
    }
  }

  Future<void> _openQuantityKeypad(
    BuildContext context,
    QuickPurchaseViewModel viewModel,
    Supply supply,
  ) async {
    final entered = await showDecimalKeypadSheet(
      context,
      initialValue: viewModel.quantity,
      title: context.l10n.purchaseHowMuchLabel,
      suffix: supply.buyUnit,
    );
    if (entered != null) {
      await viewModel.setQuantity(entered);
    }
  }

  Future<void> _openPaidKeypad(
    BuildContext context,
    QuickPurchaseViewModel viewModel,
    Supply supply,
  ) async {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: viewModel.totalPaidCup,
      title: l10n.purchaseKeypadTitle(
        QuantityFormat.decimal(viewModel.quantity, locale: locale),
        supply.buyUnit,
        supply.name.toLowerCase(),
      ),
      suffix: 'CUP',
      usdRate: viewModel.usdRate,
      helperBuilder: (val) {
        final per = viewModel.quantity > 0
            ? (val / viewModel.quantity).round()
            : val;
        return '→ ${MoneyFormat.groupInt(per, locale: locale)} CUP / ${supply.buyUnit} · ${l10n.purchasePreviousRate(MoneyFormat.groupInt(supply.lastPriceCup, locale: locale))}';
      },
    );
    if (entered != null) {
      await viewModel.setTotalPaidCup(entered);
    }
  }

  Future<void> _handleSave(
    BuildContext context,
    QuickPurchaseViewModel viewModel,
  ) async {
    final recorded = await viewModel.savePurchase();
    if (recorded == null || !context.mounted) return;
    final locale = context.localeCode;
    final movedNext = await viewModel.advanceQueueOrStay();
    if (!context.mounted) return;
    if (movedNext) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            context.l10n.purchaseSavedNextSnack(recorded.updatedSupply.name),
          ),
        ),
      );
      return;
    }
    final formatted = MoneyFormat.groupInt(
      recorded.updatedSupply.lastPriceCup,
      locale: locale,
    );
    showUndoSnack(
      context,
      message: context.l10n.purchaseSavedSnack(
        recorded.updatedSupply.name,
        formatted,
        recorded.updatedSupply.buyUnit,
      ),
      showSuccessBadge: true,
      onUndo: viewModel.undoLastPurchase,
    );
  }

  @override
  QuickPurchaseViewModel viewModelBuilder(BuildContext context) =>
      getIt<QuickPurchaseViewModel>();
}

class _SupplyChoicePill extends StatelessWidget {
  const _SupplyChoicePill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: selected ? colors.onSurface : colors.surface,
      borderColor: colors.outline,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Text(
            label,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w700,
              color: selected ? colors.primary : colors.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _PurchaseAmountCard extends StatelessWidget {
  const _PurchaseAmountCard({required this.amountCup, required this.onTap});

  final int amountCup;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.sink,
      borderRadius: AppRadius.cardBorder,
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      hasShadow: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.keyHeight56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                MoneyFormat.groupInt(amountCup, locale: locale),
                style: AppTextStyles.style(
                  size: 34,
                  weight: FontWeight.w800,
                  height: 1.0,
                  letterSpacing: -1.0,
                  color: colors.onSurface,
                  tabular: true,
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: Text(
                  'CUP',
                  style: context.text.button.copyWith(fontSize: 15),
                ),
              ),
              AppIcon(Symbols.edit_rounded, size: 20, color: colors.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}

class _PurchaseResultHeroCard extends StatelessWidget {
  const _PurchaseResultHeroCard({
    required this.supply,
    required this.unitPriceCup,
    required this.deltaPct,
    this.impact,
    required this.showSavedStamp,
  });

  final Supply supply;
  final int unitPriceCup;
  final int deltaPct;
  final SupplyRecipeImpact? impact;
  final bool showSavedStamp;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;

    final isUp = deltaPct > 0;
    final isDown = deltaPct < 0;
    final deltaBg = isUp
        ? colors.errorContainer
        : (isDown ? tokens.successContainer : colors.surface);
    final deltaFg = isUp
        ? colors.onErrorContainer
        : (isDown ? tokens.onSuccessContainer : colors.onSurface);
    final deltaIcon = isUp
        ? Symbols.arrow_upward_rounded
        : (isDown
              ? Symbols.arrow_downward_rounded
              : Symbols.drag_handle_rounded);
    final deltaText = isUp
        ? l10n.purchaseDeltaUp(deltaPct)
        : (isDown ? l10n.purchaseDeltaDown(-deltaPct) : l10n.purchaseDeltaSame);

    final daysSinceLast = supply.lastPurchasedAt != null
        ? DateTime.now().difference(supply.lastPurchasedAt!).inDays
        : null;

    return AppCard(
      variant: AppCardVariant.hero,
      elevated: true,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.purchaseUnitResultTitle,
                style: AppTextStyles.style(
                  size: 13,
                  weight: FontWeight.w700,
                  color: colors.onPrimary,
                ),
              ),
              verticalSpaceXs,
              Wrap(
                crossAxisAlignment: WrapCrossAlignment.end,
                spacing: 6,
                children: [
                  Text(
                    MoneyFormat.groupInt(unitPriceCup, locale: locale),
                    style: AppTextStyles.style(
                      size: 42,
                      weight: FontWeight.w800,
                      height: 1.0,
                      letterSpacing: -1.5,
                      color: colors.onPrimary,
                      tabular: true,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      l10n.purchaseCupPerUnit(supply.buyUnit),
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w800,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
              verticalSpaceS,
              Wrap(
                spacing: AppSpacing.s8,
                runSpacing: AppSpacing.xs4,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: deltaBg,
                      borderRadius: AppRadius.pillBorder,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(deltaIcon, size: 18, color: deltaFg),
                        horizontalSpaceXs,
                        Text(
                          deltaText,
                          style: AppTextStyles.style(
                            size: 14,
                            weight: FontWeight.w800,
                            color: deltaFg,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Text(
                    '${l10n.purchasePreviousRate(MoneyFormat.groupInt(supply.lastPriceCup, locale: locale))}${daysSinceLast != null ? ' · ${l10n.suppliesDaysAgo(daysSinceLast)}' : ''}',
                    style: AppTextStyles.style(
                      size: 13,
                      weight: FontWeight.w400,
                      color: colors.onPrimary,
                    ),
                  ),
                ],
              ),
              if (impact != null) ...[
                verticalSpaceM,
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.keyBorder,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Row(
                    children: [
                      AppIcon(
                        Symbols.bakery_dining_rounded,
                        size: 22,
                        color: colors.onSurface,
                      ),
                      horizontalSpaceS,
                      Expanded(
                        child: Text(
                          l10n.purchaseImpactLine(
                            impact!.productName,
                            impact!.versionCode,
                            MoneyFormat.groupInt(
                              impact!.projectedUnitCostCup,
                              locale: locale,
                            ),
                          ),
                          style: AppTextStyles.style(
                            size: 14,
                            weight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                      ),
                      horizontalSpaceS,
                      Text(
                        impact!.deltaCup == 0
                            ? l10n.suppliesDeltaEqual
                            : MoneyFormat.signedNumber(
                                impact!.deltaCup,
                                locale: locale,
                              ),
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w800,
                          color: impact!.deltaCup > 0
                              ? colors.error
                              : (impact!.deltaCup < 0
                                    ? tokens.onSuccessContainer
                                    : colors.onSurfaceVariant),
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
          Positioned(
            top: 0,
            right: 0,
            child: IgnorePointer(
              child: AnimatedOpacity(
                opacity: showSavedStamp ? 1.0 : 0.0,
                duration: animations.quick,
                curve: animations.quickCurve,
                child: AnimatedScale(
                  scale: showSavedStamp ? 1.0 : 1.5,
                  duration: animations.bounceIn,
                  curve: animations.bounceCurve,
                  child: Transform.rotate(
                    angle: -0.14,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: tokens.successContainer,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: tokens.onSuccessContainer,
                          width: tokens.borderWidth,
                        ),
                      ),
                      child: Text(
                        l10n.purchaseStampSaved.toUpperCase(),
                        style: AppTextStyles.style(
                          size: 13,
                          weight: FontWeight.w800,
                          color: tokens.onSuccessContainer,
                          letterSpacing: 1.0,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
