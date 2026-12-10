import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/settings/exchange_rate_sheet.dart';
import 'package:recetas/ui/screen/settings/settings_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S02: Pantalla de Ajustes (moneda, tasa USD, extras fijos, avisos, tema e idioma).
class SettingsView extends StackedView<SettingsViewModel> {
  const SettingsView({super.key});

  @override
  SettingsViewModel viewModelBuilder(BuildContext context) =>
      getIt<SettingsViewModel>();

  @override
  void onViewModelReady(SettingsViewModel viewModel) => viewModel.init();

  @override
  Widget builder(
    BuildContext context,
    SettingsViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final locale = context.localeCode;
    final rate = viewModel.latestRate;

    String formatDateLabel() {
      if (rate == null) return l10n.rateHistoryToday;
      final now = DateTime.now();
      final d = rate.recordedAt;
      if (d.year == now.year && d.month == now.month && d.day == now.day) {
        return l10n.rateHistoryToday;
      }
      return '${d.day.toString().padLeft(2, '0')}/${d.month.toString().padLeft(2, '0')}';
    }

    Future<void> openRateSheet() async {
      final saved = await showExchangeRateSheet(
        context,
        initialRate: viewModel.currentUsdRateCup,
        history: viewModel.rateHistory,
        onSave: viewModel.saveUsdRate,
      );
      if (saved != null && context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              l10n.rateSavedSnack(MoneyFormat.groupInt(saved, locale: locale)),
            ),
          ),
        );
      }
    }

    Future<void> runBackupFlow() async {
      await showSteppedProgressSheet(
        context,
        activeTitle: l10n.settingsBackupTitle,
        doneTitle: l10n.loadingSaved,
        doneSubtitle: l10n.settingsBackupDone,
        doneActionLabel: l10n.actionClose,
        activeSubtitleBuilder: (step, total, _) =>
            l10n.loadingStepOf(step, total),
        tasks: [
          (l10n.settingsBackupStep1, viewModel.collectBackupStep),
          (l10n.settingsBackupStep2, viewModel.finalizeBackupStep),
        ],
      );
    }

    Future<void> confirmClearSample() async {
      final confirmed = await showAppConfirmSheet(
        context,
        title: l10n.settingsClearSampleConfirmTitle,
        message: l10n.settingsClearSampleConfirmBody,
        confirmLabel: l10n.homeClearSample,
      );
      if (!confirmed || !context.mounted) return;
      await viewModel.clearSampleData();
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.settingsClearSampleDone)));
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            AppScreenHeader(
              title: l10n.settingsTitle,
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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    AppSpacing.xs4,
                    AppSpacing.l16,
                    AppSpacing.xxxl32,
                  ),
                  children: [
                    SectionLabel(l10n.settingsSectionMoney),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          _SettingsRow(
                            icon: Symbols.payments_rounded,
                            title: l10n.settingsCurrencyTitle,
                            subtitle: l10n.settingsCurrencySub,
                            trailing: AppIcon(
                              Symbols.lock_rounded,
                              size: 18,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          const AppDivider(),
                          _SettingsRow(
                            icon: Symbols.currency_exchange_rounded,
                            title: l10n.settingsUsdRateTitle,
                            subtitle: l10n.settingsUsdUpdated(
                              MoneyFormat.groupInt(
                                viewModel.currentUsdRateCup,
                                locale: locale,
                              ),
                              formatDateLabel(),
                            ),
                            onTap: openRateSheet,
                            trailing: AppIcon(
                              Symbols.chevron_right_rounded,
                              size: 22,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                    verticalSpaceXl,
                    SectionLabel(l10n.settingsSectionExtras),
                    verticalSpace(4),
                    Text(l10n.settingsExtrasHint, style: context.text.help),
                    verticalSpaceS,
                    Wrap(
                      spacing: AppSpacing.s8,
                      runSpacing: AppSpacing.s8,
                      children: [
                        for (final item in [
                          ('gas', l10n.bakeExtraGas),
                          ('power', l10n.bakeExtraPower),
                          ('bags', l10n.bakeExtraBags),
                          ('transport', l10n.bakeExtraTransport),
                        ])
                          AppChip(
                            label: item.$2,
                            selected: viewModel.defaultExtraIds.contains(
                              item.$1,
                            ),
                            showCheckWhenSelected: true,
                            onTap: () => viewModel.toggleDefaultExtra(item.$1),
                          ),
                      ],
                    ),
                    verticalSpaceXl,
                    SectionLabel(l10n.settingsSectionAlerts),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          _SettingsRow(
                            icon: Symbols.notifications_rounded,
                            title: l10n.settingsPermAlertsTitle,
                            subtitle: viewModel.alertsGranted
                                ? l10n.settingsPermOn
                                : l10n.settingsPermOff,
                            onTap: viewModel.openNotificationPermission,
                            trailing: _StatusPill(
                              active: viewModel.alertsGranted,
                              label: viewModel.alertsGranted
                                  ? l10n.settingsPermOn
                                  : l10n.settingsPermOff,
                            ),
                          ),
                          if (Theme.of(context).platform !=
                              TargetPlatform.iOS) ...[
                            const AppDivider(),
                            _SettingsRow(
                              icon: Symbols.alarm_rounded,
                              title: l10n.settingsPermExactTitle,
                              subtitle: l10n.settingsPermExactSub,
                              onTap: viewModel.openNotificationPermission,
                              trailing: _StatusPill(
                                active: viewModel.alertsGranted,
                                label: viewModel.alertsGranted
                                    ? l10n.settingsPermOn
                                    : l10n.settingsPermOff,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    verticalSpaceXl,
                    SectionLabel(l10n.settingsSectionScreen),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            l10n.settingsTheme,
                            style: AppTextStyles.style(
                              size: 13,
                              weight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          verticalSpaceS,
                          AppSegmentedControl<ThemeMode>(
                            selected: viewModel.themeMode,
                            expanded: true,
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
                          verticalSpaceM,
                          Text(
                            l10n.settingsLanguage,
                            style: AppTextStyles.style(
                              size: 13,
                              weight: FontWeight.w600,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          verticalSpaceS,
                          AppSegmentedControl<String>(
                            selected: viewModel.languageCode,
                            expanded: true,
                            onChanged: viewModel.setLanguageCode,
                            options: [
                              AppChipOption(
                                value: '',
                                label: l10n.languageSystem,
                              ),
                              AppChipOption(
                                value: 'es',
                                label: l10n.languageEs,
                              ),
                              AppChipOption(
                                value: 'en',
                                label: l10n.languageEn,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: _SettingsRow(
                        icon: Symbols.vibration_rounded,
                        title: l10n.settingsHapticsTitle,
                        subtitle: l10n.settingsHapticsSub,
                        triggerHaptic: false,
                        onTap: () => viewModel.setHapticsEnabled(
                          !viewModel.hapticsEnabled,
                        ),
                        trailing: _BakerySwitch(
                          value: viewModel.hapticsEnabled,
                        ),
                      ),
                    ),
                    verticalSpaceXl,
                    SectionLabel(l10n.guideSettingsSection),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: _SettingsRow(
                        icon: Symbols.menu_book_rounded,
                        title: l10n.guideSettingsTitle,
                        subtitle: l10n.guideSettingsSub,
                        onTap: viewModel.openGuideHub,
                        trailing: AppIcon(
                          Symbols.chevron_right_rounded,
                          size: 22,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                    verticalSpaceXl,
                    SectionLabel(l10n.settingsSectionData),
                    verticalSpaceS,
                    AppCard(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 4,
                      ),
                      child: Column(
                        children: [
                          _SettingsRow(
                            icon: Symbols.download_rounded,
                            title: l10n.settingsBackupTitle,
                            subtitle: l10n.settingsBackupSub,
                            onTap: runBackupFlow,
                            trailing: AppIcon(
                              Symbols.chevron_right_rounded,
                              size: 22,
                              color: colors.onSurfaceVariant,
                            ),
                          ),
                          if (viewModel.isSampleDataActive) ...[
                            const AppDivider(),
                            _SettingsRow(
                              icon: Symbols.delete_sweep_rounded,
                              iconColor: colors.error,
                              title: l10n.settingsClearSampleTitle,
                              subtitle: l10n.settingsClearSampleSub,
                              onTap: confirmClearSample,
                              trailing: AppIcon(
                                Symbols.chevron_right_rounded,
                                size: 22,
                                color: colors.error,
                              ),
                            ),
                          ],
                        ],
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
}

class _SettingsRow extends StatelessWidget {
  const _SettingsRow({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.trailing,
    this.onTap,
    this.iconColor,
    this.triggerHaptic = true,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? iconColor;
  final bool triggerHaptic;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return InkWell(
      onTap: onTap == null
          ? null
          : () {
              if (triggerHaptic) AppHaptics.tap();
              onTap!();
            },
      borderRadius: AppRadius.cardBorder,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 60),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 10),
          child: Row(
            children: [
              AppIcon(icon, size: 22, color: iconColor ?? colors.onSurface),
              horizontalSpaceM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.style(
                        size: 16,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                    verticalSpace(2),
                    Text(subtitle, style: context.text.help),
                  ],
                ),
              ),
              if (trailing != null) ...[horizontalSpaceS, trailing!],
            ],
          ),
        ),
      ),
    );
  }
}

/// Interruptor pastilla con borde de 2 dp y pulgar chocolate deslizante.
class _BakerySwitch extends StatelessWidget {
  const _BakerySwitch({required this.value});

  final bool value;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final anim = context.animations;
    return AnimatedContainer(
      duration: anim.quick,
      curve: anim.quickCurve,
      width: 52,
      height: 30,
      padding: const EdgeInsets.all(2),
      decoration: BoxDecoration(
        color: value ? colors.primary : colors.surfaceContainerLow,
        borderRadius: AppRadius.pillBorder,
        border: Border.all(color: colors.outline, width: tokens.borderWidth),
      ),
      child: AnimatedAlign(
        duration: anim.quick,
        curve: anim.bounceCurve,
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: BoxDecoration(
            color: colors.onSurface,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({required this.active, required this.label});

  final bool active;
  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final bg = active ? tokens.successContainer : colors.secondaryContainer;
    final fg = active ? tokens.onSuccessContainer : colors.onSecondaryContainer;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: bg, borderRadius: AppRadius.pillBorder),
      child: Text(
        label,
        style: AppTextStyles.style(
          size: 12,
          weight: FontWeight.w800,
          color: fg,
        ),
      ),
    );
  }
}
