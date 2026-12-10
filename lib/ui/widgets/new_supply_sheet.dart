import 'package:flutter/material.dart';
import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:material_symbols_icons/symbols.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/domain/model/catalog/models.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/app_button.dart';
import 'package:recetas/ui/widgets/app_chip.dart';
import 'package:recetas/ui/widgets/app_text_field.dart';

/// Resultado devuelto al crear un nuevo insumo desde [showNewSupplySheet].
class NewSupplyInput {
  const NewSupplyInput({
    required this.name,
    required this.buyUnit,
    required this.initialPriceCup,
  });

  final String name;
  final String buyUnit;
  final int initialPriceCup;
}

/// Hoja modal compartida para crear rápidamente un insumo nuevo desde S53 o S50.
Future<NewSupplyInput?> showNewSupplySheet(
  BuildContext context, {
  num? usdRate,
}) {
  final animations = context.animations;
  return showModalBottomSheet<NewSupplyInput>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    barrierColor: context.tokens.scrim,
    sheetAnimationStyle: AnimationStyle(
      duration: animations.sheetIn,
      reverseDuration: animations.sheetOut,
    ),
    builder: (sheetCtx) => _NewSupplySheetBody(usdRate: usdRate),
  );
}

class _NewSupplySheetBody extends HookWidget {
  const _NewSupplySheetBody({this.usdRate});

  final num? usdRate;

  static const List<String> _units = UnitConverter.buyUnits;

  @override
  Widget build(BuildContext context) {
    final l10n = context.l10n;
    final colors = context.colors;
    final tokens = context.tokens;

    final nameController = useTextEditingController();
    final nameText = useValueListenable(nameController).text.trim();
    final selectedUnit = useState('lb');
    final initialPrice = useState(500);

    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final bottomPad = MediaQuery.paddingOf(context).bottom;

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
        AppSpacing.xl20,
        AppSpacing.m12,
        AppSpacing.xl20,
        bottomInset + bottomPad + AppSpacing.xl20,
      ),
      child: SingleChildScrollView(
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
            Text(l10n.supplyNewTitle, style: context.text.title),
            verticalSpaceM,
            AppTextField(
              controller: nameController,
              label: l10n.supplyNewNameLabel,
              hint: l10n.supplyNewNameHint,
              textInputAction: TextInputAction.done,
            ),
            verticalSpaceM,
            Text(l10n.supplyNewUnitLabel, style: context.text.heading),
            verticalSpaceS,
            AppChipGroup<String>.single(
              options: [
                for (final unit in _units)
                  AppChipOption(value: unit, label: unit),
              ],
              selected: selectedUnit.value,
              onChanged: (next) => selectedUnit.value = next,
            ),
            verticalSpaceM,
            AppAmountField(
              label: l10n.supplyNewPriceLabel(selectedUnit.value),
              value: initialPrice.value,
              onChanged: (v) => initialPrice.value = v,
              suffix: 'CUP',
              usdRate: usdRate,
              keypadTitle: l10n.supplyNewPriceLabel(selectedUnit.value),
            ),
            verticalSpaceXl,
            AppButton.primary(
              label: l10n.actionSave,
              icon: Symbols.check_rounded,
              expanded: true,
              onPressed: (nameText.isNotEmpty && initialPrice.value > 0)
                  ? () {
                      Navigator.of(context).pop(
                        NewSupplyInput(
                          name: nameText,
                          buyUnit: selectedUnit.value,
                          initialPriceCup: initialPrice.value,
                        ),
                      );
                    }
                  : null,
            ),
          ],
        ),
      ),
    );
  }
}
