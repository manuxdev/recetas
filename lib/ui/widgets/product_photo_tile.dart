import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/loading/loading.dart';
import 'package:recetas/ui/widgets/motion/bounce_in.dart';

/// C06: Tarjeta de foto de producto. Al seleccionarse sube con sombra dura y
/// muestra el sello ✓ con rebote en la esquina superior derecha.
class ProductPhotoTile extends StatelessWidget {
  const ProductPhotoTile({
    super.key,
    required this.name,
    required this.selected,
    required this.onTap,
    this.subtitle,
    this.image,
    this.placeholderIcon = Symbols.bakery_dining_rounded,
  });

  final String name;
  final bool selected;
  final VoidCallback onTap;
  final String? subtitle;
  final ImageProvider? image;
  final IconData placeholderIcon;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final cardBg = selected ? colors.primary : colors.surface;
    final cardFg = selected ? colors.onPrimary : colors.onSurface;
    final subFg = selected ? colors.onPrimary : colors.onSurfaceVariant;

    return Semantics(
      button: true,
      selected: selected,
      label: subtitle != null ? '$name, $subtitle' : name,
      child: GestureDetector(
        onTap: () {
          AppHaptics.tap();
          onTap();
        },
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            AnimatedContainer(
              duration: animations.tileLift,
              curve: animations.bounceCurve,
              transform: Matrix4.translationValues(
                0,
                (!animations.reduced && selected) ? -3 : 0,
                0,
              ),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: AppRadius.cardBorder,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
                boxShadow: selected ? [tokens.hardShadow] : const [],
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(AppRadius.card - 2),
                    ),
                    child: SizedBox(
                      height: 82,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          border: Border(
                            bottom: BorderSide(
                              color: colors.outline,
                              width: tokens.borderWidth,
                            ),
                          ),
                        ),
                        child: image != null
                            ? AppPhotoFrame(
                                image: image,
                                height: 82,
                                borderRadius: BorderRadius.zero,
                                fallbackIcon: placeholderIcon,
                              )
                            : CustomPaint(
                                painter: _StripedPhotoPainter(
                                  light: tokens.photoStripeLight,
                                  dark: tokens.photoStripeDark,
                                ),
                                child: Center(
                                  child: AppIcon(
                                    placeholderIcon,
                                    size: 32,
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                              ),
                      ),
                    ),
                  ),
                  Flexible(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: AppTextStyles.style(
                              size: 14,
                              weight: FontWeight.w800,
                              height: 1.15,
                              color: cardFg,
                            ),
                          ),
                          if (subtitle != null) ...[
                            verticalSpace(2),
                            Text(
                              subtitle!,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: AppTextStyles.style(
                                size: 12,
                                weight: FontWeight.w400,
                                height: 1.25,
                                color: subFg,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              top: -AppSpacing.s8,
              right: -AppSpacing.s8,
              child: IgnorePointer(
                child: BounceIn(
                  visible: selected,
                  rotationTurnsWhenHidden: -0.08,
                  child: Container(
                    width: 32,
                    height: 32,
                    decoration: BoxDecoration(
                      color: tokens.chipSelectedBg,
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    child: Center(
                      child: AppIcon(
                        Symbols.check_rounded,
                        size: 20,
                        color: tokens.chipSelectedFg,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StripedPhotoPainter extends CustomPainter {
  const _StripedPhotoPainter({required this.light, required this.dark});

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    final bgPaint = Paint()..color = light;
    canvas.drawRect(Offset.zero & size, bgPaint);

    final stripePaint = Paint()
      ..color = dark
      ..strokeWidth = 10;

    final diag = math.sqrt(size.width * size.width + size.height * size.height);
    for (double x = -diag; x < size.width + diag; x += 20) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height, size.height),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _StripedPhotoPainter oldDelegate) {
    return oldDelegate.light != light || oldDelegate.dark != dark;
  }
}
