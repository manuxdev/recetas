import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/deliver/deliver_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S63: Registrar entrega a un lugar con precios del punto, sugerencia histórica
/// y actualización animada de "En la calle".
class DeliverView extends StackedView<DeliverViewModel> {
  const DeliverView({
    super.key,
    this.initialSellingPointId,
    this.prefillProductId,
    this.prefillUnits,
  });

  final String? initialSellingPointId;
  final String? prefillProductId;
  final int? prefillUnits;

  @override
  void onViewModelReady(DeliverViewModel viewModel) {
    viewModel.init(
      initialSellingPointId: initialSellingPointId,
      prefillProductId: prefillProductId,
      prefillUnits: prefillUnits,
    );
  }

  @override
  Widget builder(
    BuildContext context,
    DeliverViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final selectedPlace = viewModel.selectedPlace;
    final sugUnits = viewModel.availableSuggestionUnits;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.deliverTitle,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.isBusy && viewModel.places.isEmpty)
              const Expanded(
                child: AppDelayedLoader(
                  isLoading: true,
                  hasData: false,
                  skeleton: AppScreenSkeleton(showHeroCard: false, rowCount: 4),
                  child: SizedBox.shrink(),
                ),
              )
            else if (viewModel.places.isEmpty)
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    AppSpacing.xl20,
                    AppSpacing.l16,
                    AppSpacing.xl20,
                  ),
                  child: AppEmptyState(
                    icon: Symbols.storefront_rounded,
                    badgeColor: colors.secondaryContainer,
                    badgeForegroundColor: colors.onSecondaryContainer,
                    title: l10n.placesEmptyTitle,
                    description: l10n.placesEmptyBody,
                    actionLabel: l10n.placesNewButton,
                    actionIcon: Symbols.add_rounded,
                    onAction: viewModel.openNewPlace,
                  ),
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
                      Text(l10n.deliverWhereLabel, style: context.text.heading),
                      verticalSpaceS,
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          for (var i = 0; i < viewModel.places.length; i++) ...[
                            if (i > 0) verticalSpaceS,
                            Builder(
                              builder: (context) {
                                final card = _PlaceOptionCard(
                                  summary: viewModel.places[i],
                                  selected:
                                      viewModel.places[i].point.id ==
                                      selectedPlace?.point.id,
                                  onTap: () => viewModel.selectPlace(
                                    viewModel.places[i].point.id,
                                  ),
                                );
                                if (i != 0) return card;
                                return GuideShowcase(
                                  showcaseKey: GuideKeys.deliverPlace,
                                  title: l10n.guideDeliverPlaceTitle,
                                  description: l10n.guideDeliverPlaceBody,
                                  targetBorderRadius: AppRadius.cardBorder,
                                  child: card,
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                      AnimatedSize(
                        duration: animations.chipReveal,
                        curve: animations.quickCurve,
                        alignment: Alignment.topCenter,
                        child:
                            (selectedPlace != null &&
                                sugUnits != null &&
                                selectedPlace.suggestedProductName != null &&
                                selectedPlace.lastSoldUnits != null &&
                                selectedPlace.lastDeliveredUnits != null)
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _SuggestionPill(
                                  text: l10n.deliverSuggestionCopy(
                                    selectedPlace.lastSoldUnits!,
                                    selectedPlace.lastDeliveredUnits!,
                                    sugUnits,
                                  ),
                                  actionLabel: l10n.deliverSuggestionAction(
                                    sugUnits,
                                    selectedPlace.suggestedProductName!
                                        .toLowerCase(),
                                  ),
                                  onApply: viewModel.applySuggestion,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      verticalSpaceM,
                      Text(l10n.deliverWhatLabel, style: context.text.heading),
                      verticalSpaceS,
                      if (viewModel.products.isEmpty)
                        AppEmptyState(
                          icon: Symbols.inventory_2_rounded,
                          badgeColor: colors.tertiary,
                          title: l10n.deliverNoStockTitle,
                          description: l10n.deliverNoStockBody,
                          actionLabel: l10n.deliverNoStockCta,
                          actionIcon: Symbols.local_fire_department_rounded,
                          onAction: viewModel.openBakeFlow,
                        )
                      else ...[
                        AppCard(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Column(
                            children: [
                              for (
                                var i = 0;
                                i < viewModel.products.length;
                                i++
                              ) ...[
                                if (i > 0) const AppDivider(height: 1),
                                Builder(
                                  builder: (context) {
                                    final row = _ProductDeliveryRow(
                                      product: viewModel.products[i],
                                      quantity: viewModel.quantityFor(
                                        viewModel.products[i].productId,
                                      ),
                                      unitPrice: viewModel.priceFor(
                                        viewModel.products[i].productId,
                                      ),
                                      onQuantityChanged: (q) =>
                                          viewModel.setQuantity(
                                            viewModel.products[i].productId,
                                            q,
                                            viewModel
                                                .products[i]
                                                .availableAtHome,
                                          ),
                                      onEditPrice: () => _openPriceEditor(
                                        context,
                                        viewModel,
                                        viewModel.products[i],
                                      ),
                                    );
                                    if (i != 0) return row;
                                    return GuideShowcase(
                                      showcaseKey: GuideKeys.deliverProducts,
                                      title: l10n.guideDeliverProductsTitle,
                                      description:
                                          l10n.guideDeliverProductsBody,
                                      targetBorderRadius: AppRadius.cardBorder,
                                      child: row,
                                    );
                                  },
                                ),
                              ],
                            ],
                          ),
                        ),
                        verticalSpaceS,
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 4),
                          child: Text(
                            l10n.deliverPriceNote,
                            style: context.text.help,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (viewModel.products.isNotEmpty)
                StickyBottomBar(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  l10n.deliverIfAllSold,
                                  style: context.text.help,
                                ),
                                Row(
                                  crossAxisAlignment:
                                      CrossAxisAlignment.baseline,
                                  textBaseline: TextBaseline.alphabetic,
                                  children: [
                                    Text(
                                      MoneyFormat.groupInt(
                                        viewModel.totalPotentialCup,
                                        locale: locale,
                                      ),
                                      style: AppTextStyles.style(
                                        size: 28,
                                        weight: FontWeight.w800,
                                        height: 1.05,
                                        color: colors.onSurface,
                                        tabular: true,
                                      ),
                                    ),
                                    horizontalSpaceXs,
                                    Text(
                                      'CUP',
                                      style: context.text.button.copyWith(
                                        fontSize: 14,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          Text(
                            selectedPlace?.point.paysOnDelivery ?? false
                                ? l10n.deliverPayOnDelivery
                                : l10n.deliverPayOnSettle,
                            style: context.text.help,
                          ),
                        ],
                      ),
                      verticalSpaceM,
                      GuideShowcase(
                        showcaseKey: GuideKeys.deliverConfirm,
                        title: l10n.guideDeliverConfirmTitle,
                        description: l10n.guideDeliverConfirmBody,
                        isLast: true,
                        targetBorderRadius: AppRadius.pillBorder,
                        child: AppButton.primary(
                          label: l10n.deliverConfirmCta(viewModel.totalUnits),
                          icon: Symbols.storefront_rounded,
                          expanded: true,
                          onPressed:
                              (viewModel.totalUnits > 0 &&
                                  !viewModel.busy('deliver_save'))
                              ? () => _handleConfirm(context, viewModel)
                              : null,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  Future<void> _openPriceEditor(
    BuildContext context,
    DeliverViewModel viewModel,
    PlaceProductOption item,
  ) async {
    final current = viewModel.priceFor(item.productId);
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: current,
      title: context.l10n.deliverPriceEditTitle(item.productName),
      suffix: 'CUP ${context.l10n.perUnitSuffix}',
    );
    if (entered != null) {
      viewModel.setUnitPrice(item.productId, entered);
    }
  }

  Future<void> _handleConfirm(
    BuildContext context,
    DeliverViewModel viewModel,
  ) async {
    final result = await viewModel.confirmDelivery();
    if (result == null || !context.mounted) return;
    await _showDeliveryDoneSheet(context, result);
    if (context.mounted) {
      viewModel.close();
    }
  }

  Future<void> _showDeliveryDoneSheet(
    BuildContext context,
    RecordedDeliveryResult result,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;

    return showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: tokens.scrim,
      sheetAnimationStyle: AnimationStyle(
        duration: animations.sheetIn,
        reverseDuration: animations.sheetOut,
      ),
      builder: (sheetCtx) {
        return Container(
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.sheetBorder,
            border: Border(
              top: BorderSide(color: colors.outline, width: tokens.borderWidth),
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
          padding: EdgeInsets.fromLTRB(
            18,
            12,
            18,
            MediaQuery.paddingOf(sheetCtx).bottom + 20,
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
              verticalSpaceL,
              Center(
                child: BounceIn(
                  visible: true,
                  child: Transform.rotate(
                    angle: -0.1,
                    child: Container(
                      width: 84,
                      height: 84,
                      decoration: BoxDecoration(
                        color: colors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                        boxShadow: [tokens.hardShadowLg],
                      ),
                      child: Center(
                        child: AppIcon(
                          Symbols.local_shipping_rounded,
                          size: 44,
                          color: colors.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              verticalSpaceM,
              Text(
                l10n.deliverDoneHeadline(
                  result.unitsDelivered,
                  result.sellingPointName,
                ),
                textAlign: TextAlign.center,
                style: AppTextStyles.style(
                  size: 22,
                  weight: FontWeight.w800,
                  height: 1.2,
                  color: colors.onSurface,
                ),
              ),
              verticalSpaceM,
              Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: tokens.background,
                    borderRadius: AppRadius.cardBorder,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        l10n.homeOnStreetLabel,
                        style: AppTextStyles.style(
                          size: 13,
                          weight: FontWeight.w700,
                          color: colors.onSurface,
                        ),
                      ),
                      horizontalSpaceM,
                      Text(
                        MoneyFormat.groupInt(
                          result.previousUnitsOnStreet,
                          locale: locale,
                        ),
                        style: AppTextStyles.style(
                          size: 22,
                          weight: FontWeight.w800,
                          color: colors.onSurfaceVariant,
                          tabular: true,
                        ),
                      ),
                      horizontalSpaceS,
                      AppIcon(
                        Symbols.arrow_forward_rounded,
                        size: 22,
                        color: colors.onSurface,
                      ),
                      horizontalSpaceS,
                      CountUpText(
                        value: result.newUnitsOnStreet,
                        formatter: (v) =>
                            MoneyFormat.groupInt(v, locale: locale),
                        style: AppTextStyles.style(
                          size: 32,
                          weight: FontWeight.w800,
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                      horizontalSpaceXs,
                      Text(
                        l10n.unitShort,
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w800,
                          color: colors.onSurface,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              verticalSpaceM,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  AppIcon(
                    Symbols.notifications_rounded,
                    size: 18,
                    color: colors.onSurfaceVariant,
                  ),
                  horizontalSpaceXs,
                  Flexible(
                    child: Text(
                      l10n.deliverReminderNote,
                      style: context.text.help,
                    ),
                  ),
                ],
              ),
              verticalSpaceL,
              AppButton.secondary(
                label: l10n.actionDone,
                expanded: true,
                onPressed: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  DeliverViewModel viewModelBuilder(BuildContext context) =>
      getIt<DeliverViewModel>();
}

class _PlaceOptionCard extends StatelessWidget {
  const _PlaceOptionCard({
    required this.summary,
    required this.selected,
    required this.onTap,
  });

  final SellingPointSummary summary;
  final bool selected;
  final VoidCallback onTap;

  IconData _iconForKey(String key) {
    return switch (key) {
      'local_cafe' => Symbols.local_cafe_rounded,
      'cottage' => Symbols.cottage_rounded,
      _ => Symbols.storefront_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final payText = summary.point.paysOnDelivery
        ? l10n.deliverPayOnDelivery
        : l10n.deliverPayOnSettle;
    final sub = summary.unitsThere > 0
        ? l10n.deliverPlaceSubUnits(payText, summary.unitsThere)
        : l10n.deliverPlaceSubEmpty(payText);

    return AppCard(
      backgroundColor: selected ? colors.primary : colors.surface,
      elevated: selected,
      padding: const EdgeInsets.fromLTRB(8, 8, 12, 8),
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                _iconForKey(summary.point.iconKey),
                size: 22,
                color: colors.onSurface,
              ),
            ),
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  summary.point.name,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w800,
                    color: selected ? colors.onPrimary : colors.onSurface,
                  ),
                ),
                Text(
                  sub,
                  style: AppTextStyles.style(
                    size: 12,
                    weight: FontWeight.w400,
                    color: selected
                        ? colors.onPrimary
                        : colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          horizontalSpaceS,
          Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AnimatedScale(
                scale: selected ? 1.0 : 0.0,
                duration: animations.quick,
                curve: animations.bounceCurve,
                child: Container(
                  width: 12,
                  height: 12,
                  decoration: BoxDecoration(
                    color: colors.onSurface,
                    shape: BoxShape.circle,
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

class _SuggestionPill extends StatelessWidget {
  const _SuggestionPill({
    required this.text,
    required this.actionLabel,
    required this.onApply,
  });

  final String text;
  final String actionLabel;
  final VoidCallback onApply;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
      decoration: BoxDecoration(
        color: tokens.navBand,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Row(
        children: [
          AppIcon(Symbols.lightbulb_rounded, size: 22, color: colors.primary),
          horizontalSpaceS,
          Expanded(
            child: Text(
              text,
              style: AppTextStyles.style(
                size: 13,
                weight: FontWeight.w400,
                height: 1.35,
                color: tokens.onNavBand,
              ),
            ),
          ),
          horizontalSpaceS,
          AppButton.primary(
            label: actionLabel,
            compact: true,
            onPressed: onApply,
          ),
        ],
      ),
    );
  }
}

class _ProductDeliveryRow extends StatelessWidget {
  const _ProductDeliveryRow({
    required this.product,
    required this.quantity,
    required this.unitPrice,
    required this.onQuantityChanged,
    required this.onEditPrice,
  });

  final PlaceProductOption product;
  final int quantity;
  final int unitPrice;
  final ValueChanged<int> onQuantityChanged;
  final VoidCallback onEditPrice;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final locale = context.localeCode;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: InkWell(
              borderRadius: AppRadius.keyBorder,
              onTap: AppHaptics.wrap(onEditPrice),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.productName,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w700,
                        color: context.colors.onSurface,
                      ),
                    ),
                    Text(
                      l10n.deliverRowSubtitle(
                        product.availableAtHome,
                        MoneyFormat.groupInt(unitPrice, locale: locale),
                      ),
                      style: context.text.help.copyWith(
                        fontFeatures: const [FontFeature.tabularFigures()],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          horizontalSpaceS,
          AppStepper(
            value: quantity,
            min: 0,
            max: product.availableAtHome,
            compact: true,
            keypadTitle: product.productName,
            keypadSuffix: l10n.unitShort,
            onChanged: onQuantityChanged,
          ),
        ],
      ),
    );
  }
}
