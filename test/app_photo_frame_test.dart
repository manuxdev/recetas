import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/theme/theme.dart';
import 'package:recetas/ui/widgets/widgets.dart';

void main() {
  testWidgets(
    'AppPhotoFrame monta con FileImage sin romper hooks y cae al respaldo',
    (tester) async {
      final missing = File('${Directory.systemTemp.path}/no_existe_foto.jpg');
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          locale: const Locale('es'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: Scaffold(
            body: Row(
              children: [
                AppPhotoFrame(
                  width: 112,
                  height: 112,
                  image: FileImage(missing),
                  fallbackLabel: 'Polvorones',
                ),
              ],
            ),
          ),
        ),
      );
      await tester.runAsync(
        () => Future<void>.delayed(const Duration(milliseconds: 100)),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(AppPhotoFrame), findsOneWidget);
    },
  );
}
