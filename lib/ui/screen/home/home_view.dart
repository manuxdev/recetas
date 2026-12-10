import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/dashboard/models.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/home/home_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S10: Pantalla principal "¿Gané plata?" conectada en vivo a SQLite.
class HomeView extends StackedView<HomeViewModel> {
  const HomeView({super.key});

  @override
  void onViewModelReady(HomeViewModel viewModel) {
    viewModel.init();
  }

  @override
  Widget builder(BuildContext context, HomeViewModel viewModel, Widget? child) {
    final colors = context.colors;
    final snap = viewModel.snapshot;
    final bottomPadding = HangingTagNavBar.scrollBottomClearance(context);

    return SafeArea(
      bottom: false,
      child: AppCroissantRefresh(
        onRefresh: viewModel.load,
        child: SingleChildScrollView(
          padding: EdgeInsets.fromLTRB(
            AppSpacing.l16,
            AppSpacing.s8,
            AppSpacing.l16,
            bottomPadding,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _buildHeader(context, viewModel, snap),
              verticalSpaceM,
              AppDelayedLoader(
                isLoading: snap == null || viewModel.busy('home_load'),
                hasData: snap != null,
                skeleton: const AppScreenSkeleton(padding: EdgeInsets.zero),
                child: snap == null
                    ? const SizedBox.shrink()
                    : (!snap.hasAnyBatches
                          ? _buildFirstTimeBody(context, viewModel)
                          : _buildActiveDashboard(
                              context,
                              viewModel,
                              snap,
                              colors,
                            )),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    HomeViewModel viewModel,
    DashboardSnapshot? snap,
  ) {
    final l10n = context.l10n;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? l10n.homeGreetingMorning
        : (hour < 19 ? l10n.homeGreetingAfternoon : l10n.homeGreetingEvening);

    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                greeting,
                style: AppTextStyles.style(
                  size: 13,
                  weight: FontWeight.w700,
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              Text(l10n.homeQuestionTitle, style: context.text.title),
            ],
          ),
        ),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            GuideShowcase(
              showcaseKey: GuideKeys.homeAlerts,
              title: l10n.guideHomeAlertsTitle,
              description: l10n.guideHomeAlertsBody,
              targetBorderRadius: AppRadius.pillBorder,
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  AppIconButton(
                    icon: Symbols.notifications_rounded,
                    semanticLabel: l10n.alertsTitle,
                    onPressed: viewModel.openAlerts,
                  ),
                  if (snap != null && snap.alerts.isNotEmpty)
                    Positioned(
                      top: -2,
                      right: -2,
                      child: IgnorePointer(
                        child: BumpOnChange(
                          trigger: snap.alerts.length,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 1,
                            ),
                            decoration: BoxDecoration(
                              color: context.colors.tertiary,
                              borderRadius: AppRadius.pillBorder,
                              border: Border.all(
                                color: context.colors.outline,
                                width: 1.2,
                              ),
                            ),
                            child: Text(
                              '${snap.alerts.length}',
                              style: AppTextStyles.style(
                                size: 10,
                                weight: FontWeight.w800,
                                color: context.colors.onTertiary,
                                tabular: true,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            ),
            horizontalSpaceS,
            GuideShowcase(
              showcaseKey: GuideKeys.homeSettings,
              title: l10n.guideHomeSettingsTitle,
              description: l10n.guideHomeSettingsBody,
              targetBorderRadius: AppRadius.pillBorder,
              child: AppIconButton(
                icon: Symbols.settings_rounded,
                semanticLabel: l10n.settingsTitle,
                onPressed: viewModel.openSettings,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildFirstTimeBody(BuildContext context, HomeViewModel viewModel) {
    final l10n = context.l10n;
    final colors = context.colors;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        AppEmptyState(
          framed: false,
          icon: Symbols.bakery_dining_rounded,
          badgeColor: colors.tertiary,
          title: l10n.emptyHomeTitle,
          description: l10n.emptyHomeBody,
          actionLabel: l10n.emptyHomeCta,
          actionIcon: Symbols.local_fire_department_rounded,
          onAction: viewModel.openBakeFlow,
        ),
        verticalSpaceS,
        Text(l10n.homeBeforeBakeTitle, style: context.text.heading),
        verticalSpaceS,
        _SetupRow(
          icon: Symbols.shopping_basket_rounded,
          title: l10n.homeSetupSuppliesTitle,
          subtitle: l10n.homeSetupSuppliesSub,
          onTap: viewModel.openQuickPurchase,
        ),
        verticalSpaceS,
        _SetupRow(
          icon: Symbols.menu_book_rounded,
          title: l10n.homeSetupRecipesTitle,
          subtitle: l10n.homeSetupRecipesSub,
          onTap: viewModel.openNewRecipe,
        ),
      ],
    );
  }

  Widget _buildActiveDashboard(
    BuildContext context,
    HomeViewModel viewModel,
    DashboardSnapshot snap,
    ColorScheme colors,
  ) {
    final l10n = context.l10n;
    final locale = context.localeCode;
    final usdString = MoneyFormat.approxUsd(
      snap.realProfitCup,
      rate: snap.usdRate,
      locale: locale,
      signed: true,
    );
    final pocketNote = switch (snap.pocketTone) {
      PocketTone.stockInvestment => l10n.homePocketNoteStock,
      PocketTone.marginLoss => l10n.homePocketNoteLoss,
      PocketTone.healthy => l10n.homePocketNoteHealthy,
    };

    final alerts = snap.alerts.map((a) {
      final kind = switch (a.kind) {
        DashboardAlertKind.freshness ||
        DashboardAlertKind.lowStock => AlertKind.freshness,
        DashboardAlertKind.collection => AlertKind.collection,
        DashboardAlertKind.priceTip ||
        DashboardAlertKind.pendingQc => AlertKind.tip,
      };
      final icon = switch (a.kind) {
        DashboardAlertKind.freshness => Symbols.schedule_rounded,
        DashboardAlertKind.collection => Symbols.payments_rounded,
        DashboardAlertKind.priceTip => Symbols.lightbulb_rounded,
        DashboardAlertKind.pendingQc => Symbols.rate_review_rounded,
        DashboardAlertKind.lowStock => Symbols.inventory_2_rounded,
      };
      return AlertItem(
        id: a.key,
        kind: kind,
        lead: a.lead,
        body: a.body,
        icon: icon,
        onTap: () => viewModel.openAlert(a),
      );
    }).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Tarjeta héroe de Ganancia real + Bolsillo
        AppCard(
          variant: AppCardVariant.hero,
          elevated: true,
          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Flexible(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: AppHaptics.wrap(viewModel.openReports),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.moneyRealProfit,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.style(
                                size: 13,
                                weight: FontWeight.w700,
                                color: colors.onPrimary,
                              ),
                            ),
                          ),
                          horizontalSpace(2),
                          AppIcon(
                            Symbols.chevron_right_rounded,
                            size: 18,
                            color: colors.onPrimary,
                          ),
                        ],
                      ),
                    ),
                  ),
                  horizontalSpaceS,
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      AppSegmentedControl<DashboardPeriod>(
                        selected: viewModel.period,
                        onChanged: viewModel.setPeriod,
                        options: [
                          AppChipOption(
                            value: DashboardPeriod.week,
                            label: l10n.periodWeek,
                          ),
                          AppChipOption(
                            value: DashboardPeriod.month,
                            label: l10n.periodMonth,
                          ),
                        ],
                      ),
                      horizontalSpaceXs,
                      GestureDetector(
                        onTap: AppHaptics.wrap(
                          () => _showPocketExplanation(context),
                        ),
                        child: AppIcon(
                          Symbols.info_rounded,
                          size: 20,
                          color: colors.onPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              verticalSpaceXs,
              GuideShowcase(
                showcaseKey: GuideKeys.homeProfit,
                title: l10n.guideHomeProfitTitle,
                description: l10n.guideHomeProfitBody,
                targetBorderRadius: AppRadius.keyBorder,
                child: SignedMoney(
                  amountCup: snap.realProfitCup,
                  caption: l10n.homeHeroSummary(
                    usdString,
                    snap.batchesInPeriod,
                    snap.unitsSoldInPeriod,
                  ),
                ),
              ),
              verticalSpaceM,
              GuideShowcase(
                showcaseKey: GuideKeys.homePocket,
                title: l10n.guideHomePocketTitle,
                description: l10n.guideHomePocketBody,
                targetBorderRadius: AppRadius.keyBorder,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.keyBorder,
                    border: Border.all(
                      color: colors.outline,
                      width: context.tokens.borderWidth,
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              l10n.moneyPocket,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.style(
                                size: 14,
                                weight: FontWeight.w700,
                                color: colors.onSurface,
                              ),
                            ),
                          ),
                          horizontalSpaceXs,
                          MoneyPill(
                            amountCup: snap.pocketCup,
                            suffix: 'CUP',
                            outlined: false,
                          ),
                        ],
                      ),
                      verticalSpace(2),
                      Text(
                        pocketNote,
                        style: AppTextStyles.style(
                          size: 12,
                          weight: FontWeight.w400,
                          height: 1.35,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        verticalSpaceM,

        // En la calle y Por cobrar
        Row(
          children: [
            Expanded(
              child: GuideShowcase(
                showcaseKey: GuideKeys.homeOnStreet,
                title: l10n.guideHomeOnStreetTitle,
                description: l10n.guideHomeOnStreetBody,
                targetBorderRadius: AppRadius.cardBorder,
                child: AppCard(
                  onTap: viewModel.openPlaces,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeOnStreetLabel,
                        style: AppTextStyles.style(
                          size: 12,
                          weight: FontWeight.w400,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      Text(
                        QuantityFormat.units(
                          snap.unitsOnStreet,
                          unitSuffix: l10n.unitShort,
                          locale: locale,
                        ),
                        style: context.text.smallFigure,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            horizontalSpace(10),
            Expanded(
              child: GuideShowcase(
                showcaseKey: GuideKeys.homeToCollect,
                title: l10n.guideHomeToCollectTitle,
                description: l10n.guideHomeToCollectBody,
                targetBorderRadius: AppRadius.cardBorder,
                child: AppCard(
                  onTap: () => viewModel.openSettlement(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.homeToCollectLabel,
                        style: AppTextStyles.style(
                          size: 12,
                          weight: FontWeight.w400,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      MoneyText(
                        amountCup: snap.amountOwedCup,
                        style: context.text.smallFigure,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),

        // Píldora del horno en marcha
        if (snap.activeOvenBatch != null &&
            snap.activeOvenBatch!.stageEndsAt != null) ...[
          verticalSpaceM,
          OvenStatusPill(
            stageLabel: snap.activeOvenBatch!.isPaused
                ? l10n.timerPausedLabel
                : l10n.homeOvenStagePrefix(
                    snap.activeOvenBatch!.currentStage?.name ?? l10n.actionBake,
                  ),
            batchTitle: snap.activeOvenBatch!.shortLabel,
            endsAt: snap.activeOvenBatch!.stageEndsAt!,
            pausedAt: snap.activeOvenBatch!.stagePausedAt,
            onTap: viewModel.openOvenTimer,
          ),
        ],

        // Avisos accionables
        if (alerts.isNotEmpty) ...[
          verticalSpaceM,
          AlertList(items: alerts, onDismissed: viewModel.dismissAlert),
        ],

        verticalSpaceM,
        GuideShowcase(
          showcaseKey: GuideKeys.homeQuickActions,
          title: l10n.guideHomeQuickActionsTitle,
          description: l10n.guideHomeQuickActionsBody,
          targetBorderRadius: AppRadius.cardBorder,
          child: Row(
            children: [
              Expanded(
                child: QuickActionButton(
                  icon: Symbols.bakery_dining_rounded,
                  label: l10n.actionBake,
                  primary: true,
                  onPressed: viewModel.openBakeFlow,
                ),
              ),
              Expanded(
                child: QuickActionButton(
                  icon: Symbols.sell_rounded,
                  label: l10n.actionSell,
                  onPressed: viewModel.openQuickSale,
                ),
              ),
              Expanded(
                child: QuickActionButton(
                  icon: Symbols.storefront_rounded,
                  label: l10n.actionDeliver,
                  onPressed: viewModel.openDeliver,
                ),
              ),
              Expanded(
                child: QuickActionButton(
                  icon: Symbols.shopping_basket_rounded,
                  label: l10n.actionBought,
                  onPressed: viewModel.openQuickPurchase,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Future<void> _showPocketExplanation(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    return showModalBottomSheet<void>(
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
            AppSpacing.xl20,
            AppSpacing.m12,
            AppSpacing.xl20,
            MediaQuery.paddingOf(sheetCtx).bottom + AppSpacing.xl20,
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
              Text(l10n.homePocketExplainTitle, style: context.text.title),
              verticalSpaceS,
              Text(l10n.homePocketExplainBody, style: context.text.body),
              verticalSpaceXl,
              AppButton.primary(
                label: l10n.actionDone,
                expanded: true,
                onPressed: () => Navigator.of(sheetCtx).pop(),
              ),
            ],
          ),
        );
      },
    );
  }

  @override
  HomeViewModel viewModelBuilder(BuildContext context) =>
      getIt<HomeViewModel>();
}

class _SetupRow extends StatelessWidget {
  const _SetupRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return AppCard(
      onTap: onTap,
      padding: const EdgeInsets.fromLTRB(14, 10, 12, 10),
      child: Row(
        children: [
          AppIcon(icon, size: 24, color: colors.onSurface),
          horizontalSpaceM,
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
                Text(subtitle, style: context.text.help),
              ],
            ),
          ),
          AppIcon(
            Symbols.chevron_right_rounded,
            size: 22,
            color: colors.onSurface,
          ),
        ],
      ),
    );
  }
}
