import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/places/places_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S60: Lista completa de lugares de venta con alertas de frescura, cobros
/// pendientes, demanda y botón flotante para llevar mercadería.
class PlacesView extends StackedView<PlacesViewModel> {
  const PlacesView({super.key});

  @override
  void onViewModelReady(PlacesViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    PlacesViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final bottomInset = MediaQuery.paddingOf(context).bottom;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Stack(
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                AppScreenHeader(
                  title: l10n.placesTitle,
                  subtitle: viewModel.places.isEmpty
                      ? null
                      : l10n.placesSummarySubtitle(
                          viewModel.totalUnitsOnStreet,
                          MoneyFormat.groupInt(
                            viewModel.totalOwedCup,
                            locale: locale,
                          ),
                        ),
                  onBack: viewModel.goBack,
                ),
                Expanded(
                  child: AppDelayedLoader(
                    isLoading: viewModel.isBusy,
                    hasData: viewModel.isLoaded,
                    skeleton: const AppScreenSkeleton(showHeroCard: false),
                    errorTitle: viewModel.hasError
                        ? l10n.loadingLoadErrorTitle
                        : null,
                    errorBody: viewModel.hasError
                        ? l10n.loadingLoadErrorBody
                        : null,
                    onRetry: viewModel.load,
                    child: !viewModel.isLoaded
                        ? const SizedBox.shrink()
                        : AppCroissantRefresh(
                            onRefresh: viewModel.load,
                            child: (viewModel.places.isEmpty
                                ? SingleChildScrollView(
                                    padding: const EdgeInsets.all(
                                      AppSpacing.l16,
                                    ),
                                    child: AppEmptyState(
                                      icon: Symbols.storefront_rounded,
                                      title: l10n.placesEmptyTitle,
                                      description: l10n.placesEmptyBody,
                                      actionLabel: l10n.placesNewButton,
                                      actionIcon: Symbols.add_rounded,
                                      onAction: viewModel.openNewPlace,
                                    ),
                                  )
                                : ListView(
                                    padding: EdgeInsets.fromLTRB(
                                      AppSpacing.l16,
                                      0,
                                      AppSpacing.l16,
                                      bottomInset + 96,
                                    ),
                                    children: [
                                      for (
                                        var i = 0;
                                        i < viewModel.places.length;
                                        i++
                                      ) ...[
                                        if (i > 0) verticalSpaceM,
                                        CascadeIn(
                                          index: i,
                                          child: i == 0
                                              ? GuideShowcase(
                                                  showcaseKey:
                                                      GuideKeys.placesFirstCard,
                                                  title:
                                                      l10n.guidePlacesListTitle,
                                                  description:
                                                      l10n.guidePlacesListBody,
                                                  targetBorderRadius:
                                                      AppRadius.cardBorder,
                                                  child: _PlaceSummaryCard(
                                                    summary:
                                                        viewModel.places[i],
                                                    onTap: () => viewModel
                                                        .openPlaceDetail(
                                                          viewModel
                                                              .places[i]
                                                              .point
                                                              .id,
                                                        ),
                                                  ),
                                                )
                                              : _PlaceSummaryCard(
                                                  summary: viewModel.places[i],
                                                  onTap: () =>
                                                      viewModel.openPlaceDetail(
                                                        viewModel
                                                            .places[i]
                                                            .point
                                                            .id,
                                                      ),
                                                ),
                                        ),
                                      ],
                                      verticalSpaceM,
                                      AppDashedButton(
                                        label: l10n.placesNewButton,
                                        minHeight: AppSpacing.buttonHeight52,
                                        onTap: viewModel.openNewPlace,
                                      ),
                                    ],
                                  )),
                          ),
                  ),
                ),
              ],
            ),
            if (viewModel.places.isNotEmpty)
              Positioned(
                right: AppSpacing.l16,
                bottom: bottomInset + AppSpacing.l16,
                child: GuideShowcase(
                  showcaseKey: GuideKeys.placesFab,
                  title: l10n.guidePlacesFabTitle,
                  description: l10n.guidePlacesFabBody,
                  targetBorderRadius: AppRadius.pillBorder,
                  child: AppButton.primary(
                    label: l10n.actionDeliver,
                    icon: Symbols.storefront_rounded,
                    onPressed: viewModel.openDeliver,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  PlacesViewModel viewModelBuilder(BuildContext context) =>
      getIt<PlacesViewModel>();
}

class _PlaceSummaryCard extends StatelessWidget {
  const _PlaceSummaryCard({required this.summary, required this.onTap});

  final SellingPointSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final point = summary.point;

    final isUrgent = summary.hasOldUnits || summary.amountOwedCup > 0;
    final iconData = point.iconKey == 'cottage'
        ? Symbols.cottage_rounded
        : Symbols.storefront_rounded;

    final payMode = point.paysOnDelivery
        ? l10n.placesPayOnDelivery
        : l10n.placesPayOnSettle;
    final visitLabel = switch (summary.daysSinceLastDelivery) {
      null => l10n.placesVisitNone,
      0 => l10n.placesVisitToday,
      final days => l10n.placesVisitDaysAgo(days),
    };

    return AppCard(
      elevated: isUrgent,
      onTap: onTap,
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  color: isUrgent ? colors.primary : colors.secondaryContainer,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Center(
                  child: AppIcon(
                    iconData,
                    size: 22,
                    color: isUrgent ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ),
              horizontalSpaceM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(point.name, style: context.text.heading),
                    verticalSpace(2),
                    Text('$payMode · $visitLabel', style: context.text.help),
                  ],
                ),
              ),
              AppIcon(
                Symbols.chevron_right_rounded,
                size: 22,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
          if (summary.hasOldUnits || summary.amountOwedCup > 0) ...[
            verticalSpaceS,
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.xs4,
              children: [
                if (summary.hasOldUnits)
                  _StatusBadge(
                    label: l10n.placesBadgeOld,
                    background: colors.tertiaryContainer,
                    foreground: colors.onTertiaryContainer,
                  ),
                if (summary.amountOwedCup > 0)
                  _StatusBadge(
                    label: l10n.placesBadgeCollect,
                    background: colors.primaryContainer,
                    foreground: colors.onPrimaryContainer,
                  ),
              ],
            ),
          ],
          verticalSpaceM,
          Row(
            children: [
              Expanded(
                child: _MetricBlock(
                  label: l10n.placesMetricHas,
                  value: QuantityFormat.units(
                    summary.unitsThere,
                    unitSuffix: l10n.unitShort,
                    locale: locale,
                  ),
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  label: l10n.placesMetricOwed,
                  value: MoneyFormat.cup(summary.amountOwedCup, locale: locale),
                  highlight: summary.amountOwedCup > 0,
                ),
              ),
              Expanded(
                child: _MetricBlock(
                  label: l10n.placesMetricSells,
                  value: '${summary.demandPercent}%',
                  alignEnd: true,
                ),
              ),
            ],
          ),
          verticalSpaceS,
          // Barra de demanda animada del lugar
          TweenAnimationBuilder<double>(
            key: ValueKey('demand_${point.id}_${summary.demandPercent}'),
            tween: Tween(
              begin: 0.0,
              end: (summary.demandPercent / 100.0).clamp(0.05, 1.0),
            ),
            duration: animations.progressFill,
            curve: animations.standardCurve,
            builder: (context, ratio, _) {
              return Container(
                height: 8,
                decoration: BoxDecoration(
                  color: colors.surfaceContainerLow,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(color: colors.outlineVariant, width: 1),
                ),
                alignment: Alignment.centerLeft,
                child: FractionallySizedBox(
                  widthFactor: ratio,
                  child: Container(
                    decoration: BoxDecoration(
                      color: summary.demandPercent >= 70
                          ? tokens.onSuccessContainer
                          : colors.primary,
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

class _StatusBadge extends StatelessWidget {
  const _StatusBadge({
    required this.label,
    required this.background,
    required this.foreground,
  });

  final String label;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: background,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: 1.5),
      ),
      child: Text(
        label,
        style: context.text.chipSmall.copyWith(color: foreground),
      ),
    );
  }
}

class _MetricBlock extends StatelessWidget {
  const _MetricBlock({
    required this.label,
    required this.value,
    this.highlight = false,
    this.alignEnd = false,
  });

  final String label;
  final String value;
  final bool highlight;
  final bool alignEnd;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Column(
      crossAxisAlignment: alignEnd
          ? CrossAxisAlignment.end
          : CrossAxisAlignment.start,
      children: [
        Text(label, style: context.text.help),
        verticalSpace(2),
        Text(
          value,
          style: context.text.heading.copyWith(
            fontWeight: FontWeight.w800,
            color: highlight ? colors.error : colors.onSurface,
          ),
        ),
      ],
    );
  }
}
