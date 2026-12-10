import 'package:flutter/material.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';
import 'package:recetas/ui/theme/theme.dart';

export 'package:recetas/ui/theme/app_text_styles.dart' show AppTextThemeX;

/// Accesores ergonómicos sobre [BuildContext] para tokens, animaciones y l10n.
extension BuildContextX on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  ThemeData get theme => Theme.of(this);
  ColorScheme get colors => Theme.of(this).colorScheme;
  AppTokens get tokens => Theme.of(this).extension<AppTokens>()!;
  TextTheme get text => Theme.of(this).textTheme;
  AppAnimations get animations => AppAnimations.of(this);
  String get localeCode => Localizations.localeOf(this).languageCode;
}
