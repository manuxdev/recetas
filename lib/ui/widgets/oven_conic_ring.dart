import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/motion/bump_on_change.dart';

/// Anillo de S24 como temporizador de cocina: el arco es el tiempo que falta,
/// el dial con marcas gira con un resorte suave al armarlo y al sumar minutos.
class OvenConicRing extends HookWidget {
  const OvenConicRing({
    super.key,
    required this.progress,
    required this.remaining,
    required this.stageName,
    required this.temperatureNote,
    this.motionNonce = 0,
    this.animateFromRemaining,
    this.animateFromProgress,
    this.paused = false,
  });

  /// En pausa la cifra late suave para que se note que el tiempo no corre.
  final bool paused;

  /// Progreso transcurrido entre 0.0 (inicio) y 1.0 (etapa completada).
  final double progress;
  final Duration remaining;
  final String stageName;
  final String temperatureNote;

  /// Cambia al sumar +5 / +2 para disparar el giro de suma.
  final int motionNonce;

  /// Segundos / progreso justo antes de sumar (para el conteo).
  final Duration? animateFromRemaining;
  final double? animateFromProgress;

  // Marcas del dial (una por minuto en una vuelta de 60).
  static const int _ticks = 60;
  static const double _tickStep = math.pi * 2 / _ticks;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;

    final targetSeconds = remaining.isNegative ? 0 : remaining.inSeconds;
    final targetLeft = (1.0 - progress).clamp(0.0, 1.0);

    // Armado inicial: girar el dial desde 0 hasta el tiempo de la etapa.
    final windCtrl = useAnimationController(duration: animations.timerKnob);
    useAnimation(windCtrl);
    final didWind = useRef(false);
    useEffect(() {
      if (didWind.value) return null;
      didWind.value = true;
      if (animations.reduced || targetSeconds <= 0) {
        windCtrl.value = 1;
      } else {
        windCtrl.forward(from: 0);
      }
      return null;
    }, const []);

    // Suma de minutos: giro corto desde el valor previo.
    final addCtrl = useAnimationController(duration: animations.timerAdd);
    useAnimation(addCtrl);
    useEffect(() {
      if (motionNonce == 0) return null;
      if (animations.reduced) {
        addCtrl.value = 1;
      } else {
        addCtrl.forward(from: 0);
      }
      return null;
    }, [motionNonce]);

    // Cuenta regresiva: el arco se desliza entre segundos en vez de saltar.
    final tickCtrl = useAnimationController(duration: animations.timerTick);
    useAnimation(tickCtrl);
    final shownLeft = useRef(targetLeft);
    final tickFrom = useRef(targetLeft);
    useEffect(() {
      tickFrom.value = shownLeft.value;
      if (animations.reduced) {
        tickCtrl.value = 1;
      } else {
        tickCtrl.forward(from: 0);
      }
      return null;
    }, [targetLeft]);

    final pulseCtrl = useAnimationController(
      duration: animations.skeletonPulse,
    );
    final pulse = useAnimation(pulseCtrl);
    useEffect(() {
      if (paused && !animations.reduced) {
        pulseCtrl.repeat(reverse: true);
      } else {
        pulseCtrl.value = 0;
      }
      return null;
    }, [paused, animations.reduced]);
    final digitsOpacity = paused ? 1.0 - 0.55 * pulse : 1.0;

    var displaySeconds = targetSeconds;
    var displayLeft =
        tickFrom.value + (targetLeft - tickFrom.value) * tickCtrl.value;

    if (windCtrl.value < 1 && !animations.reduced) {
      final t = animations.timerSpringCurve.transform(windCtrl.value);
      displayLeft = targetLeft * t;
      displaySeconds = (targetSeconds * t).round().clamp(0, targetSeconds);
    } else if (addCtrl.isAnimating &&
        animateFromRemaining != null &&
        animateFromProgress != null) {
      final t = animations.timerSpringCurve.transform(addCtrl.value);
      final fromS = animateFromRemaining!.inSeconds;
      final fromLeft = (1.0 - animateFromProgress!).clamp(0.0, 1.0);
      displayLeft = fromLeft + (targetLeft - fromLeft) * t;
      displaySeconds = (fromS + (targetSeconds - fromS) * t).round().clamp(
        0,
        targetSeconds,
      );
    }
    if (windCtrl.value < 1 || addCtrl.isAnimating) {
      // Al terminar el resorte, el deslizamiento parte del valor final.
      tickFrom.value = targetLeft;
    }
    shownLeft.value = displayLeft;

    // El rebote puede pasar de una vuelta; el arco se topa en 2π.
    final sweep = math.pi * 2 * displayLeft.clamp(0.0, 1.0);
    final dialRotation = math.pi * 2 * displayLeft;

