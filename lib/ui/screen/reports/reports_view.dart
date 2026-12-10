import 'package:flutter/material.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/ui/screen/reports/reports_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S12: Pantalla de Reportes con explicación Ganancia real vs Bolsillo y desgloses.
class ReportsView extends StackedView<ReportsViewModel> {
  const ReportsView({super.key});

  @override
  ReportsViewModel viewModelBuilder(BuildContext context) =>
      getIt<ReportsViewModel>();

  @override
  void onViewModelReady(ReportsViewModel viewModel) => viewModel.init();

  @override
  Widget builder(
    BuildContext context,
    ReportsViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final snap = viewModel.snapshot;

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(title: l10n.reportsTitle, onBack: viewModel.goBack),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l16),
              child: AppSegmentedControl<ReportPeriod>(
                selected: viewModel.period,
                expanded: true,
                onChanged: viewModel.setPeriod,
                options: [
                  AppChipOption(
                    value: ReportPeriod.week,
                    label: l10n.reportsThisWeek,
                  ),
                  AppChipOption(
                    value: ReportPeriod.month,
                    label: l10n.reportsThisMonth,
                  ),
                  AppChipOption(
                    value: ReportPeriod.previousMonth,
                    label: l10n.reportsLastMonth,
                  ),
                ],
              ),
            ),
            verticalSpaceM,
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy,
                hasData: viewModel.hasLoaded,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: true,
                  rowCount: 3,
                ),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: snap == null
                    ? const SizedBox.shrink()
                    : AppCroissantRefresh(
                        onRefresh: viewModel.load,
                        child: ListView(
                          padding: const EdgeInsets.fromLTRB(
                            AppSpacing.l16,
                            0,
                            AppSpacing.l16,
                            AppSpacing.xxxl32,
                          ),
                          children: [
                            AppCard(
                              variant: AppCardVariant.hero,
                              elevated: true,
                              padding: const EdgeInsets.fromLTRB(
                                18,
                                16,
                                18,
                                16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  Text(
                                    l10n.moneyRealProfit,
                                    style: AppTextStyles.style(
                                      size: 13,
                                      weight: FontWeight.w700,
                                      color: colors.onPrimary,
                                    ),
                                  ),
                                  verticalSpaceXs,
                                  SignedMoney(amountCup: snap.realProfitCup),
                                  verticalSpaceM,
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 10,
                                    ),
                                    decoration: BoxDecoration(
                                      color: colors.surface,
                                      borderRadius: AppRadius.keyBorder,
                                      border: Border.all(
                                        color: colors.outline,
                                        width: tokens.borderWidth,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.stretch,
                                      children: [
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              l10n.moneyPocket,
                                              style: AppTextStyles.style(
                                                size: 14,
                                                weight: FontWeight.w700,
                                                color: colors.onSurface,
                                              ),
                                            ),
                                            MoneyPill(
                                              amountCup: snap.pocketCup,
                                              outlined: false,
                                            ),
                                          ],
                                        ),
                                        const AppDivider(height: 16),
                                        Text(
                                          l10n.reportsCompareExplainTitle,
                                          style: AppTextStyles.style(
                                            size: 13,
                                            weight: FontWeight.w800,
                                            color: colors.onSurface,
                                          ),
                                        ),
                                        verticalSpace(4),
                                        Text(
                                          l10n.reportsRealExplain,
                                          style: context.text.help,
                                        ),
                                        verticalSpace(2),
                                        Text(
                                          l10n.reportsPocketExplain,
                                          style: context.text.help,
                                        ),
                                        verticalSpace(4),
                                        Text(
                                          snap.pocketTone ==
                                                  PocketTone.marginLoss
                                              ? l10n.reportsDiffLoss
                                              : l10n.reportsDiffHealthy,
                                          style: AppTextStyles.style(
                                            size: 12,
                                            weight: FontWeight.w700,
                                            color:
                                                snap.pocketTone ==
                                                    PocketTone.marginLoss
                                                ? colors.error
                                                : tokens.onSuccessContainer,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            verticalSpaceL,
                            AppSegmentedControl<ReportBreakdownBy>(
                              selected: viewModel.breakdownBy,
                              expanded: true,
                              onChanged: viewModel.setBreakdownBy,
                              options: [
                                AppChipOption(
                                  value: ReportBreakdownBy.product,
                                  label: l10n.reportsByProduct,
                                ),
                                AppChipOption(
                                  value: ReportBreakdownBy.batch,
                                  label: l10n.reportsByBatch,
                                ),
                                AppChipOption(
                                  value: ReportBreakdownBy.place,
                                  label: l10n.reportsByPlace,
                                ),
                              ],
                            ),
                            verticalSpaceM,
                            if (viewModel.activeRows.isEmpty)
                              AppCard(
                                padding: const EdgeInsets.all(16),
                                child: Text(
                                  l10n.reportsEmptySection,
                                  style: context.text.help,
                                  textAlign: TextAlign.center,
                                ),
                              )
                            else
                              for (final row in viewModel.activeRows) ...[
                                _BreakdownRowCard(row: row),
                                verticalSpaceS,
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

class _BreakdownRowCard extends StatelessWidget {
  const _BreakdownRowCard({required this.row});

  final ReportBreakdownRow row;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final barColor = (row.profitCup < 0 || row.isLossSummary)
        ? colors.error
        : tokens.onSuccessContainer;

    return AppCard(
      padding: const EdgeInsets.all(14),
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
                      row.title,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w800,
                        color: colors.onSurface,
                      ),
                    ),
                    verticalSpace(2),
                    Text(row.subtitle, style: context.text.help),
                  ],
                ),
              ),
              horizontalSpaceS,
              MoneyPill(amountCup: row.profitCup, outlined: false),
            ],
          ),
          verticalSpaceS,
          ClipRRect(
            borderRadius: AppRadius.pillBorder,
            child: Container(
              height: 8,
              color: colors.secondaryContainer,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                duration: animations.progressFill,
                curve: animations.standardCurve,
                widthFactor: row.ratio.clamp(0.05, 1.0),
                child: Container(
                  decoration: BoxDecoration(
                    color: barColor,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
