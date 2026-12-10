import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/shopping_list/shopping_list_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S54: Lista "Para comprar" con insumos por debajo del mínimo, casillas
/// de selección estilo Papel de panadería, estimado en CUP y anotado en serie en S53.
class ShoppingListView extends StackedView<ShoppingListViewModel> {
  const ShoppingListView({super.key});

  @override
  void onViewModelReady(ShoppingListViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    ShoppingListViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.shoppingListTitle,
              subtitle: l10n.shoppingListSubtitle,
              onBack: viewModel.goBack,
              trailing: viewModel.items.isNotEmpty
                  ? AppIconButton(
                      icon: Symbols.share_rounded,
                      semanticLabel: l10n.shoppingListShareTooltip,
                      onPressed: () => _copyList(context, viewModel),
                    )
                  : null,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading:
                    viewModel.busy('shopping_list_load') &&
                    !viewModel.hasLoaded,
                hasData: viewModel.hasLoaded && !viewModel.hasError,
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: false,
                  rowCount: 4,
                ),
                child: viewModel.items.isEmpty
                    ? AppEmptyState(
                        icon: Symbols.check_circle_rounded,
                        badgeColor: tokens.successContainer,
                        badgeForegroundColor: tokens.onSuccessContainer,
                        title: l10n.shoppingListEmptyTitle,
                        description: l10n.shoppingListEmptyBody,
                      )
                    : AppCroissantRefresh(
                        onRefresh: viewModel.load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l16,
                            AppSpacing.s8,
                            AppSpacing.l16,
                            AppSpacing.xxl24,
                          ),
                          children: [
                            for (
                              var i = 0;
                              i < viewModel.items.length;
                              i++
                            ) ...[
                              if (i > 0) verticalSpace(10),
                              _ShoppingRowCard(
                                item: viewModel.items[i],
                                selected: viewModel.isSelected(
                                  viewModel.items[i].supplyId,
                                ),
                                locale: locale,
                                onTap: () => viewModel.toggleItem(
                                  viewModel.items[i].supplyId,
                                ),
                              ),
                            ],
                            verticalSpace(10),
                            AppCard(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 14,
                                vertical: 10,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  AppIcon(
                                    Symbols.lightbulb_rounded,
                                    size: 22,
                                    color: colors.onSurface,
                                  ),
                                  horizontalSpace(10),
                                  Expanded(
                                    child: Text(
                                      l10n.shoppingListTipBody,
                                      style: AppTextStyles.style(
                                        size: 13,
                                        weight: FontWeight.w400,
                                        height: 1.4,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            if (viewModel.items.isNotEmpty)
              StickyBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Flexible(
                          child: Text(
                            viewModel.selectedCount > 0
                                ? l10n.shoppingListCheckedOfTotal(
                                    viewModel.selectedCount,
                                    viewModel.items.length,
                                  )
                                : l10n.shoppingListItemsCount(
                                    viewModel.items.length,
                                  ),
                            style: AppTextStyles.style(
                              size: 15,
                              weight: FontWeight.w700,
                              color: colors.onSurface,
                              tabular: true,
                            ),
                          ),
                        ),
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(
                                text:
                                    '≈ ${MoneyFormat.groupInt(viewModel.selectedEstimatedCostCup, locale: locale)}',
                                style: AppTextStyles.style(
                                  size: 24,
                                  weight: FontWeight.w800,
                                  color: colors.onSurface,
                                  tabular: true,
                                ),
                              ),
                              TextSpan(
                                text: ' CUP',
                                style: AppTextStyles.style(
                                  size: 13,
                                  weight: FontWeight.w800,
                                  color: colors.onSurface,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    verticalSpace(10),
                    AppButton.primary(
                      label: l10n.shoppingListSelectedCount(
                        viewModel.selectedCount,
                      ),
                      icon: Symbols.shopping_basket_rounded,
                      expanded: true,
                      onPressed: viewModel.selectedCount > 0
                          ? viewModel.startBuyingSelected
                          : null,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _copyList(
    BuildContext context,
    ShoppingListViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final text = viewModel.buildShareText(
      header: l10n.shoppingListShareHeader,
      locale: context.localeCode,
    );
    await Clipboard.setData(ClipboardData(text: text));
    if (!context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.shoppingListCopiedSnack)));
  }

  @override
  ShoppingListViewModel viewModelBuilder(BuildContext context) =>
      getIt<ShoppingListViewModel>();
}

class _ShoppingRowCard extends StatelessWidget {
  const _ShoppingRowCard({
    required this.item,
    required this.selected,
    required this.locale,
    required this.onTap,
  });

  final ShoppingListItem item;
  final bool selected;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final currentStr = QuantityFormat.decimal(
      item.currentStock,
      locale: locale,
    );
    final minStr = QuantityFormat.decimal(item.minStock, locale: locale);
    final buyStr = QuantityFormat.decimal(item.suggestedBuyQty, locale: locale);
    final unitPriceStr = MoneyFormat.groupInt(
      item.unitPriceCup,
      locale: locale,
    );
    final unitPriceLabel = item.buyUnit == 'u'
        ? l10n.shoppingListUnitPriceEach(unitPriceStr)
        : l10n.shoppingListUnitPriceAt(unitPriceStr, item.buyUnit);

    return Semantics(
      button: true,
      checked: selected,
      child: Pressable(
        onTap: onTap,
        effect: PressableEffect.sink,
        hasShadow: !selected,
        shadowOffset: selected ? Offset.zero : AppShadows.hardOffset,
        borderRadius: AppRadius.cardBorder,
        backgroundColor: selected ? colors.surfaceContainerLow : colors.surface,
        borderColor: colors.outline,
        semanticButton: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            children: [
              AppCheckbox(checked: selected),
              horizontalSpaceM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: item.supplyName,
                            style: AppTextStyles.style(
                              size: 16,
                              weight: FontWeight.w700,
                              color: colors.onSurface,
                            ),
                          ),
                          TextSpan(
                            text: ' · $buyStr ${item.buyUnit}',
                            style: AppTextStyles.style(
                              size: 16,
                              weight: FontWeight.w800,
                              color: colors.onSurface,
                              tabular: true,
                            ),
                          ),
                        ],
                      ),
                    ),
                    verticalSpace(2),
                    Text(
                      l10n.shoppingListNeedLine(
                        currentStr,
                        item.buyUnit,
                        minStr,
                      ),
                      style: AppTextStyles.style(
                        size: 12,
                        weight: FontWeight.w400,
                        color: colors.onSurfaceVariant,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
              horizontalSpaceM,
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    '≈ ${MoneyFormat.groupInt(item.estimatedCostCup, locale: locale)}',
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w800,
                      color: colors.onSurface,
                      tabular: true,
                    ),
                  ),
                  Text(
                    unitPriceLabel,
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
        ),
      ),
    );
  }
}
