import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/batch/models.dart';
import 'package:recetas/ui/screen/batch_events/batch_events_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S29: Cambios y percances de la tanda — 5 tarjetas activables que muestran
/// su impacto ↑/↓ en el costo por unidad y actualizan el costo real de la tanda.
class BatchEventsView extends StackedView<BatchEventsViewModel> {
  const BatchEventsView({super.key, required this.batchId});

  final String batchId;

  @override
  void onViewModelReady(BatchEventsViewModel viewModel) {
    viewModel.init(batchId);
  }

  @override
  Widget builder(
    BuildContext context,
    BatchEventsViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;
    final detail = viewModel.detail;
    final batch = detail?.batch;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.batchEventsTitle,
              subtitle: batch == null
                  ? null
                  : l10n.bakeBatchSubtitle(
                      batch.productName,
                      batch.versionCode,
                      batch.batchNumber,
                    ),
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: viewModel.hasLoaded && detail != null && batch != null,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: false,
                  rowCount: 5,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: detail == null || batch == null
                    ? const SizedBox.shrink()
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.l16,
                          AppSpacing.xs4,
                          AppSpacing.l16,
                          AppSpacing.xl20,
                        ),
                        children: [
                          Text(
                            l10n.batchEventsIntro,
                            style: context.text.help.copyWith(fontSize: 14),
                          ),
                          verticalSpaceM,
                          if (viewModel.selectedIng != null) ...[
                            _EventAccordionCard(
                              icon: Symbols.scale_rounded,
                              title: l10n.batchEventsIngTitle,
                              hint: l10n.batchEventsIngHint(
                                viewModel.selectedIng!.supplyName,
                                QuantityFormat.quantityWithUnit(
                                  viewModel.selectedIng!.quantity,
                                  viewModel.selectedIng!.unit,
                                  locale: locale,
                                ),
                              ),
                              enabled: viewModel.ingEnabled,
                              impactCup: viewModel.impactForKind(
                                BatchEventKind.ingredientDelta,
                              ),
                              onToggle: viewModel.toggleIng,
                              expandedBody: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (viewModel.ingredients.length > 1) ...[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (
                                          var i = 0;
                                          i < viewModel.ingredients.length;
                                          i++
                                        )
                                          AppChip(
                                            label: viewModel
                                                .ingredients[i]
                                                .supplyName,
                                            selected:
                                                viewModel.ingredients[i].id ==
                                                viewModel.selectedIng!.id,
                                            onTap: () =>
                                                viewModel.selectIngIndex(i),
                                          ),
                                      ],
                                    ),
                                    verticalSpaceS,
                                  ],
                                  _InlineDeltaControl(
                                    detailText: l10n.batchEventsIngDetail(
                                      viewModel.ingDelta >= 0
                                          ? l10n.batchEventsMoreWord
                                          : l10n.batchEventsLessWord,
                                      viewModel.selectedIng!.supplyName
                                          .toLowerCase(),
                                      MoneyFormat.groupInt(
                                        viewModel
                                            .selectedIng!
                                            .frozenUnitPriceCup,
                                        locale: locale,
                                      ),
                                      viewModel.selectedIng!.unit,
                                    ),
                                    valueText:
                                        '${viewModel.ingDelta >= 0 ? '+' : '−'}${QuantityFormat.decimal(viewModel.ingDelta.abs(), locale: locale)} ${viewModel.selectedIng!.unit}',
                                    onDec: () => viewModel.stepIngDelta(-1),
                                    onInc: () => viewModel.stepIngDelta(1),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceS,
                          ],
                          _EventAccordionCard(
                            icon: Symbols.local_fire_department_rounded,
                            title: l10n.batchEventsBurnedTitle,
                            hint: l10n.batchEventsBurnedHint,
                            enabled: viewModel.burnedEnabled,
                            impactCup: viewModel.impactForKind(
                              BatchEventKind.burnedLost,
                            ),
                            onToggle: viewModel.toggleBurned,
                            expandedBody: _InlineDeltaControl(
                              detailText: l10n.batchEventsBurnedDetail,
                              valueText: '${viewModel.burnedUnits} u',
                              onDec: () => viewModel.setBurnedUnits(
                                viewModel.burnedUnits - 1,
                              ),
                              onInc: () => viewModel.setBurnedUnits(
                                viewModel.burnedUnits + 1,
                              ),
                            ),
                          ),
                          verticalSpaceS,
                          _EventAccordionCard(
                            icon: Symbols.timer_rounded,
                            title: l10n.batchEventsOvenTitle,
                            hint: l10n.batchEventsOvenHint,
                            enabled: viewModel.ovenEnabled,
                            impactCup: viewModel.impactForKind(
                              BatchEventKind.extraOvenMin,
                            ),
                            onToggle: viewModel.toggleOven,
                            expandedBody: _InlineDeltaControl(
                              detailText: l10n.batchEventsOvenDetail,
                              valueText: '+${viewModel.extraOvenMin} min',
                              onDec: () => viewModel.setExtraOvenMin(
                                viewModel.extraOvenMin - 1,
                              ),
                              onInc: () => viewModel.setExtraOvenMin(
                                viewModel.extraOvenMin + 1,
                              ),
                            ),
                          ),
                          verticalSpaceS,
                          if (viewModel.selectedPriceIng != null) ...[
                            _EventAccordionCard(
                              icon: Symbols.payments_rounded,
                              title: l10n.batchEventsPriceTitle,
                              hint: l10n.batchEventsPriceHint(
                                viewModel.selectedPriceIng!.supplyName,
                                MoneyFormat.groupInt(
                                  viewModel
                                      .selectedPriceIng!
                                      .frozenUnitPriceCup,
                                  locale: locale,
                                ),
                                viewModel.selectedPriceIng!.unit,
                              ),
                              enabled: viewModel.priceEnabled,
                              impactCup: viewModel.impactForKind(
                                BatchEventKind.priceOverride,
                              ),
                              onToggle: viewModel.togglePrice,
                              expandedBody: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  if (viewModel.ingredients.length > 1) ...[
                                    Wrap(
                                      spacing: 6,
                                      runSpacing: 6,
                                      children: [
                                        for (
                                          var i = 0;
                                          i < viewModel.ingredients.length;
                                          i++
                                        )
                                          AppChip(
                                            label: viewModel
                                                .ingredients[i]
                                                .supplyName,
                                            selected:
                                                viewModel.ingredients[i].id ==
                                                viewModel.selectedPriceIng!.id,
                                            onTap: () => viewModel
                                                .selectPriceIngIndex(i),
                                          ),
                                      ],
                                    ),
                                    verticalSpaceS,
                                  ],
                                  _InlineDeltaControl(
                                    detailText: l10n.batchEventsPriceDetail(
                                      QuantityFormat.quantityWithUnit(
                                        viewModel.selectedPriceIng!.quantity,
                                        viewModel.selectedPriceIng!.unit,
                                        locale: locale,
                                      ),
                                      MoneyFormat.groupInt(
                                        viewModel.overridePriceCup,
                                        locale: locale,
                                      ),
                                      MoneyFormat.groupInt(
                                        viewModel
                                            .selectedPriceIng!
                                            .frozenUnitPriceCup,
                                        locale: locale,
                                      ),
                                    ),
                                    valueText: MoneyFormat.groupInt(
                                      viewModel.overridePriceCup,
                                      locale: locale,
                                    ),
                                    onDec: () => viewModel.setOverridePriceCup(
                                      viewModel.overridePriceCup - 10,
                                    ),
                                    onInc: () => viewModel.setOverridePriceCup(
                                      viewModel.overridePriceCup + 10,
                                    ),
                                    onTapValue: () =>
                                        _openPriceKeypad(context, viewModel),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceS,
                          ],
                          _EventAccordionCard(
                            icon: Symbols.add_circle_rounded,
                            title: l10n.batchEventsYieldTitle,
                            hint: l10n.batchEventsYieldHint(
                              viewModel.baseUnits,
                            ),
                            enabled: viewModel.yieldEnabled,
                            impactCup: viewModel.impactForKind(
                              BatchEventKind.extraYield,
                            ),
                            onToggle: viewModel.toggleYield,
                            expandedBody: _InlineDeltaControl(
                              detailText: l10n.batchEventsYieldDetail,
                              valueText: '+${viewModel.extraYieldUnits} u',
                              onDec: () => viewModel.setExtraYieldUnits(
                                viewModel.extraYieldUnits - 1,
                              ),
                              onInc: () => viewModel.setExtraYieldUnits(
                                viewModel.extraYieldUnits + 1,
                              ),
                            ),
                          ),
                          AnimatedSize(
                            duration: animations.chipReveal,
                            curve: animations.quickCurve,
                            child: viewModel.ingEnabled
                                ? Padding(
                                    padding: const EdgeInsets.only(
                                      top: AppSpacing.m12,
                                    ),
                                    child: Container(
                                      padding: const EdgeInsets.all(
                                        AppSpacing.m12,
                                      ),
                                      decoration: BoxDecoration(
                                        color: tokens.navBand,
                                        borderRadius: AppRadius.cardBorder,
                                      ),
                                      child: Row(
                                        children: [
                                          AppIcon(
                                            Symbols.library_add_rounded,
                                            size: 22,
                                            color: colors.primary,
                                          ),
                                          horizontalSpaceS,
                                          Expanded(
                                            child: Text(
                                              l10n.batchEventsRecipeBanner,
                                              style: AppTextStyles.style(
                                                size: 13,
                                                weight: FontWeight.w400,
                                                height: 1.35,
                                                color: tokens.onNavBand,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  )
                                : const SizedBox.shrink(),
                          ),
                        ],
                      ),
              ),
            ),
            if (detail != null && batch != null)
              StickyBottomBar(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _LiveUnitCostFooterCard(
                      viewModel: viewModel,
                      locale: locale,
                    ),
                    verticalSpaceS,
                    AppButton.primary(
                      label: l10n.batchEventsSaveCount(
                        viewModel.activeChangesCount,
                      ),
                      icon: Symbols.check_rounded,
                      expanded: true,
                      onPressed: viewModel.busy('batch_events_save')
                          ? null
                          : () => _handleSave(context, viewModel),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPriceKeypad(
    BuildContext context,
    BatchEventsViewModel viewModel,
  ) async {
    final ing = viewModel.selectedPriceIng;
    if (ing == null) return;
    final entered = await showNumericKeypadSheet(
      context,
      initialValue: viewModel.overridePriceCup,
      title: ing.supplyName,
      suffix: 'CUP / ${ing.unit}',
    );
    if (entered != null && entered > 0) {
      viewModel.setOverridePriceCup(entered);
    }
  }

  Future<void> _handleSave(
    BuildContext context,
    BatchEventsViewModel viewModel,
  ) async {
    final ok = await viewModel.save();
    if (!ok || !context.mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(context.l10n.batchEventsSavedSnack)));
  }

  @override
  BatchEventsViewModel viewModelBuilder(BuildContext context) =>
      getIt<BatchEventsViewModel>();
}

class _EventAccordionCard extends StatelessWidget {
  const _EventAccordionCard({
    required this.icon,
    required this.title,
    required this.hint,
    required this.enabled,
    required this.impactCup,
    required this.onToggle,
    required this.expandedBody,
  });

  final IconData icon;
  final String title;
  final String hint;
  final bool enabled;
  final double impactCup;
  final VoidCallback onToggle;
  final Widget expandedBody;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final locale = context.localeCode;

    final isUp = impactCup > 0.05;
    final isDown = impactCup < -0.05;
    final badgeBg = isUp
        ? colors.errorContainer
        : (isDown ? tokens.successContainer : colors.surface);
    final badgeFg = isUp
        ? colors.onErrorContainer
        : (isDown ? tokens.onSuccessContainer : colors.onSurface);
    final badgeText = isUp
        ? '↑ +${QuantityFormat.decimal(impactCup, locale: locale)}'
        : (isDown
              ? '↓ −${QuantityFormat.decimal(impactCup.abs(), locale: locale)}'
              : l10n.batchEventsDeltaSame);

    return AnimatedContainer(
      duration: animations.quick,
      curve: animations.quickCurve,
      decoration: BoxDecoration(
        color: enabled ? colors.surface : colors.surfaceContainerLow,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
        boxShadow: enabled ? [tokens.hardShadow] : null,
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            onTap: AppHaptics.wrap(onToggle),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              child: Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: colors.surface,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Center(
                      child: AppIcon(icon, size: 22, color: colors.onSurface),
                    ),
                  ),
                  horizontalSpaceS,
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: AppTextStyles.style(
                            size: 15,
                            weight: FontWeight.w700,
                            color: colors.onSurface,
                          ),
                        ),
                        Text(hint, style: context.text.help),
                      ],
                    ),
                  ),
                  if (enabled) ...[
                    horizontalSpaceXs,
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: badgeBg,
                        borderRadius: AppRadius.pillBorder,
                        border: Border.all(
                          color: colors.outline,
                          width: tokens.borderWidth,
                        ),
                      ),
                      child: Text(
                        badgeText,
                        style: AppTextStyles.style(
                          size: 12,
                          weight: FontWeight.w800,
                          color: badgeFg,
                          tabular: true,
                        ),
                      ),
                    ),
                  ],
                  horizontalSpaceS,
                  _InkSwitch(value: enabled),
                ],
              ),
            ),
          ),
          AnimatedSize(
            duration: animations.chipReveal,
            curve: animations.quickCurve,
            alignment: Alignment.topCenter,
            child: enabled
                ? Padding(
                    padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                    child: expandedBody,
                  )
                : const SizedBox.shrink(),
          ),
        ],
      ),
    );
  }
}

