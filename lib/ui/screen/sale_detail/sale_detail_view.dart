import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/commerce/models.dart';
import 'package:recetas/ui/screen/sale_detail/sale_detail_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S33: Detalle de venta — muestra resumen, ganancia real y tandas FIFO de origen;
/// permite editar unidades/precio in-place o borrar con confirmación y Deshacer.
class SaleDetailView extends StackedView<SaleDetailViewModel> {
  const SaleDetailView({super.key, required this.saleOrGroupId});

  final String saleOrGroupId;

  @override
  void onViewModelReady(SaleDetailViewModel viewModel) {
    viewModel.init(saleOrGroupId);
  }

  @override
  Widget builder(
    BuildContext context,
    SaleDetailViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final detail = viewModel.detail;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: viewModel.isEditing
                  ? l10n.saleDetailEditTitle
                  : l10n.saleDetailTitle,
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: viewModel.isDeleted
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppSpacing.xxl24),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            AppIcon(
                              Symbols.delete_rounded,
                              size: 44,
                              color: colors.onSurfaceVariant,
                            ),
                            verticalSpaceM,
                            Text(
                              l10n.saleDetailDeletedTitle,
                              style: context.text.title,
                            ),
                            verticalSpaceXs,
                            Text(
                              l10n.saleDetailDeletedBody(
                                viewModel.deletedUnitsCount,
                              ),
                              textAlign: TextAlign.center,
                              style: context.text.help.copyWith(fontSize: 15),
                            ),
                          ],
                        ),
                      ),
                    )
                  : AppDelayedLoader(
                      isLoading: viewModel.isBusy,
                      hasData: viewModel.hasLoaded && detail != null,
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
                      child: detail == null
                          ? const SizedBox.shrink()
                          : ListView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.l16,
                                AppSpacing.xs4,
                                AppSpacing.l16,
                                AppSpacing.xl20,
                              ),
                              children: [
                                _SaleSummaryCard(
                                  detail: detail,
                                  viewModel: viewModel,
                                  locale: locale,
                                ),
                                if (viewModel.isEditing) ...[
                                  verticalSpaceM,
                                  Padding(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    child: Text(
                                      l10n.saleDetailEditHint,
                                      style: context.text.help,
                                    ),
                                  ),
                                ],
                              ],
                            ),
                    ),
            ),
            if (detail != null && !viewModel.isDeleted)
              StickyBottomBar(
                child: viewModel.isEditing
                    ? Row(
                        children: [
                          AppButton.secondary(
                            label: l10n.actionCancel,
                            onPressed: viewModel.cancelEdit,
                          ),
                          horizontalSpaceS,
                          Expanded(
                            child: AppButton.primary(
                              label: l10n.saleDetailSaveEditCta,
                              icon: Symbols.check_rounded,
                              expanded: true,
                              onPressed: viewModel.busy('sale_detail_save')
                                  ? null
                                  : () => _handleSaveEdit(context, viewModel),
                            ),
                          ),
                        ],
                      )
                    : Row(
                        children: [
                          Expanded(
                            child: AppButton.danger(
                              expanded: true,
                              label: l10n.saleDetailDeleteCta,
                              icon: Symbols.delete_rounded,
                              onPressed: () =>
                                  _confirmDelete(context, viewModel),
                            ),
                          ),
                          if (viewModel.canEdit) ...[
                            horizontalSpaceS,
                            Expanded(
                              child: AppButton.primary(
                                label: l10n.saleDetailEditCta,
                                icon: Symbols.edit_rounded,
                                expanded: true,
                                onPressed: viewModel.startEdit,
                              ),
                            ),
                          ],
                        ],
                      ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _handleSaveEdit(
    BuildContext context,
    SaleDetailViewModel viewModel,
  ) async {
    final updatedAmount = await viewModel.saveEdit();
    if (updatedAmount == null || !context.mounted) return;
    final formatted = MoneyFormat.groupInt(
      updatedAmount,
      locale: context.localeCode,
    );
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(context.l10n.saleDetailUpdatedSnack(formatted))),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    SaleDetailViewModel viewModel,
  ) async {
    final detail = viewModel.detail;
    if (detail == null) return;
    final l10n = context.l10n;
    final formatted = MoneyFormat.groupInt(
      detail.totalAmountCup,
      locale: context.localeCode,
    );

    final confirmed = await showAppConfirmSheet(
      context,
      title: l10n.saleDetailDeleteConfirmTitle,
      message: l10n.saleDetailDeleteConfirmBody(detail.totalUnits, formatted),
      cancelLabel: l10n.saleDetailDeleteKeep,
      confirmLabel: l10n.saleDetailDeleteConfirm,
      destructive: true,
    );
    if (!confirmed || !context.mounted) return;

    final deleted = await viewModel.deleteSale();
    if (!deleted || !context.mounted) return;

    showUndoSnack(
      context,
      message: l10n.saleDetailDeletedSnack,
      onUndo: viewModel.undoDelete,
    );
  }

  @override
  SaleDetailViewModel viewModelBuilder(BuildContext context) =>
      getIt<SaleDetailViewModel>();
}

