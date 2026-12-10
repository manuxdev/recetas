import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';

Widget _wrap(Widget child, {Locale locale = const Locale('es')}) {
  return MaterialApp(
    locale: locale,
    theme: AppTheme.light(),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    home: Scaffold(body: Center(child: child)),
  );
}

void main() {
  testWidgets('AppStepper desactiva el menos en 0 y suma al tocar más', (
    tester,
  ) async {
    var count = 0;

    await tester.pumpWidget(
      _wrap(
        StatefulBuilder(
          builder: (context, setState) {
            return AppStepper(
              label: 'Buenas',
              value: count,
              onChanged: (v) => setState(() => count = v),
            );
          },
        ),
      ),
    );

    expect(find.text('0'), findsOneWidget);

    // Tocar menos en 0: permanece en 0.
    await tester.tap(find.bySemanticsLabel('Menos'));
    await tester.pumpAndSettle();
    expect(count, 0);
    expect(find.text('0'), findsOneWidget);

    // Tocar más: pasa a 1.
    await tester.tap(find.bySemanticsLabel('Más'));
    await tester.pumpAndSettle();
    expect(count, 1);
    expect(find.text('1'), findsOneWidget);

    // Tocar menos en 1: vuelve a 0.
    await tester.tap(find.bySemanticsLabel('Menos'));
    await tester.pumpAndSettle();
    expect(count, 0);
  });

  testWidgets('NumericKeypadSheet agrupa miles y soporta borrar', (
    tester,
  ) async {
    int? submitted;

    await tester.pumpWidget(
      _wrap(
        Builder(
          builder: (context) {
            return AppButton.primary(
              label: 'Abrir',
              onPressed: () async {
                submitted = await showNumericKeypadSheet(
                  context,
                  initialValue: 0,
                  suffix: 'CUP',
                );
              },
            );
          },
        ),
      ),
    );

    await tester.tap(find.text('Abrir'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('2'));
    await tester.pump();
    await tester.tap(find.text('5'));
    await tester.pump();
    await tester.tap(find.text('00'));
    await tester.pump();

    expect(find.text('2.500'), findsOneWidget);

    // Tocar borrar -> 250
    await tester.tap(find.bySemanticsLabel('Borrar'));
    await tester.pump();
    expect(find.text('250'), findsOneWidget);

    // Confirmar
    await tester.tap(find.text('Listo'));
    await tester.pumpAndSettle();

    expect(submitted, 250);
  });
}
