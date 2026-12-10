import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/sales/sales_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S30: Pestaña Ventas con totales de Hoy/Semana, tarjeta de Lugares,
/// historial diario de movimientos y acciones rápidas (S31, S63, S64).
class SalesView extends StackedView<SalesViewModel> {
  const SalesView({super.key});

  @override
  void onViewModelReady(SalesViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    SalesViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final overview = viewModel.overview;
    final navClearance = HangingTagNavBar.scrollBottomClearance(
      context,
      hasFab: true,
    );
    final fabBottom = HangingTagNavBar.fabBottomOffset(context);

    final hasActivity = overview?.hasAnySalesOrDeliveries ?? false;

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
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
                      child: Text(l10n.tabSales, style: context.text.title),
                    ),
                    if (hasActivity) ...[
                      horizontalSpaceS,
                      AppSegmentedControl<SalesFeedPeriod>(
                        selected: viewModel.period,
                        onChanged: viewModel.setPeriod,
                        options: [
                          AppChipOption(
                            value: SalesFeedPeriod.today,
                            label: l10n.salesPeriodToday,
                          ),
                          AppChipOption(
                            value: SalesFeedPeriod.week,
                            label: l10n.salesPeriodWeek,
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              if (overview == null)
                const Expanded(
                  child: SingleChildScrollView(
                    child: AppScreenSkeleton(rowCount: 3),
                  ),
                )
              else
                Expanded(
                  child: AppCroissantRefresh(
                    onRefresh: viewModel.load,
                    child: !overview.hasAnySalesOrDeliveries
                        ? SingleChildScrollView(
                            padding: EdgeInsets.only(bottom: navClearance),
                            child: Column(
                              children: [
                                AppEmptyState(
                                  icon: Symbols.sell_rounded,
                                  badgeColor: colors.tertiary,
                                  title: l10n.emptySalesTitle,
                                  description:
                                      (overview.primaryHomeProductUnits > 0 &&
                                          overview.primaryHomeProductName !=
                                              null)
                                      ? l10n.salesEmptyWithStock(
                                          overview.primaryHomeProductUnits,
                                          overview.primaryHomeProductName!
                                              .toLowerCase(),
                                        )
                                      : l10n.emptySalesBody,
                                  actionLabel: l10n.emptySalesCta,
                                  actionIcon: Symbols.sell_rounded,
                                  onAction: viewModel.openQuickSale,
                                ),
                                Padding(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: AppSpacing.xxxl32,
                                  ),
                                  child: AppButton.secondary(
                                    label: l10n.deliverTitle,
                                    icon: Symbols.storefront_rounded,
                                    expanded: true,
                                    onPressed: viewModel.openDeliver,
                                  ),
                                ),
                              ],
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
                              GuideShowcase(
                                showcaseKey: GuideKeys.salesTotals,
                                title: l10n.guideSalesHeaderTitle,
                                description: l10n.guideSalesHeaderBody,
                                targetBorderRadius: AppRadius.heroBorder,
                                child: AppCard(
                                  variant: AppCardVariant.hero,
                                  elevated: true,
                                  padding: const EdgeInsets.fromLTRB(
                                    18,
                                    14,
                                    18,
                                    14,
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              viewModel.period ==
                                                      SalesFeedPeriod.today
                                                  ? l10n.salesReceivedToday
                                                  : l10n.salesReceivedWeek,
                                              style: AppTextStyles.style(
                                                size: 13,
                                                weight: FontWeight.w700,
                                                color: colors.onPrimary,
                                              ),
                                            ),
                                            verticalSpace(2),
                                            Row(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.baseline,
                                              textBaseline:
                                                  TextBaseline.alphabetic,
                                              children: [
                                                Flexible(
                                                  child: FittedBox(
                                                    fit: BoxFit.scaleDown,
                                                    alignment:
                                                        Alignment.centerLeft,
                                                    child: CountUpText(
                                                      value:
                                                          overview.moneyInCup,
                                                      formatter: (v) =>
                                                          MoneyFormat.groupInt(
                                                            v,
                                                            locale: locale,
                                                          ),
                                                      style:
                                                          AppTextStyles.style(
                                                            size: 36,
                                                            weight:
                                                                FontWeight.w800,
                                                            height: 1.05,
                                                            letterSpacing: -1.0,
                                                            color: colors
                                                                .onPrimary,
                                                            tabular: true,
                                                          ),
                                                    ),
                                                  ),
                                                ),
                                                horizontalSpaceXs,
                                                Text(
                                                  'CUP',
                                                  style: AppTextStyles.style(
                                                    size: 15,
                                                    weight: FontWeight.w800,
                                                    color: colors.onPrimary,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      horizontalSpaceS,
                                      ConstrainedBox(
                                        constraints: const BoxConstraints(
                                          maxWidth: 140,
                                        ),
                                        child: Text(
                                          l10n.salesUnitsAndProfit(
                                            overview.unitsSold,
                                            MoneyFormat.signedNumber(
                                              overview.profitCup,
                                              locale: locale,
                                            ),
                                          ),
                                          textAlign: TextAlign.right,
                                          softWrap: true,
                                          style: AppTextStyles.style(
                                            size: 13,
                                            weight: FontWeight.w700,
                                            color: colors.onPrimary,
                                            tabular: true,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              verticalSpaceM,
                              GuideShowcase(
                                showcaseKey: GuideKeys.salesActions,
                                title: l10n.guideSalesActionsTitle,
                                description: l10n.guideSalesActionsBody,
                                targetBorderRadius: AppRadius.cardBorder,
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _CompactActionPill(
                                            icon: Symbols.sell_rounded,
                                            label: l10n.actionSell,
                                            onTap: viewModel.openQuickSale,
                                          ),
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: _CompactActionPill(
                                            icon: Symbols.storefront_rounded,
                                            label: l10n.actionDeliver,
                                            onTap: viewModel.openDeliver,
                                          ),
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: _CompactActionPill(
                                            icon: Symbols.handshake_rounded,
                                            label: l10n.salesActionSettle,
                                            onTap: () =>
                                                viewModel.openSettlement(),
                                          ),
                                        ),
                                      ],
                                    ),
                                    verticalSpaceS,
                                    Row(
                                      children: [
                                        Expanded(
                                          child: _CompactActionPill(
                                            icon:
                                                Symbols.shopping_basket_rounded,
                                            label: l10n.salesActionMixed,
                                            onTap: viewModel.openMixedSale,
                                          ),
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: _CompactActionPill(
                                            icon: Symbols.heart_broken_rounded,
                                            label: l10n.salesActionLoss,
                                            onTap: viewModel.openLoss,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpaceM,
                              GuideShowcase(
                                showcaseKey: GuideKeys.salesPlaces,
                                title: l10n.guideSalesPlacesTitle,
                                description: l10n.guideSalesPlacesBody,
                                targetBorderRadius: AppRadius.cardBorder,
                                child: Material(
                                  color: tokens.navBand,
                                  borderRadius: AppRadius.cardBorder,
                                  child: InkWell(
                                    borderRadius: AppRadius.cardBorder,
                                    onTap: AppHaptics.wrap(
                                      viewModel.openPlaces,
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.fromLTRB(
                                        10,
                                        10,
                                        12,
                                        10,
                                      ),
                                      child: Row(
                                        children: [
                                          Container(
                                            width: 44,
                                            height: 44,
                                            decoration: BoxDecoration(
                                              color: colors.primary,
                                              shape: BoxShape.circle,
                                            ),
                                            child: Center(
                                              child: AppIcon(
                                                Symbols.storefront_rounded,
                                                size: 24,
                                                color: colors.onPrimary,
                                              ),
                                            ),
                                          ),
                                          horizontalSpaceM,
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  l10n.salesPlacesHeader(
                                                    overview.placesCount,
                                                  ),
                                                  style: AppTextStyles.style(
                                                    size: 16,
                                                    weight: FontWeight.w800,
                                                    color: tokens.onNavBand,
                                                  ),
                                                ),
                                                Text(
                                                  l10n.salesPlacesSummary(
                                                    overview.unitsOnStreet,
                                                    MoneyFormat.groupInt(
                                                      overview.amountOwedCup,
                                                      locale: locale,
                                                    ),
                                                  ),
                                                  style: AppTextStyles.style(
                                                    size: 13,
                                                    weight: FontWeight.w400,
                                                    color: colors.primary,
                                                    tabular: true,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                          if (overview.placesAlertCount >
                                              0) ...[
                                            Container(
                                              padding:
                                                  const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 2,
                                                  ),
                                              decoration: BoxDecoration(
                                                color: colors.tertiary,
                                                borderRadius:
                                                    AppRadius.pillBorder,
                                                border: Border.all(
                                                  color: colors.outline,
                                                  width: tokens.borderWidth,
                                                ),
                                              ),
                                              child: Text(
                                                '${overview.placesAlertCount}',
                                                style: AppTextStyles.style(
                                                  size: 11,
                                                  weight: FontWeight.w800,
                                                  color: colors.onSurface,
                                                ),
                                              ),
                                            ),
                                            horizontalSpaceXs,
                                          ],
                                          AppIcon(
                                            Symbols.chevron_right_rounded,
                                            size: 22,
                                            color: tokens.onNavBand,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              verticalSpaceM,
                              ..._buildDayGroups(
                                context,
                                overview.items,
                                onOpenSaleDetail: viewModel.openSaleDetail,
                              ),
                            ],
                          ),
                  ),
                ),
            ],
          ),
          if (hasActivity)
            Positioned(
              right: AppSpacing.l16,
              bottom: fabBottom,
              child: GuideShowcase(
                showcaseKey: GuideKeys.salesFab,
                title: l10n.guideSalesFabTitle,
                description: l10n.guideSalesFabBody,
                targetBorderRadius: AppRadius.pillBorder,
                child: AppButton.primary(
                  label: l10n.actionSell,
                  icon: Symbols.sell_rounded,
                  onPressed: viewModel.openQuickSale,
                ),
              ),
            ),
        ],
      ),
    );
  }

  List<Widget> _buildDayGroups(
    BuildContext context,
    List<SalesActivityItem> items, {
    required ValueChanged<SalesActivityItem> onOpenSaleDetail,
  }) {
    if (items.isEmpty) return const [];
    final l10n = context.l10n;
    final locale = context.localeCode;
    final now = DateTime.now();
    final todayDate = DateTime(now.year, now.month, now.day);
    final yesterdayDate = todayDate.subtract(const Duration(days: 1));

    final buckets = <String, List<SalesActivityItem>>{};
    for (final item in items) {
      final itemDate = DateTime(
        item.timestamp.year,
        item.timestamp.month,
        item.timestamp.day,
      );
      final String label;
      if (itemDate == todayDate) {
        label = l10n.salesDayToday;
      } else if (itemDate == yesterdayDate) {
        label = l10n.salesDayYesterday;
      } else {
        label = l10n.salesDayEarlier;
      }
      buckets.putIfAbsent(label, () => []).add(item);
    }

    final widgets = <Widget>[];
    for (final entry in buckets.entries) {
      final sumCup = entry.value.fold<int>(0, (sum, i) => sum + i.amountCup);
      widgets.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(4, 8, 4, 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(entry.key, style: context.text.heading),
              Text(
                MoneyFormat.cup(sumCup, locale: locale),
                style: context.text.help.copyWith(
                  fontWeight: FontWeight.w700,
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
        ),
      );
      for (final row in entry.value) {
        widgets.add(
          _ActivityRowCard(
            item: row,
            onTap: row.kind == SalesActivityKind.homeSale
                ? () => onOpenSaleDetail(row)
                : null,
          ),
        );
        widgets.add(verticalSpaceS);
      }
    }
    return widgets;
  }

  @override
  SalesViewModel viewModelBuilder(BuildContext context) =>
      getIt<SalesViewModel>();
}

class _CompactActionPill extends StatelessWidget {
  const _CompactActionPill({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Pressable(
      onTap: onTap,
      effect: PressableEffect.sink,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      hasShadow: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 20, color: colors.onSurface),
              horizontalSpaceXs,
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
    );
  }
}

class _ActivityRowCard extends StatelessWidget {
  const _ActivityRowCard({required this.item, this.onTap});

  final SalesActivityItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final isLoss = item.kind == SalesActivityKind.loss || item.amountCup < 0;

    final IconData icon = switch (item.kind) {
      SalesActivityKind.homeSale =>
        item.paymentMethod == PaymentMethod.transfer
            ? Symbols.phone_iphone_rounded
            : Symbols.payments_rounded,
      SalesActivityKind.settlement => Symbols.handshake_rounded,
      SalesActivityKind.loss => Symbols.heart_broken_rounded,
    };

    final timeStr =
        '${item.timestamp.hour}:${item.timestamp.minute.toString().padLeft(2, '0')}';

    return AppCard(
      onTap: onTap,
      backgroundColor: isLoss ? colors.errorContainer : colors.surface,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: tokens.background,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                icon,
                size: 20,
                color: isLoss ? colors.onErrorContainer : colors.onSurface,
              ),
            ),
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text('${item.subtitle} · $timeStr', style: context.text.help),
              ],
            ),
          ),
          horizontalSpaceS,
          Text(
            isLoss
                ? MoneyFormat.signedNumber(item.amountCup, locale: locale)
                : MoneyFormat.groupInt(item.amountCup, locale: locale),
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w800,
              color: isLoss ? colors.onErrorContainer : colors.onSurface,
              tabular: true,
            ),
          ),
          if (onTap != null) ...[
            horizontalSpace(4),
            AppIcon(
              Symbols.chevron_right_rounded,
              size: 18,
              color: colors.onSurfaceVariant,
            ),
          ],
        ],
      ),
    );
  }
}
