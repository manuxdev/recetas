import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/product_detail/product_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S41: Vista de producto con métricas unitarias, versiones y modo Comparar.
class ProductDetailView extends StackedView<ProductDetailViewModel> {
  const ProductDetailView({super.key, required this.productId});

  final String productId;

  @override
  ProductDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<ProductDetailViewModel>();

  @override
  void onViewModelReady(ProductDetailViewModel viewModel) =>
      viewModel.init(productId);

  @override
  Widget builder(
    BuildContext context,
    ProductDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final item = viewModel.bookItem;
    final best = viewModel.bestVersion;

    return Scaffold(
      body: SafeArea(
        top: false,
        child: AppDelayedLoader(
          isLoading: viewModel.isBusy,
          hasData: viewModel.hasLoaded,
          skeleton: const SafeArea(
            child: AppScreenSkeleton(showHeroCard: false, rowCount: 4),
          ),
          errorTitle: viewModel.hasError ? l10n.loadingLoadErrorTitle : null,
          errorBody: viewModel.hasError ? l10n.loadingLoadErrorBody : null,
          onRetry: viewModel.load,
          child: item == null
              ? const SizedBox.shrink()
              : Column(
                  children: [
                    Expanded(
                      child: AppCroissantRefresh(
                        onRefresh: viewModel.load,
                        child: ListView(
                          padding: EdgeInsets.zero,
                          children: [
                            Stack(
                              children: [
                                AppPhotoFrame(
                                  width: double.infinity,
                                  height: 196,
                                  borderRadius: BorderRadius.zero,
                                  image: ProductPhoto.imageFor(
                                    item.product.photoKey,
                                  ),
                                  fallbackLabel:
                                      ProductPhoto.isFilePath(
                                        item.product.photoKey,
                                      )
                                      ? item.product.name
                                      : (item.product.photoKey ??
                                            item.product.name),
                                ),
                                Positioned.fill(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      border: Border(
                                        bottom: BorderSide(
                                          color: colors.outline,
                                          width: tokens.borderWidth,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: AppSpacing.m12,
                                  top: MediaQuery.paddingOf(context).top + 8,
                                  child: AppIconButton(
                                    icon: Symbols.arrow_back_rounded,
                                    semanticLabel: l10n.actionBack,
                                    onPressed: viewModel.goBack,
                                  ),
                                ),
                                Positioned(
                                  right: AppSpacing.m12,
                                  top: MediaQuery.paddingOf(context).top + 8,
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      AppIconButton(
                                        icon: Symbols.add_rounded,
                                        semanticLabel:
                                            l10n.prodDetailNewVersionAction,
                                        onPressed: viewModel.openNewVersion,
                                      ),
                                      horizontalSpaceS,
                                      AppIconButton(
                                        icon: Symbols.edit_rounded,
                                        semanticLabel: l10n.prodDetailEditLabel,
                                        onPressed: viewModel.openEditProduct,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.l16,
                                AppSpacing.l16,
                                AppSpacing.l16,
                                AppSpacing.xl20,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    item.product.name,
                                    style: AppTextStyles.style(
                                      size: 30,
                                      weight: FontWeight.w800,
                                      height: 1.05,
                                      letterSpacing: -0.8,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                  verticalSpace(4),
                                  Text(
                                    l10n.prodDetailMetaSummary(
                                      item.product.unitName,
                                      item.product.shelfLifeDays,
                                      item.totalBatches,
                                    ),
                                    style: context.text.help,
                                  ),
                                  verticalSpaceM,
                                  Row(
                                    children: [
                                      Expanded(
                                        child: _MetricTile(
                                          label: l10n.prodDetailSellAt,
                                          value: MoneyFormat.groupInt(
                                            item.product.defaultPriceCup,
                                            locale: locale,
                                          ),
                                        ),
                                      ),
                                      horizontalSpaceS,
                                      Expanded(
                                        child: _MetricTile(
                                          label: l10n.prodDetailCostVersion(
                                            best?.code ?? 'v1',
                                          ),
                                          value: MoneyFormat.groupInt(
                                            item.todayUnitCostCup,
                                            locale: locale,
                                          ),
                                        ),
                                      ),
                                      horizontalSpaceS,
                                      Expanded(
                                        child: _MetricTile(
                                          label: l10n.prodDetailEarnUnit,
                                          value: MoneyFormat.signedNumber(
                                            item.unitMarginCup,
                                            locale: locale,
                                          ),
                                          backgroundColor:
                                              item.unitMarginCup < 0
                                              ? colors.errorContainer
                                              : tokens.successContainer,
                                          foregroundColor:
                                              item.unitMarginCup < 0
                                              ? colors.onErrorContainer
                                              : tokens.onSuccessContainer,
                                        ),
                                      ),
                                    ],
                                  ),
                                  verticalSpaceL,
                                  Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        viewModel.isComparing
                                            ? l10n.prodDetailPickHeading
                                            : l10n.prodDetailVersionsHeading,
                                        style: context.text.heading,
                                      ),
                                      if (viewModel.canCompare)
                                        AppButton.secondary(
                                          label: viewModel.isComparing
                                              ? l10n.actionCancel
                                              : l10n.prodDetailCompareAction,
                                          icon: viewModel.isComparing
                                              ? Symbols.close_rounded
                                              : Symbols.compare_arrows_rounded,
                                          compact: true,
                                          onPressed:
                                              viewModel.toggleCompareMode,
                                        ),
                                    ],
                                  ),
                                  if (viewModel.isComparing) ...[
                                    verticalSpace(6),
                                    Text(
                                      l10n.prodDetailCompareHint,
                                      style: context.text.help,
                                    ),
                                  ],
                                  verticalSpaceM,
                                  Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.stretch,
                                    children: [
                                      for (
                                        var i = 0;
                                        i < viewModel.versions.length;
                                        i++
                                      ) ...[
                                        Builder(
                                          builder: (context) {
                                            final ver = viewModel.versions[i];
                                            final card = _VersionRowCard(
                                              version: ver,
                                              comparing: viewModel.isComparing,
                                              selected: viewModel.selectedIds
                                                  .contains(ver.id),
                                              onTap: () =>
                                                  viewModel.onVersionTap(ver),
                                            );
                                            if (i != 0) return card;
                                            return GuideShowcase(
                                              showcaseKey:
                                                  GuideKeys.productVersions,
                                              title: l10n
                                                  .guideProductVersionsTitle,
                                              description:
                                                  l10n.guideProductVersionsBody,
                                              targetBorderRadius:
                                                  AppRadius.cardBorder,
                                              child: card,
                                            );
                                          },
                                        ),
                                        verticalSpaceS,
                                      ],
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    StickyBottomBar(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          GuideShowcase(
                            showcaseKey: GuideKeys.productBakeCta,
                            title: l10n.guideProductBakeCtaTitle,
                            description: l10n.guideProductBakeCtaBody,
                            isLast: true,
                            targetBorderRadius: AppRadius.pillBorder,
                            child: AppButton.primary(
                              expanded: true,
                              icon: viewModel.isComparing
                                  ? Symbols.compare_arrows_rounded
                                  : best == null
                                  ? Symbols.add_rounded
                                  : Symbols.local_fire_department_rounded,
                              label: viewModel.isComparing
                                  ? (viewModel.canConfirmCompare
                                        ? l10n.prodDetailCompareCta(
                                            viewModel.selectedIds.length,
                                          )
                                        : l10n.prodDetailCompareMinCta)
                                  : best == null
                                  ? l10n.prodDetailCreateFirstRecipeCta
                                  : l10n.prodDetailBakeCta(best.code),
                              onPressed:
                                  (viewModel.isComparing &&
                                      !viewModel.canConfirmCompare)
                                  ? null
                                  : viewModel.onBottomAction,
                            ),
                          ),
                          if (!viewModel.isComparing && best != null) ...[
                            verticalSpaceS,
                            AppButton.secondary(
                              expanded: true,
                              icon: Symbols.edit_note_rounded,
                              label: l10n.recordBatchCta,
                              onPressed: viewModel.recordAlreadyBaked,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({
    required this.label,
    required this.value,
    this.backgroundColor,
    this.foregroundColor,
  });

  final String label;
  final String value;
  final Color? backgroundColor;
  final Color? foregroundColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      backgroundColor: backgroundColor ?? colors.surface,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTextStyles.style(
              size: 11,
              weight: FontWeight.w600,
              color: foregroundColor ?? colors.onSurfaceVariant,
            ),
          ),
          verticalSpace(2),
          Text(
            value,
            style: AppTextStyles.style(
              size: 20,
              weight: FontWeight.w800,
              color: foregroundColor ?? colors.onSurface,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}

class _VersionRowCard extends StatelessWidget {
  const _VersionRowCard({
    required this.version,
    required this.comparing,
    required this.selected,
    required this.onTap,
  });

  final RecipeVersionSummary version;
  final bool comparing;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final animations = context.animations;

    final highlight = (comparing && selected) || (!comparing && version.isBest);
    final bg = highlight ? colors.primary : colors.surface;
    final fg = highlight ? colors.onPrimary : colors.onSurface;

    return AppCard(
      backgroundColor: bg,
      elevated: highlight,
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(12, 12, 14, 12),
      child: Row(
        children: [
          AnimatedContainer(
            duration: animations.quick,
            curve: animations.quickCurve,
            width: comparing ? 36 : 0,
            child: comparing
                ? Align(
                    alignment: Alignment.centerLeft,
                    child: Container(
                      width: 26,
                      height: 26,
                      decoration: BoxDecoration(
                        color: selected ? tokens.navBand : colors.surface,
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                      ),
                      child: selected
                          ? Center(
                              child: AppIcon(
                                Symbols.check_rounded,
                                size: 18,
                                color: colors.primary,
                              ),
                            )
                          : null,
                    ),
                  )
                : const SizedBox.shrink(),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 6,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Text(
                      version.code,
                      style: AppTextStyles.style(
                        size: 18,
                        weight: FontWeight.w800,
                        color: fg,
                      ),
                    ),
                    Text(
                      version.title,
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                    if (version.isBest)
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
                          l10n.prodDetailBestTag.toUpperCase(),
                          style: AppTextStyles.style(
                            size: 11,
                            weight: FontWeight.w800,
                            color: colors.primary,
                          ),
                        ),
                      ),
                  ],
                ),
                verticalSpace(6),
                Wrap(
                  spacing: 12,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AppIcon(
                          FaceRating.iconFor(version.averageRating),
                          size: 18,
                          color: fg,
                        ),
                        horizontalSpace(4),
                        Text(
                          '${QuantityFormat.decimal(version.averageRating, locale: locale)}/5',
                          style: AppTextStyles.style(
                            size: 14,
                            weight: FontWeight.w700,
                            color: fg,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      '${MoneyFormat.groupInt(version.lastUnitCostCup, locale: locale)} ${l10n.perUnitSuffix}',
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: fg,
                        tabular: true,
                      ),
                    ),
                    Text(
                      l10n.prodDetailBatchesCount(version.batchCount),
                      style: AppTextStyles.style(
                        size: 13,
                        weight: FontWeight.w600,
                        color: fg,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (!comparing)
            AppIcon(Symbols.chevron_right_rounded, size: 22, color: fg),
        ],
      ),
    );
  }
}
