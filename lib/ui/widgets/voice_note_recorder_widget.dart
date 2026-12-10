import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_icon.dart';
import 'package:recetas/ui/widgets/motion/pressable.dart';

enum VoiceNoteStatus { idle, recording, recorded }

/// C12: Grabador y reproductor visual de nota de voz en 3 estados (listo para
/// grabar, grabando con barras vivas y nota grabada con barra de progreso).
class VoiceNoteRecorderWidget extends StatelessWidget {
  const VoiceNoteRecorderWidget({
    super.key,
    required this.status,
    required this.idleLabel,
    required this.bars,
    required this.elapsedSeconds,
    required this.totalSeconds,
    required this.isPlaying,
    required this.playbackProgress,
    required this.onStartRecording,
    required this.onStopRecording,
    required this.onTogglePlay,
    required this.onDelete,
    required this.stopSemanticLabel,
    required this.playSemanticLabel,
    required this.deleteSemanticLabel,
  });

  final VoiceNoteStatus status;
  final String idleLabel;
  final List<int> bars;
  final int elapsedSeconds;
  final int totalSeconds;
  final bool isPlaying;
  final double playbackProgress;
  final VoidCallback onStartRecording;
  final VoidCallback onStopRecording;
  final VoidCallback onTogglePlay;
  final VoidCallback onDelete;
  final String stopSemanticLabel;
  final String playSemanticLabel;
  final String deleteSemanticLabel;

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    final tokens = context.tokens;

    switch (status) {
      case VoiceNoteStatus.idle:
        return Pressable(
          onTap: onStartRecording,
          effect: PressableEffect.sink,
          borderRadius: AppRadius.pillBorder,
          backgroundColor: colors.surface,
          borderColor: colors.outline,
          hasShadow: true,
          semanticLabel: idleLabel,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(6, 6, 16, 6),
            child: Row(
              children: [
                Container(
                  width: AppSpacing.minTouch48,
                  height: AppSpacing.minTouch48,
                  decoration: BoxDecoration(
                    color: colors.primary,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.outline,
                      width: tokens.borderWidth,
                    ),
                  ),
                  child: Center(
                    child: AppIcon(
                      Symbols.mic_rounded,
                      size: 26,
                      color: colors.onPrimary,
                    ),
                  ),
                ),
                horizontalSpaceM,
                Expanded(
                  child: Text(
                    idleLabel,
                    style: AppTextStyles.style(
                      size: 15,
                      weight: FontWeight.w700,
                      color: colors.onSurface,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );

      case VoiceNoteStatus.recording:
        return Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 14, 6),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.pillBorder,
            border: Border.all(
              color: colors.outline,
              width: tokens.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Pressable(
                onTap: onStopRecording,
                effect: PressableEffect.scale,
                pressedScale: AppAnimations.pressedScaleIcon,
                hasShadow: false,
                borderRadius: AppRadius.pillBorder,
                backgroundColor: colors.error,
                borderColor: colors.outline,
                semanticLabel: stopSemanticLabel,
                child: SizedBox(
                  width: AppSpacing.minTouch48,
                  height: AppSpacing.minTouch48,
                  child: Center(
                    child: Container(
                      width: 16,
                      height: 16,
                      decoration: BoxDecoration(
                        color: colors.onError,
                        borderRadius: BorderRadius.circular(4),
                      ),
                    ),
                  ),
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: _WaveformBars(
                  bars: bars,
                  activeColor: colors.onSurface,
                  inactiveColor: colors.onSurface,
                  progress: 1.0,
                ),
              ),
              horizontalSpaceS,
              Text(
                QuantityFormat.mmss(Duration(seconds: elapsedSeconds)),
                style: AppTextStyles.style(
                  size: 15,
                  weight: FontWeight.w800,
                  color: colors.onErrorContainer,
                  tabular: true,
                ),
              ),
            ],
          ),
        );

      case VoiceNoteStatus.recorded:
        final shownSecs = isPlaying
            ? (playbackProgress * totalSeconds).floor()
            : totalSeconds;
        return Container(
          padding: const EdgeInsets.fromLTRB(6, 6, 4, 6),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: AppRadius.pillBorder,
            border: Border.all(
              color: colors.outline,
              width: tokens.borderWidth,
            ),
          ),
          child: Row(
            children: [
              Pressable(
                onTap: onTogglePlay,
                effect: PressableEffect.scale,
                pressedScale: AppAnimations.pressedScaleIcon,
                hasShadow: false,
                borderRadius: AppRadius.pillBorder,
                backgroundColor: tokens.navBand,
                semanticLabel: playSemanticLabel,
                child: SizedBox(
                  width: AppSpacing.minTouch48,
                  height: AppSpacing.minTouch48,
                  child: Center(
                    child: AppIcon(
                      isPlaying
                          ? Symbols.pause_rounded
                          : Symbols.play_arrow_rounded,
                      size: 28,
                      color: colors.primary,
                      filled: true,
                    ),
                  ),
                ),
              ),
              horizontalSpaceS,
              Expanded(
                child: _WaveformBars(
                  bars: bars,
                  activeColor: colors.onSurface,
                  inactiveColor: colors.secondaryContainer,
                  progress: playbackProgress,
                ),
              ),
              horizontalSpaceS,
              Text(
                QuantityFormat.mmss(Duration(seconds: shownSecs)),
                style: AppTextStyles.style(
                  size: 13,
                  weight: FontWeight.w700,
                  color: colors.onSurface,
                  tabular: true,
                ),
              ),
              AppIconButton(
                icon: Symbols.delete_rounded,
                semanticLabel: deleteSemanticLabel,
                outlined: false,
                iconSize: 22,
                onPressed: onDelete,
              ),
            ],
          ),
        );
    }
  }
}

class _WaveformBars extends StatelessWidget {
  const _WaveformBars({
    required this.bars,
    required this.activeColor,
    required this.inactiveColor,
    required this.progress,
  });

  final List<int> bars;
  final Color activeColor;
  final Color inactiveColor;
  final double progress;

  @override
  Widget build(BuildContext context) {
    final animations = context.animations;
    final count = bars.isEmpty ? 20 : bars.length;

    return SizedBox(
      height: 32,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++) ...[
            if (i > 0) horizontalSpace(2),
            Expanded(
              child: AnimatedContainer(
                duration: animations.caretFade,
                curve: animations.standardCurve,
                height: (bars.isEmpty ? 14 : bars[i]).clamp(6, 30).toDouble(),
                decoration: BoxDecoration(
                  color: (i / count) <= progress ? activeColor : inactiveColor,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
