import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:recetas/ui/theme/theme.dart';

void main() {
  test('AppTheme.light respeta los tokens exactos de Papel de panadería', () {
    final theme = AppTheme.light();
    final tokens = theme.extension<AppTokens>();

    expect(tokens, isNotNull);
    expect(theme.brightness, Brightness.light);
    expect(theme.colorScheme.primary, const Color(0xFFF5C33B));
    expect(theme.colorScheme.onPrimary, const Color(0xFF24160D));
    expect(theme.scaffoldBackgroundColor, const Color(0xFFFFF4D6));
    expect(tokens!.background, const Color(0xFFFFF4D6));
    expect(tokens.successContainer, const Color(0xFFCFEBD3));
    expect(tokens.onSuccessContainer, const Color(0xFF145A28));
    expect(tokens.navBand, const Color(0xFF24160D));
    expect(tokens.borderWidth, 2);
  });

  test('AppTheme.dark respeta los tokens exactos del tema oscuro', () {
    final theme = AppTheme.dark();
    final tokens = theme.extension<AppTokens>();

    expect(tokens, isNotNull);
    expect(theme.brightness, Brightness.dark);
    expect(theme.colorScheme.primary, const Color(0xFFF5C33B));
    expect(theme.colorScheme.onPrimary, const Color(0xFF24160D));
    expect(theme.scaffoldBackgroundColor, const Color(0xFF1A110A));
    expect(theme.colorScheme.surface, const Color(0xFF2A1D13));
    expect(theme.colorScheme.onSurface, const Color(0xFFFFF4D6));
    expect(tokens!.background, const Color(0xFF1A110A));
    expect(tokens.navBand, const Color(0xFF0F0A06));
    expect(tokens.successContainer, const Color(0xFF173D22));
    expect(tokens.onSuccessContainer, const Color(0xFF8FE0A6));
  });

  test(
    'PageTransitionsTheme usa swipe-back nativo en iOS y transición en Android',
    () {
      final builders = AppTheme.light().pageTransitionsTheme.builders;
      expect(builders[TargetPlatform.iOS], isA<AppIosPageTransitionsBuilder>());
      expect(
        builders[TargetPlatform.android],
        isA<AppPageTransitionsBuilder>(),
      );
    },
  );
}
