import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/screen/compare_versions/compare_versions_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S44: Comparativa lado a lado de 2 a 3 versiones con ganador destacado.
class CompareVersionsView extends StackedView<CompareVersionsViewModel> {
  const CompareVersionsView({
    super.key,
    required this.productId,
    this.initialVersionIds = const [],
  });

  final String productId;
  final List<String> initialVersionIds;

  @override
  CompareVersionsViewModel viewModelBuilder(BuildContext context) =>
      getIt<CompareVersionsViewModel>();

  @override
  void onViewModelReady(CompareVersionsViewModel viewModel) =>
      viewModel.init(productId, initialVersionIds);

  @override
  Widget builder(
    BuildContext context,
    CompareVersionsViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final selected = viewModel.selectedStats;
    final winIdx = viewModel.winnerIndex;
    final winner = selected.isEmpty ? null : selected[winIdx];

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: l10n.verCompareTitle(viewModel.product?.name ?? ''),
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
                child: selected.isEmpty
                    ? const SizedBox.shrink()
                    : Column(
                        children: [
                          Expanded(
                            child: ListView(
                              padding: const EdgeInsets.fromLTRB(
                                AppSpacing.l16,
                                AppSpacing.xs4,
                                AppSpacing.l16,
                                AppSpacing.xl20,
                              ),
                              children: [
                                Wrap(
                                  spacing: AppSpacing.s8,
                                  runSpacing: AppSpacing.s8,
                                  children: [
                                    for (final s in viewModel.allStats)
                                      AppChip(
                                        label: s.summary.code,
                                        selected: viewModel.pickedIds.contains(
                                          s.summary.id,
                                        ),
                                        showCheckWhenSelected: true,
                                        onTap: () =>
                                            viewModel.togglePick(s.summary.id),
                                      ),
                                  ],
                                ),
                                verticalSpaceM,
                                _HeaderGridRow(
                                  versions: selected,
                                  winnerIndex: winIdx,
                                ),
                                verticalSpaceS,
                                _CompareMetricRow(
                                  label: l10n.verCompareRowCost,
                                  hint: l10n.verCompareRowCostHint,
                                  cells: [
                                    for (final s in selected)
                                      '${MoneyFormat.groupInt(s.todayUnitCostCup, locale: locale)} c/u',
                                  ],
                                  winnerFlags: _bestInt(
                                    selected.map((e) => e.todayUnitCostCup),
                                    lowerIsBetter: true,
                                  ),
                                ),
                                verticalSpaceS,
                                _CompareMetricRow(
                                  label: l10n.verCompareRowRating,
                                  hint: l10n.verCompareRowRatingHint,
                                  cells: [
                                    for (final s in selected)
                                      '${QuantityFormat.decimal(s.summary.averageRating, locale: locale)}/5',
                                  ],
                                  winnerFlags: _bestDouble(
                                    selected.map(
                                      (e) => e.summary.averageRating,
                                    ),
                                    lowerIsBetter: false,
                                  ),
                                ),
                                verticalSpaceS,
                                _CompareMetricRow(
                                  label: l10n.verCompareRowDefective,
                                  hint: l10n.verCompareRowDefectiveHint,
                                  cells: [
                                    for (final s in selected)
                                      '${QuantityFormat.decimal(s.defectivePercent, locale: locale)}%',
                                  ],
                                  winnerFlags: _bestDouble(
                                    selected.map((e) => e.defectivePercent),
                                    lowerIsBetter: true,
                                  ),
                                ),
                                verticalSpaceS,
                                _CompareMetricRow(
                                  label: l10n.verCompareRowSellSpeed,
                                  hint: l10n.verCompareRowSellSpeedHint,
                                  cells: [
                                    for (final s in selected)
                                      s.averageSellDays <= 0
                                          ? '—'
                                          : '${QuantityFormat.decimal(s.averageSellDays, locale: locale)} d',
                                  ],
                                  winnerFlags:
                                      selected.every(
                                        (s) => s.averageSellDays <= 0,
                                      )
                                      ? List.filled(selected.length, false)
                                      : _bestDouble(
                                          selected.map(
                                            (e) => e.averageSellDays <= 0
                                                ? 9999.0
                                                : e.averageSellDays,
                                          ),
                                          lowerIsBetter: true,
                                        ),
                                ),
                                verticalSpaceS,
                                _CompareMetricRow(
                                  label: l10n.verCompareRowNotes,
                                  hint: '',
                                  smallText: true,
                                  cells: [
                                    for (final s in selected)
                                      s.summary.lastMissedNote ?? '—',
                                  ],
                                  winnerFlags: List.filled(
                                    selected.length,
                                    false,
                                  ),
                                ),
                                if (winner != null) ...[
                                  verticalSpaceL,
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: tokens.navBand,
                                      borderRadius: AppRadius.cardBorder,
                                    ),
                                    child: Row(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        AppIcon(
                                          Symbols.emoji_events_rounded,
                                          size: 24,
                                          color: colors.primary,
                                        ),
                                        horizontalSpaceS,
                                        Expanded(
                                          child: Text(
                                            _verdictText(
                                              l10n,
                                              winner,
                                              viewModel.winsCountFor(winIdx),
                                            ),
                                            style: AppTextStyles.style(
                                              size: 15,
                                              weight: FontWeight.w600,
                                              height: 1.4,
                                              color: tokens.onNavBand,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                          if (winner != null)
                            StickyBottomBar(
                              child: AppButton.primary(
                                expanded: true,
                                icon: Symbols.local_fire_department_rounded,
                                label: l10n.prodDetailBakeCta(
                                  winner.summary.code,
                                ),
                                onPressed: viewModel.bakeWinner,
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

  String _verdictText(dynamic l10n, VersionFullStats winner, int winsCount) {
    final base = l10n.verCompareVerdict(winner.summary.code, winsCount, 4);
    final note = winner.summary.lastMissedNote;
    if (note == null || note.trim().isEmpty) return base;
    return '$base ${l10n.verCompareVerdictNote(note.toLowerCase())}';
  }

  List<bool> _bestInt(Iterable<int> values, {required bool lowerIsBetter}) {
    final list = values.toList();
    if (list.isEmpty) return const [];
    final best = list.reduce(
      (a, b) => lowerIsBetter ? (a < b ? a : b) : (a > b ? a : b),
    );
    return list.map((v) => v == best).toList();
  }

  List<bool> _bestDouble(
    Iterable<double> values, {
    required bool lowerIsBetter,
  }) {
    final list = values.toList();
    if (list.isEmpty) return const [];
    final best = list.reduce(
      (a, b) => lowerIsBetter ? (a < b ? a : b) : (a > b ? a : b),
    );
    return list.map((v) => (v - best).abs() < 0.01).toList();
  }
}

class _HeaderGridRow extends StatelessWidget {
  const _HeaderGridRow({required this.versions, required this.winnerIndex});

  final List<VersionFullStats> versions;
  final int winnerIndex;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const SizedBox(width: 78),
          for (var i = 0; i < versions.length; i++) ...[
            horizontalSpace(6),
            Expanded(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
                decoration: BoxDecoration(
                  color: i == winnerIndex ? tokens.navBand : colors.surface,
                  borderRadius: AppRadius.keyBorder,
                  border: Border.all(
                    color: colors.outline,
                    width: tokens.borderWidth,
                  ),
                ),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      versions[i].summary.code,
                      style: AppTextStyles.style(
                        size: 18,
                        weight: FontWeight.w800,
                        color: i == winnerIndex
                            ? colors.primary
                            : colors.onSurface,
                      ),
                    ),
                    Text(
                      versions[i].summary.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: AppTextStyles.style(
                        size: 11,
                        weight: FontWeight.w400,
                        color: i == winnerIndex
                            ? tokens.onNavBand
                            : colors.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _CompareMetricRow extends StatelessWidget {
  const _CompareMetricRow({
    required this.label,
    required this.hint,
    required this.cells,
    required this.winnerFlags,
    this.smallText = false,
  });

  final String label;
  final String hint;
  final List<String> cells;
  final List<bool> winnerFlags;
  final bool smallText;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 78,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  label,
                  style: AppTextStyles.style(
                    size: 13,
                    weight: FontWeight.w700,
                    color: colors.onSurface,
                  ),
                ),
                if (hint.isNotEmpty)
                  Text(
                    hint,
                    style: AppTextStyles.style(
                      size: 11,
                      weight: FontWeight.w400,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
          ),
          for (var i = 0; i < cells.length; i++) ...[
            horizontalSpace(6),
            Expanded(
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Container(
                    width: double.infinity,
                    constraints: const BoxConstraints(minHeight: 52),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: winnerFlags[i] ? colors.primary : colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: Text(
                      cells[i],
                      textAlign: TextAlign.center,
                      style: AppTextStyles.style(
                        size: smallText ? 12 : 15,
                        weight: FontWeight.w800,
                        color: winnerFlags[i]
                            ? colors.onPrimary
                            : colors.onSurface,
                        tabular: true,
                      ),
                    ),
                  ),
                  if (winnerFlags[i])
                    Positioned(
                      top: -6,
                      right: -4,
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: BoxDecoration(
                          color: tokens.navBand,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: AppIcon(
                            Symbols.check_rounded,
                            size: 13,
                            color: colors.primary,
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}
