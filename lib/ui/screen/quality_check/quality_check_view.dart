import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/ui/screen/quality_check/quality_check_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S25: Control de calidad al terminar el horneado — conteo bueno/defectuoso,
/// caras, chips, nota para la próxima vez, nota de voz (C12) y foto (C13).
class QualityCheckView extends StackedView<QualityCheckViewModel> {
  const QualityCheckView({super.key, required this.batchId});

  final String batchId;

  @override
  void onViewModelReady(QualityCheckViewModel viewModel) {
    viewModel.init(batchId);
  }

  @override
  Widget builder(
    BuildContext context,
    QualityCheckViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final batch = viewModel.batch;

    if (batch == null) {
      return const Scaffold(
        body: SafeArea(
          child: AppDelayedLoader(
            isLoading: true,
            hasData: false,
            skeleton: AppScreenSkeleton(showHeroCard: false, rowCount: 4),
            child: SizedBox.shrink(),
          ),
        ),
      );
    }

    final likedOptions = [
      AppChipOption(value: 'texture', label: l10n.qcChipTexture),
      AppChipOption(value: 'flavor', label: l10n.qcChipFlavor),
      AppChipOption(value: 'golden', label: l10n.qcChipGolden),
      AppChipOption(value: 'size', label: l10n.qcChipSize),
    ];

    final missedOptions = [
      AppChipOption(value: 'sugar', label: l10n.qcChipSugar),
      AppChipOption(value: 'oven', label: l10n.qcChipOven),
      AppChipOption(value: 'time', label: l10n.qcChipTime),
      AppChipOption(value: 'salt', label: l10n.qcChipSalt),
    ];

    final suggestionMap = {
      'sugar': l10n.qcSugSugar,
      'oven': l10n.qcSugOven,
      'time': l10n.qcSugTime,
      'salt': l10n.qcSugSalt,
    };

    final activeSuggestions = [
      for (final id in viewModel.missedIds)
        if (suggestionMap.containsKey(id)) suggestionMap[id]!,
    ];

    final unitCostText = MoneyFormat.groupInt(
      viewModel.realUnitCostCup,
      locale: context.localeCode,
    );

    List<String> resolveLabels(
      Set<String> selectedIds,
      List<AppChipOption<String>> options,
    ) {
      return options
          .where((o) => selectedIds.contains(o.value))
          .map((o) => o.label)
          .toList();
    }

    Future<void> handleSave({required bool clone}) async {
      final likedLabels = resolveLabels(viewModel.likedIds, likedOptions);
      final missedLabels = resolveLabels(viewModel.missedIds, missedOptions);
      final clonedCode = await viewModel.save(
        cloneNewVersion: clone,
        likedLabels: likedLabels,
        missedLabels: missedLabels,
      );
      if (clonedCode != null && context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(l10n.qcClonedSnack(clonedCode))));
      }
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: l10n.qcTitle,
              subtitle: l10n.bakeBatchSubtitle(
                batch.productName,
                batch.versionCode,
                batch.batchNumber,
              ),
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(
                  AppSpacing.l16,
                  AppSpacing.xs4,
                  AppSpacing.l16,
                  AppSpacing.xl20,
                ),
                children: [
                  AppCard(
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        AppStepper(
                          label: l10n.qcGoodLabel,
                          hint: l10n.qcGoodHint,
                          value: viewModel.goodUnits,
                          onChanged: viewModel.setGoodUnits,
                        ),
                        verticalSpaceM,
                        AppStepper(
                          label: l10n.qcDefectiveLabel,
                          hint: l10n.qcDefectiveHint,
                          value: viewModel.defectiveUnits,
                          onChanged: viewModel.setDefectiveUnits,
                        ),
                        const AppDivider(height: AppSpacing.l16),
                        Text(
                          l10n.qcUnitCostSummary(
                            viewModel.totalMade,
                            unitCostText,
                          ),
                          style: AppTextStyles.style(
                            size: 14,
                            weight: FontWeight.w700,
                            color: context.colors.onSurface,
                            tabular: true,
                          ),
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceM,
                  AppCard(
                    onTap: viewModel.openLogChanges,
                    backgroundColor: viewModel.changesCount > 0
                        ? context.colors.tertiaryContainer
                        : context.colors.surface,
                    padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                    child: Row(
                      children: [
                        AppIcon(
                          Symbols.edit_note_rounded,
                          size: 24,
                          color: context.colors.onSurface,
                        ),
                        horizontalSpaceM,
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                l10n.qcLogChangeTitle,
                                style: AppTextStyles.style(
                                  size: 15,
                                  weight: FontWeight.w700,
                                  color: context.colors.onSurface,
                                ),
                              ),
                              Text(
                                viewModel.changesCount > 0
                                    ? l10n.qcLogChangeCount(
                                        viewModel.changesCount,
                                      )
                                    : l10n.qcLogChangeSub,
                                style: context.text.help,
                              ),
                            ],
                          ),
                        ),
                        AppIcon(
                          Symbols.chevron_right_rounded,
                          size: 20,
                          color: context.colors.onSurfaceVariant,
                        ),
                      ],
                    ),
                  ),
                  verticalSpaceL,
                  Text(l10n.qcRatingTitle, style: context.text.heading),
                  verticalSpaceS,
                  FaceRating(
                    value: viewModel.rating,
                    onChanged: viewModel.setRating,
                  ),
                  verticalSpaceL,
                  Text(l10n.qcLikedTitle, style: context.text.heading),
                  verticalSpaceS,
                  AppChipGroup<String>.multi(
                    options: likedOptions,
                    selected: viewModel.likedIds,
                    onChanged: viewModel.setLikedIds,
                  ),
                  verticalSpaceL,
                  Text(l10n.qcMissedTitle, style: context.text.heading),
                  verticalSpaceS,
                  AppChipGroup<String>.multi(
                    variant: AppChipVariant.glaze,
                    options: missedOptions,
                    selected: viewModel.missedIds,
                    onChanged: viewModel.setMissedIds,
                  ),
                  verticalSpaceL,
                  _SyncedNoteField(
                    label: l10n.qcNextTryTitle,
                    hint: l10n.qcNextTryHint,
                    value: viewModel.nextChangeNote,
                    onChanged: viewModel.setNextChangeNote,
                  ),
                  if (activeSuggestions.isNotEmpty) ...[
                    verticalSpaceS,
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final sug in activeSuggestions)
                          AppChip(
                            label: '+ $sug',
                            selected: false,
                            onTap: () => viewModel.appendSuggestion(sug),
                          ),
                      ],
                    ),
                  ],
                  verticalSpaceL,
                  Text(l10n.qcVoiceTitle, style: context.text.heading),
                  verticalSpaceS,
                  VoiceNoteRecorderWidget(
                    status: viewModel.voiceStatus,
                    idleLabel: l10n.qcVoiceIdle,
                    bars: viewModel.bars,
                    elapsedSeconds: viewModel.recordingElapsedSec,
                    totalSeconds: viewModel.voiceDurationSec,
                    isPlaying: viewModel.isPlaying,
                    playbackProgress: viewModel.playbackProgress,
                    onStartRecording: () =>
                        _handleStartRecording(context, viewModel),
                    onStopRecording: viewModel.stopRecording,
                    onTogglePlay: viewModel.togglePlay,
                    onDelete: viewModel.deleteVoiceNote,
                    stopSemanticLabel: l10n.qcVoiceStop,
                    playSemanticLabel: l10n.qcVoicePlay,
                    deleteSemanticLabel: l10n.actionDelete,
                  ),
                  verticalSpaceL,
                  Text(l10n.qcPhotoTitle, style: context.text.heading),
                  verticalSpaceS,
                  BatchPhotoCard(
                    hasPhoto: viewModel.hasPhoto,
                    photoPath: viewModel.photoPath,
                    takePhotoLabel: l10n.qcPhotoTake,
                    photoCaption: l10n.qcPhotoCaption(batch.batchNumber),
                    removeSemanticLabel: l10n.qcPhotoRemove,
                    onTakePhoto: () =>
                        _openPhotoSourceSheet(context, viewModel),
                    onRemovePhoto: viewModel.removePhoto,
                  ),
                ],
              ),
            ),
            StickyBottomBar(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppButton.primary(
                    label: l10n.actionSave,
                    icon: Symbols.check_rounded,
                    expanded: true,
                    onPressed: viewModel.canSave
                        ? () => handleSave(clone: false)
                        : null,
                  ),
                  AnimatedSize(
                    duration: context.animations.quick,
                    curve: context.animations.quickCurve,
                    child: viewModel.canCloneVersion
                        ? Padding(
                            padding: const EdgeInsets.only(top: AppSpacing.xs4),
                            child: AppButton.text(
                              label: l10n.qcSaveAndClone(
                                viewModel.nextVersionCode,
                                viewModel.nextChangeNote.trim(),
                              ),
                              expanded: true,
                              compact: true,
                              onPressed: viewModel.canSave
                                  ? () => handleSave(clone: true)
                                  : null,
                            ),
                          )
                        : const SizedBox.shrink(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _openPhotoSourceSheet(
    BuildContext context,
    QualityCheckViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final action = await showPhotoSourceSheet(
      context,
      title: l10n.qcPhotoSourceTitle,
    );
    if (action == null) return;
    final source = photoCaptureSourceOf(action);
    if (source == null) return;
    final status = await viewModel.capturePhoto(source);
    if (!context.mounted) return;
    if (status == PhotoCaptureStatus.cameraUnavailable) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.qcPhotoCameraUnavailable)));
      if (source == PhotoCaptureSource.camera) {
        await viewModel.capturePhoto(PhotoCaptureSource.gallery);
      }
    } else if (status == PhotoCaptureStatus.permissionDenied) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.qcPhotoPermissionDenied)));
    }
  }

  Future<void> _handleStartRecording(
    BuildContext context,
    QualityCheckViewModel viewModel,
  ) async {
    final l10n = context.l10n;
    final status = await viewModel.startRecording();
    if (!context.mounted) return;
    if (status == VoiceRecordStartStatus.permissionDenied) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.qcVoicePermissionDenied)));
    } else if (status == VoiceRecordStartStatus.unavailable) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.qcVoiceUnavailable)));
    }
  }

  @override
  QualityCheckViewModel viewModelBuilder(BuildContext context) =>
      getIt<QualityCheckViewModel>();
}

/// Campo de texto sincronizado con el valor del ViewModel mediante hooks para
/// aceptar sugerencias de chips sin perder posición del cursor al escribir.
class _SyncedNoteField extends HookWidget {
  const _SyncedNoteField({
    required this.label,
    required this.hint,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String hint;
  final String value;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final controller = useTextEditingController(text: value);
    useEffect(() {
      if (controller.text != value) {
        controller.value = TextEditingValue(
          text: value,
          selection: TextSelection.collapsed(offset: value.length),
        );
      }
      return null;
    }, [value]);

    return AppTextField(
      controller: controller,
      label: label,
      hint: hint,
      maxLines: 2,
      onChanged: onChanged,
    );
  }
}
