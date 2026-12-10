import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// C13: Tarjeta de foto de la tanda para control de calidad (S25) con estado
/// vacío punteado y transición con rebote al capturar/adjuntar foto.
class BatchPhotoCard extends StatelessWidget {
  const BatchPhotoCard({
    super.key,
    required this.hasPhoto,
    this.photoPath,
    required this.takePhotoLabel,
    required this.photoCaption,
    required this.removeSemanticLabel,
    required this.onTakePhoto,
    required this.onRemovePhoto,
  });

  final bool hasPhoto;
  final String? photoPath;
  final String takePhotoLabel;
  final String photoCaption;
  final String removeSemanticLabel;
  final VoidCallback onTakePhoto;
  final VoidCallback onRemovePhoto;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    return SizedBox(
      height: 150,
      child: AnimatedSwitcher(
        duration: animations.bounceIn,
        switchInCurve: animations.bounceCurve,
        switchOutCurve: animations.exitCurve,
        child: !hasPhoto
            ? CustomPaint(
                key: const ValueKey('photo_empty'),
                painter: _DashedBorderPainter(
                  color: colors.outline,
                  radius: AppRadius.card,
                  strokeWidth: tokens.borderWidth,
                ),
                child: Center(
                  child: AppButton.secondary(
                    label: takePhotoLabel,
                    icon: Symbols.photo_camera_rounded,
                    compact: true,
                    onPressed: onTakePhoto,
                  ),
                ),
              )
            : Stack(
                key: const ValueKey('photo_filled'),
                fit: StackFit.expand,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      borderRadius: AppRadius.cardBorder,
                      border: Border.all(
                        color: colors.outline,
                        width: tokens.borderWidth,
                      ),
                    ),
                    clipBehavior: Clip.antiAlias,
                    child: _buildPhotoBody(context),
                  ),
                  Positioned(
                    right: AppSpacing.s8,
                    bottom: AppSpacing.s8,
                    child: AppIconButton(
                      icon: Symbols.delete_rounded,
                      semanticLabel: removeSemanticLabel,
                      onPressed: onRemovePhoto,
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _buildPhotoBody(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final path = LocalMediaPath.resolve(photoPath);
    if (!kIsWeb && path != null && path.isNotEmpty) {
      final file = File(path);
      if (file.existsSync()) {
        return Image.file(
          file,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) =>
              _buildStripedPlaceholder(context, colors, tokens),
        );
      }
    }
    return _buildStripedPlaceholder(context, colors, tokens);
  }

  Widget _buildStripedPlaceholder(
    BuildContext context,
    ColorScheme colors,
    AppTokens tokens,
  ) {
    return CustomPaint(
      painter: _PhotoStripesPainter(
        light: tokens.photoStripeLight,
        dark: tokens.photoStripeDark,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(
              Symbols.bakery_dining_rounded,
              size: 40,
              color: colors.onSurfaceVariant,
            ),
            verticalSpaceXs,
            Text(photoCaption, style: context.text.help),
          ],
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  const _DashedBorderPainter({
    required this.color,
    required this.radius,
    required this.strokeWidth,
  });

  final Color color;
  final double radius;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = strokeWidth
      ..style = PaintingStyle.stroke;

    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(radius),
    );
    final path = Path()..addRRect(rrect);
    for (final metric in path.computeMetrics()) {
      var distance = 0.0;
      const dash = 8.0;
      const gap = 6.0;
      while (distance < metric.length) {
        final end = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, end), paint);
        distance += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(covariant _DashedBorderPainter oldDelegate) {
    return oldDelegate.color != color ||
        oldDelegate.radius != radius ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

class _PhotoStripesPainter extends CustomPainter {
  const _PhotoStripesPainter({required this.light, required this.dark});

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = light);
    final stripePaint = Paint()
      ..color = dark
      ..strokeWidth = 12;
    final diag = math.sqrt(size.width * size.width + size.height * size.height);
    for (double x = -diag; x < size.width + diag; x += 24) {
      canvas.drawLine(
        Offset(x, 0),
        Offset(x - size.height, size.height),
        stripePaint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _PhotoStripesPainter oldDelegate) {
    return oldDelegate.light != light || oldDelegate.dark != dark;
  }
}
