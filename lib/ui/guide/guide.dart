import 'package:flutter/scheduler.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/guide/guide_catalog.dart';
import 'package:recetas/ui/guide/guide_coordinator.dart';

export 'package:recetas/ui/guide/app_guide_tooltip.dart';
export 'package:recetas/ui/guide/guide_catalog.dart';
export 'package:recetas/ui/guide/guide_coordinator.dart';
export 'package:recetas/ui/guide/guide_keys.dart';
export 'package:recetas/ui/guide/guide_script.dart';
export 'package:recetas/ui/guide/guide_shell_bridge.dart';
export 'package:recetas/ui/guide/guide_showcase.dart';
export 'package:recetas/ui/guide/guide_tour_loading.dart';

/// Avisa al coordinador cuando los targets pueden estar montados.
/// Usa dos frames: uno tras notifyListeners y otro tras el paint del Showcase.
void notifyGuideSegmentReady(String segmentId) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    SchedulerBinding.instance.addPostFrameCallback((_) {
      getIt<GuideCoordinator>().onSegmentReady(segmentId);
    });
  });
}

/// Compat: pantallas de pestaña que aún reportan por flujo.
void notifyGuideFlowReady(GuideFlow flow) {
  SchedulerBinding.instance.addPostFrameCallback((_) {
    getIt<GuideCoordinator>().onFlowContentReady(flow);
  });
}
