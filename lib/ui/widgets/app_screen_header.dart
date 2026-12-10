import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';

/// Encabezado estándar de pantalla con botón circular de volver/cerrar (48 dp),
/// título `24 / 800`, subtítulo opcional y widget a la derecha opcional.
class AppScreenHeader extends StatelessWidget {
  const AppScreenHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.onBack,
    this.backIcon = Symbols.arrow_back_rounded,
    this.backTooltip,
    this.trailing,
    this.padding = const EdgeInsets.fromLTRB(
      AppSpacing.l16,
      AppSpacing.s8,
      AppSpacing.l16,
      AppSpacing.m12,
    ),
  });

  final String title;
  final String? subtitle;
  final VoidCallback? onBack;
  final IconData backIcon;
  final String? backTooltip;
  final Widget? trailing;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: padding,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          if (onBack != null) ...[
            AppIconButton(
              icon: backIcon,
              onPressed: onBack,
              semanticLabel: backTooltip ?? context.l10n.actionBack,
            ),
            horizontalSpaceM,
          ],
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(title, style: context.text.title),
                if (subtitle != null) ...[
                  verticalSpace(2),
                  Text(subtitle!, style: context.text.help),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[horizontalSpaceS, trailing!],
        ],
      ),
    );
  }
}
