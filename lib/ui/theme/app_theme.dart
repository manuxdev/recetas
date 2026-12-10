import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:recetas/ui/theme/app_animations.dart';
import 'package:recetas/ui/theme/app_palette.dart';
import 'package:recetas/ui/theme/app_radius.dart';
import 'package:recetas/ui/theme/app_spacing.dart';
import 'package:recetas/ui/theme/app_text_styles.dart';
import 'package:recetas/ui/theme/app_tokens.dart';

/// Construye el [ThemeData] global claro y oscuro desde [AppPalette] y [AppTokens].
abstract final class AppTheme {
  static ThemeData light() => _build(AppPalette.light);
  static ThemeData dark() => _build(AppPalette.dark);

  static ThemeData _build(AppPalette palette) {
    final colorScheme = palette.toColorScheme();
    final tokens = AppTokens.fromPalette(palette);
    final textTheme = AppTextStyles.textTheme(
      onSurface: palette.onSurface,
      onSurfaceVariant: palette.onSurfaceVariant,
    );

    final outlineBorder = OutlineInputBorder(
      borderRadius: AppRadius.keyBorder,
      borderSide: BorderSide(color: palette.outline, width: tokens.borderWidth),
    );

    final errorBorder = OutlineInputBorder(
      borderRadius: AppRadius.keyBorder,
      borderSide: BorderSide(color: palette.error, width: tokens.borderWidth),
    );

    return ThemeData(
      useMaterial3: true,
      brightness: palette.brightness,
      fontFamily: AppTextStyles.fontFamily,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: palette.background,
      textTheme: textTheme,
      extensions: [tokens],
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: AppPageTransitionsBuilder(),
          TargetPlatform.iOS: AppIosPageTransitionsBuilder(),
          TargetPlatform.macOS: AppPageTransitionsBuilder(),
          TargetPlatform.linux: AppPageTransitionsBuilder(),
          TargetPlatform.windows: AppPageTransitionsBuilder(),
        },
      ),
      appBarTheme: AppBarTheme(
        backgroundColor: palette.background,
        foregroundColor: palette.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        systemOverlayStyle: palette.brightness == Brightness.dark
            ? SystemUiOverlayStyle.light.copyWith(
                statusBarColor: Colors.transparent,
              )
            : SystemUiOverlayStyle.dark.copyWith(
                statusBarColor: Colors.transparent,
              ),
        titleTextStyle: textTheme.heading,
        iconTheme: IconThemeData(color: palette.onSurface, size: 24),
      ),
      iconTheme: IconThemeData(color: palette.onSurface, size: 24),
      dividerTheme: DividerThemeData(
        color: palette.outlineVariant,
        thickness: tokens.borderWidth,
        space: AppSpacing.l16,
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: palette.surfaceContainerLow,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.l16,
          vertical: 14,
        ),
        border: outlineBorder,
        enabledBorder: outlineBorder,
        focusedBorder: outlineBorder,
        errorBorder: errorBorder,
        focusedErrorBorder: errorBorder,
        hintStyle: textTheme.body.copyWith(color: palette.onSurfaceVariant),
        labelStyle: textTheme.heading.copyWith(color: palette.onSurfaceVariant),
        errorStyle: textTheme.help.copyWith(color: palette.onErrorContainer),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        modalBarrierColor: palette.scrim,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.sheetBorder,
          side: BorderSide(color: palette.outline, width: tokens.borderWidth),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        backgroundColor: palette.inverseSurface,
        contentTextStyle: textTheme.body.copyWith(
          color: palette.onInverseSurface,
        ),
        actionTextColor: palette.primary,
        behavior: SnackBarBehavior.floating,
        shape: const RoundedRectangleBorder(borderRadius: AppRadius.pillBorder),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: palette.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: AppRadius.heroBorder,
          side: BorderSide(color: palette.outline, width: tokens.borderWidth),
        ),
        titleTextStyle: textTheme.title,
        contentTextStyle: textTheme.body,
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: palette.onSurface,
          minimumSize: const Size(AppSpacing.minTouch48, AppSpacing.minTouch48),
          textStyle: textTheme.button,
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: palette.primary,
        linearTrackColor: palette.timerTrack,
      ),
      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.onPrimary;
          return palette.onSurface;
        }),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.selected)) return palette.primary;
          return palette.surface;
        }),
        trackOutlineColor: WidgetStatePropertyAll(palette.outline),
        trackOutlineWidth: WidgetStatePropertyAll(tokens.borderWidth),
      ),
    );
  }
}
