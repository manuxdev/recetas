import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

// Duración por defecto de visibilidad del aviso Deshacer (no es animación).
const Duration _defaultUndoDuration = Duration(seconds: 5);

/// C09: Hoja inferior de confirmación (sube en 320 ms, baja en 220 ms) con
/// botón rojo destructivo y botón secundario. Devuelve `true` si se confirma.
Future<bool> showAppConfirmSheet(
  BuildContext context, {
  required String title,
  required String message,
  String? confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) async {
  final animations = context.animations;
  final result = await showModalBottomSheet<bool>(
    context: context,
    useSafeArea: true,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetContext) {
      final colors = sheetContext.colors;
      final tokens = sheetContext.tokens;
      final l10n = sheetContext.l10n;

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
          18,
          10,
          18,
          MediaQuery.paddingOf(sheetContext).bottom + 18,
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
            Text(
              title,
              style: AppTextStyles.style(
                size: 22,
                weight: FontWeight.w800,
                height: 1.2,
                color: colors.onSurface,
              ),
            ),
            verticalSpaceS,
            Text(
              message,
              style: AppTextStyles.style(
                size: 15,
                weight: FontWeight.w400,
                height: 1.45,
                color: colors.onSurfaceVariant,
              ),
            ),
            verticalSpaceXl,
            Row(
              children: [
                Expanded(
                  child: AppButton.secondary(
                    label: cancelLabel ?? l10n.actionKeepIt,
                    onPressed: () => Navigator.of(sheetContext).pop(false),
                    expanded: true,
                  ),
                ),
                horizontalSpace(10),
                Expanded(
                  child: AppButton(
                    label: confirmLabel ?? l10n.actionConfirmDelete,
                    variant: destructive
                        ? AppButtonVariant.danger
                        : AppButtonVariant.primary,
                    onPressed: () => Navigator.of(sheetContext).pop(true),
                    expanded: true,
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
  return result ?? false;
}

/// C10: Snackbar flotante color chocolate con botón "Deshacer" y barra
/// inferior mantequilla que cuenta el tiempo restante.
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showUndoSnack(
  BuildContext context, {
  required String message,
  required VoidCallback onUndo,
  String? undoLabel,
  Duration duration = _defaultUndoDuration,
  bool showSuccessBadge = false,
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  final resolvedUndoLabel = undoLabel ?? context.l10n.actionUndo;

  return messenger.showSnackBar(
    SnackBar(
      duration: duration,
      elevation: 0,
      backgroundColor: Colors.transparent,
      padding: EdgeInsets.zero,
      margin: const EdgeInsets.fromLTRB(
        AppSpacing.m12,
        0,
        AppSpacing.m12,
        AppSpacing.m12,
      ),
      behavior: SnackBarBehavior.floating,
      content: _UndoSnackBody(
        message: message,
        undoLabel: resolvedUndoLabel,
        duration: duration,
        showSuccessBadge: showSuccessBadge,
        onUndo: () {
          messenger.hideCurrentSnackBar();
          onUndo();
        },
      ),
    ),
  );
}

class _UndoSnackBody extends HookWidget {
  const _UndoSnackBody({
    required this.message,
    required this.undoLabel,
    required this.duration,
    required this.showSuccessBadge,
    required this.onUndo,
  });

  final String message;
  final String undoLabel;
  final Duration duration;
  final bool showSuccessBadge;
  final VoidCallback onUndo;

  @override
  Widget build(BuildContext context) {
    final progress = useAnimationController(
      duration: duration,
      initialValue: 1.0,
    );
    useEffect(() {
      progress.reverse();
      return null;
    }, [progress]);

    final colors = context.colors;
    final tokens = context.tokens;

    return ClipRRect(
      borderRadius: AppRadius.pillBorder,
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.buttonHeight52),
        color: tokens.navBand,
        child: Stack(
          alignment: Alignment.bottomLeft,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(showSuccessBadge ? 8 : 18, 4, 6, 7),
              child: Row(
                children: [
                  if (showSuccessBadge) ...[
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: tokens.successContainer,
                        shape: BoxShape.circle,
                      ),
                      child: Center(
                        child: AppIcon(
                          Symbols.check_rounded,
                          size: 20,
                          color: tokens.onSuccessContainer,
                        ),
                      ),
                    ),
                    horizontalSpaceS,
                  ],
                  Expanded(
                    child: Text(
                      message,
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w400,
                        color: tokens.onNavBand,
                      ),
                    ),
                  ),
                  TextButton(
                    onPressed: AppHaptics.wrap(onUndo),
                    style: TextButton.styleFrom(
                      foregroundColor: colors.primary,
                      minimumSize: const Size(
                        AppSpacing.minTouch48,
                        AppSpacing.minTouch48,
                      ),
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                    ),
                    child: Text(
                      undoLabel,
                      style: AppTextStyles.style(
                        size: 15,
                        weight: FontWeight.w800,
                        color: colors.primary,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            AnimatedBuilder(
              animation: progress,
              builder: (context, _) {
                return FractionallySizedBox(
                  widthFactor: progress.value,
                  child: Container(height: 3, color: colors.primary),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