    return SizedBox(
      width: 264,
      height: 264,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size(264, 264),
            painter: _KitchenTimerPainter(
              sweep: sweep,
              dialRotation: dialRotation,
              activeColor: colors.primary,
              trackColor: tokens.timerTrack,
              tickColor: tokens.navBand,
              indexColor: tokens.onNavBand,
            ),
          ),
          Container(
            width: 212,
            height: 212,
            decoration: BoxDecoration(
              color: tokens.navBand,
              shape: BoxShape.circle,
            ),
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.l16),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  stageName,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTextStyles.style(
                    size: 14,
                    weight: FontWeight.w700,
                    color: colors.primary,
                  ),
                ),
                verticalSpaceXs,
                BumpOnChange(
                  trigger: motionNonce,
                  bumpScale: 1.08,
                  child: Opacity(
                    opacity: digitsOpacity,
                    child: Text(
                      QuantityFormat.mmss(Duration(seconds: displaySeconds)),
                      style: AppTextStyles.style(
                        size: 60,
                        weight: FontWeight.w800,
                        height: 1.0,
                        letterSpacing: -2.0,
                        color: tokens.onNavBand,
                        tabular: true,
                      ),
                    ),
                  ),
                ),
                if (temperatureNote.isNotEmpty) ...[
                  verticalSpaceXs,
                  Text(
                    temperatureNote,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: AppTextStyles.style(
                      size: 13,
                      weight: FontWeight.w400,
                      color: colors.secondaryContainer,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Chip “+5 min” que sube desde el botón que lo disparó y se desvanece.
class TimerAddBurst extends HookWidget {
  const TimerAddBurst({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;
    final animations = context.animations;
    final ctrl = useAnimationController(duration: animations.timerBurst);
    useEffect(() {
      ctrl.forward(from: 0);
      return null;
    }, const []);
    final t = useAnimation(ctrl);

    if (animations.reduced || t >= 1) return const SizedBox.shrink();

    // Entra rápido con rebote, se sostiene y sale hacia arriba.
    final rise = animations.bounceCurve.transform((t / 0.35).clamp(0.0, 1.0));
    final fadeOut = ((t - 0.65) / 0.35).clamp(0.0, 1.0);
    final opacity = (t / 0.15).clamp(0.0, 1.0) * (1.0 - fadeOut);
    final dy = 12.0 * (1.0 - rise) - 14.0 * fadeOut;

    return IgnorePointer(
      child: Opacity(
        opacity: opacity,
        child: Transform.translate(
          offset: Offset(0, dy),
          child: Transform.scale(
            scale: 0.9 + 0.1 * rise,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
              decoration: BoxDecoration(
                color: colors.primary,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(
                  color: tokens.onNavBand,
                  width: tokens.borderWidth,
                ),
              ),
              child: Text(
                label,
                style: AppTextStyles.style(
                  size: 16,
                  weight: FontWeight.w800,
                  color: colors.onPrimary,
                  tabular: true,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _KitchenTimerPainter extends CustomPainter {
  const _KitchenTimerPainter({
    required this.sweep,
    required this.dialRotation,
    required this.activeColor,
    required this.trackColor,
    required this.tickColor,
    required this.indexColor,
  });

  /// Ángulo del tiempo que falta (0..2π), desde las 12 en sentido horario.
  final double sweep;

  /// Giro del dial con marcas (sigue al arco; a saltos mientras se arma).
  final double dialRotation;
  final Color activeColor;
  final Color trackColor;
  final Color tickColor;
  final Color indexColor;

  @override
  void paint(Canvas canvas, Size size) {
    const strokeWidth = 26.0;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(strokeWidth / 2 + 4);
    final center = rect.center;
    final radius = arcRect.width / 2;
    const top = -math.pi / 2;

    canvas.drawArc(
      arcRect,
      0,
      math.pi * 2,
      false,
      Paint()
        ..color = trackColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth,
    );

    if (sweep > 0) {
      canvas.drawArc(
        arcRect,
        top,
        sweep,
        false,
        Paint()
          ..color = activeColor
          ..style = PaintingStyle.stroke
          ..strokeWidth = strokeWidth
          ..strokeCap = StrokeCap.butt,
      );
    }

    // Marcas del dial: giran con la perilla (cada 5 más largas).
    final tickPaint = Paint()
      ..color = tickColor
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < OvenConicRing._ticks; i++) {
      final major = i % 5 == 0;
      final a = top + i * OvenConicRing._tickStep - dialRotation;
      final inner = radius - (major ? 9 : 5);
      final outer = radius + (major ? 9 : 5);
      tickPaint.strokeWidth = major ? 3 : 1.6;
      canvas.drawLine(
        Offset(
          center.dx + inner * math.cos(a),
          center.dy + inner * math.sin(a),
        ),
        Offset(
          center.dx + outer * math.cos(a),
          center.dy + outer * math.sin(a),
        ),
        tickPaint,
      );
    }

    // Índice fijo arriba (la flecha del temporizador).
    final indexPath = Path()
      ..moveTo(center.dx - 8, 0)
      ..lineTo(center.dx + 8, 0)
      ..lineTo(center.dx, 12)
      ..close();
    canvas.drawPath(indexPath, Paint()..color = indexColor);

    // Perilla en el extremo del tiempo que falta.
    final knobAngle = top + sweep;
    final knob = Offset(
      center.dx + radius * math.cos(knobAngle),
      center.dy + radius * math.sin(knobAngle),
    );
    canvas.drawCircle(knob, 13, Paint()..color = activeColor);
    canvas.drawCircle(
      knob,
      13,
      Paint()
        ..color = tickColor
        ..style = PaintingStyle.stroke
        ..strokeWidth = 3,
    );
    // Muesca de agarre orientada hacia el centro.
    canvas.drawLine(
      Offset(
        knob.dx - 6 * math.cos(knobAngle),
        knob.dy - 6 * math.sin(knobAngle),
      ),
      Offset(
        knob.dx + 6 * math.cos(knobAngle),
        knob.dy + 6 * math.sin(knobAngle),
      ),
      Paint()
        ..color = tickColor
        ..strokeWidth = 3
        ..strokeCap = StrokeCap.round,
    );
  }

  @override
  bool shouldRepaint(covariant _KitchenTimerPainter old) {
    return old.sweep != sweep ||
        old.dialRotation != dialRotation ||
        old.activeColor != activeColor ||
        old.trackColor != trackColor ||
        old.tickColor != tickColor ||
        old.indexColor != indexColor;
  }
}
