import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/recipes/recipes_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S40: Lista viva de productos con su mejor versión, costo hoy y ganancia c/u.
class RecipesView extends StackedView<RecipesViewModel> {
  const RecipesView({super.key});

  @override
  void onViewModelReady(RecipesViewModel viewModel) => viewModel.init();

  @override
  RecipesViewModel viewModelBuilder(BuildContext context) =>
      getIt<RecipesViewModel>();

  @override
  Widget builder(
    BuildContext context,
    RecipesViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final navClearance = HangingTagNavBar.scrollBottomClearance(
      context,
      hasFab: true,
    );
    final fabBottom = HangingTagNavBar.fabBottomOffset(context);

    return SafeArea(
      bottom: false,
      child: Stack(
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              AppScreenHeader(
                title: l10n.tabRecipes,
                trailing: GuideShowcase(
                  showcaseKey: GuideKeys.recipesPriceBtn,
                  title: l10n.guideRecipesHeaderTitle,
                  description: l10n.guideRecipesHeaderBody,
                  targetBorderRadius: AppRadius.pillBorder,
                  child: AppButton.secondary(
                    label: l10n.recipesPriceButton,
                    icon: Symbols.calculate_rounded,
                    compact: true,
                    onPressed: viewModel.openPriceCalculator,
                  ),
                ),
              ),
              Expanded(
                child: AppDelayedLoader(
                  isLoading: viewModel.isBusy,
                  hasData: viewModel.hasLoaded,
                  skeleton: const AppScreenSkeleton(
                    showHeroCard: false,
                    rowCount: 3,
                  ),
                  errorTitle: viewModel.hasError
                      ? l10n.loadingLoadErrorTitle
                      : null,
                  errorBody: viewModel.hasError
                      ? l10n.loadingLoadErrorBody
                      : null,
                  onRetry: viewModel.load,
                  child: AppCroissantRefresh(
                    onRefresh: viewModel.load,
                    child: viewModel.items.isEmpty
                        ? SingleChildScrollView(
                            padding: EdgeInsets.only(bottom: navClearance),
                            child: AppEmptyState(
                              icon: Symbols.menu_book_rounded,
                              badgeColor: colors.secondaryContainer,
                              badgeForegroundColor: colors.onSecondaryContainer,
                              title: l10n.emptyRecipesTitle,
                              description: l10n.emptyRecipesBody,
                              actionLabel: l10n.emptyRecipesCta,
                              actionIcon: Symbols.add_rounded,
                              onAction: viewModel.openNewProduct,
                            ),
                          )
                        : ListView.separated(
                            padding: EdgeInsets.fromLTRB(
                              AppSpacing.l16,
                              AppSpacing.xs4,
                              AppSpacing.l16,
                              navClearance,
                            ),
                            itemCount: viewModel.items.length,
                            separatorBuilder: (_, _) => verticalSpaceM,
                            itemBuilder: (context, index) {
                              final item = viewModel.items[index];
                              final card = _RecipeBookCard(
                                item: item,
                                onTap: () => viewModel.openProductDetail(item),
                              );
                              if (index != 0) return card;
                              return GuideShowcase(
                                showcaseKey: GuideKeys.recipesFirstCard,
                                title: l10n.guideRecipesListTitle,
                                description: l10n.guideRecipesListBody,
                                targetBorderRadius: AppRadius.cardBorder,
                                child: card,
                              );
                            },
                          ),
                  ),
                ),
              ),
            ],
          ),
          if (viewModel.hasLoaded && viewModel.items.isNotEmpty)
            Positioned(
              right: AppSpacing.l16,
              bottom: fabBottom,
              child: GuideShowcase(
                showcaseKey: GuideKeys.recipesFab,
                title: l10n.guideRecipesFabTitle,
                description: l10n.guideRecipesFabBody,
                targetBorderRadius: AppRadius.pillBorder,
                child: AppButton.primary(
                  label: l10n.recipesAddProductCta,
                  icon: Symbols.add_rounded,
                  onPressed: viewModel.openNewProduct,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _RecipeBookCard extends StatelessWidget {
  const _RecipeBookCard({required this.item, required this.onTap});

  final RecipeBookItem item;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final low = item.isLowMargin;

    final badgeBg = low ? colors.errorContainer : tokens.successContainer;
    final badgeFg = low ? colors.onErrorContainer : tokens.onSuccessContainer;
    final marginText =
        l10n.recipesMarginGainUnit(
          MoneyFormat.signedNumber(item.unitMarginCup, locale: locale),
        ) +
        (low && item.unitMarginCup >= 0 ? l10n.recipesMarginLowSuffix : '');

    return AppCard(
      padding: EdgeInsets.zero,
      onTap: onTap,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              width: 104,
              decoration: BoxDecoration(
                border: Border(
                  right: BorderSide(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
              ),
              child: AppPhotoFrame(
                width: 104,
                height: null,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(18),
                  bottomLeft: Radius.circular(18),
                ),
                image: ProductPhoto.imageFor(item.product.photoKey),
                fallbackLabel: ProductPhoto.isFilePath(item.product.photoKey)
                    ? item.product.name
                    : (item.product.photoKey ?? item.product.name),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.product.name,
                      style: AppTextStyles.style(
                        size: 18,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    verticalSpace(6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        if (item.bestVersionId != null)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: tokens.navBand,
                              borderRadius: AppRadius.pillBorder,
                            ),
                            child: Text(
                              item.bestVersionCode.toUpperCase(),
                              style: AppTextStyles.style(
                                size: 11,
                                weight: FontWeight.w800,
                                color: colors.primary,
                              ),
                            ),
                          ),
                        if (item.bestVersionId != null)
                          AppIcon(
                            FaceRating.iconFor(item.bestRating),
                            size: 18,
                            color: colors.onSurface,
                          ),
                        Text(
                          l10n.recipesVersionsBatchesMeta(
                            item.versionCount,
                            item.totalBatches,
                          ),
                          style: context.text.help,
                        ),
                      ],
                    ),
                    verticalSpace(6),
                    Text(
                      l10n.recipesCostSellSummary(
                        MoneyFormat.groupInt(
                          item.todayUnitCostCup,
                          locale: locale,
                        ),
                        MoneyFormat.groupInt(
                          item.product.defaultPriceCup,
                          locale: locale,
                        ),
                      ),
                      style: AppTextStyles.style(
                        size: 13,
                        weight: FontWeight.w600,
                        color: colors.onSurface,
                        tabular: true,
                      ),
                    ),
                    verticalSpace(8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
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
                          AppIcon(
                            low
                                ? Symbols.warning_rounded
                                : Symbols.arrow_upward_rounded,
                            size: 15,
                            color: badgeFg,
                          ),
                          horizontalSpace(4),
                          Flexible(
                            child: Text(
                              marginText,
                              style: AppTextStyles.style(
                                size: 13,
                                weight: FontWeight.w800,
                                color: badgeFg,
                                tabular: true,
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
          ],
        ),
      ),
    );
  }
}
