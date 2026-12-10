import 'package:flutter/material.dart';
import 'package:recetas/core/assets/assets_helper.dart';

/// Escala tipográfica con la fuente variable empaquetada `BricolageGrotesque`.
///
/// Cada estilo fija [TextStyle.fontWeight] y [TextStyle.fontVariations] (`wght`
/// y `opsz`) para que Android e iOS rendericen pesos 700/800 fielmente.
abstract final class AppTextStyles {
  static const String fontFamily = AssetsHelper.fontBricolageFamily;

  static TextStyle style({
    required double size,
    required FontWeight weight,
    double? height,
    double? letterSpacing,
    Color? color,
    bool tabular = false,
  }) {
    final numericWeight = weight.value.toDouble();
    final opsz = size.clamp(12.0, 96.0);
    return TextStyle(
      fontFamily: fontFamily,
      fontSize: size,
      fontWeight: weight,
      height: height,
      letterSpacing: letterSpacing,
      color: color,
      fontVariations: [
        FontVariation.weight(numericWeight),
        FontVariation('opsz', opsz),
      ],
      fontFeatures: tabular ? const [FontFeature.tabularFigures()] : null,
    );
  }

  /// Cifra héroe: 44 / 800 · −1.5 · tabular.
  static TextStyle heroFigure(Color color) => style(
    size: 44,
    weight: FontWeight.w800,
    height: 1.0,
    letterSpacing: -1.5,
    color: color,
    tabular: true,
  );

  /// Cifra media: 34 / 800 · −1 · tabular.
  static TextStyle mediumFigure(Color color) => style(
    size: 34,
    weight: FontWeight.w800,
    height: 1.1,
    letterSpacing: -1.0,
    color: color,
    tabular: true,
  );

  /// Título: 24 / 800 · −0.5.
  static TextStyle title(Color color) => style(
    size: 24,
    weight: FontWeight.w800,
    height: 1.2,
    letterSpacing: -0.5,
    color: color,
  );

  /// Cifra chica: 22 / 800 · tabular.
  static TextStyle smallFigure(Color color) => style(
    size: 22,
    weight: FontWeight.w800,
    height: 1.2,
    color: color,
    tabular: true,
  );

  /// Encabezado: 17 / 700.
  static TextStyle heading(Color color) =>
      style(size: 17, weight: FontWeight.w700, height: 1.3, color: color);

  /// Cuerpo: 16 / 400 · 1.45.
  static TextStyle body(Color color) =>
      style(size: 16, weight: FontWeight.w400, height: 1.45, color: color);

  /// Botón principal: 16 / 800.
  static TextStyle button(Color color) =>
      style(size: 16, weight: FontWeight.w800, height: 1.2, color: color);

  /// Chip: 15 / 700.
  static TextStyle chip(Color color) =>
      style(size: 15, weight: FontWeight.w700, height: 1.2, color: color);

  /// Chip / botón compacto: 14 / 700.
  static TextStyle chipSmall(Color color) =>
      style(size: 14, weight: FontWeight.w700, height: 1.2, color: color);

  /// Ayuda: 13 / 400 · 1.4.
  static TextStyle help(Color color) =>
      style(size: 13, weight: FontWeight.w400, height: 1.4, color: color);

  /// Etiqueta: 11 / 800 · +1.2 (las mayúsculas se aplican en SectionLabel).
  static TextStyle label(Color color) => style(
    size: 11,
    weight: FontWeight.w800,
    height: 1.0,
    letterSpacing: 1.2,
    color: color,
  );

  static TextTheme textTheme({
    required Color onSurface,
    required Color onSurfaceVariant,
  }) {
    return TextTheme(
      displayLarge: heroFigure(onSurface),
      displayMedium: mediumFigure(onSurface),
      headlineSmall: title(onSurface),
      titleLarge: smallFigure(onSurface),
      titleMedium: heading(onSurface),
      bodyLarge: body(onSurface),
      bodyMedium: style(
        size: 15,
        weight: FontWeight.w400,
        height: 1.45,
        color: onSurface,
      ),
      bodySmall: help(onSurfaceVariant),
      labelLarge: button(onSurface),
      labelMedium: chip(onSurface),
      labelSmall: label(onSurfaceVariant),
    );
  }
}

/// Getters con el vocabulario de diseño sobre [TextTheme] (`context.text.heroFigure`, etc.).
extension AppTextThemeX on TextTheme {
  TextStyle get heroFigure => displayLarge!;
  TextStyle get mediumFigure => displayMedium!;
  TextStyle get title => headlineSmall!;
  TextStyle get smallFigure => titleLarge!;
  TextStyle get heading => titleMedium!;
  TextStyle get body => bodyLarge!;
  TextStyle get button => labelLarge!;
  TextStyle get chip => labelMedium!;
  TextStyle get chipSmall =>
      AppTextStyles.chipSmall(labelMedium?.color ?? bodyLarge!.color!);
  TextStyle get help => bodySmall!;
  TextStyle get label => labelSmall!;
}
