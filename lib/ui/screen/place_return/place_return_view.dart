import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/place_return/place_return_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S65: Traer unidades de vuelta a casa o registrar pérdidas de mercadería en un lugar.
class PlaceReturnView extends StackedView<PlaceReturnViewModel> {
  const PlaceReturnView({super.key, required this.sellingPointId});

  final String sellingPointId;

  @override
  void onViewModelReady(PlaceReturnViewModel viewModel) {
    viewModel.init(sellingPointId);
  }

  @override
  Widget builder(
    BuildContext context,
    PlaceReturnViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.placeReturnTitle,
              subtitle: viewModel.placeName.isEmpty
                  ? null
                  : viewModel.placeName,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isLoading,
                hasData: !viewModel.isLoading && !viewModel.hasError,
                skeleton: const AppScreenSkeleton(showHeroCard: false),
                errorTitle: viewModel.hasError
                    ? l10n.loadingLoadErrorTitle
                    : null,
                errorBody: viewModel.hasError
                    ? l10n.loadingLoadErrorBody
                    : null,
                onRetry: viewModel.load,
                child: viewModel.lines.isEmpty
                    ? SingleChildScrollView(
                        padding: const EdgeInsets.all(AppSpacing.l16),
                        child: AppEmptyState(
                          icon: Symbols.inventory_2_rounded,
                          title: l10n.placeReturnEmptyTitle,
                          description: l10n.placeReturnEmptyBody,
                        ),
                      )
                    : ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.l16,
                          0,
                          AppSpacing.l16,
                          AppSpacing.xxl24,
                        ),
                        children: [
                          for (var i = 0; i < viewModel.lines.length; i++) ...[
                            if (i > 0) verticalSpaceM,
                            _ReturnProductCard(
                              state: viewModel.lines[i],
                              onReturnedChanged: (next) =>
                                  viewModel.setReturned(
                                    viewModel.lines[i].unitStatus.productId,
                                    next,
                                  ),
                              onLostChanged: (next) => viewModel.setLost(
                                viewModel.lines[i].unitStatus.productId,
                                next,
                              ),
                            ),
                          ],
                          verticalSpaceL,
                          IntrinsicHeight(
                            child: Row(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Expanded(
                                  child: AppCard(
                                    backgroundColor: tokens.successContainer,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.m12,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          l10n.placeReturnSummaryBack,
                                          style: context.text.help.copyWith(
                                            color: tokens.onSuccessContainer,
                                          ),
                                        ),
                                        verticalSpace(4),
                                        BumpOnChange(
                                          trigger: viewModel.totalReturned,
                                          child: Text(
                                            QuantityFormat.units(
                                              viewModel.totalReturned,
                                              unitSuffix: l10n.unitShort,
                                              locale: locale,
                                            ),
                                            style: context.text.smallFigure
                                                .copyWith(
                                                  color:
                                                      tokens.onSuccessContainer,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                horizontalSpaceS,
                                Expanded(
                                  child: AppCard(
                                    backgroundColor: viewModel.totalLost > 0
                                        ? colors.errorContainer
                                        : colors.surfaceContainerLow,
                                    padding: const EdgeInsets.all(
                                      AppSpacing.m12,
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          l10n.placeReturnSummaryLoss,
                                          style: context.text.help.copyWith(
                                            color: viewModel.totalLost > 0
                                                ? colors.onErrorContainer
                                                : colors.onSurfaceVariant,
                                          ),
                                        ),
                                        verticalSpace(4),
                                        BumpOnChange(
                                          trigger: viewModel.lossCostCup,
                                          child: Text(
                                            MoneyFormat.signedNumber(
                                              -viewModel.lossCostCup,
                                              locale: locale,
                                            ),
                                            style: context.text.smallFigure
                                                .copyWith(
                                                  color: viewModel.totalLost > 0
                                                      ? colors.onErrorContainer
                                                      : colors.onSurfaceVariant,
                                                ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            if (viewModel.lines.isNotEmpty)
              StickyBottomBar(
                child: AppButton.primary(
                  label: l10n.placeReturnConfirmCta,
                  expanded: true,
                  onPressed: viewModel.hasChanges && !viewModel.isSaving
                      ? () => _onConfirm(context, viewModel)
                      : null,
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _onConfirm(
    BuildContext context,
    PlaceReturnViewModel viewModel,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final snackText = context.l10n.placeReturnSavedSnack(viewModel.placeName);
    final res = await viewModel.confirm();
    if (res != null) {
      messenger.hideCurrentSnackBar();
      messenger.showSnackBar(SnackBar(content: Text(snackText)));
    }
  }

  @override
  PlaceReturnViewModel viewModelBuilder(BuildContext context) =>
      getIt<PlaceReturnViewModel>();
}

class _ReturnProductCard extends StatelessWidget {
  const _ReturnProductCard({
    required this.state,
    required this.onReturnedChanged,
    required this.onLostChanged,
  });

  final ReturnProductState state;
  final ValueChanged<int> onReturnedChanged;
  final ValueChanged<int> onLostChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final status = state.unitStatus;

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.l16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(status.productName, style: context.text.heading),
              ),
              BumpOnChange(
                trigger: state.stillThere,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: AppRadius.pillBorder,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Text(
                    l10n.placeReturnStillThere(state.stillThere),
                    style: context.text.chipSmall.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ),
            ],
          ),
          verticalSpaceM,
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.placeReturnReturnedLabel,
                  style: context.text.body,
                ),
              ),
              AppStepper(
                value: state.unitsReturned,
                min: 0,
                max: status.unitsThere - state.unitsLost,
                compact: true,
                keypadTitle:
                    '${status.productName} · ${l10n.placeReturnReturnedLabel}',
                onChanged: onReturnedChanged,
              ),
            ],
          ),
          verticalSpaceM,
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.placeReturnLostLabel,
                  style: context.text.body.copyWith(color: colors.error),
                ),
              ),
              AppStepper(
                value: state.unitsLost,
                min: 0,
                max: status.unitsThere - state.unitsReturned,
                compact: true,
                valueColor: colors.error,
                keypadTitle:
                    '${status.productName} · ${l10n.placeReturnLostLabel}',
                onChanged: onLostChanged,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
