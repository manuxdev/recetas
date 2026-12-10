import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/place_detail/place_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S62: Detalle de un lugar de venta con alerta de unidades viejas, métricas
/// del mes, barras de frescura, sugerencia de reposición e historial de cuadres.
class PlaceDetailView extends StackedView<PlaceDetailViewModel> {
  const PlaceDetailView({super.key, required this.sellingPointId});

  final String sellingPointId;

  @override
  void onViewModelReady(PlaceDetailViewModel viewModel) {
    viewModel.init(sellingPointId);
  }

  @override
  Widget builder(
    BuildContext context,
    PlaceDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final detail = viewModel.detail;
    final summary = detail?.summary;
    final point = summary?.point;

    String? subtitle;
    if (summary != null && point != null) {
      final payMode = point.paysOnDelivery
          ? l10n.placesPayOnDelivery
          : l10n.placesPayOnSettle;
      final visitLabel = switch (summary.daysSinceLastDelivery) {
        null => l10n.placesVisitNone,
        0 => l10n.placesVisitToday,
        final days => l10n.placesVisitDaysAgo(days),
      };
      subtitle = '$payMode · $visitLabel';
    }

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: point?.name ?? l10n.placesTitle,
              subtitle: subtitle,
              onBack: viewModel.goBack,
              trailing: point == null
                  ? null
                  : Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (point.phone != null && point.phone!.isNotEmpty) ...[
                          AppIconButton(
                            icon: Symbols.call_rounded,
                            semanticLabel: l10n.placeDetailCallTooltip,
                            onPressed: () => _copyPhone(context, point.phone!),
                          ),
                          horizontalSpaceS,
                        ],
                        AppIconButton(
                          icon: Symbols.edit_rounded,
                          semanticLabel: l10n.placeDetailEditTooltip,
                          onPressed: viewModel.openEdit,
                        ),
                      ],
                    ),
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: detail != null && summary != null,
                skeleton: const AppScreenSkeleton(showHeroCard: false),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: detail == null || summary == null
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
                            if (summary.hasOldUnits) ...[
                              AppCard(
                                backgroundColor: colors.tertiaryContainer,
                                padding: const EdgeInsets.all(AppSpacing.l16),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        AppIcon(
                                          Symbols.schedule_rounded,
                                          size: 20,
                                          color: colors.onTertiaryContainer,
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: Text(
                                            l10n.placeDetailOldTitle,
                                            style: context.text.heading
                                                .copyWith(
                                                  color: colors
                                                      .onTertiaryContainer,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    verticalSpaceS,
                                    Wrap(
                                      spacing: AppSpacing.s8,
                                      runSpacing: AppSpacing.s8,
                                      children: [
                                        AppChip(
                                          label: l10n.placeDetailOldBringBack,
                                          selected: false,
                                          onTap: viewModel.openReturn,
                                        ),
                                        AppChip(
                                          label: l10n.placeDetailOldSettle,
                                          selected: false,
                                          onTap: viewModel.openSettle,
                                        ),
                                        AppChip(
                                          label: l10n.salesActionLoss,
                                          selected: false,
                                          onTap: viewModel.openLogLoss,
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              verticalSpaceM,
                            ],

                            // 3 métricas clave del lugar
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Expanded(
                                    child: _StatTile(
                                      label: l10n.placeDetailTileLeftYou,
                                      value: MoneyFormat.cup(
                                        detail.monthProfitCup,
                                        locale: locale,
                                      ),
                                      valueColor: detail.monthProfitCup >= 0
                                          ? tokens.onSuccessContainer
                                          : colors.error,
                                    ),
                                  ),
                                  horizontalSpaceS,
                                  Expanded(
                                    child: _StatTile(
                                      label: l10n.placeDetailTileSells,
                                      value: '${summary.demandPercent}%',
                                    ),
                                  ),
                                  horizontalSpaceS,
                                  Expanded(
                                    child: _StatTile(
                                      label: l10n.placeDetailTileCameIn,
                                      value: MoneyFormat.cup(
                                        detail.monthRevenueCup,
                                        locale: locale,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceL,

                            SectionLabel(l10n.placeDetailHasNow),
                            verticalSpaceS,
                            GuideShowcase(
                              showcaseKey: GuideKeys.placeDetailStock,
                              title: l10n.guidePlaceDetailStockTitle,
                              description: l10n.guidePlaceDetailStockBody,
                              targetBorderRadius: AppRadius.cardBorder,
                              child: detail.currentUnits.isEmpty
                                  ? AppCard(
                                      variant: AppCardVariant.low,
                                      child: Text(
                                        l10n.placeDetailHasNowEmpty,
                                        style: context.text.help,
                                      ),
                                    )
                                  : AppCard(
                                      padding: const EdgeInsets.symmetric(
                                        vertical: 4,
                                      ),
                                      child: Column(
                                        children: [
                                          for (
                                            var i = 0;
                                            i < detail.currentUnits.length;
                                            i++
                                          ) ...[
                                            if (i > 0)
                                              const AppDivider(height: 1),
                                            _FreshnessUnitRow(
                                              item: detail.currentUnits[i],
                                            ),
                                          ],
                                        ],
                                      ),
                                    ),
                            ),

                            if (summary.suggestedProductId != null &&
                                summary.suggestedProductName != null &&
                                summary.suggestedUnits != null) ...[
                              verticalSpaceM,
                              Pressable(
                                onTap: () => viewModel.openDeliver(
                                  prefillProductId: summary.suggestedProductId,
                                  prefillUnits: summary.suggestedUnits,
                                ),
                                effect: PressableEffect.sink,
                                borderRadius: AppRadius.cardBorder,
                                backgroundColor: tokens.navBand,
                                borderColor: colors.outline,
                                hasShadow: true,
                                child: Padding(
                                  padding: const EdgeInsets.all(AppSpacing.l16),
                                  child: Row(
                                    children: [
                                      Container(
                                        width: 40,
                                        height: 40,
                                        decoration: BoxDecoration(
                                          color: colors.primary,
                                          shape: BoxShape.circle,
                                        ),
                                        child: Center(
                                          child: AppIcon(
                                            Symbols.lightbulb_rounded,
                                            size: 22,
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
                                              l10n.placeDetailSuggestNext(
                                                summary.suggestedUnits!,
                                                summary.suggestedProductName!,
                                              ),
                                              style: context.text.heading
                                                  .copyWith(
                                                    color: tokens.onNavBand,
                                                  ),
                                            ),
                                            verticalSpace(2),
                                            Text(
                                              l10n.placeDetailSuggestTapHint,
                                              style: context.text.help.copyWith(
                                                color: colors.primary,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      AppIcon(
                                        Symbols.chevron_right_rounded,
                                        size: 22,
                                        color: tokens.onNavBand,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ],

                            verticalSpaceL,
                            SectionLabel(l10n.placeDetailSettlements),
                            verticalSpaceS,
                            if (detail.settlementHistory.isEmpty)
                              AppCard(
                                variant: AppCardVariant.low,
                                child: Text(
                                  l10n.placeDetailSettlementsEmpty,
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
                                      i < detail.settlementHistory.length;
                                      i++
                                    ) ...[
                                      if (i > 0) const AppDivider(height: 1),
                                      _SettlementHistoryRow(
                                        entry: detail.settlementHistory[i],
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
                child: GuideShowcase(
                  showcaseKey: GuideKeys.placeDetailActions,
                  title: l10n.guidePlaceDetailActionsTitle,
                  description: l10n.guidePlaceDetailActionsBody,
                  targetBorderRadius: AppRadius.cardBorder,
                  child: Row(
                    children: [
                      Expanded(
                        child: AppButton.secondary(
                          label: l10n.placeDetailBtnSettle,
                          compact: true,
                          expanded: true,
                          onPressed: viewModel.openSettle,
                        ),
                      ),
                      horizontalSpaceS,
                      Expanded(
                        child: AppButton.primary(
                          label: l10n.placeDetailBtnDeliver,
                          compact: true,
                          expanded: true,
                          onPressed: () => viewModel.openDeliver(),
                        ),
                      ),
                      horizontalSpaceS,
                      Expanded(
                        child: AppButton.secondary(
                          label: l10n.placeDetailBtnReturn,
                          compact: true,
                          expanded: true,
                          onPressed: detail.currentUnits.isEmpty
                              ? null
                              : viewModel.openReturn,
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

  Future<void> _copyPhone(BuildContext context, String phone) async {
    await Clipboard.setData(ClipboardData(text: phone));
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(content: Text(context.l10n.placeDetailPhoneCopied(phone))),
    );
  }

  @override
  PlaceDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<PlaceDetailViewModel>();
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value, this.valueColor});

  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.m12,
        vertical: AppSpacing.m12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: context.text.help,
          ),
          verticalSpace(4),
          Text(
            value,
            style: context.text.heading.copyWith(
              fontWeight: FontWeight.w800,
              color: valueColor ?? context.colors.onSurface,
            ),
          ),
        ],
      ),
    );
  }
}

class _FreshnessUnitRow extends StatelessWidget {
  const _FreshnessUnitRow({required this.item});

  final PlaceUnitStatus item;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final ratio = item.freshnessRatio;

    final barColor = ratio >= 0.8
        ? colors.tertiary
        : (ratio >= 0.5 ? colors.primary : tokens.onSuccessContainer);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.l16,
        vertical: AppSpacing.m12,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(item.productName, style: context.text.heading),
              ),
              Text(
                QuantityFormat.units(
                  item.unitsThere,
                  unitSuffix: l10n.unitShort,
                  locale: locale,
                ),
                style: context.text.heading.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
            ],
          ),
          verticalSpace(4),
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.placeDetailAgeMeta(
                    item.oldestAgeDays,
                    item.shelfLifeDays,
                  ),
                  style: context.text.help.copyWith(
                    color: item.isAging
                        ? colors.onTertiaryContainer
                        : colors.onSurfaceVariant,
                  ),
                ),
              ),
              Text(
                MoneyFormat.cup(item.unitPriceCup, locale: locale),
                style: context.text.help,
              ),
            ],
          ),
          verticalSpaceS,
          TweenAnimationBuilder<double>(
            key: ValueKey('fresh_${item.productId}_${item.oldestAgeDays}'),
            tween: Tween(begin: 0.0, end: ratio.clamp(0.08, 1.0)),
            duration: animations.progressFill,
            curve: animations.standardCurve,
            builder: (context, animatedRatio, _) {
              return Container(
                height: 8,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(color: colors.outlineVariant, width: 1),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: animatedRatio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: barColor,
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}

class _SettlementHistoryRow extends StatelessWidget {
  const _SettlementHistoryRow({required this.entry});

  final PlaceSettlementHistoryEntry entry;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final locale = context.localeCode;

    final parts = <String>[
      if (entry.unitsSold > 0) l10n.placeDetailHistSold(entry.unitsSold),
      if (entry.unitsReturned > 0)
        l10n.placeDetailHistReturned(entry.unitsReturned),
      if (entry.unitsLost > 0) l10n.placeDetailHistLost(entry.unitsLost),
    ];
    final summaryLine = parts.isEmpty
        ? l10n.placeDetailHistNoUnits
        : parts.join(' · ');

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
                Text(summaryLine, style: context.text.heading),
                verticalSpace(2),
                Text(
                  _historyDate(entry.settledAt, locale),
                  style: context.text.help,
                ),
              ],
            ),
          ),
          if (entry.receivedAmountCup > 0)
            Text(
              MoneyFormat.cup(entry.receivedAmountCup, locale: locale),
              style: context.text.heading.copyWith(
                fontWeight: FontWeight.w800,
                color: colors.onSurface,
              ),
            ),
        ],
      ),
    );
  }
}

String _historyDate(DateTime dt, String locale) {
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
