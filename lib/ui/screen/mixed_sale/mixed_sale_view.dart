import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/screen/mixed_sale/mixed_sale_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S32: Venta mixta — varios productos, un solo pago con reparto editable
/// por candado y soporte de Deshacer al guardar.
class MixedSaleView extends StackedView<MixedSaleViewModel> {
  const MixedSaleView({super.key});

  @override
  void onViewModelReady(MixedSaleViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(
    BuildContext context,
    MixedSaleViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final splits = viewModel.splitAmounts;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.mixedSaleTitle,
              subtitle: l10n.mixedSaleSubtitle,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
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
                child: viewModel.products.isEmpty
                    ? AppEmptyState(
                        icon: Symbols.sell_rounded,
                        badgeColor: colors.tertiary,
                        title: l10n.saleNoCompletedTitle,
                        description: l10n.saleNoCompletedBody,
                        actionLabel: l10n.actionClose,
                        onAction: viewModel.close,
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.l16,
                          AppSpacing.xs4,
                          AppSpacing.l16,
                          AppSpacing.xl20,
                        ),
                        children: [
                          Text(
                            l10n.mixedSaleWhatQuestion,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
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
                                  _MixedProductStepperRow(
                                    row: viewModel.products[i],
                                    quantity: viewModel.quantityFor(
                                      viewModel.products[i].product.id,
                                    ),
                                    locale: locale,
                                    onChanged: (val) => viewModel.setQuantity(
                                      viewModel.products[i].product.id,
                                      val,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.mixedSaleTotalQuestion,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          Pressable(
                            onTap: () => _openTotalKeypad(context, viewModel),
                            effect: PressableEffect.sink,
                            borderRadius: AppRadius.cardBorder,
                            backgroundColor: colors.surface,
                            borderColor: colors.outline,
                            hasShadow: true,
                            child: Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    MoneyFormat.groupInt(
                                      viewModel.effectiveTotalCup,
                                      locale: locale,
                                    ),
                                    style: AppTextStyles.style(
                                      size: 34,
                                      weight: FontWeight.w800,
                                      height: 1.0,
                                      letterSpacing: -1.0,
                                      color: colors.onSurface,
                                      tabular: true,
                                    ),
                                  ),
                                  horizontalSpaceS,
                                  Text(
                                    'CUP',
                                    style: context.text.button.copyWith(
                                      fontSize: 15,
                                    ),
                                  ),
                                  const Spacer(),
                                  AppIcon(
                                    Symbols.edit_rounded,
                                    size: 20,
                                    color: colors.onSurface,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          verticalSpaceS,
                          Align(
                            alignment: Alignment.centerLeft,
                            child: _DiffBadge(
                              diffCup: viewModel.diffFromNormalCup,
                              normalCup: viewModel.normalTotalCup,
                              locale: locale,
                            ),
                          ),
                          if (viewModel.activeProducts.isNotEmpty) ...[
                            verticalSpaceL,
                            AppCard(
                              variant: AppCardVariant.hero,
                              elevated: true,
                              padding: const EdgeInsets.all(AppSpacing.m12),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          l10n.mixedSaleSplitTitle,
                                          style: AppTextStyles.style(
                                            size: 15,
                                            weight: FontWeight.w800,
                                            color: colors.onPrimary,
                                          ),
                                        ),
                                      ),
                                      if (viewModel.hasLocks)
                                        GestureDetector(
                                          onTap: AppHaptics.wrap(
                                            viewModel.clearLocks,
                                          ),
                                          child: Text(
                                            l10n.mixedSaleResetSplit,
                                            style:
                                                AppTextStyles.style(
                                                  size: 13,
                                                  weight: FontWeight.w800,
                                                  color: colors.onPrimary,
                                                ).copyWith(
                                                  decoration:
                                                      TextDecoration.underline,
                                                ),
                                          ),
                                        ),
                                    ],
                                  ),
                                  verticalSpaceS,
                                  for (final row
                                      in viewModel.activeProducts) ...[
                                    _SplitLineTile(
                                      name: row.product.name,
                                      units: viewModel.quantityFor(
                                        row.product.id,
                                      ),
                                      amountCup: splits[row.product.id] ?? 0,
                                      locked: viewModel.isLocked(
                                        row.product.id,
                                      ),
                                      locale: locale,
                                      onTap: () => _openLineKeypad(
                                        context,
                                        viewModel,
                                        row,
                                        splits[row.product.id] ?? 0,
                                      ),
                                    ),
                                    verticalSpaceS,
                                  ],
                                  Text(
                                    l10n.mixedSaleSplitHint,
                                    style: AppTextStyles.style(
                                      size: 13,
                                      weight: FontWeight.w400,
                                      height: 1.35,
                                      color: colors.onPrimary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                          verticalSpaceL,
                          Row(
                            children: [
                              Expanded(
                                child: _PaymentChipButton(
                                  label: l10n.salePayCash,
                                  icon: Symbols.payments_rounded,
                                  selected:
                                      viewModel.paymentMethod ==
                                      PaymentMethod.cash,
                                  onTap: () => viewModel.setPaymentMethod(
                                    PaymentMethod.cash,
                                  ),
                                ),
                              ),
                              horizontalSpaceS,
                              Expanded(
                                child: _PaymentChipButton(
                                  label: l10n.salePayTransfer,
                                  icon: Symbols.phone_iphone_rounded,
                                  selected:
                                      viewModel.paymentMethod ==
                                      PaymentMethod.transfer,
                                  onTap: () => viewModel.setPaymentMethod(
                                    PaymentMethod.transfer,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
              ),
            ),
            if (viewModel.products.isNotEmpty)
              StickyBottomBar(
                child: AppButton.primary(
                  label: l10n.mixedSaleSaveCta(
                    viewModel.totalUnits,
                    MoneyFormat.groupInt(
                      viewModel.effectiveTotalCup,
                      locale: locale,
                    ),
                  ),
                  icon: Symbols.sell_rounded,
                  expanded: true,
                  onPressed: viewModel.canSave
                      ? () => _handleSave(context, viewModel)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openTotalKeypad(
    BuildContext context,
    MixedSaleViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: viewModel.effectiveTotalCup,
      title: l10n.mixedSaleTotalQuestion,
      suffix: 'CUP',
      usdRate: viewModel.usdRate,
      helperBuilder: (_) => l10n.mixedSaleKeypadTotalHelper(
        MoneyFormat.groupInt(viewModel.normalTotalCup, locale: locale),
      ),
    );
    if (entered != null) {
      viewModel.setTotalCup(entered);
    }
  }

  Future<void> _openLineKeypad(
    BuildContext context,
    MixedSaleViewModel viewModel,
    MixedSaleProductRow row,
    int currentAmount,
  ) async {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final units = viewModel.quantityFor(row.product.id);
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: currentAmount,
      title: l10n.mixedSaleKeypadLineTitle(row.product.name.toLowerCase()),
      suffix: 'CUP',
      usdRate: viewModel.usdRate,
      helperBuilder: (val) => l10n.mixedSaleLineMath(
        units,
        MoneyFormat.groupInt(
          units > 0 ? (val / units).round() : 0,
          locale: locale,
        ),
      ),
    );
    if (entered != null) {
      viewModel.lockLineAmount(row.product.id, entered);
    }
  }

  Future<void> _handleSave(
    BuildContext context,
    MixedSaleViewModel viewModel,
  ) async {
    final recorded = await viewModel.saveMixedSale();
    if (recorded == null || !context.mounted) return;
    final formatted = MoneyFormat.groupInt(
      recorded.totalAmountCup,
      locale: context.localeCode,
    );
    showUndoSnack(
      context,
      message: context.l10n.mixedSaleSavedSnack(formatted),
      showSuccessBadge: true,
      onUndo: viewModel.undoLastMixedSale,
    );
  }

  @override
  MixedSaleViewModel viewModelBuilder(BuildContext context) =>
      getIt<MixedSaleViewModel>();
}

class _MixedProductStepperRow extends StatelessWidget {
  const _MixedProductStepperRow({
    required this.row,
    required this.quantity,
    required this.locale,
    required this.onChanged,
  });

  final MixedSaleProductRow row;
  final int quantity;
  final String locale;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  row.product.name,
                  style: AppTextStyles.style(
                    size: 16,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                Text(
                  l10n.mixedSaleHomeAndPrice(
                    row.availableAtHome,
                    MoneyFormat.groupInt(
                      row.product.defaultPriceCup,
                      locale: locale,
                    ),
                  ),
                  style: context.text.help,
                ),
              ],
            ),
          ),
          Pressable(
            onTap: quantity > 0 ? () => onChanged(quantity - 1) : null,
            effect: PressableEffect.scale,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.surface,
            borderColor: colors.outline,
            semanticLabel: l10n.actionDecrease,
            child: Opacity(
              opacity: quantity > 0 ? 1.0 : 0.35,
              child: const SizedBox(
                width: 44,
                height: 44,
                child: Center(child: AppIcon(Symbols.remove_rounded, size: 20)),
              ),
            ),
          ),
          SizedBox(
            width: 40,
            child: Text(
              '$quantity',
              textAlign: TextAlign.center,
              style: AppTextStyles.style(
                size: 20,
                weight: FontWeight.w800,
                color: colors.onSurface,
                tabular: true,
              ),
            ),
          ),
          Pressable(
            onTap: () => onChanged(quantity + 1),
            effect: PressableEffect.scale,
            hasShadow: false,
            borderRadius: AppRadius.pillBorder,
            backgroundColor: colors.primary,
            borderColor: colors.outline,
            semanticLabel: l10n.actionIncrease,
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(
                child: AppIcon(
                  Symbols.add_rounded,
                  size: 20,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DiffBadge extends StatelessWidget {
  const _DiffBadge({
    required this.diffCup,
    required this.normalCup,
    required this.locale,
  });

  final int diffCup;
  final int normalCup;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final Color bg;
    final Color fg;
    final String text;
    if (diffCup < 0) {
      bg = colors.errorContainer;
      fg = colors.onErrorContainer;
      text =
          '↓ ${l10n.mixedSaleDiffDiscount(MoneyFormat.groupInt(diffCup.abs(), locale: locale), MoneyFormat.groupInt(normalCup, locale: locale))}';
    } else if (diffCup > 0) {
      bg = tokens.successContainer;
      fg = tokens.onSuccessContainer;
      text =
          '↑ ${l10n.mixedSaleDiffTip(MoneyFormat.groupInt(diffCup, locale: locale))}';
    } else {
      bg = colors.surface;
      fg = colors.onSurface;
      text = l10n.mixedSaleDiffExact;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 5),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Text(
        text,
        style: AppTextStyles.style(
          size: 13,
          weight: FontWeight.w800,
          color: fg,
          tabular: true,
        ),
      ),
    );
  }
}

class _SplitLineTile extends StatelessWidget {
  const _SplitLineTile({
    required this.name,
    required this.units,
    required this.amountCup,
    required this.locked,
    required this.locale,
    required this.onTap,
  });

  final String name;
  final int units;
  final int amountCup;
  final bool locked;
  final String locale;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final perUnit = units > 0 ? (amountCup / units).round() : 0;

    return Material(
      color: colors.surface,
      borderRadius: AppRadius.keyBorder,
      child: InkWell(
        onTap: AppHaptics.wrap(onTap),
        borderRadius: AppRadius.keyBorder,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            borderRadius: AppRadius.keyBorder,
            border: Border.all(
              color: colors.outline,
              width: tokens.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      l10n.mixedSaleLineMath(
                        units,
                        MoneyFormat.groupInt(perUnit, locale: locale),
                      ),
                      style: context.text.help,
                    ),
                  ],
                ),
              ),
              if (locked) ...[
                AppIcon(
                  Symbols.lock_rounded,
                  size: 18,
                  color: colors.onSurface,
                ),
                horizontalSpaceXs,
              ],
              Text(
                MoneyFormat.groupInt(amountCup, locale: locale),
                style: AppTextStyles.style(
                  size: 18,
                  weight: FontWeight.w800,
                  color: colors.onSurface,
                  tabular: true,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentChipButton extends StatelessWidget {
  const _PaymentChipButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: selected ? tokens.navBand : colors.surface,
      borderColor: colors.outline,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            AppIcon(
              icon,
              size: 20,
              color: selected ? colors.primary : colors.onSurface,
            ),
            horizontalSpaceXs,
            Text(
              label,
              style: AppTextStyles.style(
                size: 15,
                weight: FontWeight.w700,
                color: selected ? colors.primary : colors.onSurface,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
