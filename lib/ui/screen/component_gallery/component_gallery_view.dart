import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/component_gallery/component_gallery_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// Catálogo interactivo (solo debug) para validar todos los widgets compartidos,
/// el tema claro/oscuro/automático y la localización ES/EN en vivo.
class ComponentGalleryView extends StackedView<ComponentGalleryViewModel> {
  const ComponentGalleryView({super.key});

  @override
  Widget builder(
    BuildContext context,
    ComponentGalleryViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;

    final activeAlerts = [
      if (!viewModel.isAlertDismissed('fresh'))
        AlertItem(
          id: 'fresh',
          kind: AlertKind.freshness,
          lead: l10n.galleryDemoAlertFreshTitle,
          body: l10n.galleryDemoAlertFreshBody,
        ),
      if (!viewModel.isAlertDismissed('collect'))
        AlertItem(
          id: 'collect',
          kind: AlertKind.collection,
          lead: l10n.galleryDemoAlertCollectTitle,
          body: l10n.galleryDemoAlertCollectBody,
        ),
    ];

    return Scaffold(
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.galleryTitle,
              subtitle: l10n.gallerySubtitle,
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  AppSpacing.s8,
                  AppSpacing.l16,
                  AppSpacing.xxxl32,
                ),
                children: [
                  // Selector de tema e idioma
                  _GallerySection(
                    title: l10n.gallerySectionAppearance,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(l10n.settingsTheme, style: context.text.heading),
                        verticalSpaceS,
                        AppSegmentedControl<ThemeMode>(
                          expanded: true,
                          selected: viewModel.themeMode,
                          onChanged: viewModel.setThemeMode,
                          options: [
                            AppChipOption(
                              value: ThemeMode.system,
                              label: l10n.themeSystem,
                            ),
                            AppChipOption(
                              value: ThemeMode.light,
                              label: l10n.themeLight,
                            ),
                            AppChipOption(
                              value: ThemeMode.dark,
                              label: l10n.themeDark,
                            ),
                          ],
                        ),
                        verticalSpaceL,
                        Text(
                          l10n.settingsLanguage,
                          style: context.text.heading,
                        ),
                        verticalSpaceS,
                        AppSegmentedControl<GalleryLanguage>(
                          expanded: true,
                          selected: viewModel.language,
                          onChanged: viewModel.setLanguage,
                          options: [
                            AppChipOption(
                              value: GalleryLanguage.system,
                              label: l10n.languageSystem,
                            ),
                            AppChipOption(
                              value: GalleryLanguage.es,
                              label: l10n.languageEs,
                            ),
                            AppChipOption(
                              value: GalleryLanguage.en,
                              label: l10n.languageEn,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // C02: Botones y acciones rápidas
                  _GallerySection(
                    title: l10n.gallerySectionButtons,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppSpacing.m12,
                          runSpacing: AppSpacing.m12,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AppButton.primary(
                              label: l10n.actionBake,
                              icon: Symbols.local_fire_department_rounded,
                              onPressed: () {},
                            ),
                            AppButton.secondary(
                              label: l10n.actionNotNow,
                              onPressed: () {},
                            ),
                            AppButton.danger(
                              label: l10n.actionConfirmDelete,
                              icon: Symbols.delete_rounded,
                              onPressed: () {},
                            ),
                            AppButton.text(
                              label: l10n.actionChangeBatch,
                              onPressed: () {},
                            ),
                            AppIconButton(
                              icon: Symbols.close_rounded,
                              semanticLabel: l10n.actionClose,
                              onPressed: () {},
                            ),
                          ],
                        ),
                        const AppDivider(),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Expanded(
                              child: QuickActionButton(
                                icon: Symbols.bakery_dining_rounded,
                                label: l10n.actionBake,
                                primary: true,
                                onPressed: () {},
                              ),
                            ),
                            Expanded(
                              child: QuickActionButton(
                                icon: Symbols.sell_rounded,
                                label: l10n.actionSell,
                                onPressed: () {},
                              ),
                            ),
                            Expanded(
                              child: QuickActionButton(
                                icon: Symbols.storefront_rounded,
                                label: l10n.actionDeliver,
                                onPressed: () {},
                              ),
                            ),
                            Expanded(
                              child: QuickActionButton(
                                icon: Symbols.shopping_basket_rounded,
                                label: l10n.actionBought,
                                onPressed: () {},
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // Tarjetas y campos de entrada
                  _GallerySection(
                    title: l10n.gallerySectionCards,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppTextField(
                          label: l10n.galleryDemoTextFieldLabel,
                          hint: l10n.galleryDemoTextFieldHint,
                        ),
                        verticalSpaceL,
                        AppAmountField(
                          label: l10n.galleryDemoAmountFieldLabel,
                          keypadTitle: l10n.galleryDemoKeypadTitle,
                          value: viewModel.amountCup,
                          usdRate: 980,
                          onChanged: viewModel.setAmountCup,
                        ),
                      ],
                    ),
                  ),

                  // C03: Stepper
                  _GallerySection(
                    title: l10n.gallerySectionStepper,
                    child: Column(
                      children: [
                        AppStepper(
                          label: l10n.galleryDemoGood,
                          hint: l10n.galleryDemoGoodHint,
                          value: viewModel.goodCount,
                          onChanged: viewModel.setGoodCount,
                        ),
                        verticalSpaceM,
                        AppStepper(
                          label: l10n.galleryDemoDefective,
                          hint: l10n.galleryDemoDefectiveHint,
                          value: viewModel.defectiveCount,
                          onChanged: viewModel.setDefectiveCount,
                        ),
                      ],
                    ),
                  ),

                  // C04: Chips y selector segmentado
                  _GallerySection(
                    title: l10n.gallerySectionChips,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AppSegmentedControl<GalleryPeriod>(
                          selected: viewModel.period,
                          onChanged: viewModel.setPeriod,
                          options: [
                            AppChipOption(
                              value: GalleryPeriod.week,
                              label: l10n.periodWeek,
                            ),
                            AppChipOption(
                              value: GalleryPeriod.month,
                              label: l10n.periodMonth,
                            ),
                          ],
                        ),
                        verticalSpaceL,
                        AppChipGroup<GalleryPayment>.single(
                          selected: viewModel.payment,
                          onChanged: viewModel.setPayment,
                          options: [
                            AppChipOption(
                              value: GalleryPayment.cash,
                              label: l10n.galleryDemoPayCash,
                              icon: Symbols.payments_rounded,
                            ),
                            AppChipOption(
                              value: GalleryPayment.transfer,
                              label: l10n.galleryDemoPayTransfer,
                              icon: Symbols.phone_iphone_rounded,
                            ),
                          ],
                        ),
                        verticalSpaceL,
                        Text(
                          l10n.galleryDemoLiked,
                          style: context.text.heading,
                        ),
                        verticalSpaceS,
                        AppChipGroup<String>.multi(
                          selected: viewModel.liked,
                          onChanged: viewModel.setLiked,
                          options: [
                            AppChipOption(
                              value: 'texture',
                              label: l10n.galleryDemoChipTexture,
                            ),
                            AppChipOption(
                              value: 'flavor',
                              label: l10n.galleryDemoChipFlavor,
                            ),
                            AppChipOption(
                              value: 'golden',
                              label: l10n.galleryDemoChipGolden,
                            ),
                          ],
                        ),
                        verticalSpaceL,
                        Text(
                          l10n.galleryDemoMissed,
                          style: context.text.heading,
                        ),
                        verticalSpaceS,
                        AppChipGroup<String>.multi(
                          variant: AppChipVariant.glaze,
                          selected: viewModel.missed,
                          onChanged: viewModel.setMissed,
                          options: [
                            AppChipOption(
                              value: 'sugar',
                              label: l10n.galleryDemoChipSugar,
                            ),
                            AppChipOption(
                              value: 'oven',
                              label: l10n.galleryDemoChipOven,
                            ),
                            AppChipOption(
                              value: 'time',
                              label: l10n.galleryDemoChipTime,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                  // C05: Plata con signo
                  _GallerySection(
                    title: l10n.gallerySectionMoney,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        SignedMoney(
                          amountCup: viewModel.profitAmount,
                          usdRate: 980,
                          rateDate: '5/12',
                        ),
                        verticalSpaceM,
                        Wrap(
                          spacing: AppSpacing.s8,
                          runSpacing: AppSpacing.s8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            const MoneyPill(amountCup: 2500),
                            const MoneyPill(amountCup: -1200),
                            MoneyPill(
                              amountCup: 38,
                              suffix: l10n.perUnitSuffix,
                              outlined: false,
                            ),
                          ],
                        ),
                        verticalSpaceM,
                        AppButton.secondary(
                          label: l10n.galleryToggleProfitLoss,
                          icon: Symbols.swap_vert_rounded,
                          compact: true,
                          onPressed: viewModel.toggleProfitLoss,
                        ),
                      ],
                    ),
                  ),

                  // C06: Tarjetas de foto de producto
                  _GallerySection(
                    title: l10n.gallerySectionProducts,
                    child: Row(
                      children: [
                        Expanded(
                          child: ProductPhotoTile(
                            name: l10n.galleryDemoProduct1,
                            subtitle: l10n.unitsLeftAtHome(25),
                            selected: viewModel.selectedProduct == 0,
                            onTap: () => viewModel.selectProduct(0),
                          ),
                        ),
                        horizontalSpaceM,
                        Expanded(
                          child: ProductPhotoTile(
                            name: l10n.galleryDemoProduct2,
                            subtitle: l10n.unitsLeftAtHome(6),
                            selected: viewModel.selectedProduct == 1,
                            onTap: () => viewModel.selectProduct(1),
                          ),
                        ),
                        horizontalSpaceM,
                        Expanded(
                          child: ProductPhotoTile(
                            name: l10n.galleryDemoProduct3,
                            subtitle: l10n.unitsLeftAtHome(0),
                            selected: viewModel.selectedProduct == 2,
                            onTap: () => viewModel.selectProduct(2),
                          ),
                        ),
                      ],
                    ),
                  ),

                  // C07: Temporizador
                  _GallerySection(
                    title: l10n.gallerySectionTimer,
                    child: TimerCard(
                      stageLabel: l10n.galleryDemoTimerStage,
                      batchTitle: l10n.galleryDemoTimerBatch,
                      endsAt: viewModel.timerEndsAt,
                      totalDuration: viewModel.timerTotal,
                      onAddFiveMin: viewModel.addFiveMinutes,
                      onFinishNow: viewModel.finishTimerNow,
                      onReview: viewModel.resetTimer,
                    ),
                  ),

                  // C08: Avisos
                  _GallerySection(
                    title: l10n.gallerySectionAlerts,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        AlertList(
                          items: activeAlerts,
                          onDismissed: viewModel.dismissAlert,
                        ),
                        if (viewModel.hasDismissedAlerts)
                          AppButton.secondary(
                            label: l10n.actionRestore,
                            compact: true,
                            onPressed: viewModel.restoreAlerts,
                          ),
                      ],
                    ),
                  ),

                  // C09 Confirmación + C10 Deshacer + C11 Teclado numérico
                  _GallerySection(
                    title: l10n.gallerySectionSheets,
                    child: Wrap(
                      spacing: AppSpacing.m12,
                      runSpacing: AppSpacing.m12,
                      children: [
                        AppButton.danger(
                          label: l10n.galleryOpenConfirm,
                          icon: Symbols.delete_rounded,
                          compact: true,
                          onPressed: () async {
                            final confirmed = await showAppConfirmSheet(
                              context,
                              title: l10n.galleryConfirmTitle,
                              message: l10n.galleryConfirmBody,
                            );
                            if (confirmed && context.mounted) {
                              viewModel.deleteDemoSale();
                              showUndoSnack(
                                context,
                                message: l10n.galleryDeletedSnack,
                                onUndo: viewModel.restoreDemoSale,
                              );
                            }
                          },
                        ),
                        AppButton.secondary(
                          label: l10n.galleryOpenKeypad,
                          icon: Symbols.dialpad_rounded,
                          compact: true,
                          onPressed: () async {
                            final result = await showNumericKeypadSheet(
                              context,
                              initialValue: viewModel.amountCup,
                              title: l10n.galleryDemoKeypadTitle,
                              suffix: 'CUP',
                              usdRate: 980,
                            );
                            if (result != null) {
                              viewModel.setAmountCup(result);
                            }
                          },
                        ),
                      ],
                    ),
                  ),

                  // C14: Calificación con caras
                  _GallerySection(
                    title: l10n.gallerySectionFaces,
                    child: FaceRating(
                      value: viewModel.rating,
                      onChanged: viewModel.setRating,
                    ),
                  ),

                  // C15: Estado vacío
                  _GallerySection(
                    title: l10n.gallerySectionEmpty,
                    child: AppEmptyState(
                      framed: true,
                      icon: Symbols.bakery_dining_rounded,
                      badgeColor: colors.tertiary,
                      title: l10n.emptyHomeTitle,
                      description: l10n.emptyHomeBody,
                      actionLabel: l10n.emptyHomeCta,
                      actionIcon: Symbols.local_fire_department_rounded,
                      onAction: () {},
                    ),
                  ),

                  // L1–L7: Estados globales de carga, espera y reintento
                  _GallerySection(
                    title: l10n.gallerySectionLoading,
                    child: const _LoadingShowcaseSection(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  ComponentGalleryViewModel viewModelBuilder(BuildContext context) =>
      getIt<ComponentGalleryViewModel>();
}

class _GallerySection extends StatelessWidget {
  const _GallerySection({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl24),
      child: AppCard(
        padding: const EdgeInsets.all(AppSpacing.xl20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisSize: MainAxisSize.min,
          children: [SectionLabel(title), verticalSpaceM, child],
        ),
      ),
    );
  }
}

class _LoadingShowcaseSection extends HookWidget {
  const _LoadingShowcaseSection();

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final saveStatus = useState<AppSaveStatus>(AppSaveStatus.idle);
    final showSkeleton = useState(false);
    final recalculating = useState(false);

    Future<void> cycleSave() async {
      if (saveStatus.value == AppSaveStatus.idle) {
        saveStatus.value = AppSaveStatus.saving;
      } else if (saveStatus.value == AppSaveStatus.saving) {
        saveStatus.value = AppSaveStatus.done;
      } else {
        saveStatus.value = AppSaveStatus.idle;
      }
    }

    Future<void> openSteps() async {
      await showSteppedProgressSheet(
        context,
        activeTitle: l10n.settingsBackupTitle,
        doneTitle: l10n.loadingSaved,
        doneSubtitle: l10n.settingsBackupDone,
        doneActionLabel: l10n.actionClose,
        activeSubtitleBuilder: (step, total, _) =>
            l10n.loadingStepOf(step, total),
        tasks: [
          (l10n.settingsBackupStep1, () async {}),
          (l10n.settingsBackupStep2, () async {}),
        ],
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(l10n.galleryDemoLoadingTitle, style: context.text.help),
        verticalSpaceS,
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const AppBunDots(),
            AppRecalculatingFigure(
              value: 150,
              suffix: 'CUP',
              isRecalculating: recalculating.value,
              style: AppTextStyles.style(
                size: 24,
                weight: FontWeight.w800,
                color: colors.onSurface,
                tabular: true,
              ),
            ),
            AppButton.secondary(
              label: l10n.loadingRecalculating,
              compact: true,
              onPressed: () => recalculating.value = !recalculating.value,
            ),
          ],
        ),
        verticalSpaceM,
        AppSavingButton(
          status: saveStatus.value,
          idleLabel: l10n.galleryDemoLoadingDots,
          savingLabel: l10n.loadingSaving,
          doneLabel: l10n.loadingSaved,
          errorLabel: l10n.rateInvalid,
          idleIcon: Symbols.save_rounded,
          onPressed: cycleSave,
        ),
        verticalSpaceM,
        Wrap(
          spacing: AppSpacing.s8,
          runSpacing: AppSpacing.s8,
          children: [
            AppButton.secondary(
              label: l10n.galleryDemoLoadingSkeleton,
              compact: true,
              onPressed: () => showSkeleton.value = !showSkeleton.value,
            ),
            AppButton.secondary(
              label: l10n.galleryDemoLoadingStep,
              compact: true,
              onPressed: openSteps,
            ),
          ],
        ),
        if (showSkeleton.value) ...[
          verticalSpaceM,
          const AppScreenSkeleton(showHeroCard: false, rowCount: 2),
        ],
        verticalSpaceM,
        AppLoadErrorCard(
          title: l10n.loadingLoadErrorTitle,
          message: l10n.loadingLoadErrorBody,
          retryLabel: l10n.loadingRetry,
          onRetry: () {},
        ),
      ],
    );
  }
}
