import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/screen/loss/loss_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S34: Registro rápido de pérdidas (en casa o en un lugar) con motivo,
/// impacto al costo real y opción de deshacer.
class LossView extends StackedView<LossViewModel> {
  const LossView({
    super.key,
    this.initialSellingPointId,
    this.initialProductId,
    this.initialReason,
  });

  final String? initialSellingPointId;
  final String? initialProductId;
  final LossReason? initialReason;

  @override
  void onViewModelReady(LossViewModel viewModel) {
    viewModel.init(
      initialSellingPointId: initialSellingPointId,
      initialProductId: initialProductId,
      initialReason: initialReason,
    );
  }

  @override
  Widget builder(BuildContext context, LossViewModel viewModel, Widget? child) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final selected = viewModel.selectedProduct;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.lossTitle,
              subtitle: l10n.lossSubtitle,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.busy('loss_load'),
                hasData: viewModel.hasLoaded,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: false,
                  rowCount: 4,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: !viewModel.hasAnyStockAnywhere
                    ? AppEmptyState(
                        icon: Symbols.heart_broken_rounded,
                        badgeColor: colors.errorContainer,
                        title: l10n.lossEmptyTitle,
                        description: l10n.lossEmptyBody,
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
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
                                  Text(
                                    l10n.lossWhereQuestion,
                                    style: context.text.heading,
                                  ),
                                  verticalSpaceS,
                                  AppSegmentedControl<bool>(
                                    selected: viewModel.isAtPlace,
                                    expanded: true,
                                    onChanged: viewModel.setIsAtPlace,
                                    options: [
                                      AppChipOption(
                                        value: false,
                                        label: l10n.lossWhereHome,
                                        icon: Symbols.home_rounded,
                                      ),
                                      if (viewModel.hasAnyPlaces)
                                        AppChipOption(
                                          value: true,
                                          label: l10n.lossWherePlace,
                                          icon: Symbols.storefront_rounded,
                                        ),
                                    ],
                                  ),
                                  AnimatedSize(
                                    duration: animations.chipReveal,
                                    curve: animations.quickCurve,
                                    alignment: Alignment.topCenter,
                                    child: viewModel.isAtPlace
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              top: AppSpacing.m12,
                                            ),
                                            child: SingleChildScrollView(
                                              scrollDirection: Axis.horizontal,
                                              child: Row(
                                                children: [
                                                  for (final place
                                                      in viewModel.places) ...[
                                                    AppChip(
                                                      label: place.name,
                                                      selected:
                                                          viewModel
                                                              .selectedSellingPointId ==
                                                          place.id,
                                                      onTap: () =>
                                                          viewModel.selectPlace(
                                                            place.id,
                                                          ),
                                                    ),
                                                    horizontalSpaceS,
                                                  ],
                                                ],
                                              ),
                                            ),
                                          )
                                        : const SizedBox.shrink(),
                                  ),
                                  verticalSpaceL,
                                  Text(
                                    l10n.lossWhatQuestion,
                                    style: context.text.heading,
                                  ),
                                  verticalSpaceS,
                                  _LossProductGrid(
                                    products: viewModel.currentProducts,
                                    selectedId: viewModel.selectedProductId,
                                    onSelect: viewModel.selectProduct,
                                  ),
                                  if (selected != null &&
                                      selected.availableUnits > 0) ...[
                                    verticalSpaceM,
                                    AppCard(
                                      padding: const EdgeInsets.fromLTRB(
                                        14,
                                        12,
                                        12,
                                        12,
                                      ),
                                      child: AppStepper(
                                        label: l10n.lossHowMany,
                                        hint: _batchAgeHint(context, selected),
                                        value: viewModel.units,
                                        min: 1,
                                        max: selected.availableUnits,
                                        keypadTitle: l10n.lossHowMany,
                                        keypadSuffix: l10n.unitShort,
                                        onChanged: viewModel.setUnits,
                                      ),
                                    ),
                                    verticalSpaceL,
                                    Text(
                                      l10n.lossReasonQuestion,
                                      style: context.text.heading,
                                    ),
                                    verticalSpaceS,
                                    Wrap(
                                      spacing: AppSpacing.s8,
                                      runSpacing: AppSpacing.s8,
                                      children: [
                                        for (final reason in LossReason.values)
                                          AppChip(
                                            label: _reasonLabel(
                                              context,
                                              reason,
                                            ),
                                            icon: _reasonIcon(reason),
                                            selected:
                                                viewModel.reason == reason,
                                            onTap: () =>
                                                viewModel.selectReason(reason),
                                          ),
                                      ],
                                    ),
                                    verticalSpaceL,
                                    _LossImpactCard(
                                      lossCostCup: viewModel.lossCostCup,
                                      reason: viewModel.reason,
                                      productName: selected.productName,
                                      locale: locale,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                          StickyBottomBar(
                            child: AppButton.primary(
                              label: l10n.lossSaveCta,
                              icon: Symbols.heart_broken_rounded,
                              expanded: true,
                              onPressed: viewModel.canSave
                                  ? () => _handleSave(context, viewModel)
                                  : null,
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

  String _batchAgeHint(BuildContext context, LossProductStock stock) {
    final l10n = context.l10n;
    if (stock.oldestBatchNumber != null && stock.oldestAgeDays != null) {
      return l10n.lossBatchAgeSub(
        stock.oldestBatchNumber!,
        stock.oldestAgeDays!,
        stock.shelfLifeDays,
      );
    }
    return l10n.lossOldestBatchSub(stock.availableUnits);
  }

  String _reasonLabel(BuildContext context, LossReason reason) {
    final l10n = context.l10n;
    return switch (reason) {
      LossReason.broken => l10n.lossReasonBroken,
      LossReason.burned => l10n.lossReasonBurned,
      LossReason.stale => l10n.lossReasonStale,
      LossReason.gifted => l10n.lossReasonGifted,
      LossReason.eaten => l10n.lossReasonEaten,
    };
  }

  IconData _reasonIcon(LossReason reason) {
    return switch (reason) {
      LossReason.broken => Symbols.broken_image_rounded,
      LossReason.burned => Symbols.local_fire_department_rounded,
      LossReason.stale => Symbols.schedule_rounded,
      LossReason.gifted => Symbols.redeem_rounded,
      LossReason.eaten => Symbols.restaurant_rounded,
    };
  }

  Future<void> _handleSave(
    BuildContext context,
    LossViewModel viewModel,
  ) async {
    final recorded = await viewModel.saveLoss();
    if (recorded == null || !context.mounted) return;
    showUndoSnack(
      context,
      message: context.l10n.lossSavedSnack(
        recorded.unitsLost,
        recorded.productName,
      ),
      onUndo: viewModel.undoLastLoss,
    );
  }

  @override
  LossViewModel viewModelBuilder(BuildContext context) =>
      getIt<LossViewModel>();
}

class _LossProductGrid extends StatelessWidget {
  const _LossProductGrid({
    required this.products,
    required this.selectedId,
    required this.onSelect,
  });

  final List<LossProductStock> products;
  final String? selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    if (products.isEmpty) {
      return AppCard(
        variant: AppCardVariant.low,
        child: Text(
          l10n.lossNoneThere,
          style: context.text.help,
          textAlign: TextAlign.center,
        ),
      );
    }

    // Filas de hasta 3 productos con altura equilibrada.
    final rows = <List<LossProductStock>>[];
    for (var i = 0; i < products.length; i += 3) {
      rows.add(
        products.sublist(i, i + 3 > products.length ? products.length : i + 3),
      );
    }

    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) verticalSpaceS,
          Row(
            children: [
              for (var c = 0; c < rows[r].length; c++) ...[
                if (c > 0) horizontalSpaceS,
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final item = rows[r][c];
                      final enabled = item.availableUnits > 0;
                      final active = enabled && item.productId == selectedId;
                      return Opacity(
                        opacity: enabled ? 1.0 : 0.45,
                        child: AnimatedContainer(
                          duration: animations.quick,
                          curve: animations.bounceCurve,
                          transform: Matrix4.translationValues(
                            0,
                            active ? -2 : 0,
                            0,
                          ),
                          decoration: BoxDecoration(
                            color: active
                                ? colors.onSurface
                                : (enabled
                                      ? colors.surface
                                      : colors.surfaceContainerLow),
                            borderRadius: AppRadius.cardBorder,
                            border: Border.all(
                              color: colors.outline,
                              width: tokens.borderWidth,
                            ),
                            boxShadow: active
                                ? [
                                    BoxShadow(
                                      color: colors.primary,
                                      offset: const Offset(3, 3),
                                    ),
                                  ]
                                : null,
                          ),
                          child: InkWell(
                            borderRadius: AppRadius.cardBorder,
                            onTap: enabled
                                ? AppHaptics.wrap(
                                    () => onSelect(item.productId),
                                  )
                                : null,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(minHeight: 62),
                              child: Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                  vertical: 8,
                                ),
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Text(
                                      item.productName,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.style(
                                        size: 14,
                                        weight: FontWeight.w800,
                                        color: active
                                            ? colors.primary
                                            : colors.onSurface,
                                      ),
                                    ),
                                    verticalSpace(2),
                                    Text(
                                      enabled
                                          ? l10n.lossAvailThere(
                                              item.availableUnits,
                                            )
                                          : l10n.lossNoneThere,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      textAlign: TextAlign.center,
                                      style: AppTextStyles.style(
                                        size: 12,
                                        weight: FontWeight.w400,
                                        color: active
                                            ? colors.primary
                                            : colors.onSurfaceVariant,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class _LossImpactCard extends StatelessWidget {
  const _LossImpactCard({
    required this.lossCostCup,
    required this.reason,
    required this.productName,
    required this.locale,
  });

  final int lossCostCup;
  final LossReason reason;
  final String productName;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final contextHint = switch (reason) {
      LossReason.stale => l10n.lossHintStale(productName.toLowerCase()),
      LossReason.burned => l10n.lossHintBurned,
      _ => l10n.lossHintDefault,
    };

    return AppCard(
      backgroundColor: colors.errorContainer,
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(
                color: colors.outline,
                width: context.tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AppIcon(
                Symbols.arrow_downward_rounded,
                size: 24,
                color: colors.onErrorContainer,
              ),
            ),
          ),
          horizontalSpaceM,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${MoneyFormat.signedNumber(-lossCostCup, locale: locale)} CUP',
                  style: AppTextStyles.style(
                    size: 24,
                    weight: FontWeight.w800,
                    height: 1.05,
                    color: colors.onErrorContainer,
                    tabular: true,
                  ),
                ),
                verticalSpace(4),
                Text(
                  '${l10n.lossImpactCostPrefix} $contextHint',
                  style: AppTextStyles.style(
                    size: 13,
                    weight: FontWeight.w600,
                    height: 1.35,
                    color: colors.onErrorContainer,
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
