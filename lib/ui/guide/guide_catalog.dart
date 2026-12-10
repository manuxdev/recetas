import 'package:flutter/widgets.dart';
import 'package:recetas/core/core.dart';
import 'package:recetas/l10n/gen/app_localizations.dart';

/// Flujos de la Guía (todos habilitados tras fases 2–5).
enum GuideFlow { home, bake, sales, recipes, supplies, places }

/// Metadatos de un flujo en el hub de Guía.
class GuideFlowInfo {
  const GuideFlowInfo({
    required this.flow,
    required this.enabled,
    required this.titleOf,
    required this.subtitleOf,
  });

  final GuideFlow flow;
  final bool enabled;
  final String Function(AppLocalizations l10n) titleOf;
  final String Function(AppLocalizations l10n) subtitleOf;
}

/// Catálogo de flujos mostrados en el hub Guía.
abstract final class GuideCatalog {
  /// Orden del tour completo de onboarding.
  static const List<GuideFlow> onboardingChain = [
    GuideFlow.home,
    GuideFlow.bake,
    GuideFlow.sales,
    GuideFlow.recipes,
    GuideFlow.supplies,
    GuideFlow.places,
  ];

  /// Índice de pestaña Shell (null = ruta apilada, p. ej. Lugares).
  static int? shellTabIndex(GuideFlow flow) => switch (flow) {
    GuideFlow.home => 0,
    GuideFlow.bake => 1,
    GuideFlow.sales => 2,
    GuideFlow.recipes => 3,
    GuideFlow.supplies => 4,
    GuideFlow.places => null,
  };

  static const List<GuideFlowInfo> flows = [
    GuideFlowInfo(
      flow: GuideFlow.home,
      enabled: true,
      titleOf: _homeTitle,
      subtitleOf: _homeSub,
    ),
    GuideFlowInfo(
      flow: GuideFlow.bake,
      enabled: true,
      titleOf: _bakeTitle,
      subtitleOf: _bakeSub,
    ),
    GuideFlowInfo(
      flow: GuideFlow.sales,
      enabled: true,
      titleOf: _salesTitle,
      subtitleOf: _salesSub,
    ),
    GuideFlowInfo(
      flow: GuideFlow.recipes,
      enabled: true,
      titleOf: _recipesTitle,
      subtitleOf: _recipesSub,
    ),
    GuideFlowInfo(
      flow: GuideFlow.supplies,
      enabled: true,
      titleOf: _suppliesTitle,
      subtitleOf: _suppliesSub,
    ),
    GuideFlowInfo(
      flow: GuideFlow.places,
      enabled: true,
      titleOf: _placesTitle,
      subtitleOf: _placesSub,
    ),
  ];

  static String _homeTitle(AppLocalizations l10n) => l10n.guideFlowHomeTitle;
  static String _homeSub(AppLocalizations l10n) => l10n.guideFlowHomeSub;
  static String _bakeTitle(AppLocalizations l10n) => l10n.guideFlowBakeTitle;
  static String _bakeSub(AppLocalizations l10n) => l10n.guideFlowBakeSub;
  static String _salesTitle(AppLocalizations l10n) => l10n.guideFlowSalesTitle;
  static String _salesSub(AppLocalizations l10n) => l10n.guideFlowSalesSub;
  static String _recipesTitle(AppLocalizations l10n) =>
      l10n.guideFlowRecipesTitle;
  static String _recipesSub(AppLocalizations l10n) => l10n.guideFlowRecipesSub;
  static String _suppliesTitle(AppLocalizations l10n) =>
      l10n.guideFlowSuppliesTitle;
  static String _suppliesSub(AppLocalizations l10n) =>
      l10n.guideFlowSuppliesSub;
  static String _placesTitle(AppLocalizations l10n) =>
      l10n.guideFlowPlacesTitle;
  static String _placesSub(AppLocalizations l10n) => l10n.guideFlowPlacesSub;
}

/// Extensión para resolver textos del catálogo con el contexto.
extension GuideFlowInfoX on GuideFlowInfo {
  String title(BuildContext context) => titleOf(context.l10n);
  String subtitle(BuildContext context) => subtitleOf(context.l10n);
}
