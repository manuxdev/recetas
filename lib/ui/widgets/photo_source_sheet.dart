import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';

/// Resultado del sheet de origen de foto (cámara, galería o quitar).
enum PhotoSourceSheetAction { camera, gallery, remove }

/// Sheet compartido para elegir cámara / galería (y opcionalmente quitar).
Future<PhotoSourceSheetAction?> showPhotoSourceSheet(
  BuildContext context, {
  required String title,
  String? cameraLabel,
  String? galleryLabel,
  String? removeLabel,
  bool showRemove = false,
}) {
  final l10n = context.l10n;
  final colors = context.colors;
  final tokens = context.tokens;
  final animations = context.animations;

  return showModalBottomSheet<PhotoSourceSheetAction>(
    context: context,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetCtx) {
      return Container(
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: AppRadius.sheetBorder,
          border: Border(
            top: BorderSide(color: colors.outline, width: tokens.borderWidth),
            left: BorderSide(color: colors.outline, width: tokens.borderWidth),
            right: BorderSide(color: colors.outline, width: tokens.borderWidth),
          ),
        ),
        padding: EdgeInsets.fromLTRB(
          AppSpacing.l16,
          AppSpacing.m12,
          AppSpacing.l16,
          MediaQuery.paddingOf(sheetCtx).bottom + AppSpacing.l16,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.secondaryContainer,
                  borderRadius: AppRadius.pillBorder,
                ),
              ),
            ),
            verticalSpaceM,
            Text(title, style: context.text.title),
            verticalSpaceM,
            AppButton.primary(
              label: cameraLabel ?? l10n.qcPhotoSourceCamera,
              icon: Symbols.photo_camera_rounded,
              expanded: true,
              onPressed: () =>
                  Navigator.of(sheetCtx).pop(PhotoSourceSheetAction.camera),
            ),
            verticalSpaceS,
            AppButton.secondary(
              label: galleryLabel ?? l10n.qcPhotoSourceGallery,
              icon: Symbols.photo_library_rounded,
              expanded: true,
              onPressed: () =>
                  Navigator.of(sheetCtx).pop(PhotoSourceSheetAction.gallery),
            ),
            if (showRemove && removeLabel != null) ...[
              verticalSpaceS,
              AppButton.text(
                label: removeLabel,
                icon: Symbols.delete_rounded,
                expanded: true,
                onPressed: () =>
                    Navigator.of(sheetCtx).pop(PhotoSourceSheetAction.remove),
              ),
            ],
          ],
        ),
      );
    },
  );
}

/// Mapea la acción del sheet al origen de captura de [MediaRepository].
PhotoCaptureSource? photoCaptureSourceOf(PhotoSourceSheetAction action) {
  return switch (action) {
    PhotoSourceSheetAction.camera => PhotoCaptureSource.camera,
    PhotoSourceSheetAction.gallery => PhotoCaptureSource.gallery,
    PhotoSourceSheetAction.remove => null,
  };
}
