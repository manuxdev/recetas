import 'package:flutter/material.dart';

/// Paleta de colores para la dirección visual "1b Papel de panadería".
///
/// Las pantallas y widgets NUNCA deben usar estos hex directamente; deben leer
/// roles semánticos de `Theme.of(context).colorScheme` y [AppTokens].
@immutable
class AppPalette {
  const AppPalette({
    required this.brightness,
    required this.background,
    required this.surface,
    required this.surfaceContainerLow,
    required this.onSurface,
    required this.onSurfaceVariant,
    required this.outline,
    required this.outlineVariant,
    required this.shadow,
    required this.primary,
    required this.onPrimary,
    required this.inverseSurface,
    required this.onInverseSurface,
    required this.navBand,
    required this.onNavBand,
    required this.tertiary,
    required this.onTertiary,
    required this.secondaryContainer,
    required this.onSecondaryContainer,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.errorContainer,
    required this.onErrorContainer,
    required this.error,
    required this.onError,
    required this.scrim,
    required this.chipSelectedBg,
    required this.chipSelectedFg,
    required this.timerTrack,
    required this.photoStripeLight,
    required this.photoStripeDark,
    required this.skeletonBorder,
    required this.skeletonIcon,
    required this.lowStockRowBg,
  });

  final Brightness brightness;
  final Color background;
  final Color surface;
  final Color surfaceContainerLow;
  final Color onSurface;
  final Color onSurfaceVariant;
  final Color outline;
  final Color outlineVariant;
  final Color shadow;
  final Color primary;
  final Color onPrimary;
  final Color inverseSurface;
  final Color onInverseSurface;
  final Color navBand;
  final Color onNavBand;
  final Color tertiary;
  final Color onTertiary;
  final Color secondaryContainer;
  final Color onSecondaryContainer;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color errorContainer;
  final Color onErrorContainer;
  final Color error;
  final Color onError;
  final Color scrim;
  final Color chipSelectedBg;
  final Color chipSelectedFg;
  final Color timerTrack;
  final Color photoStripeLight;
  final Color photoStripeDark;
  final Color skeletonBorder;
  final Color skeletonIcon;
  final Color lowStockRowBg;

  static const AppPalette light = AppPalette(
    brightness: Brightness.light,
    background: Color(0xFFFFF4D6),
    surface: Color(0xFFFFFFFF),
    surfaceContainerLow: Color(0xFFFFF9E8),
    onSurface: Color(0xFF24160D),
    onSurfaceVariant: Color(0xFF5E4A3A),
    outline: Color(0xFF24160D),
    outlineVariant: Color(0xFFF0E2BF),
    shadow: Color(0xFF24160D),
    primary: Color(0xFFF5C33B),
    onPrimary: Color(0xFF24160D),
    inverseSurface: Color(0xFF24160D),
    onInverseSurface: Color(0xFFFFF4D6),
    navBand: Color(0xFF24160D),
    onNavBand: Color(0xFFFFF4D6),
    tertiary: Color(0xFFF2A7B5),
    onTertiary: Color(0xFF24160D),
    secondaryContainer: Color(0xFFD9B98C),
    onSecondaryContainer: Color(0xFF24160D),
    successContainer: Color(0xFFCFEBD3),
    onSuccessContainer: Color(0xFF145A28),
    errorContainer: Color(0xFFF8D3CE),
    onErrorContainer: Color(0xFF9A2A21),
    error: Color(0xFFC0362C),
    onError: Color(0xFFFFFFFF),
    scrim: Color(0x7324160D), // 45 % de opacidad
    chipSelectedBg: Color(0xFF24160D),
    chipSelectedFg: Color(0xFFF5C33B),
    timerTrack: Color(0xFF4A3A2E),
    photoStripeLight: Color(0xFFF6E3B4),
    photoStripeDark: Color(0xFFF0D69A),
    skeletonBorder: Color(0xFFE6D3A8),
    skeletonIcon: Color(0xFFB89B70),
    lowStockRowBg: Color(0xFFFDE9EC),
  );

  static const AppPalette dark = AppPalette(
    brightness: Brightness.dark,
    background: Color(0xFF1A110A),
    surface: Color(0xFF2A1D13),
    surfaceContainerLow: Color(0xFF22170F),
    onSurface: Color(0xFFFFF4D6),
    onSurfaceVariant: Color(0xFFD9C3A5),
    outline: Color(0xFFFFF4D6),
    outlineVariant: Color(0xFF3D2C20),
    shadow: Color(0xFF000000),
    primary: Color(0xFFF5C33B),
    onPrimary: Color(0xFF24160D),
    inverseSurface: Color(0xFFFFF4D6),
    onInverseSurface: Color(0xFF24160D),
    navBand: Color(0xFF0F0A06),
    onNavBand: Color(0xFFFFF4D6),
    tertiary: Color(0xFFF2A7B5),
    onTertiary: Color(0xFF24160D),
    secondaryContainer: Color(0xFF5A4430),
    onSecondaryContainer: Color(0xFFFFF4D6),
    successContainer: Color(0xFF173D22),
    onSuccessContainer: Color(0xFF8FE0A6),
    errorContainer: Color(0xFF4A1E19),
    onErrorContainer: Color(0xFFFFA79C),
    error: Color(0xFFE0574B),
    onError: Color(0xFFFFFFFF),
    scrim: Color(0x99000000), // 60 % de opacidad
    chipSelectedBg: Color(0xFFFFF4D6),
    chipSelectedFg: Color(0xFF24160D),
    timerTrack: Color(0xFF3D2C20),
    photoStripeLight: Color(0xFF3A291C),
    photoStripeDark: Color(0xFF2F2117),
    skeletonBorder: Color(0xFF4A3625),
    skeletonIcon: Color(0xFF8C7154),
    lowStockRowBg: Color(0xFF3A201E),
  );

  ColorScheme toColorScheme() {
    return ColorScheme(
      brightness: brightness,
      primary: primary,
      onPrimary: onPrimary,
      primaryContainer: primary,
      onPrimaryContainer: onPrimary,
      secondary: secondaryContainer,
      onSecondary: onSecondaryContainer,
      secondaryContainer: secondaryContainer,
      onSecondaryContainer: onSecondaryContainer,
      tertiary: tertiary,
      onTertiary: onTertiary,
      tertiaryContainer: tertiary,
      onTertiaryContainer: onTertiary,
      error: error,
      onError: onError,
      errorContainer: errorContainer,
      onErrorContainer: onErrorContainer,
      surface: surface,
      onSurface: onSurface,
      surfaceContainerLowest: background,
      surfaceContainerLow: surfaceContainerLow,
      surfaceContainer: surface,
      surfaceContainerHigh: surface,
      surfaceContainerHighest: surfaceContainerLow,
      onSurfaceVariant: onSurfaceVariant,
      outline: outline,
      outlineVariant: outlineVariant,
      shadow: shadow,
      scrim: scrim,
      inverseSurface: inverseSurface,
      onInverseSurface: onInverseSurface,
      inversePrimary: primary,
    );
  }
}
