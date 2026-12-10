import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/supply_detail/supply_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S51: Detalle de insumo con gráfica interactiva de historial de precio,
/// recetas donde se usa, equivalencias y acceso directo a "Compré".
class SupplyDetailView extends StackedView<SupplyDetailViewModel> {
  const SupplyDetailView({super.key, required this.supplyId});

  final String supplyId;

  @override
  void onViewModelReady(SupplyDetailViewModel viewModel) {
    viewModel.init(supplyId);
  }

  @override
  Widget builder(
    BuildContext context,
    SupplyDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final detail = viewModel.detail;

    final String? subtitle;
    if (detail == null) {
      subtitle = null;
    } else if (detail.purchases.isNotEmpty) {
      final latest = detail.purchases.first;
      subtitle = l10n.supplyDetailLastPurchase(
        MoneyFormat.cup(latest.unitPriceCup, locale: locale),
        detail.supply.buyUnit,
        _shortDate(latest.purchasedAt, locale),
      );
    } else {
      subtitle = l10n.supplyDetailNoPurchasesSub(
        MoneyFormat.cup(detail.supply.lastPriceCup, locale: locale),
        detail.supply.buyUnit,
      );
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: detail?.supply.name ?? l10n.tabSupplies,
              subtitle: subtitle,
              onBack: viewModel.goBack,
              trailing: detail != null
                  ? AppIconButton(
                      icon: Symbols.edit_rounded,
                      semanticLabel: l10n.supplyDetailEditTooltip,
                      onPressed: viewModel.openEdit,
                    )
                  : null,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: detail != null,
                skeleton: const AppScreenSkeleton(rowCount: 4),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: detail == null
                    ? const SizedBox.shrink()
                    : AppCroissantRefresh(
                        onRefresh: viewModel.load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l16,
                            0,
                            AppSpacing.l16,
                            AppSpacing.xxl24,
                          ),
                          children: [
                            _WarehouseJarCard(
                              detail: detail,
                              onStepMin: (delta) {
                                final cur = detail.supply.minStock;
                                final u = detail.supply.buyUnit
                                    .toLowerCase()
                                    .trim();
                                final step = (u == 'u' || u == 'g' || u == 'ml')
                                    ? 1.0
                                    : 0.5;
                                viewModel.updateMinStock(cur + delta * step);
                              },
                              onOpenCount: viewModel.openStockCount,
                            ),
                            verticalSpaceL,
                            _PriceOverviewCard(detail: detail),
                            verticalSpaceL,
                            SectionLabel(l10n.supplyDetailPriceHistory),
                            verticalSpaceS,
                            _PriceHistoryChartCard(detail: detail),
                            verticalSpaceL,
                            SectionLabel(
                              detail.usedInRecipes.isEmpty
                                  ? l10n.supplyDetailUsedIn
                                  : l10n.supplyDetailUsedInSummary(
                                      detail.usedInRecipes.length,
                                    ),
                            ),
                            verticalSpaceS,
                            if (detail.usedInRecipes.isEmpty)
                              AppCard(
                                variant: AppCardVariant.low,
                                child: Text(
                                  l10n.supplyDetailNotUsedYet,
                                  style: context.text.help,
                                ),
                              )
                            else
                              AppCard(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Column(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < detail.usedInRecipes.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const AppDivider(height: 1),
                                      _RecipeUsageRow(
                                        usage: detail.usedInRecipes[i],
                                        onTap: () => viewModel.openProduct(
                                          detail.usedInRecipes[i].productId,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            verticalSpaceL,
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                SectionLabel(l10n.supplyDetailConversions),
                                GestureDetector(
                                  behavior: HitTestBehavior.opaque,
                                  onTap: AppHaptics.wrap(viewModel.openEdit),
                                  child: Text(
                                    l10n.supplyDetailEditTooltip,
                                    style: context.text.chipSmall.copyWith(
                                      color: colors.onSurface,
                                      decoration: TextDecoration.underline,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceS,
                            if (detail.conversions.isEmpty)
                              AppCard(
                                variant: AppCardVariant.low,
                                onTap: viewModel.openEdit,
                                child: Text(
                                  l10n.supplyDetailNoConversions(
                                    detail.supply.buyUnit,
                                  ),
                                  style: context.text.help,
                                ),
                              )
                            else
                              Wrap(
                                spacing: AppSpacing.s8,
                                runSpacing: AppSpacing.s8,
                                children: [
                                  for (final conv in detail.conversions)
                                    AppChip(
                                      label: l10n.supplyDetailConversionPill(
                                        detail.supply.buyUnit,
                                        QuantityFormat.decimal(
                                          conv.unitsPerBuyUnit,
                                          locale: locale,
                                        ),
                                        conv.recipeUnit,
                                      ),
                                      selected: false,
                                      onTap: viewModel.openEdit,
                                    ),
                                ],
                              ),
                            if (detail.purchases.isNotEmpty) ...[
                              verticalSpaceL,
                              SectionLabel(l10n.supplyDetailPurchases),
                              verticalSpaceS,
                              AppCard(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Column(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < detail.purchases.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const AppDivider(height: 1),
                                      _PurchaseHistoryRow(
                                        record: detail.purchases[i],
                                        buyUnit: detail.supply.buyUnit,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                            ],
                            verticalSpaceL,
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    l10n.supplyDetailMovementsHeader,
                                    style: AppTextStyles.style(
                                      size: 17,
                                      weight: FontWeight.w700,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                                Pressable(
                                  onTap: viewModel.openStockCount,
                                  effect: PressableEffect.sink,
                                  hasShadow: false,
                                  borderRadius: AppRadius.pillBorder,
                                  backgroundColor: colors.surface,
                                  borderColor: colors.outline,
                                  child: ConstrainedBox(
                                    constraints: const BoxConstraints(
                                      minHeight: 40,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                      ),
                                      child: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          AppIcon(
                                            Symbols.tune_rounded,
                                            size: 18,
                                            color: colors.onSurface,
                                          ),
                                          horizontalSpaceXs,
                                          Text(
                                            l10n.supplyDetailCountBtn,
                                            style: AppTextStyles.style(
                                              size: 13,
                                              weight: FontWeight.w700,
                                              color: colors.onSurface,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            verticalSpaceS,
                            if (detail.movements.isEmpty)
                              AppCard(
                                variant: AppCardVariant.low,
                                child: Text(
                                  l10n.supplyDetailMovementsEmpty,
                                  style: context.text.help,
                                ),
                              )
                            else
                              AppCard(
                                padding: const EdgeInsets.symmetric(
                                  vertical: 4,
                                ),
                                child: Column(
                                  children: [
                                    for (
                                      var i = 0;
                                      i < detail.movements.length;
                                      i++
                                    ) ...[
                                      if (i > 0)
                                        Container(
                                          height: 2,
                                          color: colors.outlineVariant,
                                        ),
                                      _SupplyMovementRow(
                                        movement: detail.movements[i],
                                        buyUnit: detail.supply.buyUnit,
                                      ),
                                    ],
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ),
            if (detail != null)
              StickyBottomBar(
                child: AppButton.primary(
                  label: l10n.supplyDetailBuyCta(detail.supply.name),
                  icon: Symbols.shopping_basket_rounded,
                  expanded: true,
                  onPressed: viewModel.openQuickPurchase,
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  SupplyDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<SupplyDetailViewModel>();
}

class _WarehouseJarCard extends StatelessWidget {
  const _WarehouseJarCard({
    required this.detail,
    required this.onStepMin,
    required this.onOpenCount,
  });

  final SupplyDetail detail;
  final ValueChanged<int> onStepMin;
  final VoidCallback onOpenCount;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final anim = context.animations;
    final locale = context.localeCode;
    final supply = detail.supply;

    final stockStr = QuantityFormat.decimal(
      supply.stockQuantity,
      locale: locale,
    );
    final minStr = QuantityFormat.decimal(supply.minStock, locale: locale);
    final worthStr = MoneyFormat.groupInt(
      (supply.stockQuantity * supply.lastPriceCup).round(),
      locale: locale,
    );

    final String subtitleText;
    if (detail.conversions.isNotEmpty) {
      final conv = detail.conversions.first;
      final eqQty = QuantityFormat.decimal(
        supply.stockQuantity * conv.unitsPerBuyUnit,
        locale: locale,
      );
      subtitleText = l10n.supplyDetailEquivAndWorth(
        eqQty,
        conv.recipeUnit,
        worthStr,
      );
    } else {
      subtitleText = l10n.supplyDetailWorthOnly(worthStr);
    }

    final primaryCap = detail.batchCapacities.isNotEmpty
        ? detail.batchCapacities.first
        : null;
    final minHint = primaryCap != null
        ? l10n.supplyDetailMinHintUsage(
            primaryCap.productName.toLowerCase(),
            QuantityFormat.decimal(
              primaryCap.requiredPerBatchBuyUnit,
              locale: locale,
            ),
            supply.buyUnit,
          )
        : l10n.supplyDetailMinStockLabel;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tarjeta héroe amarilla "En el almacén" con frasco animado y línea roja de mínimo.
        AppCard(
          variant: AppCardVariant.hero,
          elevated: true,
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 98),
                  child: SizedBox(
                    width: 56,
                    child: TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: supply.stockRatio),
                      duration: anim.countUp,
                      curve: anim.segmentCurve,
                      builder: (context, ratio, _) {
                        final minRatio = supply.minStockRatio;
                        return Container(
                          decoration: BoxDecoration(
                            color: tokens.background,
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(14),
                              bottom: Radius.circular(18),
                            ),
                            border: Border.all(
                              color: colors.outline,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: ClipRRect(
                            borderRadius: const BorderRadius.vertical(
                              top: Radius.circular(12),
                              bottom: Radius.circular(16),
                            ),
                            child: Stack(
                              clipBehavior: Clip.none,
                              alignment: Alignment.bottomCenter,
                              children: [
                                if (ratio > 0.01)
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      widthFactor: 1,
                                      heightFactor: ratio.clamp(0.02, 1.0),
                                      child: DecoratedBox(
                                        decoration: BoxDecoration(
                                          color: colors.secondaryContainer,
                                          border: Border(
                                            top: BorderSide(
                                              color: colors.outline,
                                              width: tokens.borderWidth,
                                            ),
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                if (minRatio != null)
                                  Align(
                                    alignment: Alignment.bottomCenter,
                                    child: FractionallySizedBox(
                                      widthFactor: 1,
                                      heightFactor: minRatio.clamp(0.06, 0.94),
                                      child: Align(
                                        alignment: Alignment.topCenter,
                                        child: AppDashedHorizontalLine(
                                          color: colors.onErrorContainer,
                                          strokeWidth: 2,
                                        ),
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ),
                horizontalSpace(14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.supplyDetailHeroLabel,
                        style: AppTextStyles.style(
                          size: 13,
                          weight: FontWeight.w700,
                          color: colors.onPrimary,
                        ),
                      ),
                      verticalSpace(4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.baseline,
                          textBaseline: TextBaseline.alphabetic,
                          children: [
                            Text(
                              stockStr,
                              style: AppTextStyles.style(
                                size: 44,
                                weight: FontWeight.w800,
                                height: 1,
                                letterSpacing: -1.5,
                                color: colors.onPrimary,
                                tabular: true,
                              ),
                            ),
                            horizontalSpace(6),
                            Text(
                              supply.buyUnit,
                              style: AppTextStyles.style(
                                size: 16,
                                weight: FontWeight.w800,
                                color: colors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      verticalSpace(4),
                      Text(
                        subtitleText,
                        style: AppTextStyles.style(
                          size: 13,
                          weight: FontWeight.w400,
                          height: 1.35,
                          color: colors.onPrimary,
                          tabular: true,
                        ),
                      ),
                      if (detail.batchCapacities.isNotEmpty) ...[
                        verticalSpaceS,
                        Wrap(
                          spacing: 6,
                          runSpacing: 6,
                          children: [
                            for (final cap in detail.batchCapacities.take(3))
                              Container(
                                height: 28,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                ),
                                decoration: BoxDecoration(
                                  color: colors.surface,
                                  borderRadius: AppRadius.pillBorder,
                                  border: Border.all(
                                    color: colors.outline,
                                    width: tokens.borderWidth,
                                  ),
                                ),
                                child: Center(
                                  widthFactor: 1,
                                  child: Text(
                                    l10n.supplyDetailChipBatches(
                                      cap.estimatedBatches,
                                      cap.productName.toLowerCase(),
                                    ),
                                    style: AppTextStyles.style(
                                      size: 12,
                                      weight: FontWeight.w700,
                                      color: colors.onSurface,
                                      tabular: true,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        verticalSpaceM,
        // Tarjeta separada "Avísame con menos de" con stepper circular − / +.
        AppCard(
          padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
          child: Row(
            children: [
              AppIcon(
                Symbols.notifications_rounded,
                size: 22,
                color: colors.onSurface,
              ),
              horizontalSpaceS,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.supplyDetailMinTitle,
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(minHint, style: context.text.help),
                  ],
                ),
              ),
              horizontalSpaceS,
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Pressable(
                    onTap: supply.minStock > 0 ? () => onStepMin(-1) : null,
                    effect: PressableEffect.scale,
                    pressedScale: AppAnimations.pressedScaleStrong,
                    hasShadow: false,
                    borderRadius: AppRadius.pillBorder,
                    backgroundColor: colors.surface,
                    borderColor: colors.outline,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: AppIcon(
                        Symbols.remove_rounded,
                        size: 20,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  horizontalSpaceXs,
                  SizedBox(
                    width: 54,
                    child: Text(
                      '$minStr ${supply.buyUnit}',
                      textAlign: TextAlign.center,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                  ),
                  horizontalSpaceXs,
                  Pressable(
                    onTap: () => onStepMin(1),
                    effect: PressableEffect.scale,
                    pressedScale: AppAnimations.pressedScaleStrong,
                    hasShadow: false,
                    borderRadius: AppRadius.pillBorder,
                    backgroundColor: colors.primary,
                    borderColor: colors.outline,
                    child: SizedBox(
                      width: 44,
                      height: 44,
                      child: AppIcon(
                        Symbols.add_rounded,
                        size: 20,
                        color: colors.onPrimary,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _SupplyMovementRow extends StatelessWidget {
  const _SupplyMovementRow({required this.movement, required this.buyUnit});

  final SupplyMovement movement;
  final String buyUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final isPos = movement.deltaQty > 0.0001;
    final isNeg = movement.deltaQty < -0.0001;

    final IconData icon;
    final Color qtyColor;
    final Color badgeBg;
    if (movement.kind == SupplyMovementKind.purchase) {
      icon = Symbols.shopping_basket_rounded;
      qtyColor = tokens.onSuccessContainer;
      badgeBg = tokens.successContainer;
    } else if (movement.kind == SupplyMovementKind.batchUse ||
        movement.kind == SupplyMovementKind.batchAdjust) {
      icon = Symbols.local_fire_department_rounded;
      qtyColor = isPos ? tokens.onSuccessContainer : colors.onErrorContainer;
      badgeBg = tokens.background;
    } else {
      icon = Symbols.tune_rounded;
      qtyColor = isNeg ? colors.onErrorContainer : colors.onSurface;
      badgeBg = isNeg ? colors.errorContainer : colors.surface;
    }

    final absQty = QuantityFormat.decimal(
      movement.deltaQty.abs(),
      locale: locale,
    );
    final deltaStr = isPos
        ? '+$absQty $buyUnit'
        : (isNeg ? '${MoneyFormat.minusSign}$absQty $buyUnit' : '0 $buyUnit');
    final remStr = QuantityFormat.decimal(
      movement.resultingStock,
      locale: locale,
    );

    final d = movement.createdAt;
    final dateText = '${d.day}/${d.month}';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: badgeBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: AppIcon(icon, size: 18, color: colors.onSurface),
          ),
          horizontalSpace(10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  movement.note ?? dateText,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  dateText,
                  style: AppTextStyles.style(
                    size: 12,
                    weight: FontWeight.w400,
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                deltaStr,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w800,
                  color: qtyColor,
                  tabular: true,
                ),
              ),
              Text(
                l10n.supplyDetailMovementLeft(remStr, buyUnit),
                style: AppTextStyles.style(
                  size: 11,
                  weight: FontWeight.w400,
                  color: colors.onSurfaceVariant,
                  tabular: true,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PriceOverviewCard extends StatelessWidget {
  const _PriceOverviewCard({required this.detail});

  final SupplyDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final supply = detail.supply;
    final deltaPct = supply.priceDeltaPct;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.supplyDetailUnitPriceLine(
                    MoneyFormat.cup(supply.lastPriceCup, locale: locale),
                    supply.buyUnit,
                  ),
                  style: context.text.mediumFigure,
                ),
                verticalSpaceXs,
                Text(
                  MoneyFormat.approxUsd(
                    supply.lastPriceCup,
                    rate: detail.usdRate,
                    locale: locale,
                  ),
                  style: context.text.help,
                ),
              ],
            ),
          ),
          if (deltaPct != null)
            _DeltaPill(deltaPct: deltaPct, colors: colors, tokens: tokens),
        ],
      ),
    );
  }
}

class _DeltaPill extends StatelessWidget {
  const _DeltaPill({
    required this.deltaPct,
    required this.colors,
    required this.tokens,
  });

  final int deltaPct;
  final ColorScheme colors;
  final AppTokens tokens;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final isUp = deltaPct > 0;
    final isDown = deltaPct < 0;
    final bg = isUp
        ? colors.tertiaryContainer
        : (isDown ? tokens.successContainer : colors.surfaceContainerLow);
    final fg = isUp
        ? colors.onTertiaryContainer
        : (isDown ? tokens.onSuccessContainer : colors.onSurfaceVariant);
    final text = isUp
        ? l10n.purchaseDeltaUp(deltaPct)
        : (isDown
              ? l10n.purchaseDeltaDown(-deltaPct)
              : l10n.suppliesDeltaEqual);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (isUp || isDown) ...[
            AppIcon(
              isUp
                  ? Symbols.arrow_upward_rounded
                  : Symbols.arrow_downward_rounded,
              size: 16,
              color: fg,
            ),
            horizontalSpace(4),
          ],
          Text(text, style: context.text.chipSmall.copyWith(color: fg)),
        ],
      ),
    );
  }
}

class _PriceHistoryChartCard extends HookWidget {
  const _PriceHistoryChartCard({required this.detail});

  final SupplyDetail detail;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;

    // Mostrar en orden cronológico ascendente (antigua -> reciente), hasta 8 compras.
    final recentDesc = detail.purchases.take(8).toList();
    final chronological = recentDesc.reversed.toList();

    final selectedIndex = useState<int>(
      chronological.isEmpty ? 0 : chronological.length - 1,
    );

    useEffect(() {
      selectedIndex.value = chronological.isEmpty
          ? 0
          : chronological.length - 1;
      return null;
    }, [chronological.length, detail.supply.id]);

    if (chronological.isEmpty) {
      return AppCard(
        variant: AppCardVariant.low,
        child: Text(l10n.supplyDetailNoChartData, style: context.text.help),
      );
    }

    final safeIdx = selectedIndex.value.clamp(0, chronological.length - 1);
    final maxPrice = chronological.fold<int>(
      1,
      (maxVal, p) => p.unitPriceCup > maxVal ? p.unitPriceCup : maxVal,
    );
    final activePurchase = chronological[safeIdx];

    return AppCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.l16,
        AppSpacing.l16,
        AppSpacing.l16,
        AppSpacing.m12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          TweenAnimationBuilder<double>(
            key: ValueKey('chart_${detail.supply.id}_${chronological.length}'),
            tween: Tween(begin: 0.0, end: 1.0),
            duration: animations.progressFill,
            curve: animations.standardCurve,
            builder: (context, t, _) {
              return SizedBox(
                height: 128,
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (var i = 0; i < chronological.length; i++) ...[
                      if (i > 0) horizontalSpaceS,
                      Expanded(
                        child: _PriceBarColumn(
                          record: chronological[i],
                          maxPrice: maxPrice,
                          growth: t,
                          selected: i == safeIdx,
                          locale: locale,
                          colors: colors,
                          tokens: tokens,
                          animations: animations,
                          onTap: () => selectedIndex.value = i,
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
          verticalSpaceM,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(
              color: colors.surfaceContainerLow,
              borderRadius: AppRadius.cardBorder,
              border: Border.all(
                color: colors.outlineVariant,
                width: tokens.borderWidth,
              ),
            ),
            child: Text(
              l10n.supplyDetailBarCaption(
                _shortDate(activePurchase.purchasedAt, locale),
                MoneyFormat.cup(activePurchase.unitPriceCup, locale: locale),
                activePurchase.unit,
                QuantityFormat.decimal(activePurchase.quantity, locale: locale),
              ),
              textAlign: TextAlign.center,
              style: context.text.chipSmall.copyWith(color: colors.onSurface),
            ),
          ),
        ],
      ),
    );
  }
}

class _PriceBarColumn extends StatelessWidget {
  const _PriceBarColumn({
    required this.record,
    required this.maxPrice,
    required this.growth,
    required this.selected,
    required this.locale,
    required this.colors,
    required this.tokens,
    required this.animations,
    required this.onTap,
  });

  final SupplyPurchaseRecord record;
  final int maxPrice;
  final double growth;
  final bool selected;
  final String locale;
  final ColorScheme colors;
  final AppTokens tokens;
  final AppAnimations animations;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = (record.unitPriceCup / maxPrice).clamp(0.18, 1.0);
    final barHeight = (74.0 * ratio * growth).clamp(8.0, 74.0);

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: AppHaptics.wrap(onTap),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            MoneyFormat.groupInt(record.unitPriceCup, locale: locale),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style(
              size: 11,
              weight: selected ? FontWeight.w800 : FontWeight.w600,
              color: selected ? colors.onSurface : colors.onSurfaceVariant,
              tabular: true,
            ),
          ),
          verticalSpace(4),
          AnimatedContainer(
            duration: animations.quick,
            curve: animations.quickCurve,
            height: barHeight,
            decoration: BoxDecoration(
              color: selected ? colors.primary : colors.secondaryContainer,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: colors.outline,
                width: selected ? tokens.borderWidth : 1.5,
              ),
            ),
          ),
          verticalSpace(4),
          Text(
            _compactDayMonth(record.purchasedAt),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style(
              size: 11,
              weight: selected ? FontWeight.w700 : FontWeight.w400,
              color: selected ? colors.onSurface : colors.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }
}

class _RecipeUsageRow extends StatelessWidget {
  const _RecipeUsageRow({required this.usage, required this.onTap});

  final SupplyRecipeUsage usage;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;

    return InkWell(
      onTap: AppHaptics.wrap(onTap),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l16,
          vertical: AppSpacing.m12,
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${usage.productName} · ${usage.versionCode}',
                    style: context.text.heading,
                  ),
                  verticalSpace(2),
                  Text(
                    QuantityFormat.quantityWithUnit(
                      usage.quantity,
                      usage.unit,
                      locale: locale,
                    ),
                    style: context.text.help,
                  ),
                ],
              ),
            ),
            Text(
              MoneyFormat.cup(usage.lineCostCup, locale: locale),
              style: context.text.heading.copyWith(fontWeight: FontWeight.w800),
            ),
            horizontalSpaceXs,
            AppIcon(
              Symbols.chevron_right_rounded,
              size: 20,
              color: colors.onSurfaceVariant,
            ),
          ],
        ),
      ),
    );
  }
}

class _PurchaseHistoryRow extends StatelessWidget {
  const _PurchaseHistoryRow({required this.record, required this.buyUnit});

  final SupplyPurchaseRecord record;
  final String buyUnit;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l16,
        vertical: AppSpacing.m12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  QuantityFormat.quantityWithUnit(
                    record.quantity,
                    record.unit,
                    locale: locale,
                  ),
                  style: context.text.heading,
                ),
                verticalSpace(2),
                Text(
                  '${_shortDate(record.purchasedAt, locale)} · ${l10n.supplyDetailUnitPriceLine(MoneyFormat.cup(record.unitPriceCup, locale: locale), buyUnit)}',
                  style: context.text.help,
                ),
              ],
            ),
          ),
          Text(
            MoneyFormat.cup(record.totalPaidCup, locale: locale),
            style: context.text.heading.copyWith(fontWeight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

String _compactDayMonth(DateTime dt) {
  return '${dt.day}/${dt.month}';
}

String _shortDate(DateTime dt, String locale) {
  const monthsEs = [
    'ene',
    'feb',
    'mar',
    'abr',
    'may',
    'jun',
    'jul',
    'ago',
    'sep',
    'oct',
    'nov',
    'dic',
  ];
  const monthsEn = [
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  final months = locale.startsWith('en') ? monthsEn : monthsEs;
  return '${dt.day} ${months[dt.month - 1]}';
}
