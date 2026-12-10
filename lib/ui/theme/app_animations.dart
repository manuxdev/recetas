import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Tokens de animación globales y resolutor de movimiento reducido.
///
/// Obtener siempre vía `AppAnimations.of(context)` o `context.animations` para
/// respetar `MediaQuery.disableAnimationsOf(context)` en toda la app.
@immutable
class AppAnimations {
  const AppAnimations._({required this.reduced});

  factory AppAnimations.of(BuildContext context) {
    final disabled = MediaQuery.disableAnimationsOf(context);
    return AppAnimations._(reduced: disabled);
  }

  /// Verdadero cuando el sistema pide reducir animaciones (solo fundidos).
  final bool reduced;

  // Duraciones base (en milisegundos)
  static const Duration rawPress = Duration(milliseconds: 90);
  static const Duration rawCaretFade = Duration(milliseconds: 120);
  static const Duration rawTagDelay = Duration(milliseconds: 120);
  static const Duration rawTagLabelHide = Duration(milliseconds: 120);
  static const Duration rawBump = Duration(milliseconds: 130);
  static const Duration rawTagLabelReturnDelay = Duration(milliseconds: 140);
  static const Duration rawQuick = Duration(milliseconds: 160);
  static const Duration rawBunBounce = Duration(milliseconds: 180);
  static const Duration rawExit = Duration(milliseconds: 200);
  static const Duration rawSheetOut = Duration(milliseconds: 220);
  static const Duration rawScreenFade = Duration(milliseconds: 220);
  static const Duration rawChipReveal = Duration(milliseconds: 220);
  static const Duration rawTileLift = Duration(milliseconds: 220);
  static const Duration rawSegmentSlide = Duration(milliseconds: 280);
  static const Duration rawFaceScale = Duration(milliseconds: 280);
  static const Duration rawSplashFade = Duration(milliseconds: 320);
  static const Duration rawTagLabelReturn = Duration(milliseconds: 300);
  static const Duration rawBounce = Duration(milliseconds: 320);
  static const Duration rawSheetIn = Duration(milliseconds: 320);
  static const Duration rawScreen = Duration(milliseconds: 340);
  static const Duration rawRingTransition = Duration(milliseconds: 420);
  static const Duration rawTagIn = Duration(milliseconds: 420);
  static const Duration rawProgressFill = Duration(milliseconds: 500);
  static const Duration rawSplashIcon = Duration(milliseconds: 800);
  static const Duration rawBellShake = Duration(milliseconds: 140);
  static const Duration rawErrorShake = Duration(milliseconds: 60);
  static const Duration rawRefreshSpin = Duration(milliseconds: 520);
  static const Duration rawWelcomeTagDrop = Duration(milliseconds: 520);
  static const Duration rawWelcomeTagStep = Duration(milliseconds: 140);
  static const Duration rawCascadeStep = Duration(milliseconds: 50);
  static const Duration rawCountUp = Duration(milliseconds: 700);
  static const Duration rawSkeletonPulse = Duration(milliseconds: 700);

  /// Giro de perilla al armar el temporizador (S24).
  static const Duration rawTimerKnob = Duration(milliseconds: 1100);

  /// Avance del anillo / cifra al sumar minutos (+5 / +2).
  static const Duration rawTimerAdd = Duration(milliseconds: 760);

  /// Deslizamiento del arco entre segundos para que no avance a saltos.
  static const Duration rawTimerTick = Duration(seconds: 1);

  /// Chip “+5 min” que sube sobre el botón tras sumar.
  static const Duration rawTimerBurst = Duration(milliseconds: 900);

  /// Pantallas que suben desde abajo (S24). En ms porque el router los exige const int.
  static const int rawSheetRouteInMs = 380;
  static const int rawSheetRouteOutMs = 280;

  // Umbrales y cadencias que no son animaciones (tiempos de espera UI)
  static const Duration loadingGraceDelay = Duration(milliseconds: 300);
  static const Duration splashDotsDelay = Duration(milliseconds: 600);
  static const Duration bunStepInterval = Duration(milliseconds: 140);

