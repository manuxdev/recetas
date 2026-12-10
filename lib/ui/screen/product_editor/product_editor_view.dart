import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/domain/model/device/models.dart';
import 'package:recetas/ui/base/base.dart';
import 'package:recetas/ui/screen/product_editor/product_editor_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S45: Crear o editar producto con vista previa en vivo antes de armar receta.
class ProductEditorView extends StackedView<ProductEditorViewModel> {
  const ProductEditorView({super.key, this.productId});

  final String? productId;

  @override
  ProductEditorViewModel viewModelBuilder(BuildContext context) =>
      getIt<ProductEditorViewModel>();

  @override
  void onViewModelReady(ProductEditorViewModel viewModel) =>
      viewModel.init(productId: productId);

  @override
  Widget builder(
    BuildContext context,
    ProductEditorViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;

    final pricePart = viewModel.defaultPriceCup > 0
        ? '${MoneyFormat.groupInt(viewModel.defaultPriceCup, locale: locale)} ${l10n.prodEditPricePerUnit(viewModel.unitName)}'
        : l10n.prodEditNoPrice;

    Future<void> openPriceKeypad() async {
      final picked = await showNumericKeypadSheet(
        context,
        initialValue: viewModel.defaultPriceCup,
        title: l10n.prodEditPriceKeypadTitle(viewModel.unitName),
        suffix: 'CUP',
        helperBuilder: (_) => l10n.prodEditPriceKeypadSub,
      );
      if (picked != null) {
        viewModel.setDefaultPriceCup(picked);
      }
    }

    Future<void> openPhotoSource() async {
      final action = await showPhotoSourceSheet(
        context,
        title: viewModel.hasPhoto
            ? l10n.prodEditPhotoChangeTitle
            : l10n.prodEditPhotoSourceTitle,
        showRemove: viewModel.hasPhoto,
        removeLabel: l10n.prodEditPhotoRemove,
      );
      if (action == null || !context.mounted) return;
      if (action == PhotoSourceSheetAction.remove) {
        await viewModel.removePhoto();
        return;
      }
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

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            AppScreenHeader(
              title: viewModel.isEditing
                  ? l10n.prodEditTitleEdit
                  : l10n.prodEditTitleNew,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.goBack,
            ),
            Expanded(
              child: AppDelayedLoader(
                isLoading: viewModel.isBusy && !viewModel.hasLoaded,
                hasData: viewModel.hasLoaded,
                skeleton: const AppScreenSkeleton(
                  showHeroCard: false,
                  rowCount: 3,
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.l16,
                          AppSpacing.xs4,
                          AppSpacing.l16,
                          AppSpacing.xl20,
                        ),
                        children: [
                          Row(
                            children: [
                              Pressable(
                                onTap: openPhotoSource,
                                hasShadow: false,
                                borderRadius: AppRadius.cardBorder,
                                child: viewModel.hasPhoto
                                    ? AppPhotoFrame(
                                        width: 112,
                                        height: 112,
                                        showBorder: true,
                                        image: ProductPhoto.imageFor(
                                          viewModel.photoKey,
                                        ),
                                        fallbackLabel:
                                            viewModel.name.trim().isEmpty
                                            ? l10n.prodEditPhotoLabel
                                            : viewModel.name.trim(),
                                      )
                                    : Container(
                                        width: 112,
                                        height: 112,
                                        decoration: BoxDecoration(
                                          color: colors.surface,
                                          borderRadius: AppRadius.cardBorder,
                                          border: Border.all(
                                            color: colors.outline,
                                            width: tokens.borderWidth,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            AppIcon(
                                              Symbols.add_a_photo_rounded,
                                              size: 30,
                                              color: colors.onSurface,
                                            ),
                                            verticalSpace(4),
                                            Text(
                                              l10n.prodEditPhotoLabel,
                                              style: AppTextStyles.style(
                                                size: 13,
                                                weight: FontWeight.w700,
                                                color: colors.onSurface,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                              ),
                              horizontalSpaceM,
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      l10n.prodEditPreviewHint,
                                      style: context.text.help,
                                    ),
                                    verticalSpace(4),
                                    Text(
                                      viewModel.name.trim().isEmpty
                                          ? l10n.prodEditUnnamed
                                          : viewModel.name.trim(),
                                      style: AppTextStyles.style(
                                        size: 22,
                                        weight: FontWeight.w800,
                                        height: 1.1,
                                        letterSpacing: -0.4,
                                        color: colors.onSurface,
                                      ),
                                    ),
                                    verticalSpace(4),
                                    Text(
                                      l10n.prodEditPreviewMeta(
                                        pricePart,
                                        viewModel.shelfLifeDays,
                                      ),
                                      style: context.text.help.copyWith(
                                        fontFeatures: const [
                                          FontFeature.tabularFigures(),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          verticalSpaceL,
                          _ProductNameField(
                            initialValue: viewModel.name,
                            onChanged: viewModel.setName,
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.prodEditUnitQuestion,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          AppChipGroup.single(
                            selected: viewModel.unitName,
                            onChanged: viewModel.setUnitName,
                            options: [
                              AppChipOption(
                                value: 'unidad',
                                label: l10n.prodEditUnitPiece,
                                icon: Symbols.cookie_rounded,
                              ),
                              AppChipOption(
                                value: 'rebanada',
                                label: l10n.prodEditUnitSlice,
                                icon: Symbols.cake_rounded,
                              ),
                              AppChipOption(
                                value: 'paquete',
                                label: l10n.prodEditUnitPack,
                                icon: Symbols.inventory_2_rounded,
                              ),
                            ],
                          ),
                          verticalSpaceL,
                          AppCard(
                            padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                            child: AppStepper(
                              label: l10n.prodEditShelfLifeTitle,
                              hint: l10n.prodEditShelfLifeHint,
                              value: viewModel.shelfLifeDays,
                              min: 1,
                              max: 60,
                              onChanged: viewModel.setShelfLifeDays,
                            ),
                          ),
                          verticalSpaceL,
                          Text(
                            l10n.prodEditPriceLabel,
                            style: context.text.heading,
                          ),
                          verticalSpaceS,
                          AppCard(
                            elevated: true,
                            onTap: openPriceKeypad,
                            padding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 12,
                            ),
                            child: Row(
                              children: [
                                Text(
                                  MoneyFormat.groupInt(
                                    viewModel.defaultPriceCup,
                                    locale: locale,
                                  ),
                                  style: context.text.mediumFigure,
                                ),
                                horizontalSpaceS,
                                Expanded(
                                  child: Text(
                                    l10n.prodEditPricePerUnit(
                                      viewModel.unitName,
                                    ),
                                    style: AppTextStyles.style(
                                      size: 15,
                                      weight: FontWeight.w800,
                                      color: colors.onSurface,
                                    ),
                                  ),
                                ),
                                AppIcon(
                                  Symbols.edit_rounded,
                                  size: 20,
                                  color: colors.onSurface,
                                ),
                              ],
                            ),
                          ),
                          verticalSpaceXs,
                          Text(
                            l10n.prodEditPriceHint,
                            style: context.text.help,
                          ),
                        ],
                      ),
                    ),
                    StickyBottomBar(
                      child: AppSavingButton(
                        status: viewModel.saveStatus,
                        idleLabel: viewModel.isEditing
                            ? l10n.prodEditSaveCta
                            : l10n.prodEditNextCta,
                        savingLabel: l10n.loadingSaving,
                        doneLabel: l10n.loadingSaved,
                        errorLabel: l10n.rateInvalid,
                        idleIcon: viewModel.isEditing
                            ? Symbols.check_rounded
                            : Symbols.arrow_forward_rounded,
                        onPressed: viewModel.canSubmit
                            ? viewModel.submit
                            : null,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductNameField extends HookWidget {
  const _ProductNameField({
    required this.initialValue,
    required this.onChanged,
  });

  final String initialValue;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final controller = useTextEditingController(text: initialValue);
    useEffect(() {
      if (controller.text != initialValue && initialValue.isNotEmpty) {
        controller.text = initialValue;
      }
      return null;
    }, [initialValue]);

    return AppTextField(
      controller: controller,
      label: l10n.prodEditNameLabel,
      hint: l10n.prodEditNameHint,
      onChanged: onChanged,
    );
  }
}
