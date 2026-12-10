import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/bake_select/bake_select_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S21: Paso 1 de 3 del flujo Hornear — elegir producto y versión de receta.
class BakeSelectView extends StackedView<BakeSelectViewModel> {
  const BakeSelectView({super.key});

  @override
  void onViewModelReady(BakeSelectViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    BakeSelectViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final product = viewModel.selectedProduct;
    final version = viewModel.selectedVersion;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            BakeStepHeader(
              stepLabel: l10n.bakeStepIndicator(1, 3),
              currentStep: 1,
              isClose: true,
              onLeadingPressed: viewModel.closeFlow,
            ),
            Expanded(
              child: viewModel.isBusy && viewModel.products.isEmpty
                  ? const AppDelayedLoader(
                      isLoading: true,
                      hasData: false,
                      skeleton: AppScreenSkeleton(
                        showHeroCard: false,
                        rowCount: 3,
                      ),
                      child: SizedBox.shrink(),
                    )
                  : viewModel.products.isEmpty
                  ? SingleChildScrollView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.l16,
                        AppSpacing.xl20,
                        AppSpacing.l16,
                        AppSpacing.xl20,
                      ),
                      child: AppEmptyState(
                        icon: Symbols.menu_book_rounded,
                        badgeColor: colors.secondaryContainer,
                        badgeForegroundColor: colors.onSecondaryContainer,
                        title: l10n.emptyRecipesTitle,
                        description: l10n.emptyRecipesBody,
                        actionLabel: l10n.emptyRecipesCta,
                        actionIcon: Symbols.add_rounded,
                        onAction: viewModel.openCreateRecipe,
                      ),
                    )
                  : ListView(
                      padding: const EdgeInsets.fromLTRB(
                        AppSpacing.l16,
                        AppSpacing.xs4,
                        AppSpacing.l16,
                        AppSpacing.xl20,
                      ),
                      children: [
                        Text(l10n.bakeSelectTitle, style: context.text.title),
                        verticalSpaceM,
                        GridView.builder(
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          itemCount: viewModel.products.length,
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 3,
                                crossAxisSpacing: 10,
                                mainAxisSpacing: 10,
                                mainAxisExtent: 168,
                              ),
                          itemBuilder: (context, index) {
                            final item = viewModel.products[index];
                            final tile = ProductPhotoTile(
                              name: item.product.name,
                              subtitle: l10n.unitsLeftAtHome(
                                item.availableAtHome,
                              ),
                              selected: index == viewModel.selectedProductIndex,
                              image: ProductPhoto.imageFor(
                                item.product.photoKey,
                              ),
                              onTap: () => viewModel.selectProduct(index),
                            );
                            if (index != 0) return tile;
                            return GuideShowcase(
                              showcaseKey: GuideKeys.bakeSelectProducts,
                              title: l10n.guideBakeSelectProductsTitle,
                              description: l10n.guideBakeSelectProductsBody,
                              targetBorderRadius: AppRadius.cardBorder,
                              child: tile,
                            );
                          },
                        ),
                        if (product != null) ...[
                          verticalSpaceL,
                          Text(
                            l10n.bakeSelectVersionsTitle(product.product.name),
                            style: context.text.heading,
                          ),
                          verticalSpaceM,
                          if (viewModel.loadingVersions)
                            const AppDelayedLoader(
                              isLoading: true,
                              hasData: false,
                              skeleton: AppScreenSkeleton(
                                showHeroCard: false,
                                rowCount: 2,
                                padding: EdgeInsets.zero,
                              ),
                              child: SizedBox.shrink(),
                            )
                          else
                            for (
                              var i = 0;
                              i < viewModel.versions.length;
                              i++
                            ) ...[
                              CascadeIn(
                                index: i,
                                child: i == 0
                                    ? GuideShowcase(
                                        showcaseKey:
                                            GuideKeys.bakeSelectVersion,
                                        title: l10n.guideBakeSelectVersionTitle,
                                        description:
                                            l10n.guideBakeSelectVersionBody,
                                        targetBorderRadius:
                                            AppRadius.cardBorder,
                                        child: _VersionCard(
                                          version: viewModel.versions[i],
                                          selected:
                                              i ==
                                              viewModel.selectedVersionIndex,
                                          onTap: () =>
                                              viewModel.selectVersion(i),
                                        ),
                                      )
                                    : _VersionCard(
                                        version: viewModel.versions[i],
                                        selected:
                                            i == viewModel.selectedVersionIndex,
                                        onTap: () => viewModel.selectVersion(i),
                                      ),
                              ),
                              verticalSpaceS,
                            ],
                        ],
                      ],
                    ),
            ),
            if (version != null)
              StickyBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    GuideShowcase(
                      showcaseKey: GuideKeys.bakeSelectContinue,
                      title: l10n.guideBakeSelectContinueTitle,
                      description: l10n.guideBakeSelectContinueBody,
                      targetBorderRadius: AppRadius.pillBorder,
                      child: AppButton.primary(
                        label: l10n.bakeContinueWithVersion(version.code),
                        icon: Symbols.arrow_forward_rounded,
                        expanded: true,
                        onPressed: viewModel.continueToIngredients,
                      ),
                    ),
                    verticalSpaceS,
                    AppButton.secondary(
                      label: l10n.bakeSelectRecordBatchCta,
                      icon: Symbols.edit_note_rounded,
                      expanded: true,
                      onPressed: viewModel.openRecordBatch,
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  BakeSelectViewModel viewModelBuilder(BuildContext context) =>
      getIt<BakeSelectViewModel>();
}