  /// Pausa en S04 tras otorgar avisos para ver el estado de confirmación.
  static const Duration permissionConfirmHold = Duration(milliseconds: 1800);

  // Curvas base
  static const Curve rawPressCurve = Curves.linear;
  static const Curve rawQuickCurve = Curves.easeOut;
  static const Curve rawStandardCurve = Curves.easeOut;
  static const Curve rawBounceCurve = Cubic(0.34, 1.56, 0.64, 1.0);
  static const Curve rawSegmentCurve = Cubic(0.34, 1.30, 0.64, 1.0);
  static const Curve rawExitCurve = Cubic(0.50, 0.0, 0.90, 0.40);
  static const Curve rawScreenCurve = Cubic(0.20, 0.80, 0.20, 1.0);
  static const Curve rawCountUpCurve = Curves.easeOutCubic;

  /// Resorte del anillo del temporizador: un rebote suave (~9 %) y se asienta.
  static const Curve rawTimerSpringCurve = _SoftSpringCurve();

  // Desplazamientos espaciales y escalas táctiles
  static const double screenSlideOffset = 28;
  static const double cascadeSlideOffset = 18;
  static const double pressedScale = 0.94;
  static const double pressedScaleStrong = 0.88;
  static const double pressedScaleIcon = 0.90;
  static const double pressedScaleChip = 0.95;
  static const double pressedScaleTimer = 0.96;

  // Duraciones resueltas según preferencia de movimiento del sistema
  Duration get press => reduced ? Duration.zero : rawPress;
  Duration get caretFade => reduced ? Duration.zero : rawCaretFade;
  Duration get bump => reduced ? Duration.zero : rawBump;
  Duration get quick => reduced ? const Duration(milliseconds: 80) : rawQuick;
  Duration get exit => reduced ? const Duration(milliseconds: 100) : rawExit;
  Duration get sheetIn =>
      reduced ? const Duration(milliseconds: 120) : rawSheetIn;
  Duration get sheetOut =>
      reduced ? const Duration(milliseconds: 100) : rawSheetOut;
  Duration get bounceIn =>
      reduced ? const Duration(milliseconds: 120) : rawBounce;
  Duration get chipReveal => reduced ? Duration.zero : rawChipReveal;
  Duration get tileLift => reduced ? Duration.zero : rawTileLift;
  Duration get segmentSlide => reduced ? Duration.zero : rawSegmentSlide;
  Duration get faceScale => reduced ? Duration.zero : rawFaceScale;
  Duration get tagIn => reduced ? const Duration(milliseconds: 140) : rawTagIn;
  Duration get tagDelay => reduced ? Duration.zero : rawTagDelay;
  Duration get tagLabelHide =>
      reduced ? const Duration(milliseconds: 80) : rawTagLabelHide;
  Duration get tagLabelReturn => reduced ? quick : rawTagLabelReturn;
  Duration get tagLabelReturnDelay =>
      reduced ? Duration.zero : rawTagLabelReturnDelay;
  Duration get screen =>
      reduced ? const Duration(milliseconds: 120) : rawScreen;
  Duration get ringTransition =>
      reduced ? const Duration(milliseconds: 120) : rawRingTransition;
  Duration get bellShake => reduced ? Duration.zero : rawBellShake;
  Duration get welcomeTagDrop =>
      reduced ? const Duration(milliseconds: 120) : rawWelcomeTagDrop;
  Duration get welcomeTagStep => reduced ? Duration.zero : rawWelcomeTagStep;
  Duration get screenFade =>
      reduced ? const Duration(milliseconds: 120) : rawScreenFade;
  Duration get cascadeStep => reduced ? Duration.zero : rawCascadeStep;
  Duration get countUp => reduced ? Duration.zero : rawCountUp;
  Duration get skeletonPulse => reduced ? Duration.zero : rawSkeletonPulse;
  Duration get timerKnob =>
      reduced ? const Duration(milliseconds: 120) : rawTimerKnob;
  Duration get timerAdd =>
      reduced ? const Duration(milliseconds: 100) : rawTimerAdd;
  Duration get timerBurst => reduced ? Duration.zero : rawTimerBurst;
  Duration get timerTick => reduced ? Duration.zero : rawTimerTick;
  Duration get bunBounce => reduced ? Duration.zero : rawBunBounce;
  Duration get progressFill => reduced ? Duration.zero : rawProgressFill;
  Duration get splashFade =>
      reduced ? const Duration(milliseconds: 120) : rawSplashFade;
  Duration get splashIcon =>
      reduced ? const Duration(milliseconds: 120) : rawSplashIcon;
  Duration get refreshSpin => reduced ? Duration.zero : rawRefreshSpin;
  Duration get errorShake => reduced ? Duration.zero : rawErrorShake;