class _InkSwitch extends StatelessWidget {
  const _InkSwitch({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    return AnimatedContainer(
      duration: animations.quick,
      curve: animations.quickCurve,
      width: 44,
      height: 26,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: value ? tokens.navBand : colors.surface,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      alignment: value ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        width: 18,
        height: 18,
        decoration: BoxDecoration(
          color: value ? colors.primary : colors.onSurface,
          shape: BoxShape.circle,
        ),
      ),
    );
  }
}

class _InlineDeltaControl extends StatelessWidget {
  const _InlineDeltaControl({
    required this.detailText,
    required this.valueText,
    required this.onDec,
    required this.onInc,
    this.onTapValue,
  });

  final String detailText;
  final String valueText;
  final VoidCallback onDec;
  final VoidCallback onInc;
  final VoidCallback? onTapValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Row(
      children: [
        Expanded(
          child: Text(
            detailText,
            style: context.text.help.copyWith(fontSize: 13),
          ),
        ),
        horizontalSpaceS,
        Pressable(
          onTap: onDec,
          effect: PressableEffect.scale,
          hasShadow: false,
          borderRadius: AppRadius.pillBorder,
          backgroundColor: colors.surface,
          borderColor: colors.outline,
          semanticLabel: l10n.actionDecrease,
          child: const SizedBox(
            width: 44,
            height: 44,
            child: Center(child: AppIcon(Symbols.remove_rounded, size: 20)),
          ),
        ),
        GestureDetector(
          onTap: AppHaptics.wrap(onTapValue),
          child: ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 68),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6),
              child: Text(
                valueText,
                textAlign: TextAlign.center,
                style:
                    AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w800,
                      color: colors.onSurface,
                      tabular: true,
                    ).copyWith(
                      decoration: onTapValue != null
                          ? TextDecoration.underline
                          : TextDecoration.none,
                      decorationThickness: tokens.borderWidth,
                    ),
              ),
            ),
          ),
        ),
        Pressable(
          onTap: onInc,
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
    );
  }
}

