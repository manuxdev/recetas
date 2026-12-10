import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/guide/guide.dart';
import 'package:recetas/ui/screen/guide_hub/guide_hub_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// Hub de la Guía: flujos disponibles y “Próximamente”.
class GuideHubView extends StackedView<GuideHubViewModel> {
  const GuideHubView({super.key});

  @override
  Widget builder(
    BuildContext context,
    GuideHubViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: l10n.guideHubTitle,
              onBack: viewModel.navigationService.back,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  AppSpacing.xs4,
                  AppSpacing.l16,
                  AppSpacing.xxxl32,
                ),
                children: [
                  Text(l10n.guideHubBody, style: context.text.help),
                  verticalSpaceL,
                  AppCard(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 4,
                    ),
                    child: Column(
                      children: [
                        for (var i = 0; i < GuideCatalog.flows.length; i++) ...[
                          if (i > 0) const AppDivider(),
                          _GuideFlowRow(
                            info: GuideCatalog.flows[i],
                            busy: viewModel.isBusy,
                            onTap: GuideCatalog.flows[i].enabled
                                ? () => _openFlow(
                                    context,
                                    viewModel,
                                    GuideCatalog.flows[i].flow,
                                  )
                                : null,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openFlow(
    BuildContext context,
    GuideHubViewModel viewModel,
    GuideFlow flow,
  ) async {
    final l10n = context.l10n;
    var loadSample = false;
    if (!viewModel.isSampleDataActive) {
      final hasRealData = await viewModel.hasUserBusinessData();
      if (!context.mounted) return;
      if (hasRealData) {
        // Nunca sustituye datos reales: el tour usa lo que ya tienes.
        loadSample = false;
      } else {
        final ok = await showAppConfirmSheet(
          context,
          title: l10n.guideLoadSampleTitle,
          message: l10n.guideLoadSampleBody,
          confirmLabel: l10n.guideLoadSampleConfirm,
          cancelLabel: l10n.actionCancel,
          destructive: false,
        );
        if (!ok) return;
        loadSample = true;
      }
    }
    await viewModel.startFlowGuide(flow: flow, loadSample: loadSample);
  }

  @override
  GuideHubViewModel viewModelBuilder(BuildContext context) =>
      getIt<GuideHubViewModel>();
}

class _GuideFlowRow extends StatelessWidget {
  const _GuideFlowRow({required this.info, required this.busy, this.onTap});

  final GuideFlowInfo info;
  final bool busy;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final enabled = info.enabled && onTap != null && !busy;
    final titleColor = enabled ? colors.onSurface : colors.onSurfaceVariant;

    return Pressable(
      onTap: enabled ? onTap : null,
      hasShadow: false,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 12),
        child: Row(
          children: [
            AppIcon(
              _iconFor(info.flow),
              size: 22,
              color: enabled ? colors.primary : colors.onSurfaceVariant,
            ),
            horizontalSpaceM,
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    info.title(context),
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w700,
                      color: titleColor,
                    ),
                  ),
                  verticalSpace(2),
                  Text(
                    info.subtitle(context),
                    style: AppTextStyles.style(
                      size: 13,
                      weight: FontWeight.w400,
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
            if (enabled)
              AppIcon(
                Symbols.chevron_right_rounded,
                size: 22,
                color: colors.onSurfaceVariant,
              ),
          ],
        ),
      ),
    );
  }

  IconData _iconFor(GuideFlow flow) {
    return switch (flow) {
      GuideFlow.home => Symbols.home_rounded,
      GuideFlow.bake => Symbols.bakery_dining_rounded,
      GuideFlow.sales => Symbols.sell_rounded,
      GuideFlow.recipes => Symbols.menu_book_rounded,
      GuideFlow.supplies => Symbols.inventory_2_rounded,
      GuideFlow.places => Symbols.storefront_rounded,
    };
  }
}
