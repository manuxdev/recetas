import 'package:flutter/material.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/di/di.dart';
import 'package:recetas/ui/screen/place_editor/place_editor_viewmodel.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';
import 'package:stacked/stacked.dart';

/// S61: Crear o editar un lugar de venta con teléfono opcional, cuándo paga
/// y precios personalizados por producto comparados contra casa.
class PlaceEditorView extends StackedView<PlaceEditorViewModel> {
  const PlaceEditorView({super.key, this.sellingPointId});

  final String? sellingPointId;

  @override
  void onViewModelReady(PlaceEditorViewModel viewModel) {
    viewModel.init(sellingPointId);
  }

  @override
  Widget builder(
    BuildContext context,
    PlaceEditorViewModel viewModel,
    Widget? child,
  ) {
    final l10n = context.l10n;
    final tokens = context.tokens;

    return Scaffold(
      backgroundColor: tokens.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            AppScreenHeader(
              title: viewModel.isEditing
                  ? l10n.placeEditTitleEdit
                  : l10n.placeEditTitleNew,
              backIcon: Symbols.close_rounded,
              backTooltip: l10n.actionClose,
              onBack: viewModel.close,
            ),
            if (viewModel.isLoading)
              const Expanded(child: AppScreenSkeleton(showHeroCard: false))
            else
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(
                    AppSpacing.l16,
                    0,
                    AppSpacing.l16,
                    AppSpacing.xxl24,
                  ),
                  children: [
                    AppTextField(
                      controller: viewModel.nameController,
                      label: l10n.placeEditNameLabel,
                      hint: l10n.placeEditNameHint,
                      errorText: viewModel.nameError,
                      onChanged: (_) => viewModel.clearNameError(),
                    ),
                    verticalSpaceL,
                    AppTextField(
                      controller: viewModel.phoneController,
                      label: l10n.placeEditPhoneLabel,
                      hint: l10n.placeEditPhoneHint,
                      keyboardType: TextInputType.phone,
                    ),
                    verticalSpaceL,
                    Text(l10n.placeEditTypeLabel, style: context.text.heading),
                    verticalSpaceS,
                    AppSegmentedControl<String>(
                      selected: viewModel.iconKey,
                      expanded: true,
                      onChanged: viewModel.setIconKey,
                      options: [
                        AppChipOption(
                          value: 'storefront',
                          label: l10n.placeEditTypeShop,
                          icon: Symbols.storefront_rounded,
                        ),
                        AppChipOption(
                          value: 'cottage',
                          label: l10n.placeEditTypeNeighbor,
                          icon: Symbols.cottage_rounded,
                        ),
                      ],
                    ),
                    verticalSpaceL,
                    Text(
                      l10n.placeEditWhenPaysLabel,
                      style: context.text.heading,
                    ),
                    verticalSpaceS,
                    AppSegmentedControl<bool>(
                      selected: viewModel.paysOnDelivery,
                      expanded: true,
                      onChanged: viewModel.setPaysOnDelivery,
                      options: [
                        AppChipOption(
                          value: false,
                          label: l10n.placesPayOnSettle,
                        ),
                        AppChipOption(
                          value: true,
                          label: l10n.placesPayOnDelivery,
                        ),
                      ],
                    ),
                    if (viewModel.productPrices.isNotEmpty) ...[
                      verticalSpaceL,
                      SectionLabel(l10n.placeEditPricesTitle),
                      verticalSpaceS,
                      for (
                        var i = 0;
                        i < viewModel.productPrices.length;
                        i++
                      ) ...[
                        if (i > 0) verticalSpaceS,
                        _PlaceProductPriceRow(
                          item: viewModel.productPrices[i],
                          onChanged: (next) => viewModel.setProductPrice(
                            viewModel.productPrices[i].productId,
                            next,
                          ),
                        ),
                      ],
                    ],
                  ],
                ),
              ),
            StickyBottomBar(
              child: AppButton.primary(
                label: l10n.placeEditSaveCta,
                expanded: true,
                onPressed: viewModel.isSaving
                    ? null
                    : () => viewModel.save(
                        emptyNameError: l10n.placeEditNameRequired,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  PlaceEditorViewModel viewModelBuilder(BuildContext context) =>
      getIt<PlaceEditorViewModel>();
}

class _PlaceProductPriceRow extends StatelessWidget {
  const _PlaceProductPriceRow({required this.item, required this.onChanged});

  final EditablePlaceProductPrice item;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;
    final locale = context.localeCode;
    final diff = item.diffFromHomeCup;

    final Color diffBg;
    final Color diffFg;
    final String diffLabel;
    if (diff == 0) {
      diffBg = colors.surfaceContainerLow;
      diffFg = colors.onSurfaceVariant;
      diffLabel = l10n.placeEditSameAsHome;
    } else if (diff > 0) {
      diffBg = tokens.successContainer;
      diffFg = tokens.onSuccessContainer;
      diffLabel = MoneyFormat.signedNumber(diff, locale: locale);
    } else {
      diffBg = colors.tertiaryContainer;
      diffFg = colors.onTertiaryContainer;
      diffLabel = MoneyFormat.signedNumber(diff, locale: locale);
    }

    return AppCard(
      padding: const EdgeInsets.all(AppSpacing.m12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(item.productName, style: context.text.heading),
                    verticalSpace(2),
                    Text(
                      l10n.placeEditHomePrice(
                        MoneyFormat.cup(item.homePriceCup, locale: locale),
                      ),
                      style: context.text.help,
                    ),
                  ],
                ),
              ),
              AppStepper(
                value: item.placePriceCup,
                min: 0,
                max: 999999,
                step: 5,
                compact: true,
                keypadTitle: l10n.placeEditKeypadPriceTitle(item.productName),
                keypadSuffix: 'CUP',
                onChanged: onChanged,
              ),
            ],
          ),
          verticalSpaceS,
          Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: diffBg,
                borderRadius: AppRadius.pillBorder,
                border: Border.all(color: colors.outlineVariant, width: 1),
              ),
              child: Text(
                diffLabel,
                style: context.text.chipSmall.copyWith(color: diffFg),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
