import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';

/// S03: Hoja inferior para revisar y actualizar la tasa del dólar del día.
Future<int?> showExchangeRateSheet(
  BuildContext context, {
  required int initialRate,
  required List<ExchangeRate> history,
  required Future<void> Function(int rateCupPerUsd) onSave,
}) {
  final animations = context.animations;
  return showModalBottomSheet<int>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetCtx) {
      return _ExchangeRateSheetContent(
        initialRate: initialRate,
        history: history,
        onSave: onSave,
      );
    },
  );
}

class _ExchangeRateSheetContent extends HookWidget {
  const _ExchangeRateSheetContent({
    required this.initialRate,
    required this.history,
    required this.onSave,
  });

  final int initialRate;
  final List<ExchangeRate> history;
  final Future<void> Function(int rateCupPerUsd) onSave;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    final rate = useState<int>(initialRate > 0 ? initialRate : 980);
    final saveStatus = useState<AppSaveStatus>(AppSaveStatus.idle);

    Future<void> openKeypad() async {
      final picked = await showNumericKeypadSheet(
        context,
        initialValue: rate.value,
        title: l10n.rateSheetTitle,
        suffix: 'CUP',
        maxDigits: 5,
      );
      if (picked != null && picked > 0) {
        rate.value = picked;
      }
    }

    Future<void> handleSave() async {
      if (rate.value <= 0) {
        saveStatus.value = AppSaveStatus.error;
        return;
      }
      saveStatus.value = AppSaveStatus.saving;
      try {
        await onSave(rate.value);
        saveStatus.value = AppSaveStatus.done;
        if (context.mounted) {
          Navigator.of(context).pop(rate.value);
        }
      } catch (_) {
        saveStatus.value = AppSaveStatus.error;
      }
    }

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: AppRadius.sheetBorder,
        border: Border(
          top: BorderSide(color: colors.outline, width: tokens.borderWidth),
          left: BorderSide(color: colors.outline, width: tokens.borderWidth),
          right: BorderSide(color: colors.outline, width: tokens.borderWidth),
        ),
      ),
      padding: EdgeInsets.fromLTRB(
        AppSpacing.l16,
        AppSpacing.m12,
        AppSpacing.l16,
        MediaQuery.paddingOf(context).bottom + AppSpacing.l16,
      ),
      child: SingleChildScrollView(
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
            Text(l10n.rateSheetTitle, style: context.text.title),
            verticalSpace(2),
            Text(l10n.rateStepHint, style: context.text.help),
            verticalSpaceM,
            AppCard(
              backgroundColor: colors.secondaryContainer,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  Row(
                    children: [
                      _StepChipButton(
                        label: '−10',
                        onTap: () {
                          final next = rate.value - 10;
                          if (next > 0) rate.value = next;
                        },
                      ),
                      horizontalSpaceS,
                      Expanded(
                        child: Pressable(
                          onTap: openKeypad,
                          hasShadow: false,
                          borderRadius: AppRadius.keyBorder,
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 12,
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
                              children: [
                                Text(
                                  '1 USD',
                                  style: AppTextStyles.style(
                                    size: 12,
                                    weight: FontWeight.w600,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                                verticalSpace(2),
                                BumpOnChange(
                                  trigger: rate.value,
                                  child: Text(
                                    MoneyFormat.cup(rate.value, locale: locale),
                                    style: context.text.smallFigure,
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      horizontalSpaceS,
                      _StepChipButton(
                        label: '+10',
                        onTap: () => rate.value = rate.value + 10,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            if (history.isNotEmpty) ...[
              verticalSpaceM,
              SectionLabel(l10n.ratePreviousTitle),
              verticalSpaceS,
              AppCard(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    for (var i = 0; i < history.take(4).length; i++) ...[
                      if (i > 0) const AppDivider(),
                      _HistoryRow(
                        item: history[i],
                        onSelect: () => rate.value = history[i].rateCupPerUsd,
                      ),
                    ],
                  ],
                ),
              ),
            ],
            verticalSpaceL,
            AppSavingButton(
              status: saveStatus.value,
              idleLabel: l10n.rateSaveToday,
              savingLabel: l10n.loadingSaving,
              doneLabel: l10n.loadingSaved,
              errorLabel: l10n.rateInvalid,
              idleIcon: Symbols.check_rounded,
              onPressed: handleSave,
            ),
          ],
        ),
      ),
    );
  }
}

class _StepChipButton extends StatelessWidget {
  const _StepChipButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    return Pressable(
      onTap: onTap,
      hasShadow: false,
      borderRadius: AppRadius.keyBorder,
      child: Container(
        constraints: const BoxConstraints(
          minWidth: 56,
          minHeight: AppSpacing.minTouch48,
        ),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.keyBorder,
          border: Border.all(color: colors.outline, width: tokens.borderWidth),
        ),
        child: Text(
          label,
          style: AppTextStyles.style(
            size: 16,
            weight: FontWeight.w800,
            color: colors.onSurface,
            tabular: true,
          ),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({required this.item, required this.onSelect});

  final ExchangeRate item;
  final VoidCallback onSelect;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final locale = context.localeCode;
    final today = DateTime.now();
    final isToday =
        item.recordedAt.year == today.year &&
        item.recordedAt.month == today.month &&
        item.recordedAt.day == today.day;
    final dateText = isToday
        ? l10n.rateHistoryToday
        : '${item.recordedAt.day.toString().padLeft(2, '0')}/${item.recordedAt.month.toString().padLeft(2, '0')}';

    return InkWell(
      onTap: AppHaptics.wrap(onSelect),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 10),
        child: Row(
          children: [
            Expanded(
              child: Text(
                dateText,
                style: AppTextStyles.style(
                  size: 14,
                  weight: FontWeight.w600,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
            Text(
              MoneyFormat.cup(item.rateCupPerUsd, locale: locale),
              style: AppTextStyles.style(
                size: 15,
                weight: FontWeight.w800,
                color: colors.onSurface,
                tabular: true,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
