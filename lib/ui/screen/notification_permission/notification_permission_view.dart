import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/settings/models.dart';
import 'package:recetas/ui/screen/notification_permission/notification_permission_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S04: Pantalla educativa antes de activar el permiso de notificaciones.
class NotificationPermissionView
    extends StackedView<NotificationPermissionViewModel> {
  const NotificationPermissionView({
    super.key,
    this.fromBakeFlow = false,
    this.autoContinue = false,
  });

  final bool fromBakeFlow;

  /// Si es true, cierra sola tras activar o saltar (onboarding / hornear).
  final bool autoContinue;

  @override
  NotificationPermissionViewModel viewModelBuilder(BuildContext context) =>
      getIt<NotificationPermissionViewModel>();

  @override
  void onViewModelReady(NotificationPermissionViewModel viewModel) {
    // En onboarding: si ya había respondido, muestra S04 un momento y sigue.
    if (!autoContinue) return;
    final perm = viewModel.status;
    if (perm == AppNotificationPermissionState.unasked) return;
    Future<void>.delayed(AppAnimations.permissionConfirmHold, () {
      viewModel.finish(granted: perm == AppNotificationPermissionState.granted);
    });
  }

  @override
  Widget builder(
    BuildContext context,
    NotificationPermissionViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final perm = viewModel.status;

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.l16,
            AppSpacing.s8,
            AppSpacing.l16,
            AppSpacing.l16,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  AppIconButton(
                    icon: Symbols.close_rounded,
                    semanticLabel: l10n.actionClose,
                    onPressed: () async {
                      if (perm == AppNotificationPermissionState.unasked) {
                        await viewModel.denyPermission();
                      }
                      viewModel.finish(
                        granted:
                            viewModel.status ==
                            AppNotificationPermissionState.granted,
                      );
                    },
                  ),
                ],
              ),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      verticalSpaceM,
                      Center(
                        child: Container(
                          width: 84,
                          height: 84,
                          decoration: BoxDecoration(
                            color:
                                perm == AppNotificationPermissionState.granted
                                ? tokens.successContainer
                                : colors.secondaryContainer,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.outline,
                              width: tokens.borderWidth,
                            ),
                          ),
                          child: Center(
                            child: AppIcon(
                              perm == AppNotificationPermissionState.granted
                                  ? Symbols.notifications_active_rounded
                                  : perm ==
                                        AppNotificationPermissionState.denied
                                  ? Symbols.notifications_off_rounded
                                  : Symbols.oven_gen_rounded,
                              size: 40,
                              color:
                                  perm == AppNotificationPermissionState.granted
                                  ? tokens.onSuccessContainer
                                  : colors.onSurface,
                            ),
                          ),
                        ),
                      ),
                      verticalSpaceXl,
                      if (perm == AppNotificationPermissionState.granted) ...[
                        Text(
                          l10n.permGrantedTitle,
                          style: context.text.title,
                          textAlign: TextAlign.center,
                        ),
                        verticalSpaceS,
                        Text(
                          l10n.permGrantedBody,
                          style: context.text.body.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ] else if (perm ==
                          AppNotificationPermissionState.denied) ...[
                        Text(
                          l10n.permDeniedTitle,
                          style: context.text.title,
                          textAlign: TextAlign.center,
                        ),
                        verticalSpaceS,
                        Text(
                          l10n.permDeniedBody,
                          style: context.text.body.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ] else ...[
                        Text(
                          l10n.permTitle,
                          style: context.text.title,
                          textAlign: TextAlign.center,
                        ),
                        verticalSpaceS,
                        Text(
                          l10n.permBody,
                          style: context.text.body.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        verticalSpaceXl,
                        AppCard(
                          backgroundColor: colors.secondaryContainer,
                          padding: const EdgeInsets.all(14),
                          child: Column(
                            children: [
                              _PermBullet(
                                icon: Symbols.touch_app_rounded,
                                title: l10n.permStep1Title,
                                body: l10n.permStep1Body,
                              ),
                              verticalSpaceM,
                              const AppDivider(),
                              verticalSpaceM,
                              _PermBullet(
                                icon: Symbols.schedule_rounded,
                                title: l10n.permStep2Title,
                                body: l10n.permStep2Body,
                              ),
                            ],
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              verticalSpaceM,
              if (perm == AppNotificationPermissionState.granted) ...[
                AppButton.primary(
                  label: fromBakeFlow ? l10n.permGrantedCta : l10n.actionClose,
                  expanded: true,
                  icon: Symbols.check_rounded,
                  onPressed: () => viewModel.finish(granted: true),
                ),
              ] else if (perm == AppNotificationPermissionState.denied) ...[
                AppButton.primary(
                  label: l10n.permDeniedEnable,
                  expanded: true,
                  icon: Symbols.notifications_active_rounded,
                  onPressed: viewModel.grantPermission,
                ),
                verticalSpaceS,
                AppButton.text(
                  label: l10n.permDeniedContinue,
                  expanded: true,
                  onPressed: () => viewModel.finish(granted: false),
                ),
              ] else ...[
                AppButton.primary(
                  label: l10n.permGrantCta,
                  expanded: true,
                  icon: Symbols.notifications_active_rounded,
                  onPressed: () async {
                    await viewModel.grantPermission();
                    if (!autoContinue || !context.mounted) return;
                    final granted =
                        viewModel.status ==
                        AppNotificationPermissionState.granted;
                    // Deja ver el estado/animación de confirmación antes de seguir.
                    if (granted) {
                      await Future<void>.delayed(
                        AppAnimations.permissionConfirmHold,
                      );
                      if (!context.mounted) return;
                    }
                    viewModel.finish(granted: granted);
                  },
                ),
                verticalSpaceS,
                AppButton.text(
                  label: l10n.permSkipCta,
                  expanded: true,
                  onPressed: () async {
                    await viewModel.denyPermission();
                    if (autoContinue && context.mounted) {
                      viewModel.finish(granted: false);
                    }
                  },
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _PermBullet extends StatelessWidget {
  const _PermBullet({
    required this.icon,
    required this.title,
    required this.body,
  });

  final IconData icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIcon(icon, size: 22, color: colors.onSurface),
        horizontalSpaceM,
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w800,
                  color: colors.onSurface,
                ),
              ),
              verticalSpace(2),
              Text(body, style: context.text.help),
            ],
          ),
        ),
      ],
    );
  }
}
