import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/guide/guide_coordinator.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';

/// Overlay global mientras la guía espera a que la pantalla monte sus targets.
class GuideTourLoadingHost extends StatelessWidget {
  const GuideTourLoadingHost({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final coordinator = getIt<GuideCoordinator>();
    return AnimatedBuilder(
      animation: coordinator.isWaitingForScreen,
      builder: (context, _) {
        final waiting = coordinator.isWaitingForScreen.value;
        final show = coordinator.shouldShowTourLoading;

        // Flag huérfano (waiting=true sin tour): apagar sin tapar S01.
        if (waiting && !coordinator.isTourActive) {
          SchedulerBinding.instance.addPostFrameCallback((_) {
            coordinator.dismissTourLoadingOverlay();
          });
        }

        return Stack(
          fit: StackFit.expand,
          children: [child, if (show) const _GuideTourLoadingOverlay()],
        );
      },
    );
  }
}

class _GuideTourLoadingOverlay extends StatelessWidget {
  const _GuideTourLoadingOverlay();

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final l10n = context.l10n;

    return Stack(
      fit: StackFit.expand,
      children: [
        ModalBarrier(dismissible: false, color: tokens.scrim),
        SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 320),
              child: Material(
                color: Colors.transparent,
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 24),
                  padding: const EdgeInsets.fromLTRB(20, 22, 20, 16),
                  decoration: BoxDecoration(
                    color: colors.surface,
                    borderRadius: AppRadius.cardBorder,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                    boxShadow: [AppShadows.hard(colors.outline)],
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AppBunDots(size: 12, gap: 8, jumpOffset: 8),
                      verticalSpaceM,
                      Text(
                        l10n.guideLoadingTitle,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.style(
                          size: 18,
                          weight: FontWeight.w800,
                          height: 1.25,
                          color: colors.onSurface,
                        ),
                      ),
                      verticalSpace(6),
                      Text(
                        l10n.guideLoadingBody,
                        textAlign: TextAlign.center,
                        style: AppTextStyles.style(
                          size: 14,
                          weight: FontWeight.w400,
                          height: 1.4,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      verticalSpaceL,
                      AppButton.text(
                        label: l10n.guideSkip,
                        onPressed: () =>
                            getIt<GuideCoordinator>().skipActiveTour(),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
