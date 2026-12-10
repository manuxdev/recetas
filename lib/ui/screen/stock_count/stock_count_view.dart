import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/stock_count/stock_count_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S55: Pantalla "Contar lo que hay" para cuadrar el inventario físico real de un insumo.
class StockCountView extends StackedView<StockCountViewModel> {
  const StockCountView({super.key, required this.supplyId});

  final String supplyId;

  @override
  void onViewModelReady(StockCountViewModel viewModel) {
    viewModel.init(supplyId);
  }

  @override
  Widget builder(
    BuildContext context,
    StockCountViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final supply = viewModel.supply;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: supply != null
                  ? l10n.stockCountTitle(supply.name.toLowerCase())
                  : l10n.supplyDetailCountBtn,
              subtitle: supply != null
                  ? l10n.stockCountSubtitle(
                      QuantityFormat.decimal(
                        supply.stockQuantity,
                        locale: locale,
                      ),
                      supply.buyUnit,
                    )
                  : null,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading:
                    viewModel.busy('stock_count_load') && !viewModel.hasLoaded,
                hasData:
                    viewModel.hasLoaded &&
                    supply != null &&
                    !viewModel.hasError,
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: () => viewModel.init(supplyId),
                skeleton: const AppScreenSkeleton(
                  showHeroCard: true,
                  rowCount: 3,
                ),
                child: supply == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.l16,
                          AppSpacing.xs4,
                          AppSpacing.l16,
                          AppSpacing.xl20,
                        ),
                        children: [
                          _MeasuredQuantityCard(
                            supply: supply,
                            measuredQty: viewModel.measuredQuantity,
                            delta: viewModel.delta,
                            hasDifference: viewModel.hasDifference,
                            locale: locale,
                            onDecrement: () =>
                                viewModel.stepMeasuredQuantity(-1),
                            onIncrement: () =>
                                viewModel.stepMeasuredQuantity(1),
                            onTapNumber: () =>
                                _openKeypad(context, viewModel, supply),
                          ),
                          if (viewModel.hasDifference) ...[
                            verticalSpaceL,
                            SectionLabel(l10n.stockCountReasonTitle),
                            verticalSpaceS,
                            _ReasonOption(
                              icon: Symbols.edit_note_rounded,
                              label: l10n.stockCountReasonError,
                              selected:
                                  viewModel.reason ==
                                  StockCountReason.countingError,
                              onTap: () => viewModel.setReason(
                                StockCountReason.countingError,
                              ),
                            ),
                            verticalSpaceS,
                            _ReasonOption(
                              icon: Symbols.water_drop_rounded,
                              label: l10n.stockCountReasonSpoiled,
                              selected:
                                  viewModel.reason ==
                                  StockCountReason.spoiledOrSpilled,
                              onTap: () => viewModel.setReason(
                                StockCountReason.spoiledOrSpilled,
                              ),
                            ),
                            verticalSpaceS,
                            _ReasonOption(
                              icon: Symbols.restaurant_rounded,
                              label: l10n.stockCountReasonHome,
                              selected:
                                  viewModel.reason ==
                                  StockCountReason.usedAtHome,
                              onTap: () => viewModel.setReason(
                                StockCountReason.usedAtHome,
                              ),
                            ),
                            if (viewModel.estimatedLossCup > 0) ...[
                              verticalSpaceM,
                              AppCard(
                                backgroundColor: colors.errorContainer,
                                padding: const EdgeInsets.all(14),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    AppIcon(
                                      Symbols.warning_rounded,
                                      size: 20,
                                      color: colors.onErrorContainer,
                                    ),
                                    horizontalSpaceS,
                                    Expanded(
                                      child: Text(
                                        l10n.stockCountLossImpactNote(
                                          MoneyFormat.groupInt(
                                            viewModel.estimatedLossCup,
                                            locale: locale,
                                          ),
                                        ),
                                        style: AppTextStyles.style(
                                          size: 14,
                                          weight: FontWeight.w600,
                                          height: 1.35,
                                          color: colors.onErrorContainer,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ],
                      ),
              ),
            ),
            if (supply != null)
              StickyBottomBar(
                child: AppButton.primary(
                  label: l10n.stockCountSaveCta,
                  icon: Symbols.check_rounded,
                  expanded: true,
                  onPressed: viewModel.busy('stock_count_save')
                      ? null
                      : () => _handleSave(context, viewModel, supply),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openKeypad(
    BuildContext context,
    StockCountViewModel viewModel,
    Supply supply,
  ) async {
    final l10n = context.l10n;
    final entered = await showDecimalKeypadSheet(
      context,
      initialValue: viewModel.measuredQuantity,
      title: l10n.stockCountTitle(supply.name.toLowerCase()),
      suffix: supply.buyUnit,
    );
    if (entered != null) {
      viewModel.setMeasuredQuantity(entered);
    }
  }

  Future<void> _handleSave(
    BuildContext context,
    StockCountViewModel viewModel,
    Supply supply,
  ) async {
    final saved = await viewModel.saveCount();
    if (saved == null || !context.mounted) return;
    final l10n = context.l10n;
    final qtyStr = QuantityFormat.decimal(
      saved.newStock,
      locale: context.localeCode,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(l10n.stockCountSavedSnack(qtyStr, supply.buyUnit)),
      ),
    );
    viewModel.close();
  }

  @override
  StockCountViewModel viewModelBuilder(BuildContext context) =>
      getIt<StockCountViewModel>();
}

class _MeasuredQuantityCard extends StatelessWidget {
  const _MeasuredQuantityCard({
    required this.supply,
    required this.measuredQty,
    required this.delta,
    required this.hasDifference,
    required this.locale,
    required this.onDecrement,
    required this.onIncrement,
    required this.onTapNumber,
  });

  final Supply supply;
  final double measuredQty;
  final double delta;
  final bool hasDifference;
  final String locale;
  final VoidCallback onDecrement;
  final VoidCallback onIncrement;
  final VoidCallback onTapNumber;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final String diffText;
    final Color diffBg;
    final Color diffFg;
    if (!hasDifference) {
      diffText = l10n.stockCountExactDiff;
      diffBg = tokens.successContainer;
      diffFg = tokens.onSuccessContainer;
    } else if (delta > 0) {
      diffText = l10n.stockCountMoreDiff(
        QuantityFormat.decimal(delta, locale: locale),
        supply.buyUnit,
      );
      diffBg = colors.tertiary;
      diffFg = colors.onTertiary;
    } else {
      diffText = l10n.stockCountLessDiff(
        QuantityFormat.decimal(-delta, locale: locale),
        supply.buyUnit,
      );
      diffBg = colors.errorContainer;
      diffFg = colors.onErrorContainer;
    }

    return AppCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Text(l10n.stockCountMeasuredLabel, style: context.text.help),
          verticalSpaceM,
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Pressable(
                onTap: measuredQty > 0 ? onDecrement : null,
                effect: PressableEffect.scale,
                hasShadow: false,
                borderRadius: AppRadius.pillBorder,
                backgroundColor: colors.surfaceContainerLow,
                borderColor: colors.outline,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: AppIcon(
                    Symbols.remove_rounded,
                    size: 24,
                    color: colors.onSurface,
                  ),
                ),
              ),
              horizontalSpaceM,
              Expanded(
                child: GestureDetector(
                  behavior: HitTestBehavior.opaque,
                  onTap: AppHaptics.wrap(onTapNumber),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 10,
                    ),
                    decoration: BoxDecoration(
                      color: colors.surfaceContainerLow,
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(
                            QuantityFormat.decimal(measuredQty, locale: locale),
                            style: AppTextStyles.style(
                              size: 36,
                              weight: FontWeight.w800,
                              color: colors.onSurface,
                              tabular: true,
                            ),
                          ),
                          horizontalSpaceXs,
                          Text(
                            supply.buyUnit,
                            style: AppTextStyles.style(
                              size: 16,
                              weight: FontWeight.w700,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              horizontalSpaceM,
              Pressable(
                onTap: onIncrement,
                effect: PressableEffect.scale,
                hasShadow: false,
                borderRadius: AppRadius.pillBorder,
                backgroundColor: colors.surfaceContainerLow,
                borderColor: colors.outline,
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: AppIcon(
                    Symbols.add_rounded,
                    size: 24,
                    color: colors.onSurface,
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceM,
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: diffBg,
              borderRadius: AppRadius.pillBorder,
            ),
            child: Text(
              diffText,
              style: AppTextStyles.style(
                size: 13,
                weight: FontWeight.w800,
                color: diffFg,
                tabular: true,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ReasonOption extends StatelessWidget {
  const _ReasonOption({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.sink,
      hasShadow: !selected,
      borderRadius: AppRadius.cardBorder,
      backgroundColor: selected ? colors.onSurface : colors.surface,
      borderColor: colors.outline,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          child: Row(
            children: [
              AppIcon(
                icon,
                size: 22,
                color: selected ? colors.primary : colors.onSurface,
              ),
              horizontalSpaceS,
              Expanded(
                child: Text(
                  label,
                  style: AppTextStyles.style(
                    size: 15,
                    weight: FontWeight.w700,
                    color: selected ? colors.surface : colors.onSurface,
                  ),
                ),
              ),
              if (selected)
                AppIcon(
                  Symbols.check_circle_rounded,
                  size: 20,
                  color: colors.primary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}