  // Curvas resueltas
  Curve get pressCurve => rawPressCurve;
  Curve get quickCurve => rawQuickCurve;
  Curve get standardCurve => rawStandardCurve;
  Curve get bounceCurve => reduced ? Curves.easeOut : rawBounceCurve;
  Curve get segmentCurve => reduced ? Curves.easeOut : rawSegmentCurve;
  Curve get exitCurve => reduced ? Curves.easeOut : rawExitCurve;
  Curve get screenCurve => reduced ? Curves.easeOut : rawScreenCurve;
  Curve get countUpCurve => rawCountUpCurve;
  Curve get timerSpringCurve => reduced ? Curves.easeOut : rawTimerSpringCurve;
}

/// Oscilación amortiguada que termina exacta en 1 (cos(2.5π) = 0).
class _SoftSpringCurve extends Curve {
  const _SoftSpringCurve();

  @override
  double transformInternal(double t) =>
      1 - math.exp(-6 * t) * math.cos(2.5 * math.pi * t);
}

/// Transición global entre pantallas: 28 dp de deslizamiento + fundido en
/// 340 ms (solo fundido si el teléfono pide reducir movimiento).
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final animations = AppAnimations.of(context);
    final fade = CurvedAnimation(
      parent: animation,
      curve: AppAnimations.rawStandardCurve,
    );
    if (animations.reduced) {
      return FadeTransition(opacity: fade, child: child);
    }

    final curved = CurvedAnimation(
      parent: animation,
      curve: AppAnimations.rawScreenCurve,
      reverseCurve: AppAnimations.rawExitCurve,
    );
    return FadeTransition(
      opacity: fade,
      child: AnimatedBuilder(
        animation: curved,
        builder: (context, inner) {
          final dx = (1 - curved.value) * AppAnimations.screenSlideOffset;
          return Transform.translate(offset: Offset(dx, 0), child: inner);
        },
        child: child,
      ),
    );
  }
}

/// Transiciones de ruta por pantalla (referenciadas desde `@StackedApp`).
abstract final class AppRouteTransitions {
  /// Sube desde abajo al abrir y baja al cerrar (solo fundido si se reduce movimiento).
  static Widget slideUp(
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppAnimations.of(context).reduced) {
      return FadeTransition(
        opacity: CurvedAnimation(
          parent: animation,
          curve: AppAnimations.rawStandardCurve,
        ),
        child: child,
      );
    }
    return SlideTransition(
      position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
          .animate(
            CurvedAnimation(
              parent: animation,
              curve: AppAnimations.rawScreenCurve,
              reverseCurve: AppAnimations.rawExitCurve.flipped,
            ),
          ),
      child: child,
    );
  }
}

/// Transición nativa iOS con gesto interactivo swipe-back desde el borde izquierdo,
/// sustituyendo por fundido suave cuando el sistema activa "Reducir movimiento".
class AppIosPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppIosPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final animations = AppAnimations.of(context);
    if (animations.reduced) {
      final fade = CurvedAnimation(
        parent: animation,
        curve: AppAnimations.rawStandardCurve,
      );
      return FadeTransition(opacity: fade, child: child);
    }
    return const CupertinoPageTransitionsBuilder().buildTransitions(
      route,
      context,
      animation,
      secondaryAnimation,
      child,
    );
  }
}