class _SaleSummaryCard extends StatelessWidget {
  const _SaleSummaryCard({
    required this.detail,
    required this.viewModel,
    required this.locale,
  });

  final SaleDetail detail;
  final SaleDetailViewModel viewModel;
  final String locale;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final payMethod = viewModel.isEditing
        ? viewModel.editPaymentMethod
        : detail.paymentMethod;
    final payIcon = payMethod == PaymentMethod.transfer
        ? Symbols.phone_iphone_rounded
        : Symbols.payments_rounded;
    final payLabel = payMethod == PaymentMethod.transfer
        ? l10n.salePayTransfer.toLowerCase()
        : l10n.salePayCash.toLowerCase();

    final dt = detail.soldAt;
    final whenText =
        '${dt.day}/${dt.month} ${dt.hour}:${dt.minute.toString().padLeft(2, '0')}';

    final headerTitle = detail.isMixed
        ? l10n.saleDetailMixedHeader(detail.totalUnits)
        : '${viewModel.isEditing ? viewModel.editUnits : detail.totalUnits} ${detail.lines.first.productName.toLowerCase()}';

    final profit = viewModel.displayProfitCup;
    final isNeg = profit < 0;

    final batchSummary = detail.lines
        .expand((l) => l.slices)
        .map((s) => '${s.units} de T${s.batchNumber}')
        .join(' + ');

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Center(
                  child: AppIcon(payIcon, size: 24, color: colors.onPrimary),
                ),
              ),
              horizontalSpaceM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      headerTitle,
                      style: AppTextStyles.style(
                        size: 20,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    Text(
                      l10n.saleDetailMeta(whenText, payLabel),
                      style: context.text.help,
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceM,
          if (!viewModel.isEditing) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text(l10n.saleDetailCameIn, style: context.text.body),
                Text(
                  MoneyFormat.cup(detail.totalAmountCup, locale: locale),
                  style: AppTextStyles.style(
                    size: 26,
                    weight: FontWeight.w800,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
              ],
            ),
            if (!detail.isMixed && detail.lines.isNotEmpty) ...[
              verticalSpaceXs,
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(l10n.saleDetailPrice, style: context.text.body),
                  Text(
                    l10n.saleDetailPerUnit(
                      MoneyFormat.groupInt(
                        detail.lines.first.unitPriceCup,
                        locale: locale,
                      ),
                    ),
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w800,
                      color: colors.onSurface,
                      tabular: true,
                    ),
                  ),
                ],
              ),
            ],
            if (detail.isMixed) ...[
              verticalSpaceS,
              for (final line in detail.lines) ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${line.units} ${line.productName.toLowerCase()}',
                          style: context.text.body,
                        ),
                      ),
                      Text(
                        MoneyFormat.cup(line.totalAmountCup, locale: locale),
                        style: AppTextStyles.style(
                          size: 15,
                          weight: FontWeight.w700,
                          color: colors.onSurface,
                          tabular: true,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ] else ...[
            AppStepper(
              label: l10n.saleDetailUnitsLabel,
              value: viewModel.editUnits,
              min: 1,
              max: 9999,
              keypadTitle: l10n.saleDetailUnitsLabel,
              keypadSuffix: l10n.unitShort,
              onChanged: viewModel.setEditUnits,
            ),
            verticalSpaceM,
            AppStepper(
              label: l10n.saleDetailUnitPriceLabel,
              value: viewModel.editUnitPriceCup,
              min: 5,
              max: 999999,
              step: 5,
              keypadTitle: l10n.saleDetailUnitPriceLabel,
              keypadSuffix: 'CUP',
              onChanged: viewModel.setEditUnitPrice,
            ),
            verticalSpaceM,
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(l10n.saleDetailTotalLabel, style: context.text.body),
                Text(
                  MoneyFormat.cup(viewModel.displayAmountCup, locale: locale),
                  style: AppTextStyles.style(
                    size: 22,
                    weight: FontWeight.w800,
                    color: colors.onSurface,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ],
          const AppDivider(height: AppSpacing.xxl24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(l10n.saleDetailYouEarned, style: context.text.body),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: isNeg
                      ? colors.errorContainer
                      : tokens.successContainer,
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
                      isNeg
                          ? Symbols.arrow_downward_rounded
                          : Symbols.arrow_upward_rounded,
                      size: 16,
                      color: isNeg
                          ? colors.onErrorContainer
                          : tokens.onSuccessContainer,
                    ),
                    horizontalSpace(2),
                    Text(
                      MoneyFormat.signedNumber(profit, locale: locale),
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w800,
                        color: isNeg
                            ? colors.onErrorContainer
                            : tokens.onSuccessContainer,
                        tabular: true,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceM,
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(
                Symbols.inventory_2_rounded,
                size: 18,
                color: colors.onSurfaceVariant,
              ),
              horizontalSpaceS,
              Expanded(
                child: Text(
                  l10n.saleDetailFromBatches(batchSummary),
                  style: context.text.help,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
