import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/quick_sale/quick_sale_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S31: Venta rápida en casa con reparto FIFO, precio por unidad/total y Deshacer.
class QuickSaleView extends StackedView<QuickSaleViewModel> {
  const QuickSaleView({super.key, this.initialProductId});

  final String? initialProductId;

  @override
  void onViewModelReady(QuickSaleViewModel viewModel) {
    viewModel.init(initialProductId: initialProductId);
  }

  @override
  Widget builder(
    BuildContext context,
    QuickSaleViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final now = TimeOfDay.now();
    final timeText = '${now.hour}:${now.minute.toString().padLeft(2, '0')}';

    final selected = viewModel.selectedOption;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.saleTitle,
              subtitle: l10n.saleSubtitleHome(timeText),
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.isBusy && viewModel.products.isEmpty)
              const Expanded(
                child: AppDelayedLoader(
                  isLoading: true,
                  hasData: false,
                  skeleton: AppScreenSkeleton(showHeroCard: false, rowCount: 4),
                  child: SizedBox.shrink(),
                ),
              )
            else if (selected == null)
              Expanded(
                child: AppEmptyState(
                  icon: Symbols.sell_rounded,
                  badgeColor: colors.tertiary,
                  title: l10n.saleNoCompletedTitle,
                  description: l10n.saleNoCompletedBody,
                  actionLabel: l10n.actionBake,
                  actionIcon: Symbols.local_fire_department_rounded,
                  onAction: viewModel.openBakeFlow,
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
                      GuideShowcase(
                        showcaseKey: GuideKeys.quickSaleProduct,
                        title: l10n.guideQuickSaleProductTitle,
                        description: l10n.guideQuickSaleProductBody,
                        targetBorderRadius: AppRadius.cardBorder,
                        child: _ProductSelectorRow(
                          options: viewModel.products,
                          selectedId: selected.product.id,
                          onSelect: viewModel.selectProduct,
                        ),
                      ),
                      if (viewModel.products.length > 1) ...[
                        verticalSpaceXs,
                        Align(
                          alignment: Alignment.centerRight,
                          child: AppButton.text(
                            label: l10n.saleOpenMixedLink,
                            compact: true,
                            onPressed: viewModel.openMixedSale,
                          ),
                        ),
                      ],
                      verticalSpaceM,
                      GuideShowcase(
                        showcaseKey: GuideKeys.quickSaleQty,
                        title: l10n.guideQuickSaleQtyTitle,
                        description: l10n.guideQuickSaleQtyBody,
                        targetBorderRadius: AppRadius.cardBorder,
                        child: AppCard(
                          padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                          child: AppStepper(
                            label: l10n.saleHowMany,
                            value: viewModel.units,
                            min: 1,
                            max: 9999,
                            valueColor: viewModel.isOverselling
                                ? colors.error
                                : null,
                            keypadTitle: l10n.saleHowMany,
                            keypadSuffix: l10n.unitShort,
                            onChanged: viewModel.setUnits,
                          ),
                        ),
                      ),
                      AnimatedSize(
                        duration: animations.chipReveal,
                        curve: animations.quickCurve,
                        alignment: Alignment.topCenter,
                        child: viewModel.shouldShowOversellBanner
                            ? Padding(
                                padding: const EdgeInsets.only(top: 12),
                                child: _OversellWarningCard(
                                  available: viewModel.availableAtHome,
                                  onLower: viewModel.lowerToAvailable,
                                  onForce: viewModel.confirmOversell,
                                ),
                              )
                            : const SizedBox.shrink(),
                      ),
                      verticalSpaceM,
                      _BatchAllocationRow(
                        allocations: viewModel.batchAllocations,
                        canChange: selected.batches.length > 1,
                        onChange: () => _openBatchPicker(context, viewModel),
                      ),
                      verticalSpaceM,
                      Row(
                        children: [
                          Expanded(
                            child: Text(
                              l10n.salePriceLabel,
                              style: context.text.heading,
                            ),
                          ),
                          AppSegmentedControl<SalePriceMode>(
                            selected: viewModel.priceMode,
                            onChanged: viewModel.setPriceMode,
                            options: [
                              AppChipOption(
                                value: SalePriceMode.perUnit,
                                label: l10n.saleModePerUnit,
                              ),
                              AppChipOption(
                                value: SalePriceMode.total,
                                label: l10n.saleModeTotal,
                              ),
                            ],
                          ),
                        ],
                      ),
                      verticalSpaceS,
                      _SaleAmountBox(
                        amountCup: viewModel.priceMode == SalePriceMode.perUnit
                            ? viewModel.unitPriceInputCup
                            : viewModel.totalPriceInputCup,
                        suffix: viewModel.priceMode == SalePriceMode.perUnit
                            ? l10n.salePerUnitInputSuffix
                            : l10n.saleTotalInputSuffix,
                        onTap: () => _openPriceKeypad(context, viewModel),
                      ),
                      verticalSpace(6),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4),
                        child: Text(
                          _buildMathLine(context, viewModel, locale),
                          style: context.text.help.copyWith(
                            fontFeatures: const [FontFeature.tabularFigures()],
                          ),
                        ),
                      ),
                      verticalSpaceM,
                      Text(l10n.saleHowPaid, style: context.text.heading),
                      verticalSpaceS,
                      Row(
                        children: [
                          Expanded(
                            child: _PaymentChoicePill(
                              label: l10n.salePayCash,
                              icon: Symbols.payments_rounded,
                              selected:
                                  viewModel.paymentMethod == PaymentMethod.cash,
                              onTap: () => viewModel.setPaymentMethod(
                                PaymentMethod.cash,
                              ),
                            ),
                          ),
                          horizontalSpaceS,
                          Expanded(
                            child: _PaymentChoicePill(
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
                              Text(l10n.saleMoneyIn, style: context.text.help),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text(
                                    MoneyFormat.groupInt(
                                      viewModel.effectiveTotalAmountCup,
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
                        _ProfitDeltaBadge(
                          profitCup: viewModel.estimatedProfitCup,
                        ),
                      ],
                    ),
                    verticalSpaceM,
                    GuideShowcase(
                      showcaseKey: GuideKeys.quickSalePay,
                      title: l10n.guideQuickSalePayTitle,
                      description: l10n.guideQuickSalePayBody,
                      targetBorderRadius: AppRadius.pillBorder,
                      child: AppButton.primary(
                        label: l10n.saleSaveCta,
                        icon: Symbols.sell_rounded,
                        expanded: true,
                        onPressed:
                            (viewModel.units > 0 &&
                                viewModel.effectiveTotalAmountCup > 0 &&
                                !viewModel.busy('quick_sale_save'))
                            ? () => _handleSave(context, viewModel)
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

  String _buildMathLine(
    BuildContext context,
    QuickSaleViewModel viewModel,
    String locale,
  ) {
    final l10n = context.l10n;
    if (viewModel.priceMode == SalePriceMode.perUnit) {
      return l10n.saleMathPerUnit(
        viewModel.units,
        MoneyFormat.groupInt(viewModel.unitPriceInputCup, locale: locale),
        MoneyFormat.groupInt(viewModel.effectiveTotalAmountCup, locale: locale),
      );
    }
    final per = viewModel.effectiveUnitPriceCup;
    final perText = per == per.roundToDouble()
        ? MoneyFormat.groupInt(per.round(), locale: locale)
        : per.toStringAsFixed(2).replaceAll('.', locale == 'es' ? ',' : '.');
    return l10n.saleMathTotal(
      MoneyFormat.groupInt(viewModel.effectiveTotalAmountCup, locale: locale),
      viewModel.units,
      perText,
    );
  }

  Future<void> _openPriceKeypad(
    BuildContext context,
    QuickSaleViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final isPerUnit = viewModel.priceMode == SalePriceMode.perUnit;
    final locale = context.localeCode;
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: isPerUnit
          ? viewModel.unitPriceInputCup
          : viewModel.totalPriceInputCup,
      title: isPerUnit
          ? l10n.saleKeypadPerUnitTitle
          : l10n.saleKeypadTotalTitle,
      suffix: isPerUnit ? l10n.salePerUnitInputSuffix : 'CUP',
      usdRate: viewModel.usdRate,
      helperBuilder: (val) {
        if (isPerUnit) {
          return l10n.saleMathPerUnit(
            viewModel.units,
            MoneyFormat.groupInt(val, locale: locale),
            MoneyFormat.groupInt(val * viewModel.units, locale: locale),
          );
        }
        final per = viewModel.units > 0 ? (val / viewModel.units) : 0.0;
        final perText = per.toStringAsFixed(0);
        return l10n.saleMathTotal(
          MoneyFormat.groupInt(val, locale: locale),
          viewModel.units,
          MoneyFormat.groupInt(int.tryParse(perText) ?? 0, locale: locale),
        );
      },
    );
    if (entered != null) {
      viewModel.setAmountFromKeypad(entered);
    }
  }

  Future<void> _openBatchPicker(
    BuildContext context,
    QuickSaleViewModel viewModel,
  ) async {
    final selected = viewModel.selectedOption;
    if (selected == null) return;
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final picked = await showModalBottomSheet<String?>(
      context: context,
      useSafeArea: true,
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
            AppSpacing.l16,
            AppSpacing.m12,
            AppSpacing.l16,
            MediaQuery.paddingOf(sheetCtx).bottom + AppSpacing.l16,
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
              verticalSpaceM,
              Text(l10n.saleChangeBatchTitle, style: context.text.title),
              verticalSpaceM,
              AppCard(
                backgroundColor: viewModel.preferredBatchId == null
                    ? colors.primary
                    : colors.surface,
                onTap: () => Navigator.of(sheetCtx).pop('__auto__'),
                child: Text(
                  l10n.saleChangeBatchAuto,
                  style: context.text.heading,
                ),
              ),
              for (final batch in selected.batches) ...[
                verticalSpaceS,
                AppCard(
                  backgroundColor: viewModel.preferredBatchId == batch.batchId
                      ? colors.primary
                      : colors.surface,
                  onTap: () => Navigator.of(sheetCtx).pop(batch.batchId),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          'T${batch.batchNumber} · ${batch.versionCode}',
                          style: context.text.heading,
                        ),
                      ),
                      Text(
                        l10n.saleAtHomeChip(batch.availableAtHome),
                        style: context.text.help,
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );

    if (picked == null) return;
    viewModel.setPreferredBatch(picked == '__auto__' ? null : picked);
  }

  Future<void> _handleSave(
    BuildContext context,
    QuickSaleViewModel viewModel,
  ) async {
    final recorded = await viewModel.saveSale();
    if (recorded == null || !context.mounted) return;

    final formatted = MoneyFormat.groupInt(
      recorded.totalAmountCup,
      locale: context.localeCode,
    );
    showUndoSnack(
      context,
      message: context.l10n.saleSavedSnack(formatted),
      showSuccessBadge: true,
      onUndo: viewModel.undoLastSale,
    );
  }

  @override
  QuickSaleViewModel viewModelBuilder(BuildContext context) =>
      getIt<QuickSaleViewModel>();
}

class _ProductSelectorRow extends StatelessWidget {
  const _ProductSelectorRow({
    required this.options,
    required this.selectedId,
    required this.onSelect,
  });

  final List<QuickSaleProductOption> options;
  final String selectedId;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final l10n = context.l10n;

    return Row(
      children: [
        for (var i = 0; i < options.length; i++) ...[
          if (i > 0) horizontalSpaceS,
          Expanded(
            child: Builder(
              builder: (context) {
                final item = options[i];
                final active = item.product.id == selectedId;
                return AnimatedContainer(
                  duration: animations.quick,
                  curve: animations.bounceCurve,
                  transform: Matrix4.translationValues(0, active ? -2 : 0, 0),
                  decoration: BoxDecoration(
                    color: active ? colors.onSurface : colors.surface,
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
                    onTap: AppHaptics.wrap(() => onSelect(item.product.id)),
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(minHeight: 60),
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
                              item.product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              textAlign: TextAlign.center,
                              style: AppTextStyles.style(
                                size: 15,
                                weight: FontWeight.w800,
                                color: active
                                    ? colors.primary
                                    : colors.onSurface,
                              ),
                            ),
                            verticalSpace(2),
                            Text(
                              l10n.saleAtHomeChip(item.availableAtHome),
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
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

class _OversellWarningCard extends StatelessWidget {
  const _OversellWarningCard({
    required this.available,
    required this.onLower,
    required this.onForce,
  });

  final int available;
  final VoidCallback onLower;
  final VoidCallback onForce;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AppCard(
      backgroundColor: colors.tertiary,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                Symbols.warning_rounded,
                size: 24,
                color: colors.onSurface,
              ),
              horizontalSpaceS,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: context.text.body.copyWith(fontSize: 15),
                    children: [
                      TextSpan(
                        text: '${l10n.saleOversellWarningTitle(available)} ',
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      TextSpan(text: l10n.saleOversellWarningBody),
                    ],
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceM,
          Row(
            children: [
              if (available > 0) ...[
                Expanded(
                  child: AppButton.secondary(
                    label: l10n.saleOversellLower(available),
                    compact: true,
                    expanded: true,
                    onPressed: onLower,
                  ),
                ),
                horizontalSpaceS,
              ],
              Expanded(
                child: OutlinedButton(
                  onPressed: AppHaptics.wrap(onForce),
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 48),
                    foregroundColor: colors.onSurface,
                    side: BorderSide(
                      color: colors.outline,
                      width: context.tokens.borderWidth,
                    ),
                    shape: const RoundedRectangleBorder(
                      borderRadius: AppRadius.pillBorder,
                    ),
                  ),
                  child: Text(
                    l10n.saleOversellForce,
                    style: context.text.button.copyWith(fontSize: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _BatchAllocationRow extends StatelessWidget {
  const _BatchAllocationRow({
    required this.allocations,
    required this.canChange,
    required this.onChange,
  });

  final List<BatchAllocationPart> allocations;
  final bool canChange;
  final VoidCallback onChange;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final summary = allocations.isEmpty
        ? l10n.saleNoBatchSelected
        : allocations
              .map(
                (p) => p.isUnbackedOversell
                    ? l10n.saleUnbackedUnits(p.units)
                    : '${p.units} de T${p.batchNumber}',
              )
              .join(' + ');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4),
      child: Row(
        children: [
          AppIcon(
            Symbols.inventory_2_rounded,
            size: 22,
            color: colors.onSurface,
          ),
          horizontalSpaceS,
          Expanded(
            child: RichText(
              text: TextSpan(
                style: AppTextStyles.style(
                  size: 14,
                  weight: FontWeight.w400,
                  color: colors.onSurface,
                ),
                children: [
                  TextSpan(text: l10n.saleFromBatchesPrefix),
                  TextSpan(
                    text: summary,
                    style: const TextStyle(fontWeight: FontWeight.w800),
                  ),
                ],
              ),
            ),
          ),
          if (canChange)
            TextButton(
              onPressed: AppHaptics.wrap(onChange),
              style: TextButton.styleFrom(
                minimumSize: const Size(48, 44),
                foregroundColor: colors.onSurface,
              ),
              child: Text(
                l10n.actionChangeBatch,
                style: AppTextStyles.style(
                  size: 14,
                  weight: FontWeight.w800,
                  color: colors.onSurface,
                ).copyWith(decoration: TextDecoration.underline),
              ),
            ),
        ],
      ),
    );
  }
}

class _SaleAmountBox extends StatelessWidget {
  const _SaleAmountBox({
    required this.amountCup,
    required this.suffix,
    required this.onTap,
  });

  final int amountCup;
  final String suffix;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final locale = context.localeCode;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.sink,
      borderRadius: AppRadius.cardBorder,
      backgroundColor: colors.surface,
      borderColor: colors.outline,
      hasShadow: true,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.keyHeight56),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                MoneyFormat.groupInt(amountCup, locale: locale),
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
              Expanded(
                child: Text(
                  suffix,
                  style: context.text.button.copyWith(fontSize: 15),
                ),
              ),
              AppIcon(Symbols.edit_rounded, size: 20, color: colors.onSurface),
            ],
          ),
        ),
      ),
    );
  }
}

class _PaymentChoicePill extends StatelessWidget {
  const _PaymentChoicePill({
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
    final bg = selected ? colors.onSurface : colors.surface;
    final fg = selected ? colors.primary : colors.onSurface;

    return Pressable(
      onTap: onTap,
      effect: PressableEffect.scale,
      hasShadow: false,
      borderRadius: AppRadius.pillBorder,
      backgroundColor: bg,
      borderColor: colors.outline,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              AppIcon(icon, size: 20, color: fg),
              horizontalSpace(6),
              Text(
                label,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w700,
                  color: fg,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ProfitDeltaBadge extends StatelessWidget {
  const _ProfitDeltaBadge({required this.profitCup});

  final int profitCup;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final isNeg = profitCup < 0;

    final bg = isNeg ? colors.errorContainer : tokens.successContainer;
    final fg = isNeg ? colors.onErrorContainer : tokens.onSuccessContainer;
    final signed = MoneyFormat.signedNumber(profitCup, locale: locale);
    final label = isNeg
        ? l10n.saleProfitLoss(signed)
        : l10n.saleProfitGain(signed);

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AppIcon(
            isNeg
                ? Symbols.arrow_downward_rounded
                : Symbols.arrow_upward_rounded,
            size: 18,
            color: fg,
          ),
          horizontalSpaceXs,
          Text(
            label,
            style: AppTextStyles.style(
              size: 14,
              weight: FontWeight.w800,
              color: fg,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}
