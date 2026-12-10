import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:recetas/ui/theme/app_palette.dart';
import 'package:recetas/ui/theme/app_shadows.dart';

/// Tokens de diseño semánticos fuera del [ColorScheme] estándar de Material.
@immutable
class AppTokens extends ThemeExtension<AppTokens> {
  const AppTokens({
    required this.background,
    required this.successContainer,
    required this.onSuccessContainer,
    required this.navBand,
    required this.onNavBand,
    required this.chipSelectedBg,
    required this.chipSelectedFg,
    required this.scrim,
    required this.timerTrack,
    required this.photoStripeLight,
    required this.photoStripeDark,
    required this.skeletonBorder,
    required this.skeletonIcon,
    required this.lowStockRowBg,
    required this.hardShadow,
    required this.hardShadowLg,
    required this.borderWidth,
  });

  factory AppTokens.fromPalette(AppPalette palette) {
    return AppTokens(
      background: palette.background,
      successContainer: palette.successContainer,
      onSuccessContainer: palette.onSuccessContainer,
      navBand: palette.navBand,
      onNavBand: palette.onNavBand,
      chipSelectedBg: palette.chipSelectedBg,
      chipSelectedFg: palette.chipSelectedFg,
      scrim: palette.scrim,
      timerTrack: palette.timerTrack,
      photoStripeLight: palette.photoStripeLight,
      photoStripeDark: palette.photoStripeDark,
      skeletonBorder: palette.skeletonBorder,
      skeletonIcon: palette.skeletonIcon,
      lowStockRowBg: palette.lowStockRowBg,
      hardShadow: AppShadows.hard(palette.shadow),
      hardShadowLg: AppShadows.hardLg(palette.shadow),
      borderWidth: 2,
    );
  }

  final Color background;
  final Color successContainer;
  final Color onSuccessContainer;
  final Color navBand;
  final Color onNavBand;
  final Color chipSelectedBg;
  final Color chipSelectedFg;
  final Color scrim;
  final Color timerTrack;
  final Color photoStripeLight;
  final Color photoStripeDark;
  final Color skeletonBorder;
  final Color skeletonIcon;
  final Color lowStockRowBg;
  final BoxShadow hardShadow;
  final BoxShadow hardShadowLg;
  final double borderWidth;

  @override
  AppTokens copyWith({
    Color? background,
    Color? successContainer,
    Color? onSuccessContainer,
    Color? navBand,
    Color? onNavBand,
    Color? chipSelectedBg,
    Color? chipSelectedFg,
    Color? scrim,
    Color? timerTrack,
    Color? photoStripeLight,
    Color? photoStripeDark,
    Color? skeletonBorder,
    Color? skeletonIcon,
    Color? lowStockRowBg,
    BoxShadow? hardShadow,
    BoxShadow? hardShadowLg,
    double? borderWidth,
  }) {
    return AppTokens(
      background: background ?? this.background,
      successContainer: successContainer ?? this.successContainer,
      onSuccessContainer: onSuccessContainer ?? this.onSuccessContainer,
      navBand: navBand ?? this.navBand,
      onNavBand: onNavBand ?? this.onNavBand,
      chipSelectedBg: chipSelectedBg ?? this.chipSelectedBg,
      chipSelectedFg: chipSelectedFg ?? this.chipSelectedFg,
      scrim: scrim ?? this.scrim,
      timerTrack: timerTrack ?? this.timerTrack,
      photoStripeLight: photoStripeLight ?? this.photoStripeLight,
      photoStripeDark: photoStripeDark ?? this.photoStripeDark,
      skeletonBorder: skeletonBorder ?? this.skeletonBorder,
      skeletonIcon: skeletonIcon ?? this.skeletonIcon,
      lowStockRowBg: lowStockRowBg ?? this.lowStockRowBg,
      hardShadow: hardShadow ?? this.hardShadow,
      hardShadowLg: hardShadowLg ?? this.hardShadowLg,
      borderWidth: borderWidth ?? this.borderWidth,
    );
  }

  @override
  AppTokens lerp(covariant ThemeExtension<AppTokens>? other, double t) {
    if (other is! AppTokens) return this;
    return AppTokens(
      background: Color.lerp(background, other.background, t)!,
      successContainer: Color.lerp(
        successContainer,
        other.successContainer,
        t,
      )!,
      onSuccessContainer: Color.lerp(
        onSuccessContainer,
        other.onSuccessContainer,
        t,
      )!,
      navBand: Color.lerp(navBand, other.navBand, t)!,
      onNavBand: Color.lerp(onNavBand, other.onNavBand, t)!,
      chipSelectedBg: Color.lerp(chipSelectedBg, other.chipSelectedBg, t)!,
      chipSelectedFg: Color.lerp(chipSelectedFg, other.chipSelectedFg, t)!,
      scrim: Color.lerp(scrim, other.scrim, t)!,
      timerTrack: Color.lerp(timerTrack, other.timerTrack, t)!,
      photoStripeLight: Color.lerp(
        photoStripeLight,
        other.photoStripeLight,
        t,
      )!,
      photoStripeDark: Color.lerp(photoStripeDark, other.photoStripeDark, t)!,
      skeletonBorder: Color.lerp(skeletonBorder, other.skeletonBorder, t)!,
      skeletonIcon: Color.lerp(skeletonIcon, other.skeletonIcon, t)!,
      lowStockRowBg: Color.lerp(lowStockRowBg, other.lowStockRowBg, t)!,
      hardShadow: BoxShadow.lerp(hardShadow, other.hardShadow, t)!,
      hardShadowLg: BoxShadow.lerp(hardShadowLg, other.hardShadowLg, t)!,
      borderWidth: lerpDouble(borderWidth, other.borderWidth, t)!,
    );
  }
}
