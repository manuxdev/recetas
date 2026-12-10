import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_card.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// L7: Tarjeta de error con lenguaje claro: dice qué falló, aclara que los
/// números guardados siguen intactos y ofrece reintentar y una salida opcional.
class AppLoadErrorCard extends StatelessWidget {
  const AppLoadErrorCard({
    super.key,
    required this.title,
    required this.message,
    this.onRetry,
    this.retryLabel,
    this.secondaryLabel,
    this.onSecondary,
    this.icon = Symbols.sd_card_alert_rounded,
  });

  final String title;
  final String message;
  final VoidCallback? onRetry;
  final String? retryLabel;
  final String? secondaryLabel;
  final VoidCallback? onSecondary;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;

    return AppCard(
      backgroundColor: colors.errorContainer,
      padding: const EdgeInsets.all(14),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcon(icon, size: 24, color: colors.onErrorContainer),
              horizontalSpaceS,
              Expanded(
                child: RichText(
                  text: TextSpan(
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w400,
                      height: 1.4,
                      color: colors.onSurface,
                    ),
                    children: [
                      TextSpan(
                        text: title,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      if (message.isNotEmpty) TextSpan(text: ' $message'),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (onRetry != null ||
              (secondaryLabel != null && onSecondary != null)) ...[
            verticalSpaceM,
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              children: [
                if (onRetry != null)
                  AppButton.secondary(
                    label: retryLabel ?? l10n.loadingRetry,
                    icon: Symbols.refresh_rounded,
                    compact: true,
                    onPressed: onRetry,
                  ),
                if (secondaryLabel != null && onSecondary != null)
                  OutlinedButton(
                    onPressed: () {
                      AppHaptics.tap();
                      onSecondary!();
                    },
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(0, 44),
                      foregroundColor: colors.onSurface,
                      side: BorderSide(
                        color: colors.outline,
                        width: context.tokens.borderWidth,
                      ),
                      shape: const RoundedRectangleBorder(
                        borderRadius: AppRadius.pillBorder,
                      ),
                    ),
                    child: Text(
                      secondaryLabel!,
                      style: AppTextStyles.style(
                        size: 14,
                        weight: FontWeight.w700,
                        color: colors.onSurface,
                      ),
                    ),
                  ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}
