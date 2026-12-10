import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/ui/screen/alerts_advice/alerts_advice_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S11: Pantalla de Avisos y consejos ordenada por urgencia.
class AlertsAdviceView extends StackedView<AlertsAdviceViewModel> {
  const AlertsAdviceView({super.key});

  @override
  AlertsAdviceViewModel viewModelBuilder(BuildContext context) =>
      getIt<AlertsAdviceViewModel>();

  @override
  void onViewModelReady(AlertsAdviceViewModel viewModel) => viewModel.init();

  @override
  Widget builder(
    BuildContext context,
    AlertsAdviceViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;

    final subtitle = viewModel.hasLoaded
        ? l10n.alertsPendingCount(viewModel.totalCount)
        : null;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: l10n.alertsTitle,
              subtitle: subtitle,
              onBack: viewModel.goBack,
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
                child: AppCroissantRefresh(
                  onRefresh: viewModel.load,
                  child: viewModel.totalCount == 0
                      ? SingleChildScrollView(
                          padding: const EdgeInsets.all(AppSpacing.l16),
                          child: AppEmptyState(
                            framed: true,
                            icon: Symbols.check_circle_rounded,
                            badgeColor: colors.secondaryContainer,
                            title: l10n.alertsEmptyTitle,
                            description: l10n.alertsEmptyBody,
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l16,
                            AppSpacing.xs4,
                            AppSpacing.l16,
                            AppSpacing.xxxl32,
                          ),
                          children: [
                            if (viewModel.todayAlerts.isNotEmpty) ...[
                              SectionLabel(l10n.alertsGroupToday),
                              verticalSpaceS,
                              for (final alert in viewModel.todayAlerts) ...[
                                _DetailedAlertCard(
                                  alert: alert,
                                  onTap: () => viewModel.openAlert(alert),
                                  onDismiss: () =>
                                      viewModel.dismissAlert(alert.key),
                                ),
                                verticalSpaceS,
                              ],
                              verticalSpaceM,
                            ],
                            if (viewModel.tipAlerts.isNotEmpty) ...[
                              SectionLabel(l10n.alertsGroupTips),
                              verticalSpaceS,
                              for (final alert in viewModel.tipAlerts) ...[
                                _DetailedAlertCard(
                                  alert: alert,
                                  onTap: () => viewModel.openAlert(alert),
                                  onDismiss: () =>
                                      viewModel.dismissAlert(alert.key),
                                ),
                                verticalSpaceS,
                              ],
                              verticalSpaceM,
                            ],
                            if (viewModel.shoppingAlerts.isNotEmpty) ...[
                              SectionLabel(l10n.alertsGroupShopping),
                              verticalSpaceS,
                              for (final alert in viewModel.shoppingAlerts) ...[
                                _DetailedAlertCard(
                                  alert: alert,
                                  onTap: () => viewModel.openAlert(alert),
                                  onDismiss: () =>
                                      viewModel.dismissAlert(alert.key),
                                ),
                                verticalSpaceS,
                              ],
                              verticalSpaceM,
                            ],
                            if (viewModel.priceAlerts.isNotEmpty) ...[
                              SectionLabel(l10n.alertsGroupPrices),
                              verticalSpaceS,
                              for (final alert in viewModel.priceAlerts) ...[
                                _DetailedAlertCard(
                                  alert: alert,
                                  onTap: () => viewModel.openAlert(alert),
                                  onDismiss: () =>
                                      viewModel.dismissAlert(alert.key),
                                ),
                                verticalSpaceS,
                              ],
                            ],
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DetailedAlertCard extends StatelessWidget {
  const _DetailedAlertCard({
    required this.alert,
    required this.onTap,
    required this.onDismiss,
  });

  final DashboardAlert alert;
  final VoidCallback onTap;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    final bg = switch (alert.kind) {
      DashboardAlertKind.freshness ||
      DashboardAlertKind.lowStock => colors.tertiary,
      DashboardAlertKind.collection ||
      DashboardAlertKind.pendingQc => colors.secondaryContainer,
      DashboardAlertKind.priceTip => colors.surface,
    };
    final fg = switch (alert.kind) {
      DashboardAlertKind.freshness ||
      DashboardAlertKind.lowStock => colors.onTertiary,
      DashboardAlertKind.collection ||
      DashboardAlertKind.pendingQc => colors.onSecondaryContainer,
      DashboardAlertKind.priceTip => colors.onSurface,
    };
    final icon = switch (alert.kind) {
      DashboardAlertKind.freshness => Symbols.schedule_rounded,
      DashboardAlertKind.collection => Symbols.storefront_rounded,
      DashboardAlertKind.pendingQc => Symbols.fact_check_rounded,
      DashboardAlertKind.priceTip => Symbols.trending_up_rounded,
      DashboardAlertKind.lowStock => Symbols.inventory_2_rounded,
    };
    final actionLabel = switch (alert.actionKind) {
      DashboardAlertAction.reviewBatch => l10n.alertsActionReview,
      DashboardAlertAction.settlePlace => l10n.alertsActionSettle,
      DashboardAlertAction.openCalculator => l10n.alertsActionCalculator,
      DashboardAlertAction.deliverPlace => l10n.alertsActionDeliver,
      DashboardAlertAction.openPurchase => l10n.alertsActionSupply,
      DashboardAlertAction.openShoppingList => l10n.alertsActionShoppingList,
    };

    return AppCard(
      backgroundColor: bg,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(icon, size: 22, color: fg),
              horizontalSpaceS,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w400,
                      height: 1.4,
                      color: fg,
                    ),
                    children: [
                      TextSpan(
                        text: alert.lead,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (alert.body.isNotEmpty)
                        TextSpan(text: ' ${alert.body}'),
                    ],
                  ),
                ),
              ),
              AppIconButton(
                icon: Symbols.close_rounded,
                iconSize: 18,
                semanticLabel: l10n.actionClose,
                onPressed: onDismiss,
              ),
            ],
          ),
          if (alert.why.isNotEmpty) ...[
            verticalSpace(6),
            Text(
              alert.why,
              style: AppTextStyles.style(
                size: 13,
                weight: FontWeight.w600,
                height: 1.35,
                color: fg,
              ),
            ),
          ],
          verticalSpaceM,
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton.secondary(
              label: actionLabel,
              compact: true,
              icon: Symbols.arrow_forward_rounded,
              onPressed: onTap,
            ),
          ),
        ],
      ),
    );
  }
}
