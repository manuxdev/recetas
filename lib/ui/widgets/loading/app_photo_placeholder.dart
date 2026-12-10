import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_icon.dart';

/// L4: Marco para fotos de productos y tandas que reserva espacio con un
/// pulso suave en tono kraft y muestra la imagen con zoom al estar lista.
class AppPhotoFrame extends HookWidget {
  const AppPhotoFrame({
    super.key,
    this.image,
    this.width,
    this.height = 96,
    this.borderRadius = AppRadius.cardBorder,
    this.fallbackIcon = Symbols.bakery_dining_rounded,
    this.fallbackLabel,
    this.fit = BoxFit.cover,
    this.showBorder = false,
  });

  final ImageProvider? image;
  final double? width;
  final double? height;
  final BorderRadius borderRadius;
  final IconData fallbackIcon;
  final String? fallbackLabel;
  final BoxFit fit;
  final bool showBorder;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final loaded = useState(image == null);
    final failed = useState(false);
    // Fuera del efecto: hooks no permite leer InheritedWidgets en initHook.
    final imageConfig = createLocalImageConfiguration(context);

    useEffect(() {
      if (image == null) {
        loaded.value = true;
        failed.value = false;
        return null;
      }
      loaded.value = false;
      failed.value = false;

      final stream = image!.resolve(imageConfig);
      final listener = ImageStreamListener(
        (_, _) {
          loaded.value = true;
          failed.value = false;
        },
        onError: (_, _) {
          loaded.value = true;
          failed.value = true;
        },
      );
      stream.addListener(listener);
      return () => stream.removeListener(listener);
    }, [image]);

    final pulseController = useAnimationController(
      duration: animations.skeletonPulse,
    );
    useEffect(() {
      if (loaded.value || animations.reduced) {
        pulseController.stop();
        return null;
      }
      pulseController.repeat(reverse: true);
      return pulseController.stop;
    }, [loaded.value, animations.reduced, animations.skeletonPulse]);

    final fallback = CustomPaint(
      painter: _StripedPhotoBgPainter(
        light: tokens.photoStripeLight,
        dark: tokens.photoStripeDark,
      ),
      child: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AppIcon(fallbackIcon, size: 30, color: colors.onSurfaceVariant),
            if (fallbackLabel != null) ...[
              verticalSpaceXs,
              Text(
                fallbackLabel!,
                style: AppTextStyles.style(
                  size: 11,
                  weight: FontWeight.w700,
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ],
        ),
      ),
    );

    return ClipRRect(
      borderRadius: borderRadius,
      child: Container(
        width: width,
        height: height,
        decoration: showBorder
            ? BoxDecoration(
                borderRadius: borderRadius,
                border: Border.all(
                  color: colors.outline,
                  width: tokens.borderWidth,
                ),
              )
            : null,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (image == null || failed.value)
              fallback
            else ...[
              Positioned.fill(
                child: AnimatedScale(
                  scale: loaded.value ? 1.0 : 0.88,
                  duration: animations.tagIn,
                  curve: animations.bounceCurve,
                  child: AnimatedOpacity(
                    opacity: loaded.value ? 1.0 : 0.0,
                    duration: animations.screenFade,
                    curve: animations.standardCurve,
                    child: Image(image: image!, fit: fit),
                  ),
                ),
              ),
              Positioned.fill(
                child: IgnorePointer(
                  ignoring: loaded.value,
                  child: AnimatedOpacity(
                    opacity: loaded.value ? 0.0 : 1.0,
                    duration: animations.quick,
                    curve: animations.quickCurve,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Container(color: colors.outlineVariant),
                        AnimatedBuilder(
                          animation: pulseController,
                          builder: (context, _) {
                            return Opacity(
                              opacity: animations.reduced
                                  ? 0.7
                                  : 0.45 + 0.45 * pulseController.value,
                              child: Container(color: tokens.skeletonBorder),
                            );
                          },
                        ),
                        Center(
                          child: AppIcon(
                            Symbols.image_rounded,
                            size: 28,
                            color: tokens.skeletonIcon,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _StripedPhotoBgPainter extends CustomPainter {
  const _StripedPhotoBgPainter({required this.light, required this.dark});

  final Color light;
  final Color dark;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = light);
    final stripePaint = Paint()..color = dark;
    const step = 20.0;
    const width = 10.0;
    for (double x = -size.height; x < size.width + size.height; x += step) {
      final path = Path()
        ..moveTo(x, size.height)
        ..lineTo(x + width, size.height)
        ..lineTo(x + size.height + width, 0)
        ..lineTo(x + size.height, 0)
        ..close();
      canvas.drawPath(path, stripePaint);
    }
  }

  @override
  bool shouldRepaint(covariant _StripedPhotoBgPainter oldDelegate) =>
      oldDelegate.light != light || oldDelegate.dark != dark;
}