class _LiveUnitCostFooterCard extends StatelessWidget {
  const _LiveUnitCostFooterCard({
    required this.viewModel,
    required this.locale,
  });

  final BatchEventsViewModel viewModel;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final delta = viewModel.unitCostDeltaRounded;
    final bg = delta > 0
        ? colors.errorContainer
        : (delta < 0 ? tokens.successContainer : colors.surface);
    final fg = delta > 0
        ? colors.onErrorContainer
        : (delta < 0 ? tokens.onSuccessContainer : colors.onSurface);
    final deltaLabel = delta == 0
        ? l10n.batchEventsDeltaSame
        : l10n.batchEventsDeltaUnit(
            MoneyFormat.signedNumber(delta, locale: locale),
          );
    final gain = viewModel.productPriceCup - viewModel.projectedUnitCostRounded;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.cardBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.batchEventsUnitCostLabel,
                      style: context.text.help.copyWith(fontSize: 12),
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          MoneyFormat.groupInt(
                            viewModel.baseUnitCostRounded,
                            locale: locale,
                          ),
                          style:
                              AppTextStyles.style(
                                size: 16,
                                weight: FontWeight.w700,
                                color: colors.onSurfaceVariant,
                                tabular: true,
                              ).copyWith(
                                decoration: delta != 0
                                    ? TextDecoration.lineThrough
                                    : TextDecoration.none,
                              ),
                        ),
                        horizontalSpaceXs,
                        AppIcon(
                          Symbols.arrow_forward_rounded,
                          size: 16,
                          color: colors.onSurface,
                        ),
                        horizontalSpaceXs,
                        Text(
                          MoneyFormat.groupInt(
                            viewModel.projectedUnitCostRounded,
                            locale: locale,
                          ),
                          style: AppTextStyles.style(
                            size: 28,
                            weight: FontWeight.w800,
                            height: 1.0,
                            color: colors.onSurface,
                            tabular: true,
                          ),
                        ),
                        horizontalSpaceXs,
                        Text(
                          'CUP c/u',
                          style: AppTextStyles.style(
                            size: 13,
                            weight: FontWeight.w800,
                            color: colors.onSurface,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: AppRadius.pillBorder,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (delta != 0)
                      AppIcon(
                        delta > 0
                            ? Symbols.arrow_upward_rounded
                            : Symbols.arrow_downward_rounded,
                        size: 16,
                        color: fg,
                      ),
                    Text(
                      deltaLabel,
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w800,
                        color: fg,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpace(4),
          Text(
            l10n.batchEventsSummarySentence(
              MoneyFormat.groupInt(
                viewModel.projectedTotalCostCup,
                locale: locale,
              ),
              viewModel.projectedGoodUnits,
              MoneyFormat.groupInt(viewModel.productPriceCup, locale: locale),
              MoneyFormat.signedNumber(gain, locale: locale),
            ),
            style: AppTextStyles.style(
              size: 13,
              weight: FontWeight.w400,
              height: 1.35,
              color: colors.onSurface,
              tabular: true,
            ),
          ),
        ],
      ),
    );
  }
}
