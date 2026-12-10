import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/supplies/supplies_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S50: Listado de insumos con último precio, variación porcentual, aviso de
/// subidas recientes y botón flotante Compré (S53).
class SuppliesView extends StackedView<SuppliesViewModel> {
  const SuppliesView({super.key});

  @override
  void onViewModelReady(SuppliesViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    SuppliesViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final navClearance = HangingTagNavBar.scrollBottomClearance(
      context,
      hasFab: true,
    );
    final fabBottom = HangingTagNavBar.fabBottomOffset(
      context,
      activeTagOnRight: true,
    );

    final list = viewModel.sortedSupplies;
    final warehouseList = viewModel.warehouseSupplies;
    final raised = viewModel.increasedSupplies;
    final lowCount = viewModel.lowStockCount;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Cabecera compacta en una fila con el tab Precios | Almacén al mismo nivel.
              Padding(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  AppSpacing.s8,
                  AppSpacing.l16,
                  AppSpacing.m12,
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        l10n.tabSupplies,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: context.text.title,
                      ),
                    ),
                    horizontalSpaceS,
                    GuideShowcase(
                      showcaseKey: GuideKeys.suppliesMode,
                      title: l10n.guideSuppliesModeTitle,
                      description: l10n.guideSuppliesModeBody,
                      targetBorderRadius: AppRadius.pillBorder,
                      child: AppSegmentedControl<SuppliesTabMode>(
                        selected: viewModel.tabMode,
                        onChanged: viewModel.setTabMode,
                        options: [
                          AppChipOption(
                            value: SuppliesTabMode.prices,
                            label: l10n.suppliesTabPrices,
                          ),
                          AppChipOption(
                            value: SuppliesTabMode.warehouse,
                            label: l10n.suppliesTabWarehouse,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (!viewModel.hasSupplies && viewModel.busy('supplies_load'))
                const Expanded(
                  child: SingleChildScrollView(
                    child: AppScreenSkeleton(showHeroCard: false, rowCount: 4),
                  ),
                )
              else
                Expanded(
                  child: AppCroissantRefresh(
                    onRefresh: viewModel.load,
                    child: !viewModel.hasSupplies
                        ? SingleChildScrollView(
                            padding: EdgeInsets.only(bottom: navClearance),
                            child: AppEmptyState(
                              icon: Symbols.inventory_2_rounded,
                              badgeColor: colors.primary,
                              title: l10n.emptySuppliesTitle,
                              description: l10n.emptySuppliesBody,
                              actionLabel: l10n.emptySuppliesCta,
                              actionIcon: Symbols.shopping_basket_rounded,
                              onAction: () => viewModel.openSupplyEditor(),
                            ),
                          )
                        : ListView(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.l16,
                              0,
                              AppSpacing.l16,
                              navClearance,
                            ),
                            children: [
                              if (viewModel.tabMode ==
                                  SuppliesTabMode.warehouse) ...[
                                if (lowCount > 0) ...[
                                  _LowStockAlertCard(
                                    lowSupplies: viewModel.lowStockSupplies,
                                    bottleneck:
                                        viewModel.bottleneckForMainProduct,
                                    onOpenList: viewModel.openShoppingList,
                                  ),
                                  verticalSpaceM,
                                ],
                                AppCard(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(
                                      AppRadius.card - 2,
                                    ),
                                    child: Column(
                                      children: [
                                        for (
                                          var i = 0;
                                          i < warehouseList.length;
                                          i++
                                        ) ...[
                                          if (i > 0)
                                            Container(
                                              height: 2,
                                              color: colors.outlineVariant,
                                            ),
                                          _WarehouseListRow(
                                            supply: warehouseList[i],
                                            capacity: viewModel
                                                .primaryCapacityFor(
                                                  warehouseList[i].id,
                                                ),
                                            onTap: () =>
                                                viewModel.openSupplyDetail(
                                                  warehouseList[i].id,
                                                ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ),
                              ] else ...[
                                if (raised.isNotEmpty) ...[
                                  AppCard(
                                    backgroundColor: colors.tertiary,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 14,
                                      vertical: 10,
                                    ),
                                    child: Row(
                                      children: [
                                        AppIcon(
                                          Symbols.trending_up_rounded,
                                          size: 24,
                                          color: colors.onSurface,
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: RichText(
                                            text: TextSpan(
                                              style: AppTextStyles.style(
                                                size: 14,
                                                weight: FontWeight.w400,
                                                height: 1.35,
                                                color: colors.onSurface,
                                              ),
                                              children: [
                                                TextSpan(
                                                  text: l10n
                                                      .suppliesPriceAlertLead(
                                                        raised
                                                            .take(2)
                                                            .map((s) => s.name)
                                                            .join(' y '),
                                                      ),
                                                  style: const TextStyle(
                                                    fontWeight: FontWeight.w800,
                                                  ),
                                                ),
                                                TextSpan(
                                                  text: l10n
                                                      .suppliesPriceAlertBody,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  verticalSpaceM,
                                ],
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  children: [
                                    AppChip(
                                      label: l10n.suppliesSortUp,
                                      selected:
                                          viewModel.sortOrder ==
                                          SupplySortOrder.priceUp,
                                      onTap: () => viewModel.setSortOrder(
                                        SupplySortOrder.priceUp,
                                      ),
                                    ),
                                    AppChip(
                                      label: l10n.suppliesSortRecent,
                                      selected:
                                          viewModel.sortOrder ==
                                          SupplySortOrder.recent,
                                      onTap: () => viewModel.setSortOrder(
                                        SupplySortOrder.recent,
                                      ),
                                    ),
                                    AppChip(
                                      label: l10n.suppliesSortAlpha,
                                      selected:
                                          viewModel.sortOrder ==
                                          SupplySortOrder.alpha,
                                      onTap: () => viewModel.setSortOrder(
                                        SupplySortOrder.alpha,
                                      ),
                                    ),
                                  ],
                                ),
                                verticalSpaceM,
                                AppCard(
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 4,
                                  ),
                                  child: Column(
                                    children: [
                                      for (var i = 0; i < list.length; i++) ...[
                                        if (i > 0) const AppDivider(height: 1),
                                        if (i == 0)
                                          GuideShowcase(
                                            showcaseKey:
                                                GuideKeys.suppliesFirstRow,
                                            title: l10n.guideSuppliesListTitle,
                                            description:
                                                l10n.guideSuppliesListBody,
                                            targetBorderRadius:
                                                AppRadius.cardBorder,
                                            child: _SupplyListRow(
                                              supply: list[i],
                                              onTap: () => viewModel
                                                  .openSupplyDetail(list[i].id),
                                            ),
                                          )
                                        else
                                          _SupplyListRow(
                                            supply: list[i],
                                            onTap: () => viewModel
                                                .openSupplyDetail(list[i].id),
                                          ),
                                      ],
                                    ],
                                  ),
                                ),
                              ],
                              verticalSpaceM,
                              AppDashedButton(
                                label: l10n.suppliesAddNew,
                                minHeight: AppSpacing.buttonHeight52,
                                onTap: () => viewModel.openSupplyEditor(),
                              ),
                            ],
                          ),
                  ),
                ),
            ],
          ),
          if (viewModel.hasSupplies)
            Positioned(
              right: AppSpacing.l16,
              bottom: fabBottom,
              child: GuideShowcase(
                showcaseKey: GuideKeys.suppliesFab,
                title: l10n.guideSuppliesFabTitle,
                description: l10n.guideSuppliesFabBody,
                targetBorderRadius: AppRadius.pillBorder,
                child: AppButton.primary(
                  label: l10n.actionBought,
                  icon: Symbols.shopping_basket_rounded,
                  onPressed: () => viewModel.openQuickPurchase(),
                ),
              ),
            ),
        ],
      ),
    );
  }

  @override
  SuppliesViewModel viewModelBuilder(BuildContext context) =>
      getIt<SuppliesViewModel>();
}

class _SupplyListRow extends StatelessWidget {
  const _SupplyListRow({required this.supply, required this.onTap});

  final Supply supply;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final delta = supply.priceDeltaPct ?? 0;
    final days = supply.lastPurchasedAt != null
        ? DateTime.now().difference(supply.lastPurchasedAt!).inDays
        : null;

    final Color deltaColor;
    final IconData deltaIcon;
    final String deltaText;
    if (delta > 0) {
      deltaColor = colors.error;
      deltaIcon = Symbols.arrow_upward_rounded;
      deltaText = '+$delta%';
    } else if (delta < 0) {
      deltaColor = tokens.onSuccessContainer;
      deltaIcon = Symbols.arrow_downward_rounded;
      deltaText = '${MoneyFormat.minusSign}${-delta}%';
    } else {
      deltaColor = colors.onSurfaceVariant;
      deltaIcon = Symbols.drag_handle_rounded;
      deltaText = l10n.suppliesDeltaEqual;
    }

    return InkWell(
      onTap: AppHaptics.wrap(onTap),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      supply.name,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    if (days != null)
                      Text(
                        l10n.suppliesDaysAgo(days),
                        style: context.text.help,
                      ),
                  ],
                ),
              ),
              horizontalSpaceS,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  RichText(
                    text: TextSpan(
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                      children: [
                        TextSpan(
                          text: MoneyFormat.groupInt(
                            supply.lastPriceCup,
                            locale: locale,
                          ),
                        ),
                        TextSpan(
                          text: ' /${supply.buyUnit}',
                          style: AppTextStyles.style(
                            size: 12,
                            weight: FontWeight.w700,
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppIcon(deltaIcon, size: 16, color: deltaColor),
                      horizontalSpace(2),
                      Text(
                        deltaText,
                        style: AppTextStyles.style(
                          size: 12,
                          weight: FontWeight.w800,
                          color: deltaColor,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _LowStockAlertCard extends StatelessWidget {
  const _LowStockAlertCard({
    required this.lowSupplies,
    required this.bottleneck,
    required this.onOpenList,
  });

  final List<Supply> lowSupplies;
  final ({String productName, int batches})? bottleneck;
  final VoidCallback onOpenList;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final title = lowSupplies.length == 1
        ? l10n.suppliesLowTitleSingle(lowSupplies.first.name.toLowerCase())
        : l10n.suppliesLowTitleMany(lowSupplies.length);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: colors.tertiary,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
        boxShadow: [tokens.hardShadowLg],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                Symbols.production_quantity_limits_rounded,
                size: 24,
                color: colors.onTertiary,
              ),
              horizontalSpaceS,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        height: 1.35,
                        color: colors.onTertiary,
                      ),
                    ),
                    if (bottleneck != null)
                      Text(
                        l10n.suppliesLowSubBatches(
                          bottleneck!.batches,
                          bottleneck!.productName.toLowerCase(),
                        ),
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w400,
                          height: 1.35,
                          color: colors.onTertiary,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceS,
          Align(
            alignment: Alignment.centerLeft,
            child: Padding(
              padding: const EdgeInsets.only(left: 34),
              child: Pressable(
                onTap: onOpenList,
                effect: PressableEffect.sink,
                hasShadow: true,
                borderRadius: AppRadius.pillBorder,
                backgroundColor: colors.surface,
                borderColor: colors.outline,
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 44),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          Symbols.checklist_rounded,
                          size: 18,
                          color: colors.onSurface,
                        ),
                        horizontalSpace(6),
                        Flexible(
                          child: Text(
                            l10n.suppliesLowActionBtn,
                            style: AppTextStyles.style(
                              size: 14,
                              weight: FontWeight.w800,
                              color: colors.onSurface,
                            ),
                          ),
                        ),
                      ],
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

class _WarehouseListRow extends StatelessWidget {
  const _WarehouseListRow({
    required this.supply,
    required this.capacity,
    required this.onTap,
  });

  final Supply supply;
  final SupplyBatchCapacity? capacity;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final anim = context.animations;
    final isLow = supply.isLowStock;

    final qtyStr = QuantityFormat.decimal(supply.stockQuantity, locale: locale);
    final minText = supply.minStock > 0
        ? l10n.suppliesRowMinLabel(
            QuantityFormat.decimal(supply.minStock, locale: locale),
            supply.buyUnit,
          )
        : l10n.suppliesWarehouseNoMin;

    final barColor = isLow ? colors.error : colors.secondaryContainer;
    final fgColor = isLow ? colors.onErrorContainer : colors.onSurface;
    final statusText = isLow
        ? (capacity != null
              ? l10n.suppliesRowLowWithBatches(capacity!.estimatedBatches)
              : l10n.suppliesRowLowStatus)
        : (capacity != null
              ? l10n.suppliesRowEnoughBatches(capacity!.estimatedBatches)
              : l10n.suppliesRowUnused);

    return Material(
      color: isLow ? tokens.lowStockRowBg : colors.surface,
      child: InkWell(
        onTap: AppHaptics.wrap(onTap),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Expanded(
                    child: Text(
                      supply.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
                  horizontalSpaceS,
                  Text(
                    '$qtyStr ${supply.buyUnit}',
                    style: AppTextStyles.style(
                      size: 16,
                      weight: FontWeight.w800,
                      color: fgColor,
                      tabular: true,
                    ),
                  ),
                ],
              ),
              verticalSpace(6),
              SizedBox(
                height: 10,
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    final w = constraints.maxWidth;
                    final minRatio = supply.minStockRatio;
                    return TweenAnimationBuilder<double>(
                      tween: Tween<double>(begin: 0, end: supply.stockRatio),
                      duration: anim.countUp,
                      curve: anim.screenCurve,
                      builder: (context, ratio, _) {
                        return Stack(
                          clipBehavior: Clip.none,
                          children: [
                            Container(
                              height: 10,
                              decoration: BoxDecoration(
                                color: tokens.background,
                                borderRadius: AppRadius.pillBorder,
                                border: Border.all(
                                  color: colors.outline,
                                  width: tokens.borderWidth,
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppRadius.pill,
                                ),
                                child: Align(
                                  alignment: Alignment.centerLeft,
                                  child: FractionallySizedBox(
                                    widthFactor: ratio,
                                    heightFactor: 1,
                                    child: ColoredBox(color: barColor),
                                  ),
                                ),
                              ),
                            ),
                            if (minRatio != null)
                              Positioned(
                                left: (w * minRatio).clamp(2.0, w - 4),
                                top: -1,
                                child: Container(
                                  width: 2,
                                  height: 12,
                                  color: colors.outline,
                                ),
                              ),
                          ],
                        );
                      },
                    );
                  },
                ),
              ),
              verticalSpace(6),
              Row(
                children: [
                  Expanded(
                    child: Row(
                      children: [
                        if (isLow) ...[
                          AppIcon(
                            Symbols.warning_rounded,
                            size: 14,
                            color: colors.onErrorContainer,
                          ),
                          horizontalSpaceXs,
                        ],
                        Flexible(
                          child: Text(
                            statusText,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.style(
                              size: 12,
                              weight: isLow ? FontWeight.w700 : FontWeight.w400,
                              color: isLow
                                  ? colors.onErrorContainer
                                  : colors.onSurfaceVariant,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  horizontalSpaceS,
                  Text(
                    minText,
                    style: AppTextStyles.style(
                      size: 12,
                      weight: FontWeight.w400,
                      color: colors.onSurfaceVariant,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
