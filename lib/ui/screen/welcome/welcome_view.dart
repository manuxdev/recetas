import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/welcome/welcome_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S01: Bienvenida de primer uso, o cierre de la guía onboarding ([afterGuide]).
class WelcomeView extends StackedView<WelcomeViewModel> {
  const WelcomeView({super.key, this.afterGuide = false});

  /// Tras completar «Ver cómo funciona»: textos de cierre y sin CTA del demo.
  final bool afterGuide;

  @override
  Widget builder(
    BuildContext context,
    WelcomeViewModel viewModel,
    Widget? child,
  ) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;
    final headline = afterGuide ? l10n.guideWelcomeTitle : l10n.welcomeHeadline;
    final body = afterGuide ? l10n.guideWelcomeBody : l10n.welcomeBody;
    final primaryLabel = afterGuide
        ? l10n.guideWelcomePrimary
        : l10n.welcomeStartPrimary;
    final primaryIcon = afterGuide
        ? Symbols.bakery_dining_rounded
        : Symbols.menu_book_rounded;

    return Scaffold(
      backgroundColor: colors.primary,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.xl20,
            AppSpacing.xxl24,
            AppSpacing.xl20,
            AppSpacing.xl20,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: LayoutBuilder(
                  builder: (context, viewportConstraints) {
                    return SingleChildScrollView(
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: viewportConstraints.maxHeight,
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            SizedBox(
                              height: 210,
                              child: LayoutBuilder(
                                builder: (context, constraints) {
                                  final maxW = constraints.maxWidth;
                                  return Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Positioned(
                                        left: 4,
                                        top: 28,
                                        child: CascadeIn(
                                          index: 0,
                                          child: _WelcomeTag(
                                            label: l10n.welcomeTagCost,
                                            value: l10n.welcomeTagCostSample,
                                            background: colors.surface,
                                            foreground: colors.onPrimary,
                                            angleRad: -8 * math.pi / 180,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        left: (maxW - 140)
                                            .clamp(60, 140)
                                            .toDouble(),
                                        top: 4,
                                        child: CascadeIn(
                                          index: 2,
                                          child: _WelcomeTag(
                                            label: l10n.welcomeTagProfit,
                                            value: l10n.welcomeTagProfitSample,
                                            background: tokens.navBand,
                                            foreground: colors.primary,
                                            angleRad: 4 * math.pi / 180,
                                          ),
                                        ),
                                      ),
                                      Positioned(
                                        right: 4,
                                        top: 102,
                                        child: CascadeIn(
                                          index: 4,
                                          child: _WelcomeTag(
                                            label: l10n.welcomeTagOwed,
                                            value: l10n.welcomeTagOwedSample,
                                            background: colors.tertiary,
                                            foreground: colors.onTertiary,
                                            angleRad: -5 * math.pi / 180,
                                          ),
                                        ),
                                      ),
                                    ],
                                  );
                                },
                              ),
                            ),
                            verticalSpaceXl,
                            Text(
                              headline,
                              style: AppTextStyles.style(
                                size: 38,
                                weight: FontWeight.w800,
                                height: 1.0,
                                letterSpacing: -1.4,
                                color: colors.onPrimary,
                              ),
                            ),
                            verticalSpaceS,
                            Text(
                              body,
                              style: AppTextStyles.style(
                                size: 17,
                                weight: FontWeight.w400,
                                height: 1.45,
                                color: colors.onPrimary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
              AppButton(
                label: primaryLabel,
                icon: primaryIcon,
                expanded: true,
                onPressed: viewModel.isBusy
                    ? null
                    : (afterGuide
                          ? viewModel.startAfterGuide
                          : viewModel.startEmpty),
                variant: AppButtonVariant.secondary,
              ),
              if (!afterGuide) ...[
                verticalSpaceS,
                AppButton(
                  label: l10n.welcomeSeeHowItWorks,
                  icon: Symbols.play_circle_rounded,
                  expanded: true,
                  onPressed: viewModel.isBusy ? null : viewModel.seeHowItWorks,
                  variant: AppButtonVariant.secondary,
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  WelcomeViewModel viewModelBuilder(BuildContext context) =>
      getIt<WelcomeViewModel>();
}

class _WelcomeTag extends StatelessWidget {
  const _WelcomeTag({
    required this.label,
    required this.value,
    required this.background,
    required this.foreground,
    required this.angleRad,
  });

  final String label;
  final String value;
  final Color background;
  final Color foreground;
  final double angleRad;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    return Transform.rotate(
      angle: angleRad,
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 20, 16, 12),
        decoration: BoxDecoration(
          color: background,
          borderRadius: AppRadius.navTagBorder,
          border: Border.all(
            color: colors.onPrimary,
            width: tokens.borderWidth,
          ),
          boxShadow: [AppShadows.hardLg(colors.onPrimary)],
        ),
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: -13,
              child: Container(
                width: 12,
                height: 12,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: colors.onPrimary,
                    width: tokens.borderWidth,
                  ),
                ),
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  label,
                  style: AppTextStyles.style(
                    size: 12,
                    weight: FontWeight.w700,
                    color: foreground,
                  ),
                ),
                verticalSpace(2),
                Text(
                  value,
                  style: AppTextStyles.style(
                    size: 26,
                    weight: FontWeight.w800,
                    height: 1.0,
                    letterSpacing: -0.8,
                    color: foreground,
                    tabular: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