class _VersionCard extends StatelessWidget {
  const _VersionCard({
    required this.version,
    required this.selected,
    required this.onTap,
  });

  final RecipeVersionSummary version;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final l10n = context.l10n;
    final locale = context.localeCode;

    final ratingRound = version.averageRating.round().clamp(1, 5);
    final faceIcon = switch (ratingRound) {
      1 => Symbols.sentiment_very_dissatisfied_rounded,
      2 => Symbols.sentiment_dissatisfied_rounded,
      3 => Symbols.sentiment_neutral_rounded,
      4 => Symbols.sentiment_satisfied_rounded,
      _ => Symbols.sentiment_very_satisfied_rounded,
    };

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.sink,
      borderRadius: AppRadius.cardBorder,
      backgroundColor: selected ? colors.primary : colors.surface,
      borderColor: colors.outline,
      hasShadow: selected,
      semanticLabel: '${version.code} ${version.title}',
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 6,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        version.code,
                        style: AppTextStyles.style(
                          size: 17,
                          weight: FontWeight.w800,
                          color: selected ? colors.onPrimary : colors.onSurface,
                        ),
                      ),
                      Text(
                        version.title,
                        style: AppTextStyles.style(
                          size: 15,
                          weight: FontWeight.w600,
                          color: selected ? colors.onPrimary : colors.onSurface,
                        ),
                      ),
                      if (version.isBest)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: tokens.chipSelectedBg,
                            borderRadius: AppRadius.pillBorder,
                          ),
                          child: Text(
                            l10n.bakeVersionBestBadge.toUpperCase(),
                            style: AppTextStyles.style(
                              size: 11,
                              weight: FontWeight.w800,
                              letterSpacing: 0.8,
                              color: tokens.chipSelectedFg,
                            ),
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
                    child: BounceIn(
                      visible: selected,
                      duration: animations.chipReveal,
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
            verticalSpaceS,
            Wrap(
              spacing: 14,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AppIcon(
                      faceIcon,
                      size: 20,
                      color: selected ? colors.onPrimary : colors.onSurface,
                    ),
                    horizontalSpaceXs,
                    Text(
                      '${version.averageRating.toStringAsFixed(1)}/5',
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w400,
                        color: selected ? colors.onPrimary : colors.onSurface,
                      ),
                    ),
                  ],
                ),
                Text(
                  MoneyFormat.cupPerUnit(
                    version.lastUnitCostCup,
                    perUnitSuffix: l10n.perUnitSuffix,
                    locale: locale,
                  ),
                  style: AppTextStyles.style(
                    size: 14,
                    weight: FontWeight.w800,
                    color: selected ? colors.onPrimary : colors.onSurface,
                  ),
                ),
                Text(
                  l10n.bakeVersionBatchCount(version.batchCount),
                  style: AppTextStyles.style(
                    size: 14,
                    weight: FontWeight.w400,
                    color: selected ? colors.onPrimary : colors.onSurface,
                  ),
                ),
              ],
            ),
            if (version.lastMissedNote != null &&
                version.lastMissedNote!.isNotEmpty) ...[
              verticalSpaceS,
              Container(
                padding: const EdgeInsets.fromLTRB(8, 5, 12, 5),
                decoration: BoxDecoration(
                  color: colors.tertiary,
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
                      Symbols.history_rounded,
                      size: 18,
                      color: colors.onTertiary,
                    ),
                    horizontalSpace(6),
                    Flexible(
                      child: Text(
                        l10n.bakeVersionLastMissed(version.lastMissedNote!),
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w700,
                          color: colors.onTertiary,
                        ),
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
}
