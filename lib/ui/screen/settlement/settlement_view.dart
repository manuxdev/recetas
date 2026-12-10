import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/screen/settlement/settlement_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S64: Cuadre en un lugar con conteo automático de "Quedan allá", monto
/// esperado vs recibido explicado en palabras y sugerencia de reposición.
class SettlementView extends StackedView<SettlementViewModel> {
  const SettlementView({super.key, this.initialSellingPointId});

  final String? initialSellingPointId;

  @override
  void onViewModelReady(SettlementViewModel viewModel) {
    viewModel.init(initialSellingPointId: initialSellingPointId);
  }

  @override
  Widget builder(
    BuildContext context,
    SettlementViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final ctx = viewModel.contextData;

    final subtitle = ctx == null
        ? null
        : (ctx.daysSinceLastDelivery != null
              ? l10n.settleSubtitleDays(
                  ctx.point.name,
                  ctx.daysSinceLastDelivery!,
                )
              : l10n.settleSubtitleNew(ctx.point.name));

    final hasWork =
        ctx != null && (ctx.products.isNotEmpty || ctx.priorOwedCup > 0);
    final restockProduct = viewModel.primaryRestockProduct;
    final restockUnits = viewModel.suggestedRestockUnits;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.settleTitle,
              subtitle: subtitle,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.places.length > 1)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  0,
                  AppSpacing.l16,
                  AppSpacing.s8,
                ),
                child: Row(
                  children: [
                    for (var i = 0; i < viewModel.places.length; i++) ...[
                      if (i > 0) horizontalSpaceS,
                      AppChip(
                        label: viewModel.places[i].point.name,
                        selected:
                            viewModel.places[i].point.id ==
                            viewModel.selectedPlaceId,
                        onTap: () =>
                            viewModel.selectPlace(viewModel.places[i].point.id),
                      ),
                    ],
                  ],
                ),
              ),
            if (viewModel.isBusy && ctx == null)
              const Expanded(
                child: AppDelayedLoader(
                  isLoading: true,
                  hasData: false,
                  skeleton: AppScreenSkeleton(showHeroCard: true, rowCount: 3),
                  child: SizedBox.shrink(),
                ),
              )
            else if (!hasWork)
              Expanded(
                child: AppEmptyState(
                  icon: Symbols.handshake_rounded,
                  badgeColor: tokens.successContainer,
                  title: l10n.settleNothingOpenTitle,
                  description: l10n.settleNothingOpenBody,
                  actionLabel: l10n.actionDeliver,
                  actionIcon: Symbols.storefront_rounded,
                  onAction: viewModel.openDeliverForCurrentPlace,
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
                      for (var i = 0; i < ctx.products.length; i++) ...[
                        if (i > 0) verticalSpaceM,
                        _SettlementProductCard(
                          group: ctx.products[i],
                          sold: viewModel.soldFor(ctx.products[i].productId),
                          lost: viewModel.lostFor(ctx.products[i].productId),
                          left: viewModel.leftFor(ctx.products[i]),
                          onSoldChanged: (v) =>
                              viewModel.setSold(ctx.products[i], v),
                          onLostChanged: (v) =>
                              viewModel.setLost(ctx.products[i], v),
                        ),
                      ],
                      if (ctx.products.isNotEmpty) verticalSpaceM,
                      _SettlementCashCard(
                        expectedCup: viewModel.totalExpectedCup,
                        priorOwedCup: viewModel.priorOwedCup,
                        receivedCup: viewModel.receivedAmountCup,
                        diffCup: viewModel.moneyDiffCup,
                        onOpenKeypad: () async {
                          final entered = await showNumericKeypadSheet(
                            context,
                            initialValue: viewModel.receivedAmountCup,
                            title: l10n.settleReceivedQuestion,
                            suffix: 'CUP',
                            helperBuilder: (val) {
                              final d = val - viewModel.totalExpectedCup;
                              final expectedText = MoneyFormat.groupInt(
                                viewModel.totalExpectedCup,
                                locale: locale,
                              );
                              if (d < 0) {
                                return '${l10n.settleExpectedLabel}: $expectedText · ${l10n.settleDiffLess(MoneyFormat.groupInt(-d, locale: locale))}';
                              }
                              if (d > 0) {
                                return '${l10n.settleExpectedLabel}: $expectedText · ${l10n.settleDiffMore(MoneyFormat.groupInt(d, locale: locale))}';
                              }
                              return '${l10n.settleExpectedLabel}: $expectedText · ${l10n.settleDiffExact}';
                            },
                          );
                          if (entered != null) {
                            viewModel.setReceivedAmountCup(entered);
                          }
                        },
                      ),
                      if (restockProduct != null && restockUnits != null) ...[
                        verticalSpaceM,
                        Container(
                          padding: const EdgeInsets.all(14),
                          decoration: BoxDecoration(
                            color: tokens.navBand,
                            borderRadius: AppRadius.cardBorder,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppIcon(
                                    Symbols.lightbulb_rounded,
                                    size: 24,
                                    color: colors.primary,
                                  ),
                                  horizontalSpaceS,
                                  Expanded(
                                    child: Text(
                                      l10n.settleSuggestionText(
                                        viewModel.soldFor(
                                          restockProduct.productId,
                                        ),
                                        restockProduct.unitsThere,
                                        restockProduct.productName
                                            .toLowerCase(),
                                        restockUnits,
                                      ),
                                      style: AppTextStyles.style(
                                        size: 15,
                                        weight: FontWeight.w400,
                                        height: 1.4,
                                        color: tokens.onNavBand,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              verticalSpaceM,
                              AppButton.primary(
                                label: l10n.settleRestockCta(restockUnits),
                                icon: Symbols.storefront_rounded,
                                expanded: true,
                                onPressed: !viewModel.busy('settle_save')
                                    ? viewModel.saveAndRestock
                                    : null,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              StickyBottomBar(
                child: AppButton.primary(
                  label: l10n.settleCloseCta(viewModel.totalRemainingThere),
                  icon: Symbols.handshake_rounded,
                  expanded: true,
                  onPressed: !viewModel.busy('settle_save')
                      ? () => _handleClose(context, viewModel, ctx.point.name)
                      : null,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _handleClose(
    BuildContext context,
    SettlementViewModel viewModel,
    String placeName,
  ) async {
    final result = await viewModel.closeSettlement();
    if (result == null || !context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.settleSavedSnack(placeName))),
    );
    viewModel.close();
  }

  @override
  SettlementViewModel viewModelBuilder(BuildContext context) =>
      getIt<SettlementViewModel>();
}

class _SettlementProductCard extends StatelessWidget {
  const _SettlementProductCard({
    required this.group,
    required this.sold,
    required this.lost,
    required this.left,
    required this.onSoldChanged,
    required this.onLostChanged,
  });

  final OpenPlaceProductGroup group;
  final int sold;
  final int lost;
  final int left;
  final ValueChanged<int> onSoldChanged;
  final ValueChanged<int> onLostChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return AppCard(
      padding: const EdgeInsets.fromLTRB(14, 12, 10, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  group.productName,
                  style: AppTextStyles.style(
                    size: 17,
                    weight: FontWeight.w800,
                    color: colors.onSurface,
                  ),
                ),
              ),
              Text(
                l10n.settleRowMeta(
                  group.unitsThere,
                  MoneyFormat.groupInt(group.unitPriceCup, locale: locale),
                ),
                style: context.text.help.copyWith(
                  fontFeatures: const [FontFeature.tabularFigures()],
                ),
              ),
            ],
          ),
          verticalSpaceS,
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settleSoldLabel,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppStepper(
                value: sold,
                min: 0,
                max: (group.unitsThere - lost).clamp(0, group.unitsThere),
                compact: true,
                keypadTitle: l10n.settleSoldLabel,
                onChanged: onSoldChanged,
              ),
            ],
          ),
          verticalSpaceS,
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.settleLostLabel,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
              ),
              AppStepper(
                value: lost,
                min: 0,
                max: (group.unitsThere - sold).clamp(0, group.unitsThere),
                compact: true,
                keypadTitle: l10n.settleLostLabel,
                onChanged: onLostChanged,
              ),
            ],
          ),
          verticalSpaceS,
          Container(
            padding: const EdgeInsets.fromLTRB(14, 4, 6, 4),
            decoration: BoxDecoration(
              color: colors.secondaryContainer,
              borderRadius: AppRadius.pillBorder,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    l10n.settleLeftLabel,
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w700,
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
                BumpOnChange(
                  trigger: left,
                  child: Container(
                    constraints: const BoxConstraints(
                      minWidth: 44,
                      minHeight: 36,
                    ),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: AppRadius.pillBorder,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Center(
                      child: Text(
                        MoneyFormat.groupInt(left, locale: locale),
                        style: AppTextStyles.style(
                          size: 20,
                          weight: FontWeight.w800,
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SettlementCashCard extends StatelessWidget {
  const _SettlementCashCard({
    required this.expectedCup,
    required this.priorOwedCup,
    required this.receivedCup,
    required this.diffCup,
    required this.onOpenKeypad,
  });

  final int expectedCup;
  final int priorOwedCup;
  final int receivedCup;
  final int diffCup;
  final VoidCallback onOpenKeypad;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    final isLess = diffCup < 0;
    final isMore = diffCup > 0;
    final badgeBg = isLess
        ? colors.errorContainer
        : (isMore ? tokens.successContainer : colors.surface);
    final badgeFg = isLess
        ? colors.onErrorContainer
        : (isMore ? tokens.onSuccessContainer : colors.onSurface);
    final badgeIcon = isLess
        ? Symbols.arrow_downward_rounded
        : (isMore ? Symbols.arrow_upward_rounded : Symbols.check_rounded);
    final badgeText = isLess
        ? l10n.settleDiffLess(MoneyFormat.groupInt(-diffCup, locale: locale))
        : (isMore
              ? l10n.settleDiffMore(
                  MoneyFormat.groupInt(diffCup, locale: locale),
                )
              : l10n.settleDiffExact);

    return AppCard(
      variant: AppCardVariant.hero,
      elevated: true,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                l10n.settleExpectedLabel,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w700,
                  color: colors.onPrimary,
                ),
              ),
              Text(
                MoneyFormat.cup(expectedCup, locale: locale),
                style: AppTextStyles.style(
                  size: 17,
                  weight: FontWeight.w800,
                  color: colors.onPrimary,
                  tabular: true,
                ),
              ),
            ],
          ),
          if (priorOwedCup > 0) ...[
            verticalSpace(2),
            Text(
              l10n.settleIncludesPriorOwed(
                MoneyFormat.groupInt(priorOwedCup, locale: locale),
              ),
              style: AppTextStyles.style(
                size: 12,
                weight: FontWeight.w400,
                color: colors.onPrimary,
              ),
            ),
          ],
          verticalSpaceM,
          Text(
            l10n.settleReceivedQuestion,
            style: AppTextStyles.style(
              size: 15,
              weight: FontWeight.w700,
              color: colors.onPrimary,
            ),
          ),
          verticalSpaceS,
          Pressable(
            onTap: onOpenKeypad,
            effect: PressableEffect.sink,
            borderRadius: AppRadius.cardBorder,
            backgroundColor: colors.surface,
            borderColor: colors.outline,
            hasShadow: true,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.baseline,
                textBaseline: TextBaseline.alphabetic,
                children: [
                  Text(
                    MoneyFormat.groupInt(receivedCup, locale: locale),
                    style: AppTextStyles.style(
                      size: 32,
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
                  AppIcon(
                    Symbols.edit_rounded,
                    size: 20,
                    color: colors.onSurface,
                  ),
                ],
              ),
            ),
          ),
          verticalSpaceM,
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: badgeBg,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcon(badgeIcon, size: 20, color: badgeFg),
                  horizontalSpace(6),
                  Text(
                    badgeText,
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w800,
                      color: badgeFg,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
