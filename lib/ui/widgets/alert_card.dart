import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

enum AlertKind {
  /// Aviso de frescura (`tertiary`, glaseado rosa).
  freshness,

  /// Recordatorio de cobro (`secondaryContainer`, kraft).
  collection,

  /// Consejo o pendiente de revisión (`surface`, blanco/oscuro con contorno).
  tip,
}

/// Modelo visual de datos para [AlertList].
@immutable
class AlertItem {
  const AlertItem({
    required this.id,
    required this.kind,
    required this.lead,
    required this.body,
    this.icon,
    this.onTap,
  });

  final String id;
  final AlertKind kind;
  final String lead;
  final String body;
  final IconData? icon;
  final VoidCallback? onTap;
}

/// C08: Tarjeta individual de aviso descartable (frescura o cobro).
class AlertCard extends StatelessWidget {
  const AlertCard({
    super.key,
    required this.kind,
    required this.lead,
    required this.body,
    this.icon,
    this.onTap,
    this.onDismiss,
  });

  final AlertKind kind;
  final String lead;
  final String body;
  final IconData? icon;
  final VoidCallback? onTap;
  final VoidCallback? onDismiss;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    final bg = switch (kind) {
      AlertKind.freshness => colors.tertiary,
      AlertKind.collection => colors.secondaryContainer,
      AlertKind.tip => colors.surface,
    };
    final fg = switch (kind) {
      AlertKind.freshness => colors.onTertiary,
      AlertKind.collection => colors.onSecondaryContainer,
      AlertKind.tip => colors.onSurface,
    };
    final resolvedIcon =
        icon ??
        switch (kind) {
          AlertKind.freshness => Symbols.schedule_rounded,
          AlertKind.collection => Symbols.storefront_rounded,
          AlertKind.tip => Symbols.lightbulb_rounded,
        };

    return GestureDetector(
      onTap: AppHaptics.wrap(onTap),
      child: Container(
        constraints: const BoxConstraints(minHeight: AppSpacing.minTouch48),
        padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: AppRadius.cardBorder,
          border: Border.all(color: colors.outline, width: tokens.borderWidth),
        ),
        child: Row(
          children: [
            AppIcon(resolvedIcon, size: 24, color: fg),
            horizontalSpaceM,
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: lead,
                        style: AppTextStyles.style(
                          size: 15,
                          weight: FontWeight.w700,
                          height: 1.35,
                          color: fg,
                        ),
                      ),
                      TextSpan(
                        text: body,
                        style: AppTextStyles.style(
                          size: 15,
                          weight: FontWeight.w400,
                          height: 1.35,
                          color: fg,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (onDismiss != null)
              AppIconButton(
                icon: Symbols.close_rounded,
                onPressed: onDismiss,
                semanticLabel: context.l10n.actionDismiss,
                outlined: false,
                foregroundColor: fg,
                iconSize: 22,
              ),
          ],
        ),
      ),
    );
  }
}

/// C08: Lista animada de avisos que salen de costado y cierran su espacio
/// vertical al descartarse para que los de abajo suban suavemente.
class AlertList extends HookWidget {
  const AlertList({super.key, required this.items, required this.onDismissed});

  final List<AlertItem> items;
  final ValueChanged<String> onDismissed;

  @override
  Widget build(BuildContext context) {
    final exitingIds = useState<Set<String>>({});
    final animations = context.animations;

    Future<void> handleDismiss(String id) async {
      if (exitingIds.value.contains(id)) return;
      exitingIds.value = {...exitingIds.value, id};
      await Future<void>.delayed(animations.exit);
      if (!context.mounted) return;
      onDismissed(id);
      final next = Set<String>.from(exitingIds.value)..remove(id);
      exitingIds.value = next;
    }

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final item in items)
          _AnimatedAlertRow(
            key: ValueKey(item.id),
            exiting: exitingIds.value.contains(item.id),
            animations: animations,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: AlertCard(
                kind: item.kind,
                lead: item.lead,
                body: item.body,
                icon: item.icon,
                onTap: item.onTap,
                onDismiss: () => handleDismiss(item.id),
              ),
            ),
          ),
      ],
    );
  }
}

class _AnimatedAlertRow extends StatelessWidget {
  const _AnimatedAlertRow({
    super.key,
    required this.exiting,
    required this.animations,
    required this.child,
  });

  final bool exiting;
  final AppAnimations animations;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return ClipRect(
      child: AnimatedSize(
        duration: animations.exit,
        curve: animations.standardCurve,
        alignment: Alignment.topCenter,
        child: exiting
            ? const SizedBox(width: double.infinity, height: 0)
            : AnimatedSlide(
                offset: (!animations.reduced && exiting)
                    ? const Offset(0.4, 0)
                    : Offset.zero,
                duration: animations.exit,
                curve: animations.exitCurve,
                child: AnimatedOpacity(
                  opacity: exiting ? 0 : 1,
                  duration: animations.exit,
                  curve: animations.standardCurve,
                  child: child,
                ),
              ),
      ),
    );
  }
}
