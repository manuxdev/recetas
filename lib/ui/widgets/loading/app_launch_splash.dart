import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/loading/app_startup_splash.dart';

/// Contenedor animado de arranque L1: cubre la pantalla con mantequilla e ícono
/// mientras termina de inicializarse DI/SQLite y se desvanece suavemente al quedar listo.
class AppLaunchSplash extends HookWidget {
  const AppLaunchSplash({
    super.key,
    required this.isReady,
    required this.child,
  });

  final bool isReady;
  final Widget child;

  static const Duration _minHold = Duration(milliseconds: 1050);

  @override
  Widget build(BuildContext context) {
    final animations = AppAnimations.of(context);
    final minElapsed = useState(animations.reduced);
    final dismissed = useState(false);

    useEffect(() {
      if (animations.reduced) {
        minElapsed.value = true;
        return null;
      }
      final timer = Timer(_minHold, () {
        if (context.mounted) minElapsed.value = true;
      });
      return timer.cancel;
    }, [animations.reduced]);

    final shouldHideSplash = isReady && minElapsed.value;

    useEffect(() {
      if (!shouldHideSplash) return null;
      final fadeDelay = animations.splashFade;
      final timer = Timer(fadeDelay, () {
        if (context.mounted) dismissed.value = true;
      });
      return timer.cancel;
    }, [shouldHideSplash, animations.splashFade]);

    return Stack(
      children: [
        if (isReady) child,
        if (!dismissed.value)
          Positioned.fill(
            child: IgnorePointer(
              ignoring: shouldHideSplash,
              child: AnimatedOpacity(
                opacity: shouldHideSplash ? 0.0 : 1.0,
                duration: animations.splashFade,
                curve: animations.standardCurve,
                child: AppStartupSplash(isReady: isReady),
              ),
            ),
          ),
      ],
    );
  }
}
