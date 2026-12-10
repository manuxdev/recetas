import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// L6: Tarjeta oscura de progreso con pasos en palabras para procesos de > 2 s
/// (cargar ejemplo, copia de seguridad, restaurar).
class AppSteppedProgressCard extends StatelessWidget {
  const AppSteppedProgressCard({
    super.key,
    required this.steps,
    required this.completedSteps,
    required this.title,
    required this.subtitle,
  });

  final List<String> steps;
  final int completedSteps;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final total = steps.isEmpty ? 1 : steps.length;
    final done = completedSteps >= total;
    final pct = (completedSteps / total).clamp(0.0, 1.0);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.l16),
      decoration: BoxDecoration(
        color: tokens.navBand,
        borderRadius: AppRadius.cardBorder,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: colors.primary,
                  shape: BoxShape.circle,
                ),
                child: Center(
                  child: AnimatedRotation(
                    turns: done ? 0 : (completedSteps * 0.25),
                    duration: animations.progressFill,
                    curve: animations.bounceCurve,
                    child: AppIcon(
                      done
                          ? Symbols.check_rounded
                          : Symbols.bakery_dining_rounded,
                      size: 26,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
              ),
              horizontalSpaceM,
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: AppTextStyles.style(
                        size: 17,
                        weight: FontWeight.w800,
                        color: tokens.onNavBand,
                      ),
                    ),
                    Text(
                      subtitle,
                      style: AppTextStyles.style(
                        size: 13,
                        weight: FontWeight.w400,
                        color: colors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          verticalSpaceM,
          ClipRRect(
            borderRadius: AppRadius.pillBorder,
            child: Container(
              height: 12,
              color: tokens.timerTrack,
              alignment: Alignment.centerLeft,
              child: AnimatedFractionallySizedBox(
                widthFactor: pct,
                duration: animations.progressFill,
                curve: animations.screenCurve,
                child: Container(
                  decoration: BoxDecoration(
                    color: colors.primary,
                    borderRadius: AppRadius.pillBorder,
                  ),
                ),
              ),
            ),
          ),
          verticalSpaceM,
          for (var i = 0; i < steps.length; i++) ...[
            if (i > 0) verticalSpace(6),
            _ProgressStepRow(
              label: steps[i],
              isDone: i < completedSteps,
              isCurrentOrDone: i <= completedSteps,
            ),
          ],
        ],
      ),
    );
  }
}

class _ProgressStepRow extends StatelessWidget {
  const _ProgressStepRow({
    required this.label,
    required this.isDone,
    required this.isCurrentOrDone,
  });

  final String label;
  final bool isDone;
  final bool isCurrentOrDone;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    return AnimatedOpacity(
      opacity: isCurrentOrDone ? 1.0 : 0.45,
      duration: animations.quick,
      curve: animations.quickCurve,
      child: Row(
        children: [
          AnimatedContainer(
            duration: animations.quick,
            curve: animations.quickCurve,
            width: 22,
            height: 22,
            decoration: BoxDecoration(
              color: isDone ? colors.primary : Colors.transparent,
              shape: BoxShape.circle,
              border: Border.all(
                color: tokens.onNavBand,
                width: tokens.borderWidth,
              ),
            ),
            child: Center(
              child: AnimatedScale(
                scale: isDone ? 1.0 : 0.0,
                duration: animations.faceScale,
                curve: animations.bounceCurve,
                child: AppIcon(
                  Symbols.check_rounded,
                  size: 14,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
          horizontalSpaceS,
          Expanded(
            child: Text(
              label,
              style: AppTextStyles.style(
                size: 14,
                weight: FontWeight.w400,
                color: tokens.onNavBand,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Abre una hoja modal con progreso real paso a paso mientras ejecuta [tasks].
Future<void> showSteppedProgressSheet(
  BuildContext context, {
  required String activeTitle,
  required String doneTitle,
  required String doneSubtitle,
  required String doneActionLabel,
  required String Function(int step, int total, String label)
  activeSubtitleBuilder,
  required List<(String label, Future<void> Function() task)> tasks,
}) async {
  final animations = context.animations;
  final colors = context.colors;
  final tokens = context.tokens;

  await showModalBottomSheet<void>(
    context: context,
    isDismissible: false,
    enableDrag: false,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetCtx) {
      return _SteppedProgressSheetBody(
        activeTitle: activeTitle,
        doneTitle: doneTitle,
        doneSubtitle: doneSubtitle,
        doneActionLabel: doneActionLabel,
        activeSubtitleBuilder: activeSubtitleBuilder,
        tasks: tasks,
        sheetColor: colors.surface,
      );
    },
  );
}

class _SteppedProgressSheetBody extends HookWidget {
  const _SteppedProgressSheetBody({
    required this.activeTitle,
    required this.doneTitle,
    required this.doneSubtitle,
    required this.doneActionLabel,
    required this.activeSubtitleBuilder,
    required this.tasks,
    required this.sheetColor,
  });

  final String activeTitle;
  final String doneTitle;
  final String doneSubtitle;
  final String doneActionLabel;
  final String Function(int step, int total, String label)
  activeSubtitleBuilder;
  final List<(String label, Future<void> Function() task)> tasks;
  final Color sheetColor;

  @override
  Widget build(BuildContext context) {
    final completed = useState(0);
    final colors = context.colors;
    final tokens = context.tokens;

    useEffect(() {
      var cancelled = false;
      Future<void>(() async {
        for (var i = 0; i < tasks.length; i++) {
          if (cancelled) return;
          await tasks[i].$2();
          if (!cancelled) {
            completed.value = i + 1;
          }
        }
      });
      return () => cancelled = true;
    }, const []);

    final total = tasks.length;
    final isDone = completed.value >= total;
    final currentLabel = completed.value < total
        ? tasks[completed.value].$1
        : '';

    return Container(
      decoration: BoxDecoration(
        color: sheetColor,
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
          AppSteppedProgressCard(
            steps: tasks.map((e) => e.$1).toList(),
            completedSteps: completed.value,
            title: isDone ? doneTitle : activeTitle,
            subtitle: isDone
                ? doneSubtitle
                : activeSubtitleBuilder(
                    completed.value + 1,
                    total,
                    currentLabel,
                  ),
          ),
          verticalSpaceM,
          AppButton.primary(
            label: doneActionLabel,
            expanded: true,
            onPressed: isDone ? () => Navigator.of(context).pop() : null,
          ),
        ],
      ),
    );
  }
}
