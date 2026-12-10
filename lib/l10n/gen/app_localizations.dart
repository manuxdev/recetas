import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('es'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get appTitle;

  /// No description provided for @tabHome.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get tabHome;

  /// No description provided for @tabBatches.
  ///
  /// In es, this message translates to:
  /// **'Tandas'**
  String get tabBatches;

  /// No description provided for @tabSales.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get tabSales;

  /// No description provided for @tabRecipes.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get tabRecipes;

  /// No description provided for @tabSupplies.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get tabSupplies;

  /// No description provided for @actionBake.
  ///
  /// In es, this message translates to:
  /// **'Hornear'**
  String get actionBake;

  /// No description provided for @actionSell.
  ///
  /// In es, this message translates to:
  /// **'Vender'**
  String get actionSell;

  /// No description provided for @actionDeliver.
  ///
  /// In es, this message translates to:
  /// **'Llevar'**
  String get actionDeliver;

  /// No description provided for @actionBought.
  ///
  /// In es, this message translates to:
  /// **'Compré'**
  String get actionBought;

  /// No description provided for @actionSave.
  ///
  /// In es, this message translates to:
  /// **'Guardar'**
  String get actionSave;

  /// No description provided for @actionCancel.
  ///
  /// In es, this message translates to:
  /// **'Cancelar'**
  String get actionCancel;

  /// No description provided for @actionNotNow.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get actionNotNow;

  /// No description provided for @actionConfirmDelete.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar'**
  String get actionConfirmDelete;

  /// No description provided for @actionKeepIt.
  ///
  /// In es, this message translates to:
  /// **'No, dejarla'**
  String get actionKeepIt;

  /// No description provided for @actionUndo.
  ///
  /// In es, this message translates to:
  /// **'Deshacer'**
  String get actionUndo;

  /// No description provided for @actionClose.
  ///
  /// In es, this message translates to:
  /// **'Cerrar'**
  String get actionClose;

  /// No description provided for @actionDelete.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get actionDelete;

  /// No description provided for @actionDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get actionDone;

  /// No description provided for @actionBack.
  ///
  /// In es, this message translates to:
  /// **'Atrás'**
  String get actionBack;

  /// No description provided for @actionDismiss.
  ///
  /// In es, this message translates to:
  /// **'Descartar'**
  String get actionDismiss;

  /// No description provided for @actionIncrease.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get actionIncrease;

  /// No description provided for @actionDecrease.
  ///
  /// In es, this message translates to:
  /// **'Menos'**
  String get actionDecrease;

  /// No description provided for @actionAddFiveMin.
  ///
  /// In es, this message translates to:
  /// **'+5 min'**
  String get actionAddFiveMin;

  /// No description provided for @actionAddTwoMin.
  ///
  /// In es, this message translates to:
  /// **'Le falta · +2 min'**
  String get actionAddTwoMin;

  /// No description provided for @actionFinishNow.
  ///
  /// In es, this message translates to:
  /// **'Ya está'**
  String get actionFinishNow;

  /// No description provided for @actionReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar'**
  String get actionReview;

  /// No description provided for @actionReviewNow.
  ///
  /// In es, this message translates to:
  /// **'Revisar ahora'**
  String get actionReviewNow;

  /// No description provided for @actionRestore.
  ///
  /// In es, this message translates to:
  /// **'Volver a mostrar'**
  String get actionRestore;

  /// No description provided for @actionViewComponents.
  ///
  /// In es, this message translates to:
  /// **'Ver componentes'**
  String get actionViewComponents;

  /// No description provided for @actionChangeBatch.
  ///
  /// In es, this message translates to:
  /// **'Cambiar tanda'**
  String get actionChangeBatch;

  /// No description provided for @actionContinue.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get actionContinue;

  /// No description provided for @actionMinimize.
  ///
  /// In es, this message translates to:
  /// **'Minimizar'**
  String get actionMinimize;

  /// No description provided for @unitShort.
  ///
  /// In es, this message translates to:
  /// **'u'**
  String get unitShort;

  /// No description provided for @perUnitSuffix.
  ///
  /// In es, this message translates to:
  /// **'c/u'**
  String get perUnitSuffix;

  /// No description provided for @unitsShortCount.
  ///
  /// In es, this message translates to:
  /// **'{count} u'**
  String unitsShortCount(int count);

  /// No description provided for @unitsLeftAtHome.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin unidades en casa} =1{Queda 1 en casa} other{Quedan {count} en casa}}'**
  String unitsLeftAtHome(int count);

  /// No description provided for @usdRateCaption.
  ///
  /// In es, this message translates to:
  /// **'{usd} · tasa {rate} del {date}'**
  String usdRateCaption(String usd, String rate, String date);

  /// No description provided for @moneySpent.
  ///
  /// In es, this message translates to:
  /// **'Gasté'**
  String get moneySpent;

  /// No description provided for @moneyReceived.
  ///
  /// In es, this message translates to:
  /// **'Me entró'**
  String get moneyReceived;

  /// No description provided for @moneyProfit.
  ///
  /// In es, this message translates to:
  /// **'Gané'**
  String get moneyProfit;

  /// No description provided for @moneyRealProfit.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real'**
  String get moneyRealProfit;

  /// No description provided for @moneyPocket.
  ///
  /// In es, this message translates to:
  /// **'Bolsillo'**
  String get moneyPocket;

  /// No description provided for @periodWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get periodWeek;

  /// No description provided for @periodMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes'**
  String get periodMonth;

  /// No description provided for @ratingBad.
  ///
  /// In es, this message translates to:
  /// **'Salió mal'**
  String get ratingBad;

  /// No description provided for @ratingWeak.
  ///
  /// In es, this message translates to:
  /// **'Flojo'**
  String get ratingWeak;

  /// No description provided for @ratingNormal.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get ratingNormal;

  /// No description provided for @ratingGood.
  ///
  /// In es, this message translates to:
  /// **'Salió bien'**
  String get ratingGood;

  /// No description provided for @ratingGreat.
  ///
  /// In es, this message translates to:
  /// **'¡Riquísimo!'**
  String get ratingGreat;

  /// No description provided for @timerDoneTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Listo!'**
  String get timerDoneTitle;

  /// No description provided for @timerDoneSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Revisa cómo salió la tanda'**
  String get timerDoneSubtitle;

  /// No description provided for @emptyHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no horneaste nada'**
  String get emptyHomeTitle;

  /// No description provided for @emptyHomeBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando hagas tu primera tanda, aquí verás cuánto te costó y cuánto ganaste.'**
  String get emptyHomeBody;

  /// No description provided for @emptyHomeCta.
  ///
  /// In es, this message translates to:
  /// **'Hornear la primera'**
  String get emptyHomeCta;

  /// No description provided for @emptyBatchesTitle.
  ///
  /// In es, this message translates to:
  /// **'El horno está frío'**
  String get emptyBatchesTitle;

  /// No description provided for @emptyBatchesBody.
  ///
  /// In es, this message translates to:
  /// **'Cada vez que hornees, la tanda aparecerá aquí con su costo, cómo salió y cuánto te dejó.'**
  String get emptyBatchesBody;

  /// No description provided for @emptyBatchesCta.
  ///
  /// In es, this message translates to:
  /// **'Hornear la primera'**
  String get emptyBatchesCta;

  /// No description provided for @emptySalesTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no vendiste'**
  String get emptySalesTitle;

  /// No description provided for @emptySalesBody.
  ///
  /// In es, this message translates to:
  /// **'Anota cada venta o entrega y verás cuánto te entra y cuánto ganas.'**
  String get emptySalesBody;

  /// No description provided for @emptySalesCta.
  ///
  /// In es, this message translates to:
  /// **'Anotar una venta'**
  String get emptySalesCta;

  /// No description provided for @emptyRecipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes recetas'**
  String get emptyRecipesTitle;

  /// No description provided for @emptyRecipesBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega tus productos con sus ingredientes y rendimiento para calcular cada tanda.'**
  String get emptyRecipesBody;

  /// No description provided for @emptyRecipesCta.
  ///
  /// In es, this message translates to:
  /// **'Crear primera receta'**
  String get emptyRecipesCta;

  /// No description provided for @emptySuppliesTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes insumos'**
  String get emptySuppliesTitle;

  /// No description provided for @emptySuppliesBody.
  ///
  /// In es, this message translates to:
  /// **'Anota tus compras de harina, aceite o azúcar para seguir sus precios reales.'**
  String get emptySuppliesBody;

  /// No description provided for @emptySuppliesCta.
  ///
  /// In es, this message translates to:
  /// **'Anotar primera compra'**
  String get emptySuppliesCta;

  /// No description provided for @settingsTheme.
  ///
  /// In es, this message translates to:
  /// **'Tema'**
  String get settingsTheme;

  /// No description provided for @themeSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In es, this message translates to:
  /// **'Claro'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In es, this message translates to:
  /// **'Oscuro'**
  String get themeDark;

  /// No description provided for @settingsLanguage.
  ///
  /// In es, this message translates to:
  /// **'Idioma'**
  String get settingsLanguage;

  /// No description provided for @settingsHapticsTitle.
  ///
  /// In es, this message translates to:
  /// **'Vibración al tocar'**
  String get settingsHapticsTitle;

  /// No description provided for @settingsHapticsSub.
  ///
  /// In es, this message translates to:
  /// **'Toque suave al presionar botones y tarjetas'**
  String get settingsHapticsSub;

  /// No description provided for @languageSystem.
  ///
  /// In es, this message translates to:
  /// **'Automático'**
  String get languageSystem;

  /// No description provided for @languageEs.
  ///
  /// In es, this message translates to:
  /// **'Español'**
  String get languageEs;

  /// No description provided for @languageEn.
  ///
  /// In es, this message translates to:
  /// **'English'**
  String get languageEn;

  /// No description provided for @welcomeTagCost.
  ///
  /// In es, this message translates to:
  /// **'Te cuesta'**
  String get welcomeTagCost;

  /// No description provided for @welcomeTagCostSample.
  ///
  /// In es, this message translates to:
  /// **'36 c/u'**
  String get welcomeTagCostSample;

  /// No description provided for @welcomeTagProfit.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real'**
  String get welcomeTagProfit;

  /// No description provided for @welcomeTagProfitSample.
  ///
  /// In es, this message translates to:
  /// **'+4.850'**
  String get welcomeTagProfitSample;

  /// No description provided for @welcomeTagOwed.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get welcomeTagOwed;

  /// No description provided for @welcomeTagOwedSample.
  ///
  /// In es, this message translates to:
  /// **'1.800'**
  String get welcomeTagOwedSample;

  /// No description provided for @welcomeHeadline.
  ///
  /// In es, this message translates to:
  /// **'¿Gané plata\ncon lo que horneo?'**
  String get welcomeHeadline;

  /// No description provided for @welcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Anota lo que compras, horneas y vendes. La app te dice cuánto te cuesta cada uno y cuánto te queda de verdad.'**
  String get welcomeBody;

  /// No description provided for @welcomeStartPrimary.
  ///
  /// In es, this message translates to:
  /// **'Empezar con mi primera receta'**
  String get welcomeStartPrimary;

  /// No description provided for @welcomeSeeHowItWorks.
  ///
  /// In es, this message translates to:
  /// **'Ver cómo funciona la app'**
  String get welcomeSeeHowItWorks;

  /// No description provided for @guideNext.
  ///
  /// In es, this message translates to:
  /// **'Siguiente'**
  String get guideNext;

  /// No description provided for @guideSkip.
  ///
  /// In es, this message translates to:
  /// **'Saltar'**
  String get guideSkip;

  /// No description provided for @guideDone.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get guideDone;

  /// No description provided for @guideWelcomeTitle.
  ///
  /// In es, this message translates to:
  /// **'¡Listo! Ya conoces Recetas'**
  String get guideWelcomeTitle;

  /// No description provided for @guideWelcomeBody.
  ///
  /// In es, this message translates to:
  /// **'Recorriste Inicio, hornear, ventas, recetas, insumos y lugares. Borramos el ejemplo: ahora la app queda para tu panadería de verdad. Si quieres repetir un flujo, está en Ajustes → Guía.'**
  String get guideWelcomeBody;

  /// No description provided for @guideWelcomePrimary.
  ///
  /// In es, this message translates to:
  /// **'Empezar con mi panadería'**
  String get guideWelcomePrimary;

  /// No description provided for @guideLoadingTitle.
  ///
  /// In es, this message translates to:
  /// **'Preparando la guía…'**
  String get guideLoadingTitle;

  /// No description provided for @guideLoadingBody.
  ///
  /// In es, this message translates to:
  /// **'Esperamos a que cargue la pantalla para señalar cada control con calma.'**
  String get guideLoadingBody;

  /// No description provided for @guideSkipConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Salir de la guía?'**
  String get guideSkipConfirmTitle;

  /// No description provided for @guideSkipConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Al saltar cierras el recorrido. Puedes borrar los datos de ejemplo o dejarlos para explorar la app.'**
  String get guideSkipConfirmBody;

  /// No description provided for @guideSkipConfirmClean.
  ///
  /// In es, this message translates to:
  /// **'Borrar ejemplo y salir'**
  String get guideSkipConfirmClean;

  /// No description provided for @guideSkipConfirmKeepSample.
  ///
  /// In es, this message translates to:
  /// **'Salir y dejar el ejemplo'**
  String get guideSkipConfirmKeepSample;

  /// No description provided for @guideLoadSampleTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cargar datos de ejemplo?'**
  String get guideLoadSampleTitle;

  /// No description provided for @guideLoadSampleBody.
  ///
  /// In es, this message translates to:
  /// **'Tu app está vacía. Cargamos un ejemplo temporal solo para la guía. Al terminar (o al borrar el ejemplo) se limpia; tus datos futuros no se mezclan con esto.'**
  String get guideLoadSampleBody;

  /// No description provided for @guideLoadSampleConfirm.
  ///
  /// In es, this message translates to:
  /// **'Cargar ejemplo'**
  String get guideLoadSampleConfirm;

  /// No description provided for @guideSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía de la app'**
  String get guideSettingsTitle;

  /// No description provided for @guideSettingsSub.
  ///
  /// In es, this message translates to:
  /// **'Recorre Inicio, hornear, ventas, recetas e insumos'**
  String get guideSettingsSub;

  /// No description provided for @guideSettingsSection.
  ///
  /// In es, this message translates to:
  /// **'Guía'**
  String get guideSettingsSection;

  /// No description provided for @guideHubTitle.
  ///
  /// In es, this message translates to:
  /// **'Guía'**
  String get guideHubTitle;

  /// No description provided for @guideHubBody.
  ///
  /// In es, this message translates to:
  /// **'Elige un flujo para verlo paso a paso sobre la app.'**
  String get guideHubBody;

  /// No description provided for @guideFlowHomeTitle.
  ///
  /// In es, this message translates to:
  /// **'Inicio'**
  String get guideFlowHomeTitle;

  /// No description provided for @guideFlowHomeSub.
  ///
  /// In es, this message translates to:
  /// **'Ganancia, bolsillo, calle y acciones rápidas'**
  String get guideFlowHomeSub;

  /// No description provided for @guideFlowBakeTitle.
  ///
  /// In es, this message translates to:
  /// **'Hornear'**
  String get guideFlowBakeTitle;

  /// No description provided for @guideFlowBakeSub.
  ///
  /// In es, this message translates to:
  /// **'Tandas en el horno, revisión y botón Hornear'**
  String get guideFlowBakeSub;

  /// No description provided for @guideFlowSalesTitle.
  ///
  /// In es, this message translates to:
  /// **'Ventas y cobros'**
  String get guideFlowSalesTitle;

  /// No description provided for @guideFlowSalesSub.
  ///
  /// In es, this message translates to:
  /// **'Vender, llevar, cuadrar y puntos de venta'**
  String get guideFlowSalesSub;

  /// No description provided for @guideFlowRecipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get guideFlowRecipesTitle;

  /// No description provided for @guideFlowRecipesSub.
  ///
  /// In es, this message translates to:
  /// **'Productos, costo por unidad y nueva receta'**
  String get guideFlowRecipesSub;

  /// No description provided for @guideFlowSuppliesTitle.
  ///
  /// In es, this message translates to:
  /// **'Insumos y almacén'**
  String get guideFlowSuppliesTitle;

  /// No description provided for @guideFlowSuppliesSub.
  ///
  /// In es, this message translates to:
  /// **'Precios, stock y compras'**
  String get guideFlowSuppliesSub;

  /// No description provided for @guideFlowPlacesTitle.
  ///
  /// In es, this message translates to:
  /// **'Puntos de venta'**
  String get guideFlowPlacesTitle;

  /// No description provided for @guideFlowPlacesSub.
  ///
  /// In es, this message translates to:
  /// **'Lo que hay en la calle y lo por cobrar'**
  String get guideFlowPlacesSub;

  /// No description provided for @guideFlowComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Disponible en una próxima versión'**
  String get guideFlowComingSoon;

  /// No description provided for @guideFlowComingSoonBadge.
  ///
  /// In es, this message translates to:
  /// **'Próximamente'**
  String get guideFlowComingSoonBadge;

  /// No description provided for @guideHomeProfitTitle.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real'**
  String get guideHomeProfitTitle;

  /// No description provided for @guideHomeProfitBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves cuánto te quedó de verdad con lo que vendiste o perdiste en el período.'**
  String get guideHomeProfitBody;

  /// No description provided for @guideHomePocketTitle.
  ///
  /// In es, this message translates to:
  /// **'En el bolsillo'**
  String get guideHomePocketTitle;

  /// No description provided for @guideHomePocketBody.
  ///
  /// In es, this message translates to:
  /// **'Resta lo que gastaste comprando insumos en el período. Puede bajar si estás abasteciendo el almacén.'**
  String get guideHomePocketBody;

  /// No description provided for @guideHomeOnStreetTitle.
  ///
  /// In es, this message translates to:
  /// **'En la calle'**
  String get guideHomeOnStreetTitle;

  /// No description provided for @guideHomeOnStreetBody.
  ///
  /// In es, this message translates to:
  /// **'Unidades que dejaste en puntos de venta y todavía no cuadraste.'**
  String get guideHomeOnStreetBody;

  /// No description provided for @guideHomeToCollectTitle.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get guideHomeToCollectTitle;

  /// No description provided for @guideHomeToCollectBody.
  ///
  /// In es, this message translates to:
  /// **'Dinero que te deben en los puntos. Toca para ir a cuadrar.'**
  String get guideHomeToCollectBody;

  /// No description provided for @guideHomeQuickActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Atajos del día'**
  String get guideHomeQuickActionsTitle;

  /// No description provided for @guideHomeQuickActionsBody.
  ///
  /// In es, this message translates to:
  /// **'Hornear, vender, llevar a un punto o anotar una compra sin salir de Inicio.'**
  String get guideHomeQuickActionsBody;

  /// No description provided for @guideHomeAlertsTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get guideHomeAlertsTitle;

  /// No description provided for @guideHomeAlertsBody.
  ///
  /// In es, this message translates to:
  /// **'La campana junta frescura, cobros y tips para que no se te pase nada.'**
  String get guideHomeAlertsBody;

  /// No description provided for @guideHomeSettingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get guideHomeSettingsTitle;

  /// No description provided for @guideHomeSettingsBody.
  ///
  /// In es, this message translates to:
  /// **'Tasa del dólar, tema, idioma y esta guía cuando quieras repetirla.'**
  String get guideHomeSettingsBody;

  /// No description provided for @guideBakeHeaderTitle.
  ///
  /// In es, this message translates to:
  /// **'Tandas'**
  String get guideBakeHeaderTitle;

  /// No description provided for @guideBakeHeaderBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves lo que está en el horno, lo que falta revisar y lo terminado.'**
  String get guideBakeHeaderBody;

  /// No description provided for @guideBakeListTitle.
  ///
  /// In es, this message translates to:
  /// **'Por urgencia'**
  String get guideBakeListTitle;

  /// No description provided for @guideBakeListBody.
  ///
  /// In es, this message translates to:
  /// **'Primero el horno, luego calidad y al final las tandas listas para vender.'**
  String get guideBakeListBody;

  /// No description provided for @guideBakeFabTitle.
  ///
  /// In es, this message translates to:
  /// **'Hornear'**
  String get guideBakeFabTitle;

  /// No description provided for @guideBakeFabBody.
  ///
  /// In es, this message translates to:
  /// **'Empieza una tanda nueva: eliges la receta, escalas e ingredientes y enciendes el horno.'**
  String get guideBakeFabBody;

  /// No description provided for @guideSalesHeaderTitle.
  ///
  /// In es, this message translates to:
  /// **'Ventas'**
  String get guideSalesHeaderTitle;

  /// No description provided for @guideSalesHeaderBody.
  ///
  /// In es, this message translates to:
  /// **'Resumen de lo vendido hoy o en la semana.'**
  String get guideSalesHeaderBody;

  /// No description provided for @guideSalesActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimientos del día'**
  String get guideSalesActionsTitle;

  /// No description provided for @guideSalesActionsBody.
  ///
  /// In es, this message translates to:
  /// **'Vender en casa, llevar a un punto, cuadrar cobros, venta mixta o anotar pérdida.'**
  String get guideSalesActionsBody;

  /// No description provided for @guideSalesPlacesTitle.
  ///
  /// In es, this message translates to:
  /// **'Puntos de venta'**
  String get guideSalesPlacesTitle;

  /// No description provided for @guideSalesPlacesBody.
  ///
  /// In es, this message translates to:
  /// **'Cuánto hay en la calle y cuánto te deben. Toca para ver cada lugar.'**
  String get guideSalesPlacesBody;

  /// No description provided for @guideSalesFabTitle.
  ///
  /// In es, this message translates to:
  /// **'Vender'**
  String get guideSalesFabTitle;

  /// No description provided for @guideSalesFabBody.
  ///
  /// In es, this message translates to:
  /// **'Venta rápida: descuenta del stock de casa y anota el cobro al instante.'**
  String get guideSalesFabBody;

  /// No description provided for @guideRecipesHeaderTitle.
  ///
  /// In es, this message translates to:
  /// **'Recetas'**
  String get guideRecipesHeaderTitle;

  /// No description provided for @guideRecipesHeaderBody.
  ///
  /// In es, this message translates to:
  /// **'Tus productos con costo de hoy. La calculadora ayuda a fijar precio.'**
  String get guideRecipesHeaderBody;

  /// No description provided for @guideRecipesListTitle.
  ///
  /// In es, this message translates to:
  /// **'Libro de recetas'**
  String get guideRecipesListTitle;

  /// No description provided for @guideRecipesListBody.
  ///
  /// In es, this message translates to:
  /// **'Cada tarjeta muestra costo y ganancia por unidad. Entra para ver versiones e ingredientes.'**
  String get guideRecipesListBody;

  /// No description provided for @guideRecipesFabTitle.
  ///
  /// In es, this message translates to:
  /// **'Nueva receta'**
  String get guideRecipesFabTitle;

  /// No description provided for @guideRecipesFabBody.
  ///
  /// In es, this message translates to:
  /// **'Crea un producto con ingredientes, etapas y rendimiento esperado.'**
  String get guideRecipesFabBody;

  /// No description provided for @guideSuppliesHeaderTitle.
  ///
  /// In es, this message translates to:
  /// **'Insumos'**
  String get guideSuppliesHeaderTitle;

  /// No description provided for @guideSuppliesHeaderBody.
  ///
  /// In es, this message translates to:
  /// **'Harina, mantequilla y todo lo que compras para hornear.'**
  String get guideSuppliesHeaderBody;

  /// No description provided for @guideSuppliesModeTitle.
  ///
  /// In es, this message translates to:
  /// **'Precios o almacén'**
  String get guideSuppliesModeTitle;

  /// No description provided for @guideSuppliesModeBody.
  ///
  /// In es, this message translates to:
  /// **'Precios mira costos; Almacén mira cuánto te queda y avisos de stock bajo.'**
  String get guideSuppliesModeBody;

  /// No description provided for @guideSuppliesListTitle.
  ///
  /// In es, this message translates to:
  /// **'Tu lista'**
  String get guideSuppliesListTitle;

  /// No description provided for @guideSuppliesListBody.
  ///
  /// In es, this message translates to:
  /// **'Toca un insumo para ver compras, equivalencias y movimientos.'**
  String get guideSuppliesListBody;

  /// No description provided for @guideSuppliesFabTitle.
  ///
  /// In es, this message translates to:
  /// **'Compré'**
  String get guideSuppliesFabTitle;

  /// No description provided for @guideSuppliesFabBody.
  ///
  /// In es, this message translates to:
  /// **'Anota una compra: actualiza precio y suma al almacén.'**
  String get guideSuppliesFabBody;

  /// No description provided for @guidePlacesHeaderTitle.
  ///
  /// In es, this message translates to:
  /// **'Lugares'**
  String get guidePlacesHeaderTitle;

  /// No description provided for @guidePlacesHeaderBody.
  ///
  /// In es, this message translates to:
  /// **'Cada punto donde dejas mercancía: frescura, stock y cobros.'**
  String get guidePlacesHeaderBody;

  /// No description provided for @guidePlacesListTitle.
  ///
  /// In es, this message translates to:
  /// **'Tus puntos'**
  String get guidePlacesListTitle;

  /// No description provided for @guidePlacesListBody.
  ///
  /// In es, this message translates to:
  /// **'Entra a un lugar para llevar, cuadrar o traer de vuelta.'**
  String get guidePlacesListBody;

  /// No description provided for @guidePlacesFabTitle.
  ///
  /// In es, this message translates to:
  /// **'Llevar'**
  String get guidePlacesFabTitle;

  /// No description provided for @guidePlacesFabBody.
  ///
  /// In es, this message translates to:
  /// **'Saca unidades de casa hacia un punto de venta.'**
  String get guidePlacesFabBody;

  /// No description provided for @guideBakeSelectProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige qué hornear'**
  String get guideBakeSelectProductsTitle;

  /// No description provided for @guideBakeSelectProductsBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el producto que vas a preparar. Debajo ves cuántas unidades te quedan en casa.'**
  String get guideBakeSelectProductsBody;

  /// No description provided for @guideBakeSelectVersionTitle.
  ///
  /// In es, this message translates to:
  /// **'Versión de la receta'**
  String get guideBakeSelectVersionTitle;

  /// No description provided for @guideBakeSelectVersionBody.
  ///
  /// In es, this message translates to:
  /// **'Cada versión tiene su costo y su puntuación. La marcada como mejor sale seleccionada.'**
  String get guideBakeSelectVersionBody;

  /// No description provided for @guideBakeSelectContinueTitle.
  ///
  /// In es, this message translates to:
  /// **'Continuar'**
  String get guideBakeSelectContinueTitle;

  /// No description provided for @guideBakeSelectContinueBody.
  ///
  /// In es, this message translates to:
  /// **'Con la versión elegida pasas a ajustar ingredientes y cantidades.'**
  String get guideBakeSelectContinueBody;

  /// No description provided for @guideBakeIngScaleTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuánto vas a hacer'**
  String get guideBakeIngScaleTitle;

  /// No description provided for @guideBakeIngScaleBody.
  ///
  /// In es, this message translates to:
  /// **'Elige la mitad, una tanda, una y media o el doble. Las cantidades se ajustan solas.'**
  String get guideBakeIngScaleBody;

  /// No description provided for @guideBakeIngLineTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio de cada insumo'**
  String get guideBakeIngLineTitle;

  /// No description provided for @guideBakeIngLineBody.
  ///
  /// In es, this message translates to:
  /// **'Toca el precio para cambiarlo si hoy lo compraste distinto. El costo se recalcula al momento.'**
  String get guideBakeIngLineBody;

  /// No description provided for @guideBakeIngCostTitle.
  ///
  /// In es, this message translates to:
  /// **'Costo en vivo'**
  String get guideBakeIngCostTitle;

  /// No description provided for @guideBakeIngCostBody.
  ///
  /// In es, this message translates to:
  /// **'Aquí ves cuánto te cuesta la tanda y cuánto sale cada unidad, más o menos.'**
  String get guideBakeIngCostBody;

  /// No description provided for @guideBakeIngContinueTitle.
  ///
  /// In es, this message translates to:
  /// **'Seguir al horno'**
  String get guideBakeIngContinueTitle;

  /// No description provided for @guideBakeIngContinueBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando los precios estén bien, pasa al último paso: unidades y horno.'**
  String get guideBakeIngContinueBody;

  /// No description provided for @guideBakeOvenYieldTitle.
  ///
  /// In es, this message translates to:
  /// **'Unidades esperadas'**
  String get guideBakeOvenYieldTitle;

  /// No description provided for @guideBakeOvenYieldBody.
  ///
  /// In es, this message translates to:
  /// **'Cuenta cuántas piezas crees que van a salir. Con eso se calcula el costo por unidad.'**
  String get guideBakeOvenYieldBody;

  /// No description provided for @guideBakeOvenStagesTitle.
  ///
  /// In es, this message translates to:
  /// **'Etapas del horno'**
  String get guideBakeOvenStagesTitle;

  /// No description provided for @guideBakeOvenStagesBody.
  ///
  /// In es, this message translates to:
  /// **'Ajusta los minutos de cada etapa. El temporizador las sigue una por una.'**
  String get guideBakeOvenStagesBody;

  /// No description provided for @guideBakeOvenExtrasTitle.
  ///
  /// In es, this message translates to:
  /// **'Gastos extra'**
  String get guideBakeOvenExtrasTitle;

  /// No description provided for @guideBakeOvenExtrasBody.
  ///
  /// In es, this message translates to:
  /// **'Suma gas, luz, bolsas u otros gastos para que el costo sea el real.'**
  String get guideBakeOvenExtrasBody;

  /// No description provided for @guideBakeOvenStartTitle.
  ///
  /// In es, this message translates to:
  /// **'Meter al horno'**
  String get guideBakeOvenStartTitle;

  /// No description provided for @guideBakeOvenStartBody.
  ///
  /// In es, this message translates to:
  /// **'Empieza la tanda y activa el temporizador. Te avisamos cuando toque sacarla.'**
  String get guideBakeOvenStartBody;

  /// No description provided for @guideQuickSaleProductTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué vendes'**
  String get guideQuickSaleProductTitle;

  /// No description provided for @guideQuickSaleProductBody.
  ///
  /// In es, this message translates to:
  /// **'Elige el producto. Debajo ves cuántas unidades tienes en casa.'**
  String get guideQuickSaleProductBody;

  /// No description provided for @guideQuickSaleQtyTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuántas unidades'**
  String get guideQuickSaleQtyTitle;

  /// No description provided for @guideQuickSaleQtyBody.
  ///
  /// In es, this message translates to:
  /// **'Usa más o menos, o toca el número para escribirlo.'**
  String get guideQuickSaleQtyBody;

  /// No description provided for @guideQuickSalePayTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar la venta'**
  String get guideQuickSalePayTitle;

  /// No description provided for @guideQuickSalePayBody.
  ///
  /// In es, this message translates to:
  /// **'Anota el cobro y descuenta del stock de casa. Puedes deshacerlo al instante.'**
  String get guideQuickSalePayBody;

  /// No description provided for @guideDeliverPlaceTitle.
  ///
  /// In es, this message translates to:
  /// **'A dónde llevas'**
  String get guideDeliverPlaceTitle;

  /// No description provided for @guideDeliverPlaceBody.
  ///
  /// In es, this message translates to:
  /// **'Elige el punto de venta. Cada lugar tiene sus propios precios.'**
  String get guideDeliverPlaceBody;

  /// No description provided for @guideDeliverProductsTitle.
  ///
  /// In es, this message translates to:
  /// **'Qué llevas'**
  String get guideDeliverProductsTitle;

  /// No description provided for @guideDeliverProductsBody.
  ///
  /// In es, this message translates to:
  /// **'Pon cuántas unidades de cada producto dejas y ajusta el precio si hace falta.'**
  String get guideDeliverProductsBody;

  /// No description provided for @guideDeliverConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'Confirmar entrega'**
  String get guideDeliverConfirmTitle;

  /// No description provided for @guideDeliverConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Registra lo que dejaste. Pasa a «En la calle» hasta que cuadres.'**
  String get guideDeliverConfirmBody;

  /// No description provided for @guideProductVersionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Versiones'**
  String get guideProductVersionsTitle;

  /// No description provided for @guideProductVersionsBody.
  ///
  /// In es, this message translates to:
  /// **'Cada receta puede tener varias versiones. Toca una para verla o compáralas entre sí.'**
  String get guideProductVersionsBody;

  /// No description provided for @guideProductBakeCtaTitle.
  ///
  /// In es, this message translates to:
  /// **'Hornear este producto'**
  String get guideProductBakeCtaTitle;

  /// No description provided for @guideProductBakeCtaBody.
  ///
  /// In es, this message translates to:
  /// **'Empieza una tanda con la mejor versión. Si no hay receta, aquí creas la primera.'**
  String get guideProductBakeCtaBody;

  /// No description provided for @guidePurchaseQtyTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuánto compraste'**
  String get guidePurchaseQtyTitle;

  /// No description provided for @guidePurchaseQtyBody.
  ///
  /// In es, this message translates to:
  /// **'Usa más o menos, o toca el número para escribir la cantidad.'**
  String get guidePurchaseQtyBody;

  /// No description provided for @guidePurchaseTotalTitle.
  ///
  /// In es, this message translates to:
  /// **'Total pagado'**
  String get guidePurchaseTotalTitle;

  /// No description provided for @guidePurchaseTotalBody.
  ///
  /// In es, this message translates to:
  /// **'Escribe cuánto pagaste en total. Con eso sacamos el precio por unidad.'**
  String get guidePurchaseTotalBody;

  /// No description provided for @guidePurchaseSaveTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar compra'**
  String get guidePurchaseSaveTitle;

  /// No description provided for @guidePurchaseSaveBody.
  ///
  /// In es, this message translates to:
  /// **'Suma el insumo al almacén y actualiza el costo de tus recetas.'**
  String get guidePurchaseSaveBody;

  /// No description provided for @guidePlaceDetailStockTitle.
  ///
  /// In es, this message translates to:
  /// **'Lo que hay ahora'**
  String get guidePlaceDetailStockTitle;

  /// No description provided for @guidePlaceDetailStockBody.
  ///
  /// In es, this message translates to:
  /// **'Unidades que tienes en este punto y qué tan frescas están.'**
  String get guidePlaceDetailStockBody;

  /// No description provided for @guidePlaceDetailActionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Acciones del lugar'**
  String get guidePlaceDetailActionsTitle;

  /// No description provided for @guidePlaceDetailActionsBody.
  ///
  /// In es, this message translates to:
  /// **'Cuadra los cobros, lleva más mercancía o trae de vuelta lo que no se vendió.'**
  String get guidePlaceDetailActionsBody;

  /// No description provided for @homeGreetingMorning.
  ///
  /// In es, this message translates to:
  /// **'Buen día'**
  String get homeGreetingMorning;

  /// No description provided for @homeGreetingAfternoon.
  ///
  /// In es, this message translates to:
  /// **'Buenas tardes'**
  String get homeGreetingAfternoon;

  /// No description provided for @homeGreetingEvening.
  ///
  /// In es, this message translates to:
  /// **'Buenas noches'**
  String get homeGreetingEvening;

  /// No description provided for @homeQuestionTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Gané plata?'**
  String get homeQuestionTitle;

  /// No description provided for @homeSampleBanner.
  ///
  /// In es, this message translates to:
  /// **'Viendo datos de ejemplo'**
  String get homeSampleBanner;

  /// No description provided for @homeClearSample.
  ///
  /// In es, this message translates to:
  /// **'Borrar ejemplo'**
  String get homeClearSample;

  /// No description provided for @homeClearSampleConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar los datos de ejemplo?'**
  String get homeClearSampleConfirmTitle;

  /// No description provided for @homeClearSampleConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se limpiarán las recetas, tandas, ventas y compras de prueba para empezar con tus propios datos.'**
  String get homeClearSampleConfirmBody;

  /// No description provided for @homeSampleCleared.
  ///
  /// In es, this message translates to:
  /// **'Datos de ejemplo borrados'**
  String get homeSampleCleared;

  /// No description provided for @homeOnStreetLabel.
  ///
  /// In es, this message translates to:
  /// **'En la calle'**
  String get homeOnStreetLabel;

  /// No description provided for @homeToCollectLabel.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get homeToCollectLabel;

  /// No description provided for @homeOvenStagePrefix.
  ///
  /// In es, this message translates to:
  /// **'En el horno · {stage}'**
  String homeOvenStagePrefix(String stage);

  /// No description provided for @homeHeroSummary.
  ///
  /// In es, this message translates to:
  /// **'{usd} · {batches, plural, =1{1 tanda} other{{batches} tandas}}, {sold} vendidas'**
  String homeHeroSummary(String usd, int batches, int sold);

  /// No description provided for @homePocketNoteStock.
  ///
  /// In es, this message translates to:
  /// **'Compraste insumos para próximas tandas. No es pérdida.'**
  String get homePocketNoteStock;

  /// No description provided for @homePocketNoteLoss.
  ///
  /// In es, this message translates to:
  /// **'Esta semana vendiste por debajo de lo que costaron algunas tandas.'**
  String get homePocketNoteLoss;

  /// No description provided for @homePocketNoteHealthy.
  ///
  /// In es, this message translates to:
  /// **'Después de pagar las compras del período, te quedó esto.'**
  String get homePocketNoteHealthy;

  /// No description provided for @homePocketExplainTitle.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real vs. Bolsillo'**
  String get homePocketExplainTitle;

  /// No description provided for @homePocketExplainBody.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real resta solo lo que costaron las unidades que vendiste o perdiste.\n\nBolsillo resta toda la plata que gastaste comprando insumos en el período. Puede ser negativo si compraste harina para varias tandas futuras.'**
  String get homePocketExplainBody;

  /// No description provided for @homeBeforeBakeTitle.
  ///
  /// In es, this message translates to:
  /// **'Antes de hornear'**
  String get homeBeforeBakeTitle;

  /// No description provided for @homeSetupSuppliesTitle.
  ///
  /// In es, this message translates to:
  /// **'Anotar tus insumos y compras'**
  String get homeSetupSuppliesTitle;

  /// No description provided for @homeSetupSuppliesSub.
  ///
  /// In es, this message translates to:
  /// **'Harina, manteca, azúcar y huevos con su precio'**
  String get homeSetupSuppliesSub;

  /// No description provided for @homeSetupRecipesTitle.
  ///
  /// In es, this message translates to:
  /// **'Cargar tus recetas'**
  String get homeSetupRecipesTitle;

  /// No description provided for @homeSetupRecipesSub.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes y cuántas unidades rinde cada tanda'**
  String get homeSetupRecipesSub;

  /// No description provided for @homeComingSoon.
  ///
  /// In es, this message translates to:
  /// **'Disponible en la próxima fase (Ventas y Compras)'**
  String get homeComingSoon;

  /// No description provided for @batchesFilterAll.
  ///
  /// In es, this message translates to:
  /// **'Todas'**
  String get batchesFilterAll;

  /// No description provided for @batchesSectionOven.
  ///
  /// In es, this message translates to:
  /// **'En el horno'**
  String get batchesSectionOven;

  /// No description provided for @batchesSectionReview.
  ///
  /// In es, this message translates to:
  /// **'Falta revisar'**
  String get batchesSectionReview;

  /// No description provided for @batchesSectionDone.
  ///
  /// In es, this message translates to:
  /// **'Terminadas'**
  String get batchesSectionDone;

  /// No description provided for @batchesFinishedAgo.
  ///
  /// In es, this message translates to:
  /// **'Salió hace {minutes} min · esperabas {expected}'**
  String batchesFinishedAgo(int minutes, int expected);

  /// No description provided for @batchesRowSummary.
  ///
  /// In es, this message translates to:
  /// **'{good} buenas · {unitCost} CUP c/u'**
  String batchesRowSummary(int good, String unitCost);

  /// No description provided for @batchesStatusSoldOut.
  ///
  /// In es, this message translates to:
  /// **'Vendida'**
  String get batchesStatusSoldOut;

  /// No description provided for @batchesStatusAtHome.
  ///
  /// In es, this message translates to:
  /// **'{count} en casa'**
  String batchesStatusAtHome(int count);

  /// No description provided for @batchesNoFilterMatches.
  ///
  /// In es, this message translates to:
  /// **'No hay tandas de este producto todavía.'**
  String get batchesNoFilterMatches;

  /// No description provided for @bakeStepIndicator.
  ///
  /// In es, this message translates to:
  /// **'Hornear · paso {step} de {total}'**
  String bakeStepIndicator(int step, int total);

  /// No description provided for @bakeSelectTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué vas a hornear?'**
  String get bakeSelectTitle;

  /// No description provided for @bakeSelectVersionsTitle.
  ///
  /// In es, this message translates to:
  /// **'Versiones de {product}'**
  String bakeSelectVersionsTitle(String product);

  /// No description provided for @bakeSelectEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todavía no tienes recetas'**
  String get bakeSelectEmptyTitle;

  /// No description provided for @bakeSelectEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu primer producto con ingredientes y rendimiento para poder hornear.'**
  String get bakeSelectEmptyBody;

  /// No description provided for @bakeVersionBestBadge.
  ///
  /// In es, this message translates to:
  /// **'Mejor'**
  String get bakeVersionBestBadge;

  /// No description provided for @bakeVersionBatchCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin tandas} =1{1 tanda} other{{count} tandas}}'**
  String bakeVersionBatchCount(int count);

  /// No description provided for @bakeVersionLastMissed.
  ///
  /// In es, this message translates to:
  /// **'La última vez faltó: {note}'**
  String bakeVersionLastMissed(String note);

  /// No description provided for @bakeContinueWithVersion.
  ///
  /// In es, this message translates to:
  /// **'Seguir con {version}'**
  String bakeContinueWithVersion(String version);

  /// No description provided for @bakeIngredientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get bakeIngredientsTitle;

  /// No description provided for @bakeBatchSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{product} · {version} · Tanda {number}'**
  String bakeBatchSubtitle(String product, String version, int number);

  /// No description provided for @bakeMultiplierHalf.
  ///
  /// In es, this message translates to:
  /// **'×½'**
  String get bakeMultiplierHalf;

  /// No description provided for @bakeMultiplierOne.
  ///
  /// In es, this message translates to:
  /// **'×1'**
  String get bakeMultiplierOne;

  /// No description provided for @bakeMultiplierOneHalf.
  ///
  /// In es, this message translates to:
  /// **'×1½'**
  String get bakeMultiplierOneHalf;

  /// No description provided for @bakeMultiplierDouble.
  ///
  /// In es, this message translates to:
  /// **'×2'**
  String get bakeMultiplierDouble;

  /// No description provided for @bakePricesHint.
  ///
  /// In es, this message translates to:
  /// **'Precios de tu última compra. Toca uno si cambió.'**
  String get bakePricesHint;

  /// No description provided for @bakeAddExtraIngredient.
  ///
  /// In es, this message translates to:
  /// **'Agregar ingrediente solo esta vez'**
  String get bakeAddExtraIngredient;

  /// No description provided for @bakeExtraIngredientName.
  ///
  /// In es, this message translates to:
  /// **'Nombre del ingrediente'**
  String get bakeExtraIngredientName;

  /// No description provided for @bakeExtraIngredientHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Ralladura de limón'**
  String get bakeExtraIngredientHint;

  /// No description provided for @bakeExtraIngredientCostTitle.
  ///
  /// In es, this message translates to:
  /// **'Costo para esta tanda'**
  String get bakeExtraIngredientCostTitle;

  /// No description provided for @bakeIngredientsCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo de ingredientes'**
  String get bakeIngredientsCostLabel;

  /// No description provided for @bakeApproxUnitCost.
  ///
  /// In es, this message translates to:
  /// **'≈ {unitCost} CUP c/u'**
  String bakeApproxUnitCost(String unitCost);

  /// No description provided for @bakePriceModalTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio de {supply}'**
  String bakePriceModalTitle(String supply);

  /// No description provided for @bakePriceModalSuffix.
  ///
  /// In es, this message translates to:
  /// **'CUP por {unit}'**
  String bakePriceModalSuffix(String unit);

  /// No description provided for @bakePriceSame.
  ///
  /// In es, this message translates to:
  /// **'Igual que antes ({price} CUP)'**
  String bakePriceSame(String price);

  /// No description provided for @bakePriceUp.
  ///
  /// In es, this message translates to:
  /// **'Subió {pct}% (antes {price} CUP)'**
  String bakePriceUp(int pct, String price);

  /// No description provided for @bakePriceDown.
  ///
  /// In es, this message translates to:
  /// **'Bajó {pct}% (antes {price} CUP)'**
  String bakePriceDown(int pct, String price);

  /// No description provided for @bakeOvenTitle.
  ///
  /// In es, this message translates to:
  /// **'Horneado y gastos'**
  String get bakeOvenTitle;

  /// No description provided for @bakeExpectedUnitsLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántas van a salir?'**
  String get bakeExpectedUnitsLabel;

  /// No description provided for @bakeExpectedUnitsHint.
  ///
  /// In es, this message translates to:
  /// **'La receta rinde {count}'**
  String bakeExpectedUnitsHint(int count);

  /// No description provided for @bakeOvenSectionTitle.
  ///
  /// In es, this message translates to:
  /// **'Horno'**
  String get bakeOvenSectionTitle;

  /// No description provided for @bakeOvenSameAsBatch.
  ///
  /// In es, this message translates to:
  /// **'Igual que la tanda {number}'**
  String bakeOvenSameAsBatch(int number);

  /// No description provided for @bakeMinutesShort.
  ///
  /// In es, this message translates to:
  /// **'min'**
  String get bakeMinutesShort;

  /// No description provided for @bakeExtrasTitle.
  ///
  /// In es, this message translates to:
  /// **'Otros gastos'**
  String get bakeExtrasTitle;

  /// No description provided for @bakeExtraGas.
  ///
  /// In es, this message translates to:
  /// **'Gas'**
  String get bakeExtraGas;

  /// No description provided for @bakeExtraPower.
  ///
  /// In es, this message translates to:
  /// **'Luz'**
  String get bakeExtraPower;

  /// No description provided for @bakeExtraBags.
  ///
  /// In es, this message translates to:
  /// **'Bolsas'**
  String get bakeExtraBags;

  /// No description provided for @bakeExtraTransport.
  ///
  /// In es, this message translates to:
  /// **'Transporte'**
  String get bakeExtraTransport;

  /// No description provided for @bakeExtraOther.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get bakeExtraOther;

  /// No description provided for @bakeExtraOtherTitle.
  ///
  /// In es, this message translates to:
  /// **'Otro gasto'**
  String get bakeExtraOtherTitle;

  /// No description provided for @bakeExtraOtherHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Bandejas'**
  String get bakeExtraOtherHint;

  /// No description provided for @bakeSummaryIngredients.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get bakeSummaryIngredients;

  /// No description provided for @bakeSummaryExtras.
  ///
  /// In es, this message translates to:
  /// **'Otros gastos'**
  String get bakeSummaryExtras;

  /// No description provided for @bakeSummaryTotal.
  ///
  /// In es, this message translates to:
  /// **'Costo de la tanda'**
  String get bakeSummaryTotal;

  /// No description provided for @bakeSummaryPerUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Por unidad, si salen {count}'**
  String bakeSummaryPerUnitLabel(int count);

  /// No description provided for @bakeStartOvenCta.
  ///
  /// In es, this message translates to:
  /// **'Meter al horno · {minutes} min'**
  String bakeStartOvenCta(int minutes);

  /// No description provided for @bakeAlarmNote.
  ///
  /// In es, this message translates to:
  /// **'Suena aunque cierres la app'**
  String get bakeAlarmNote;

  /// No description provided for @timerStagePill.
  ///
  /// In es, this message translates to:
  /// **'Etapa {current} de {total} · {name}'**
  String timerStagePill(int current, int total, String name);

  /// No description provided for @timerNextStagePrefix.
  ///
  /// In es, this message translates to:
  /// **'Luego: {name} ({minutes} min)'**
  String timerNextStagePrefix(String name, int minutes);

  /// No description provided for @timerLastStageHint.
  ///
  /// In es, this message translates to:
  /// **'Última etapa del horneado'**
  String get timerLastStageHint;

  /// No description provided for @timerAddedMinutes.
  ///
  /// In es, this message translates to:
  /// **'+{minutes} min'**
  String timerAddedMinutes(int minutes);

  /// No description provided for @timerBackgroundNotice.
  ///
  /// In es, this message translates to:
  /// **'Puedes salir: te avisamos al terminar'**
  String get timerBackgroundNotice;

  /// No description provided for @timerCancelCta.
  ///
  /// In es, this message translates to:
  /// **'Cancelar tanda'**
  String get timerCancelCta;

  /// No description provided for @timerCancelConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cancelar esta tanda?'**
  String get timerCancelConfirmTitle;

  /// No description provided for @timerCancelConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se borra la tanda {batch} y los insumos vuelven al almacén porque no se usaron.'**
  String timerCancelConfirmBody(String batch);

  /// No description provided for @timerCancelConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, cancelar'**
  String get timerCancelConfirm;

  /// No description provided for @timerCancelKeep.
  ///
  /// In es, this message translates to:
  /// **'Seguir horneando'**
  String get timerCancelKeep;

  /// No description provided for @timerCancelledSnack.
  ///
  /// In es, this message translates to:
  /// **'Tanda cancelada. Los insumos volvieron al almacén.'**
  String get timerCancelledSnack;

  /// No description provided for @timerPausedNotice.
  ///
  /// In es, this message translates to:
  /// **'En pausa: no te avisamos hasta que sigas'**
  String get timerPausedNotice;

  /// No description provided for @timerPausedLabel.
  ///
  /// In es, this message translates to:
  /// **'En pausa'**
  String get timerPausedLabel;

  /// No description provided for @actionPauseTimer.
  ///
  /// In es, this message translates to:
  /// **'Pausar'**
  String get actionPauseTimer;

  /// No description provided for @actionResumeTimer.
  ///
  /// In es, this message translates to:
  /// **'Seguir'**
  String get actionResumeTimer;

  /// No description provided for @timerFinishedHeadline.
  ///
  /// In es, this message translates to:
  /// **'¡Listo!'**
  String get timerFinishedHeadline;

  /// No description provided for @timerFinishedBody.
  ///
  /// In es, this message translates to:
  /// **'Sácalos del horno y revisa cómo salió la tanda {number}'**
  String timerFinishedBody(int number);

  /// No description provided for @qcTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo salió?'**
  String get qcTitle;

  /// No description provided for @qcGoodLabel.
  ///
  /// In es, this message translates to:
  /// **'Buenas'**
  String get qcGoodLabel;

  /// No description provided for @qcGoodHint.
  ///
  /// In es, this message translates to:
  /// **'Salieron bien'**
  String get qcGoodHint;

  /// No description provided for @qcDefectiveLabel.
  ///
  /// In es, this message translates to:
  /// **'Defectuosas'**
  String get qcDefectiveLabel;

  /// No description provided for @qcDefectiveHint.
  ///
  /// In es, this message translates to:
  /// **'Rotas o feas'**
  String get qcDefectiveHint;

  /// No description provided for @qcUnitCostSummary.
  ///
  /// In es, this message translates to:
  /// **'Hechas {made} · costo real: {unitCost} CUP c/u'**
  String qcUnitCostSummary(int made, String unitCost);

  /// No description provided for @qcRatingTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Qué tal quedaron?'**
  String get qcRatingTitle;

  /// No description provided for @qcLikedTitle.
  ///
  /// In es, this message translates to:
  /// **'Gustó'**
  String get qcLikedTitle;

  /// No description provided for @qcMissedTitle.
  ///
  /// In es, this message translates to:
  /// **'Faltó'**
  String get qcMissedTitle;

  /// No description provided for @qcChipTexture.
  ///
  /// In es, this message translates to:
  /// **'Textura'**
  String get qcChipTexture;

  /// No description provided for @qcChipFlavor.
  ///
  /// In es, this message translates to:
  /// **'Sabor'**
  String get qcChipFlavor;

  /// No description provided for @qcChipGolden.
  ///
  /// In es, this message translates to:
  /// **'Dorado'**
  String get qcChipGolden;

  /// No description provided for @qcChipSize.
  ///
  /// In es, this message translates to:
  /// **'Tamaño'**
  String get qcChipSize;

  /// No description provided for @qcChipSugar.
  ///
  /// In es, this message translates to:
  /// **'Azúcar'**
  String get qcChipSugar;

  /// No description provided for @qcChipOven.
  ///
  /// In es, this message translates to:
  /// **'Horno'**
  String get qcChipOven;

  /// No description provided for @qcChipTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get qcChipTime;

  /// No description provided for @qcChipSalt.
  ///
  /// In es, this message translates to:
  /// **'Sal'**
  String get qcChipSalt;

  /// No description provided for @qcNextTryTitle.
  ///
  /// In es, this message translates to:
  /// **'La próxima vez probar…'**
  String get qcNextTryTitle;

  /// No description provided for @qcNextTryHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: 20 g más de azúcar'**
  String get qcNextTryHint;

  /// No description provided for @qcSugSugar.
  ///
  /// In es, this message translates to:
  /// **'más azúcar'**
  String get qcSugSugar;

  /// No description provided for @qcSugOven.
  ///
  /// In es, this message translates to:
  /// **'horno más fuerte'**
  String get qcSugOven;

  /// No description provided for @qcSugTime.
  ///
  /// In es, this message translates to:
  /// **'más tiempo'**
  String get qcSugTime;

  /// No description provided for @qcSugSalt.
  ///
  /// In es, this message translates to:
  /// **'una pizca de sal'**
  String get qcSugSalt;

  /// No description provided for @qcVoiceTitle.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz'**
  String get qcVoiceTitle;

  /// No description provided for @qcVoiceIdle.
  ///
  /// In es, this message translates to:
  /// **'Cuéntalo con tu voz'**
  String get qcVoiceIdle;

  /// No description provided for @qcVoiceStop.
  ///
  /// In es, this message translates to:
  /// **'Parar grabación'**
  String get qcVoiceStop;

  /// No description provided for @qcVoicePlay.
  ///
  /// In es, this message translates to:
  /// **'Escuchar nota'**
  String get qcVoicePlay;

  /// No description provided for @qcPhotoTitle.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get qcPhotoTitle;

  /// No description provided for @qcPhotoTake.
  ///
  /// In es, this message translates to:
  /// **'Sacar foto'**
  String get qcPhotoTake;

  /// No description provided for @qcPhotoCaption.
  ///
  /// In es, this message translates to:
  /// **'Foto de la tanda {number}'**
  String qcPhotoCaption(int number);

  /// No description provided for @qcPhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get qcPhotoRemove;

  /// No description provided for @qcSaveAndClone.
  ///
  /// In es, this message translates to:
  /// **'Guardar y crear {nextCode} · {note}'**
  String qcSaveAndClone(String nextCode, String note);

  /// No description provided for @qcClonedSnack.
  ///
  /// In es, this message translates to:
  /// **'Guardado y creada versión {code}'**
  String qcClonedSnack(String code);

  /// No description provided for @saleTitle.
  ///
  /// In es, this message translates to:
  /// **'Vender'**
  String get saleTitle;

  /// No description provided for @saleSubtitleHome.
  ///
  /// In es, this message translates to:
  /// **'En casa · hoy {time}'**
  String saleSubtitleHome(String time);

  /// No description provided for @saleAtHomeChip.
  ///
  /// In es, this message translates to:
  /// **'{count} en casa'**
  String saleAtHomeChip(int count);

  /// No description provided for @saleHowMany.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos?'**
  String get saleHowMany;

  /// No description provided for @saleOversellWarningTitle.
  ///
  /// In es, this message translates to:
  /// **'Solo tienes {count} en casa.'**
  String saleOversellWarningTitle(int count);

  /// No description provided for @saleOversellWarningBody.
  ///
  /// In es, this message translates to:
  /// **'¿Hiciste una tanda sin anotar o vendiste de un lugar?'**
  String get saleOversellWarningBody;

  /// No description provided for @saleOversellLower.
  ///
  /// In es, this message translates to:
  /// **'Bajar a {count}'**
  String saleOversellLower(int count);

  /// No description provided for @saleOversellForce.
  ///
  /// In es, this message translates to:
  /// **'Vender igual'**
  String get saleOversellForce;

  /// No description provided for @saleFromBatchesPrefix.
  ///
  /// In es, this message translates to:
  /// **'Sale de '**
  String get saleFromBatchesPrefix;

  /// No description provided for @saleNoBatchSelected.
  ///
  /// In es, this message translates to:
  /// **'Sin tanda terminada'**
  String get saleNoBatchSelected;

  /// No description provided for @saleUnbackedUnits.
  ///
  /// In es, this message translates to:
  /// **'{count} sin tanda'**
  String saleUnbackedUnits(int count);

  /// No description provided for @saleChangeBatchTitle.
  ///
  /// In es, this message translates to:
  /// **'¿De qué tanda sale primero?'**
  String get saleChangeBatchTitle;

  /// No description provided for @saleChangeBatchAuto.
  ///
  /// In es, this message translates to:
  /// **'Automático (la más vieja)'**
  String get saleChangeBatchAuto;

  /// No description provided for @salePriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get salePriceLabel;

  /// No description provided for @saleModePerUnit.
  ///
  /// In es, this message translates to:
  /// **'Por unidad'**
  String get saleModePerUnit;

  /// No description provided for @saleModeTotal.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get saleModeTotal;

  /// No description provided for @salePerUnitInputSuffix.
  ///
  /// In es, this message translates to:
  /// **'CUP c/u'**
  String get salePerUnitInputSuffix;

  /// No description provided for @saleTotalInputSuffix.
  ///
  /// In es, this message translates to:
  /// **'CUP en total'**
  String get saleTotalInputSuffix;

  /// No description provided for @saleKeypadPerUnitTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A cuánto cada uno?'**
  String get saleKeypadPerUnitTitle;

  /// No description provided for @saleKeypadTotalTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto te dieron en total?'**
  String get saleKeypadTotalTitle;

  /// No description provided for @saleMathPerUnit.
  ///
  /// In es, this message translates to:
  /// **'{units} × {unitPrice} = {total} CUP'**
  String saleMathPerUnit(int units, String unitPrice, String total);

  /// No description provided for @saleMathTotal.
  ///
  /// In es, this message translates to:
  /// **'{total} ÷ {units} = {unitPrice} CUP c/u'**
  String saleMathTotal(String total, int units, String unitPrice);

  /// No description provided for @saleHowPaid.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo te pagó?'**
  String get saleHowPaid;

  /// No description provided for @salePayCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get salePayCash;

  /// No description provided for @salePayTransfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get salePayTransfer;

  /// No description provided for @saleMoneyIn.
  ///
  /// In es, this message translates to:
  /// **'Te entra'**
  String get saleMoneyIn;

  /// No description provided for @saleProfitGain.
  ///
  /// In es, this message translates to:
  /// **'ganas {amount}'**
  String saleProfitGain(String amount);

  /// No description provided for @saleProfitLoss.
  ///
  /// In es, this message translates to:
  /// **'pierdes {amount}'**
  String saleProfitLoss(String amount);

  /// No description provided for @saleSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar venta'**
  String get saleSaveCta;

  /// No description provided for @saleSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Venta guardada · {amount} CUP'**
  String saleSavedSnack(String amount);

  /// No description provided for @saleNoCompletedTitle.
  ///
  /// In es, this message translates to:
  /// **'Necesitas una tanda terminada'**
  String get saleNoCompletedTitle;

  /// No description provided for @saleNoCompletedBody.
  ///
  /// In es, this message translates to:
  /// **'Hornea y revisa al menos una tanda antes de anotar ventas.'**
  String get saleNoCompletedBody;

  /// No description provided for @deliverTitle.
  ///
  /// In es, this message translates to:
  /// **'Llevar a un lugar'**
  String get deliverTitle;

  /// No description provided for @deliverWhereLabel.
  ///
  /// In es, this message translates to:
  /// **'¿A dónde?'**
  String get deliverWhereLabel;

  /// No description provided for @deliverWhatLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Qué llevas?'**
  String get deliverWhatLabel;

  /// No description provided for @deliverNoStockTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay nada en casa para llevar'**
  String get deliverNoStockTitle;

  /// No description provided for @deliverNoStockBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando tengas unidades en casa, aquí eliges cuántas dejas en el lugar.'**
  String get deliverNoStockBody;

  /// No description provided for @deliverNoStockCta.
  ///
  /// In es, this message translates to:
  /// **'Hornear'**
  String get deliverNoStockCta;

  /// No description provided for @deliverRowSubtitle.
  ///
  /// In es, this message translates to:
  /// **'{home} en casa · {price} c/u allá'**
  String deliverRowSubtitle(int home, String price);

  /// No description provided for @deliverPriceEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio de {product} allá'**
  String deliverPriceEditTitle(String product);

  /// No description provided for @deliverPriceNote.
  ///
  /// In es, this message translates to:
  /// **'Precio de este lugar. Toca una fila si quieres cambiarlo para esta entrega.'**
  String get deliverPriceNote;

  /// No description provided for @deliverSuggestionAction.
  ///
  /// In es, this message translates to:
  /// **'Llevar {count} {product}'**
  String deliverSuggestionAction(int count, String product);

  /// No description provided for @deliverSuggestionCopy.
  ///
  /// In es, this message translates to:
  /// **'La última vez vendió {sold} de {delivered}. Sugerimos llevar {suggested}.'**
  String deliverSuggestionCopy(int sold, int delivered, int suggested);

  /// No description provided for @deliverIfAllSold.
  ///
  /// In es, this message translates to:
  /// **'Si vende todo'**
  String get deliverIfAllSold;

  /// No description provided for @deliverPayOnDelivery.
  ///
  /// In es, this message translates to:
  /// **'Te paga hoy al entregar'**
  String get deliverPayOnDelivery;

  /// No description provided for @deliverPayOnSettle.
  ///
  /// In es, this message translates to:
  /// **'Cobras al cuadrar'**
  String get deliverPayOnSettle;

  /// No description provided for @deliverConfirmCta.
  ///
  /// In es, this message translates to:
  /// **'Llevar {count} u'**
  String deliverConfirmCta(int count);

  /// No description provided for @deliverDoneHeadline.
  ///
  /// In es, this message translates to:
  /// **'Llevaste {count} u a {place}'**
  String deliverDoneHeadline(int count, String place);

  /// No description provided for @deliverReminderNote.
  ///
  /// In es, this message translates to:
  /// **'En 3 días te recordamos pasar a cuadrar'**
  String get deliverReminderNote;

  /// No description provided for @deliverPlaceSubEmpty.
  ///
  /// In es, this message translates to:
  /// **'{pay} · no tiene nada'**
  String deliverPlaceSubEmpty(String pay);

  /// No description provided for @deliverPlaceSubUnits.
  ///
  /// In es, this message translates to:
  /// **'{pay} · tiene {count} u'**
  String deliverPlaceSubUnits(String pay, int count);

  /// No description provided for @settleTitle.
  ///
  /// In es, this message translates to:
  /// **'Cuadre'**
  String get settleTitle;

  /// No description provided for @settleSubtitleDays.
  ///
  /// In es, this message translates to:
  /// **'{place} · llevaste hace {days} días'**
  String settleSubtitleDays(String place, int days);

  /// No description provided for @settleSubtitleNew.
  ///
  /// In es, this message translates to:
  /// **'{place} · saldo pendiente'**
  String settleSubtitleNew(String place);

  /// No description provided for @settleRowMeta.
  ///
  /// In es, this message translates to:
  /// **'llevaste {count} · {price} c/u'**
  String settleRowMeta(int count, String price);

  /// No description provided for @settleSoldLabel.
  ///
  /// In es, this message translates to:
  /// **'Vendidas'**
  String get settleSoldLabel;

  /// No description provided for @settleLostLabel.
  ///
  /// In es, this message translates to:
  /// **'Se perdieron'**
  String get settleLostLabel;

  /// No description provided for @settleLeftLabel.
  ///
  /// In es, this message translates to:
  /// **'Quedan allá'**
  String get settleLeftLabel;

  /// No description provided for @settleExpectedLabel.
  ///
  /// In es, this message translates to:
  /// **'Te tienen que dar'**
  String get settleExpectedLabel;

  /// No description provided for @settleIncludesPriorOwed.
  ///
  /// In es, this message translates to:
  /// **'Incluye {amount} CUP pendientes de antes'**
  String settleIncludesPriorOwed(String amount);

  /// No description provided for @settleReceivedQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto te dieron?'**
  String get settleReceivedQuestion;

  /// No description provided for @settleDiffExact.
  ///
  /// In es, this message translates to:
  /// **'Justo, cuadra'**
  String get settleDiffExact;

  /// No description provided for @settleDiffLess.
  ///
  /// In es, this message translates to:
  /// **'Te dieron {amount} menos'**
  String settleDiffLess(String amount);

  /// No description provided for @settleDiffMore.
  ///
  /// In es, this message translates to:
  /// **'Te dieron {amount} de más'**
  String settleDiffMore(String amount);

  /// No description provided for @settleSuggestionText.
  ///
  /// In es, this message translates to:
  /// **'Vendió {sold} de {delivered} {product}. La próxima lleva {suggested}.'**
  String settleSuggestionText(
    int sold,
    int delivered,
    String product,
    int suggested,
  );

  /// No description provided for @settleRestockCta.
  ///
  /// In es, this message translates to:
  /// **'Volver a llevar {count}'**
  String settleRestockCta(int count);

  /// No description provided for @settleCloseCta.
  ///
  /// In es, this message translates to:
  /// **'Cerrar cuadre · {count} quedan allá'**
  String settleCloseCta(int count);

  /// No description provided for @settleSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Cuadre guardado · {place}'**
  String settleSavedSnack(String place);

  /// No description provided for @settleNothingOpenTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo está cuadrado'**
  String get settleNothingOpenTitle;

  /// No description provided for @settleNothingOpenBody.
  ///
  /// In es, this message translates to:
  /// **'Este lugar no tiene unidades ni cobros pendientes por ahora.'**
  String get settleNothingOpenBody;

  /// No description provided for @purchaseTitle.
  ///
  /// In es, this message translates to:
  /// **'Compré'**
  String get purchaseTitle;

  /// No description provided for @purchaseWhatLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Qué compraste?'**
  String get purchaseWhatLabel;

  /// No description provided for @purchaseOtherButton.
  ///
  /// In es, this message translates to:
  /// **'Otro'**
  String get purchaseOtherButton;

  /// No description provided for @purchaseHowMuchLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto?'**
  String get purchaseHowMuchLabel;

  /// No description provided for @purchaseTotalPaidLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto pagaste en total?'**
  String get purchaseTotalPaidLabel;

  /// No description provided for @purchaseUsdPocketNote.
  ///
  /// In es, this message translates to:
  /// **'{usd} · sale del bolsillo'**
  String purchaseUsdPocketNote(String usd);

  /// No description provided for @purchaseUnitResultTitle.
  ///
  /// In es, this message translates to:
  /// **'Te salió a'**
  String get purchaseUnitResultTitle;

  /// No description provided for @purchaseCupPerUnit.
  ///
  /// In es, this message translates to:
  /// **'CUP por {unit}'**
  String purchaseCupPerUnit(String unit);

  /// No description provided for @purchasePreviousRate.
  ///
  /// In es, this message translates to:
  /// **'antes {price}'**
  String purchasePreviousRate(String price);

  /// No description provided for @purchaseDeltaUp.
  ///
  /// In es, this message translates to:
  /// **'Subió {pct}%'**
  String purchaseDeltaUp(int pct);

  /// No description provided for @purchaseDeltaDown.
  ///
  /// In es, this message translates to:
  /// **'Bajó {pct}%'**
  String purchaseDeltaDown(int pct);

  /// No description provided for @purchaseDeltaSame.
  ///
  /// In es, this message translates to:
  /// **'Igual'**
  String get purchaseDeltaSame;

  /// No description provided for @purchaseImpactLine.
  ///
  /// In es, this message translates to:
  /// **'{product} {version} pasan a {cost} CUP c/u'**
  String purchaseImpactLine(String product, String version, String cost);

  /// No description provided for @purchaseStampSaved.
  ///
  /// In es, this message translates to:
  /// **'Guardado'**
  String get purchaseStampSaved;

  /// No description provided for @purchaseSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar compra'**
  String get purchaseSaveCta;

  /// No description provided for @purchaseSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'{supply} a {price} por {unit}'**
  String purchaseSavedSnack(String supply, String price, String unit);

  /// No description provided for @purchaseKeypadTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto pagaste por {qty} {unit} de {supply}?'**
  String purchaseKeypadTitle(String qty, String unit, String supply);

  /// No description provided for @purchaseEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Agrega tu primer insumo'**
  String get purchaseEmptyTitle;

  /// No description provided for @purchaseEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Anota harina, aceite o azúcar para registrar lo que gastaste y seguir su precio.'**
  String get purchaseEmptyBody;

  /// No description provided for @supplyNewTitle.
  ///
  /// In es, this message translates to:
  /// **'Nuevo insumo'**
  String get supplyNewTitle;

  /// No description provided for @supplyNewNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get supplyNewNameLabel;

  /// No description provided for @supplyNewNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Harina de trigo'**
  String get supplyNewNameHint;

  /// No description provided for @supplyNewUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Se compra por'**
  String get supplyNewUnitLabel;

  /// No description provided for @supplyNewPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio por {unit}'**
  String supplyNewPriceLabel(String unit);

  /// No description provided for @salesPeriodToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get salesPeriodToday;

  /// No description provided for @salesPeriodWeek.
  ///
  /// In es, this message translates to:
  /// **'Semana'**
  String get salesPeriodWeek;

  /// No description provided for @salesReceivedToday.
  ///
  /// In es, this message translates to:
  /// **'Me entró hoy'**
  String get salesReceivedToday;

  /// No description provided for @salesReceivedWeek.
  ///
  /// In es, this message translates to:
  /// **'Me entró esta semana'**
  String get salesReceivedWeek;

  /// No description provided for @salesUnitsAndProfit.
  ///
  /// In es, this message translates to:
  /// **'{units} vendidas · ganas {profit}'**
  String salesUnitsAndProfit(int units, String profit);

  /// No description provided for @salesActionSettle.
  ///
  /// In es, this message translates to:
  /// **'Cuadrar'**
  String get salesActionSettle;

  /// No description provided for @salesPlacesHeader.
  ///
  /// In es, this message translates to:
  /// **'Lugares · {count}'**
  String salesPlacesHeader(int count);

  /// No description provided for @salesPlacesSummary.
  ///
  /// In es, this message translates to:
  /// **'{onStreet} u en la calle · {owed} por cobrar'**
  String salesPlacesSummary(int onStreet, String owed);

  /// No description provided for @salesDayToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get salesDayToday;

  /// No description provided for @salesDayYesterday.
  ///
  /// In es, this message translates to:
  /// **'Ayer'**
  String get salesDayYesterday;

  /// No description provided for @salesDayEarlier.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get salesDayEarlier;

  /// No description provided for @salesEmptyWithStock.
  ///
  /// In es, this message translates to:
  /// **'Tienes {count} {product} en casa. Anota cada venta y verás cuánto te entra y cuánto ganas.'**
  String salesEmptyWithStock(int count, String product);

  /// No description provided for @suppliesSortUp.
  ///
  /// In es, this message translates to:
  /// **'Subió'**
  String get suppliesSortUp;

  /// No description provided for @suppliesSortRecent.
  ///
  /// In es, this message translates to:
  /// **'Reciente'**
  String get suppliesSortRecent;

  /// No description provided for @suppliesSortAlpha.
  ///
  /// In es, this message translates to:
  /// **'A–Z'**
  String get suppliesSortAlpha;

  /// No description provided for @suppliesPriceAlertLead.
  ///
  /// In es, this message translates to:
  /// **'{supplies} subieron.'**
  String suppliesPriceAlertLead(String supplies);

  /// No description provided for @suppliesPriceAlertBody.
  ///
  /// In es, this message translates to:
  /// **' Toca Compré si cambió algún precio en el mercado.'**
  String get suppliesPriceAlertBody;

  /// No description provided for @suppliesAddNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo insumo'**
  String get suppliesAddNew;

  /// No description provided for @suppliesDeltaEqual.
  ///
  /// In es, this message translates to:
  /// **'igual'**
  String get suppliesDeltaEqual;

  /// No description provided for @suppliesDaysAgo.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Hoy} =1{Ayer} other{Hace {days} días}}'**
  String suppliesDaysAgo(int days);

  /// No description provided for @galleryTitle.
  ///
  /// In es, this message translates to:
  /// **'Componentes'**
  String get galleryTitle;

  /// No description provided for @gallerySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Catálogo interactivo de piezas y tema'**
  String get gallerySubtitle;

  /// No description provided for @gallerySectionAppearance.
  ///
  /// In es, this message translates to:
  /// **'Tema e idioma'**
  String get gallerySectionAppearance;

  /// No description provided for @gallerySectionButtons.
  ///
  /// In es, this message translates to:
  /// **'Botones y acciones'**
  String get gallerySectionButtons;

  /// No description provided for @gallerySectionCards.
  ///
  /// In es, this message translates to:
  /// **'Tarjetas y campos'**
  String get gallerySectionCards;

  /// No description provided for @gallerySectionStepper.
  ///
  /// In es, this message translates to:
  /// **'Stepper − / +'**
  String get gallerySectionStepper;

  /// No description provided for @gallerySectionChips.
  ///
  /// In es, this message translates to:
  /// **'Chips y selector'**
  String get gallerySectionChips;

  /// No description provided for @gallerySectionMoney.
  ///
  /// In es, this message translates to:
  /// **'Plata con signo'**
  String get gallerySectionMoney;

  /// No description provided for @gallerySectionProducts.
  ///
  /// In es, this message translates to:
  /// **'Foto de producto'**
  String get gallerySectionProducts;

  /// No description provided for @gallerySectionTimer.
  ///
  /// In es, this message translates to:
  /// **'Temporizador'**
  String get gallerySectionTimer;

  /// No description provided for @gallerySectionAlerts.
  ///
  /// In es, this message translates to:
  /// **'Avisos'**
  String get gallerySectionAlerts;

  /// No description provided for @gallerySectionSheets.
  ///
  /// In es, this message translates to:
  /// **'Confirmación, Deshacer y teclado'**
  String get gallerySectionSheets;

  /// No description provided for @gallerySectionFaces.
  ///
  /// In es, this message translates to:
  /// **'Calificación con caras'**
  String get gallerySectionFaces;

  /// No description provided for @gallerySectionEmpty.
  ///
  /// In es, this message translates to:
  /// **'Estado vacío'**
  String get gallerySectionEmpty;

  /// No description provided for @galleryToggleProfitLoss.
  ///
  /// In es, this message translates to:
  /// **'Probar pérdida / ganancia'**
  String get galleryToggleProfitLoss;

  /// No description provided for @galleryOpenConfirm.
  ///
  /// In es, this message translates to:
  /// **'Probar confirmación'**
  String get galleryOpenConfirm;

  /// No description provided for @galleryOpenKeypad.
  ///
  /// In es, this message translates to:
  /// **'Abrir teclado'**
  String get galleryOpenKeypad;

  /// No description provided for @galleryConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta venta?'**
  String get galleryConfirmTitle;

  /// No description provided for @galleryConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'25 polvorones por 2.500 CUP. Las unidades vuelven a la tanda.'**
  String get galleryConfirmBody;

  /// No description provided for @galleryDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Venta borrada'**
  String get galleryDeletedSnack;

  /// No description provided for @galleryDemoGood.
  ///
  /// In es, this message translates to:
  /// **'Buenas'**
  String get galleryDemoGood;

  /// No description provided for @galleryDemoGoodHint.
  ///
  /// In es, this message translates to:
  /// **'Salieron bien'**
  String get galleryDemoGoodHint;

  /// No description provided for @galleryDemoDefective.
  ///
  /// In es, this message translates to:
  /// **'Defectuosas'**
  String get galleryDemoDefective;

  /// No description provided for @galleryDemoDefectiveHint.
  ///
  /// In es, this message translates to:
  /// **'Rotas o feas'**
  String get galleryDemoDefectiveHint;

  /// No description provided for @galleryDemoPayCash.
  ///
  /// In es, this message translates to:
  /// **'Efectivo'**
  String get galleryDemoPayCash;

  /// No description provided for @galleryDemoPayTransfer.
  ///
  /// In es, this message translates to:
  /// **'Transferencia'**
  String get galleryDemoPayTransfer;

  /// No description provided for @galleryDemoLiked.
  ///
  /// In es, this message translates to:
  /// **'Qué gustó'**
  String get galleryDemoLiked;

  /// No description provided for @galleryDemoMissed.
  ///
  /// In es, this message translates to:
  /// **'Qué faltó'**
  String get galleryDemoMissed;

  /// No description provided for @galleryDemoChipTexture.
  ///
  /// In es, this message translates to:
  /// **'Textura'**
  String get galleryDemoChipTexture;

  /// No description provided for @galleryDemoChipFlavor.
  ///
  /// In es, this message translates to:
  /// **'Sabor'**
  String get galleryDemoChipFlavor;

  /// No description provided for @galleryDemoChipGolden.
  ///
  /// In es, this message translates to:
  /// **'Dorado'**
  String get galleryDemoChipGolden;

  /// No description provided for @galleryDemoChipSugar.
  ///
  /// In es, this message translates to:
  /// **'Azúcar'**
  String get galleryDemoChipSugar;

  /// No description provided for @galleryDemoChipOven.
  ///
  /// In es, this message translates to:
  /// **'Horno'**
  String get galleryDemoChipOven;

  /// No description provided for @galleryDemoChipTime.
  ///
  /// In es, this message translates to:
  /// **'Tiempo'**
  String get galleryDemoChipTime;

  /// No description provided for @galleryDemoProduct1.
  ///
  /// In es, this message translates to:
  /// **'Polvorones'**
  String get galleryDemoProduct1;

  /// No description provided for @galleryDemoProduct2.
  ///
  /// In es, this message translates to:
  /// **'Panqué'**
  String get galleryDemoProduct2;

  /// No description provided for @galleryDemoProduct3.
  ///
  /// In es, this message translates to:
  /// **'Pan'**
  String get galleryDemoProduct3;

  /// No description provided for @galleryDemoTimerStage.
  ///
  /// In es, this message translates to:
  /// **'Etapa 2 de 2 · Dorar'**
  String get galleryDemoTimerStage;

  /// No description provided for @galleryDemoTimerBatch.
  ///
  /// In es, this message translates to:
  /// **'Polvorones · v3 · Tanda 12'**
  String get galleryDemoTimerBatch;

  /// No description provided for @galleryDemoAlertFreshTitle.
  ///
  /// In es, this message translates to:
  /// **'8 panqués con 4 días'**
  String get galleryDemoAlertFreshTitle;

  /// No description provided for @galleryDemoAlertFreshBody.
  ///
  /// In es, this message translates to:
  /// **' en Bodega de Marta.'**
  String get galleryDemoAlertFreshBody;

  /// No description provided for @galleryDemoAlertCollectTitle.
  ///
  /// In es, this message translates to:
  /// **'Hace 3 días llevaste 20'**
  String get galleryDemoAlertCollectTitle;

  /// No description provided for @galleryDemoAlertCollectBody.
  ///
  /// In es, this message translates to:
  /// **' a Cafetería La Esquina.'**
  String get galleryDemoAlertCollectBody;

  /// No description provided for @galleryDemoTextFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del producto'**
  String get galleryDemoTextFieldLabel;

  /// No description provided for @galleryDemoTextFieldHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Polvorones de mantequilla'**
  String get galleryDemoTextFieldHint;

  /// No description provided for @galleryDemoAmountFieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio total'**
  String get galleryDemoAmountFieldLabel;

  /// No description provided for @galleryDemoKeypadTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto recibiste?'**
  String get galleryDemoKeypadTitle;

  /// No description provided for @gallerySectionLoading.
  ///
  /// In es, this message translates to:
  /// **'Cargas y espera (L1–L7)'**
  String get gallerySectionLoading;

  /// No description provided for @galleryDemoLoadingTitle.
  ///
  /// In es, this message translates to:
  /// **'Estados de espera reutilizables'**
  String get galleryDemoLoadingTitle;

  /// No description provided for @galleryDemoLoadingSkeleton.
  ///
  /// In es, this message translates to:
  /// **'Probar skeleton (L2)'**
  String get galleryDemoLoadingSkeleton;

  /// No description provided for @galleryDemoLoadingDots.
  ///
  /// In es, this message translates to:
  /// **'Simular guardado (L3)'**
  String get galleryDemoLoadingDots;

  /// No description provided for @galleryDemoLoadingStep.
  ///
  /// In es, this message translates to:
  /// **'Probar progreso por pasos (L6)'**
  String get galleryDemoLoadingStep;

  /// No description provided for @galleryDemoLoadingError.
  ///
  /// In es, this message translates to:
  /// **'Probar error y reintento (L7)'**
  String get galleryDemoLoadingError;

  /// No description provided for @galleryDemoLoadingReset.
  ///
  /// In es, this message translates to:
  /// **'Todo listo'**
  String get galleryDemoLoadingReset;

  /// No description provided for @loadingSaving.
  ///
  /// In es, this message translates to:
  /// **'Guardando'**
  String get loadingSaving;

  /// No description provided for @loadingSaved.
  ///
  /// In es, this message translates to:
  /// **'Listo'**
  String get loadingSaved;

  /// No description provided for @loadingRetry.
  ///
  /// In es, this message translates to:
  /// **'Reintentar'**
  String get loadingRetry;

  /// No description provided for @loadingLoadErrorTitle.
  ///
  /// In es, this message translates to:
  /// **'No pudimos cargar esto ahora'**
  String get loadingLoadErrorTitle;

  /// No description provided for @loadingLoadErrorBody.
  ///
  /// In es, this message translates to:
  /// **'Inténtalo de nuevo en un momento.'**
  String get loadingLoadErrorBody;

  /// No description provided for @loadingStepOf.
  ///
  /// In es, this message translates to:
  /// **'Paso {current} de {total}'**
  String loadingStepOf(int current, int total);

  /// No description provided for @loadingRecalculating.
  ///
  /// In es, this message translates to:
  /// **'Recalculando...'**
  String get loadingRecalculating;

  /// No description provided for @settingsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ajustes'**
  String get settingsTitle;

  /// No description provided for @settingsSectionMoney.
  ///
  /// In es, this message translates to:
  /// **'Plata y moneda'**
  String get settingsSectionMoney;

  /// No description provided for @settingsCurrencyTitle.
  ///
  /// In es, this message translates to:
  /// **'Moneda principal'**
  String get settingsCurrencyTitle;

  /// No description provided for @settingsCurrencySub.
  ///
  /// In es, this message translates to:
  /// **'Peso cubano (CUP)'**
  String get settingsCurrencySub;

  /// No description provided for @settingsUsdRateTitle.
  ///
  /// In es, this message translates to:
  /// **'Tasa del dólar'**
  String get settingsUsdRateTitle;

  /// No description provided for @settingsUsdUpdated.
  ///
  /// In es, this message translates to:
  /// **'1 USD = {rate} CUP · {dateLabel}'**
  String settingsUsdUpdated(String rate, String dateLabel);

  /// No description provided for @settingsSectionExtras.
  ///
  /// In es, this message translates to:
  /// **'Gastos fijos del horneado'**
  String get settingsSectionExtras;

  /// No description provided for @settingsExtrasHint.
  ///
  /// In es, this message translates to:
  /// **'Se marcan solos cada vez que metes una tanda al horno.'**
  String get settingsExtrasHint;

  /// No description provided for @settingsSectionAlerts.
  ///
  /// In es, this message translates to:
  /// **'Avisos y alarmas'**
  String get settingsSectionAlerts;

  /// No description provided for @settingsPermAlertsTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos en pantalla'**
  String get settingsPermAlertsTitle;

  /// No description provided for @settingsPermExactTitle.
  ///
  /// In es, this message translates to:
  /// **'Alarma de horno al segundo'**
  String get settingsPermExactTitle;

  /// No description provided for @settingsPermExactSub.
  ///
  /// In es, this message translates to:
  /// **'Necesario si tu teléfono ahorra batería'**
  String get settingsPermExactSub;

  /// No description provided for @settingsPermOn.
  ///
  /// In es, this message translates to:
  /// **'Activado'**
  String get settingsPermOn;

  /// No description provided for @settingsPermOff.
  ///
  /// In es, this message translates to:
  /// **'Desactivado'**
  String get settingsPermOff;

  /// No description provided for @settingsSectionScreen.
  ///
  /// In es, this message translates to:
  /// **'Pantalla e idioma'**
  String get settingsSectionScreen;

  /// No description provided for @settingsSectionData.
  ///
  /// In es, this message translates to:
  /// **'Copia y datos'**
  String get settingsSectionData;

  /// No description provided for @settingsBackupTitle.
  ///
  /// In es, this message translates to:
  /// **'Guardar copia en el teléfono'**
  String get settingsBackupTitle;

  /// No description provided for @settingsBackupSub.
  ///
  /// In es, this message translates to:
  /// **'Archivo ligero con tus recetas y cuentas'**
  String get settingsBackupSub;

  /// No description provided for @settingsBackupStep1.
  ///
  /// In es, this message translates to:
  /// **'Juntando tus recetas e insumos…'**
  String get settingsBackupStep1;

  /// No description provided for @settingsBackupStep2.
  ///
  /// In es, this message translates to:
  /// **'Armando copia de seguridad…'**
  String get settingsBackupStep2;

  /// No description provided for @settingsBackupDone.
  ///
  /// In es, this message translates to:
  /// **'Copia lista para compartir o guardar'**
  String get settingsBackupDone;

  /// No description provided for @settingsClearSampleTitle.
  ///
  /// In es, this message translates to:
  /// **'Empezar limpio (borrar ejemplos)'**
  String get settingsClearSampleTitle;

  /// No description provided for @settingsClearSampleSub.
  ///
  /// In es, this message translates to:
  /// **'Quita los datos de prueba'**
  String get settingsClearSampleSub;

  /// No description provided for @settingsClearSampleConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar los datos de ejemplo?'**
  String get settingsClearSampleConfirmTitle;

  /// No description provided for @settingsClearSampleConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se quita el ejemplo. Si tenías datos propios antes de cargarlo, se restauran automáticamente.'**
  String get settingsClearSampleConfirmBody;

  /// No description provided for @settingsClearSampleDone.
  ///
  /// In es, this message translates to:
  /// **'Ejemplo quitado; tus datos están de vuelta'**
  String get settingsClearSampleDone;

  /// No description provided for @rateSheetTitle.
  ///
  /// In es, this message translates to:
  /// **'Tasa del dólar de hoy'**
  String get rateSheetTitle;

  /// No description provided for @rateStepHint.
  ///
  /// In es, this message translates to:
  /// **'Ajusta con −10 / +10 o toca el número'**
  String get rateStepHint;

  /// No description provided for @ratePreviousTitle.
  ///
  /// In es, this message translates to:
  /// **'Últimas tasas guardadas'**
  String get ratePreviousTitle;

  /// No description provided for @rateSaveToday.
  ///
  /// In es, this message translates to:
  /// **'Guardar tasa de hoy'**
  String get rateSaveToday;

  /// No description provided for @rateSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Tasa actualizada a {rate} CUP'**
  String rateSavedSnack(String rate);

  /// No description provided for @rateInvalid.
  ///
  /// In es, this message translates to:
  /// **'Pon un número mayor a cero'**
  String get rateInvalid;

  /// No description provided for @rateHistoryToday.
  ///
  /// In es, this message translates to:
  /// **'Hoy'**
  String get rateHistoryToday;

  /// No description provided for @permTitle.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos cuando salga del horno'**
  String get permTitle;

  /// No description provided for @permBody.
  ///
  /// In es, this message translates to:
  /// **'Para que no se pase ni un minuto, necesitamos mostrarte la alarma incluso si cierras la app.'**
  String get permBody;

  /// No description provided for @permStep1Title.
  ///
  /// In es, this message translates to:
  /// **'Tocarás «Permitir» en tu teléfono'**
  String get permStep1Title;

  /// No description provided for @permStep1Body.
  ///
  /// In es, this message translates to:
  /// **'Así suena el aviso cuando termina una etapa del horneado.'**
  String get permStep1Body;

  /// No description provided for @permStep2Title.
  ///
  /// In es, this message translates to:
  /// **'Solo avisos que te sirven'**
  String get permStep2Title;

  /// No description provided for @permStep2Body.
  ///
  /// In es, this message translates to:
  /// **'Horno, cobros pendientes y días sin rotar pan. Nada de publicidad.'**
  String get permStep2Body;

  /// No description provided for @permGrantCta.
  ///
  /// In es, this message translates to:
  /// **'Activar avisos'**
  String get permGrantCta;

  /// No description provided for @permSkipCta.
  ///
  /// In es, this message translates to:
  /// **'Ahora no'**
  String get permSkipCta;

  /// No description provided for @permGrantedTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos activados'**
  String get permGrantedTitle;

  /// No description provided for @permGrantedBody.
  ///
  /// In es, this message translates to:
  /// **'Ya puedes escuchar el horno aunque bloquees el teléfono.'**
  String get permGrantedBody;

  /// No description provided for @permGrantedCta.
  ///
  /// In es, this message translates to:
  /// **'Seguir al horno'**
  String get permGrantedCta;

  /// No description provided for @permDeniedTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos apagados'**
  String get permDeniedTitle;

  /// No description provided for @permDeniedBody.
  ///
  /// In es, this message translates to:
  /// **'Mientras esté encendido dentro del temporizador lo verás en pantalla. Puedes activarlos luego en Ajustes.'**
  String get permDeniedBody;

  /// No description provided for @permDeniedEnable.
  ///
  /// In es, this message translates to:
  /// **'Activar ahora'**
  String get permDeniedEnable;

  /// No description provided for @permDeniedContinue.
  ///
  /// In es, this message translates to:
  /// **'Seguir sin avisos'**
  String get permDeniedContinue;

  /// No description provided for @alertsTitle.
  ///
  /// In es, this message translates to:
  /// **'Avisos y consejos'**
  String get alertsTitle;

  /// No description provided for @alertsPendingCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Todo al día} =1{1 cosa por mirar} other{{count} cosas por mirar}}'**
  String alertsPendingCount(int count);

  /// No description provided for @alertsGroupToday.
  ///
  /// In es, this message translates to:
  /// **'Para hacer hoy'**
  String get alertsGroupToday;

  /// No description provided for @alertsGroupTips.
  ///
  /// In es, this message translates to:
  /// **'Consejos'**
  String get alertsGroupTips;

  /// No description provided for @alertsGroupPrices.
  ///
  /// In es, this message translates to:
  /// **'Precios'**
  String get alertsGroupPrices;

  /// No description provided for @alertsEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Todo tranquilo por hoy'**
  String get alertsEmptyTitle;

  /// No description provided for @alertsEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'No hay tandas viejas, cobros pendientes ni subidas fuertes de insumos.'**
  String get alertsEmptyBody;

  /// No description provided for @alertsActionReview.
  ///
  /// In es, this message translates to:
  /// **'Revisar tanda'**
  String get alertsActionReview;

  /// No description provided for @alertsActionSettle.
  ///
  /// In es, this message translates to:
  /// **'Liquidar ahora'**
  String get alertsActionSettle;

  /// No description provided for @alertsActionCalculator.
  ///
  /// In es, this message translates to:
  /// **'Ver precio'**
  String get alertsActionCalculator;

  /// No description provided for @alertsActionDeliver.
  ///
  /// In es, this message translates to:
  /// **'Llevar pan'**
  String get alertsActionDeliver;

  /// No description provided for @alertsActionSupply.
  ///
  /// In es, this message translates to:
  /// **'Anotar compra'**
  String get alertsActionSupply;

  /// No description provided for @reportsTitle.
  ///
  /// In es, this message translates to:
  /// **'Reportes'**
  String get reportsTitle;

  /// No description provided for @reportsThisWeek.
  ///
  /// In es, this message translates to:
  /// **'Esta semana'**
  String get reportsThisWeek;

  /// No description provided for @reportsThisMonth.
  ///
  /// In es, this message translates to:
  /// **'Este mes'**
  String get reportsThisMonth;

  /// No description provided for @reportsLastMonth.
  ///
  /// In es, this message translates to:
  /// **'Mes pasado'**
  String get reportsLastMonth;

  /// No description provided for @reportsCompareExplainTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué no coinciden?'**
  String get reportsCompareExplainTitle;

  /// No description provided for @reportsRealExplain.
  ///
  /// In es, this message translates to:
  /// **'Ganancia real = lo que vendiste menos lo que costaron tus ingredientes, extras y mermas.'**
  String get reportsRealExplain;

  /// No description provided for @reportsPocketExplain.
  ///
  /// In es, this message translates to:
  /// **'Bolsillo = plata que cobraste menos lo que gastaste comprando insumos este período.'**
  String get reportsPocketExplain;

  /// No description provided for @reportsDiffHealthy.
  ///
  /// In es, this message translates to:
  /// **'La diferencia viene de compras para stock futuro o plata que todavía te deben en consigna.'**
  String get reportsDiffHealthy;

  /// No description provided for @reportsDiffLoss.
  ///
  /// In es, this message translates to:
  /// **'En este período costó más de lo que entró.'**
  String get reportsDiffLoss;

  /// No description provided for @reportsByProduct.
  ///
  /// In es, this message translates to:
  /// **'Por producto'**
  String get reportsByProduct;

  /// No description provided for @reportsByBatch.
  ///
  /// In es, this message translates to:
  /// **'Por tanda'**
  String get reportsByBatch;

  /// No description provided for @reportsByPlace.
  ///
  /// In es, this message translates to:
  /// **'Por lugar'**
  String get reportsByPlace;

  /// No description provided for @reportsBatchRowTitle.
  ///
  /// In es, this message translates to:
  /// **'{product} · {code}'**
  String reportsBatchRowTitle(String product, String code);

  /// No description provided for @reportsUnitsCount.
  ///
  /// In es, this message translates to:
  /// **'{count} u.'**
  String reportsUnitsCount(int count);

  /// No description provided for @reportsEmptySection.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay movimientos en este período.'**
  String get reportsEmptySection;

  /// No description provided for @calcTitle.
  ///
  /// In es, this message translates to:
  /// **'Calculadora de precio'**
  String get calcTitle;

  /// No description provided for @calcPickRecipe.
  ///
  /// In es, this message translates to:
  /// **'Receta'**
  String get calcPickRecipe;

  /// No description provided for @calcCostPerUnit.
  ///
  /// In es, this message translates to:
  /// **'Costo hoy por unidad'**
  String get calcCostPerUnit;

  /// No description provided for @calcYieldNote.
  ///
  /// In es, this message translates to:
  /// **'{version} · rinde {yieldCount} u.'**
  String calcYieldNote(String version, int yieldCount);

  /// No description provided for @calcModePct.
  ///
  /// In es, this message translates to:
  /// **'Por ganancia %'**
  String get calcModePct;

  /// No description provided for @calcModePrice.
  ///
  /// In es, this message translates to:
  /// **'Por precio final'**
  String get calcModePrice;

  /// No description provided for @calcGainLabel.
  ///
  /// In es, this message translates to:
  /// **'Ganancia que quieres (%)'**
  String get calcGainLabel;

  /// No description provided for @calcPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio por unidad (CUP)'**
  String get calcPriceLabel;

  /// No description provided for @calcSellAtLabel.
  ///
  /// In es, this message translates to:
  /// **'Vender a'**
  String get calcSellAtLabel;

  /// No description provided for @calcYouEarnLabel.
  ///
  /// In es, this message translates to:
  /// **'Ganas'**
  String get calcYouEarnLabel;

  /// No description provided for @calcPerUnit.
  ///
  /// In es, this message translates to:
  /// **'{amount} por unidad'**
  String calcPerUnit(String amount);

  /// No description provided for @calcPerBatch.
  ///
  /// In es, this message translates to:
  /// **'Por tanda ({yieldCount} u.): {amount}'**
  String calcPerBatch(int yieldCount, String amount);

  /// No description provided for @calcLossNote.
  ///
  /// In es, this message translates to:
  /// **'Con ese precio pierdes plata en cada unidad.'**
  String get calcLossNote;

  /// No description provided for @calcRoundNote.
  ///
  /// In es, this message translates to:
  /// **'Redondeado a múltiplos de 5 CUP para dar cambio fácil.'**
  String get calcRoundNote;

  /// No description provided for @calcUsePriceCta.
  ///
  /// In es, this message translates to:
  /// **'Usar {price} como precio de venta'**
  String calcUsePriceCta(String price);

  /// No description provided for @calcPriceUpdatedSnack.
  ///
  /// In es, this message translates to:
  /// **'Precio actualizado para {product}'**
  String calcPriceUpdatedSnack(String product);

  /// No description provided for @calcEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Sin recetas activas'**
  String get calcEmptyTitle;

  /// No description provided for @calcEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Crea una receta primero para calcular tu precio de venta.'**
  String get calcEmptyBody;

  /// No description provided for @recipesPriceButton.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get recipesPriceButton;

  /// No description provided for @recipesAddProductCta.
  ///
  /// In es, this message translates to:
  /// **'Producto'**
  String get recipesAddProductCta;

  /// No description provided for @recipesVersionsBatchesMeta.
  ///
  /// In es, this message translates to:
  /// **'{versions, plural, =0{Sin recetas aún} =1{1 versión} other{{versions} versiones}} · {batches, plural, =0{sin tandas} =1{1 tanda} other{{batches} tandas}}'**
  String recipesVersionsBatchesMeta(int versions, int batches);

  /// No description provided for @recipesCostSellSummary.
  ///
  /// In es, this message translates to:
  /// **'Cuesta {cost} · vendes a {price}'**
  String recipesCostSellSummary(String cost, String price);

  /// No description provided for @recipesMarginGainUnit.
  ///
  /// In es, this message translates to:
  /// **'ganas {amount} c/u'**
  String recipesMarginGainUnit(String amount);

  /// No description provided for @recipesMarginLowSuffix.
  ///
  /// In es, this message translates to:
  /// **' · poco'**
  String get recipesMarginLowSuffix;

  /// No description provided for @prodDetailEditLabel.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get prodDetailEditLabel;

  /// No description provided for @prodDetailMetaSummary.
  ///
  /// In es, this message translates to:
  /// **'Por {unit} · dura {days, plural, =1{1 día} other{{days} días}} · {batches, plural, =0{sin tandas} =1{1 tanda} other{{batches} tandas}}'**
  String prodDetailMetaSummary(String unit, int days, int batches);

  /// No description provided for @prodDetailSellAt.
  ///
  /// In es, this message translates to:
  /// **'Vendes a'**
  String get prodDetailSellAt;

  /// No description provided for @prodDetailCostVersion.
  ///
  /// In es, this message translates to:
  /// **'Cuesta ({code})'**
  String prodDetailCostVersion(String code);

  /// No description provided for @prodDetailEarnUnit.
  ///
  /// In es, this message translates to:
  /// **'Ganas c/u'**
  String get prodDetailEarnUnit;

  /// No description provided for @prodDetailVersionsHeading.
  ///
  /// In es, this message translates to:
  /// **'Versiones'**
  String get prodDetailVersionsHeading;

  /// No description provided for @prodDetailPickHeading.
  ///
  /// In es, this message translates to:
  /// **'Elige cuáles'**
  String get prodDetailPickHeading;

  /// No description provided for @prodDetailCompareAction.
  ///
  /// In es, this message translates to:
  /// **'Comparar'**
  String get prodDetailCompareAction;

  /// No description provided for @prodDetailNewVersionAction.
  ///
  /// In es, this message translates to:
  /// **'Nueva versión'**
  String get prodDetailNewVersionAction;

  /// No description provided for @prodDetailBestTag.
  ///
  /// In es, this message translates to:
  /// **'Mejor'**
  String get prodDetailBestTag;

  /// No description provided for @prodDetailCompareHint.
  ///
  /// In es, this message translates to:
  /// **'Elige 2 o 3 versiones para verlas lado a lado.'**
  String get prodDetailCompareHint;

  /// No description provided for @prodDetailBakeCta.
  ///
  /// In es, this message translates to:
  /// **'Hornear {code}'**
  String prodDetailBakeCta(String code);

  /// No description provided for @prodDetailCreateFirstRecipeCta.
  ///
  /// In es, this message translates to:
  /// **'Crear primera receta'**
  String get prodDetailCreateFirstRecipeCta;

  /// No description provided for @prodDetailCompareCta.
  ///
  /// In es, this message translates to:
  /// **'Comparar {count}'**
  String prodDetailCompareCta(int count);

  /// No description provided for @prodDetailCompareMinCta.
  ///
  /// In es, this message translates to:
  /// **'Elige al menos 2'**
  String get prodDetailCompareMinCta;

  /// No description provided for @prodDetailBatchesCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Sin tandas} =1{1 tanda} other{{count} tandas}}'**
  String prodDetailBatchesCount(int count);

  /// No description provided for @verDetailEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar versión'**
  String get verDetailEditTooltip;

  /// No description provided for @verDetailCreatedOn.
  ///
  /// In es, this message translates to:
  /// **'{title} · creada el {date}'**
  String verDetailCreatedOn(String title, String date);

  /// No description provided for @verDetailCostTodayLabel.
  ///
  /// In es, this message translates to:
  /// **'Cuesta hoy, por unidad'**
  String get verDetailCostTodayLabel;

  /// No description provided for @verDetailCostUpNote.
  ///
  /// In es, this message translates to:
  /// **'Subió por {supplies}. Vendiendo a {price} ganas {margin} c/u.'**
  String verDetailCostUpNote(String supplies, String price, String margin);

  /// No description provided for @verDetailCostSteadyNote.
  ///
  /// In es, this message translates to:
  /// **'Vendiendo a {price} ganas {margin} c/u.'**
  String verDetailCostSteadyNote(String price, String margin);

  /// No description provided for @verDetailDeltaSincePrev.
  ///
  /// In es, this message translates to:
  /// **'{delta} frente a compras previas'**
  String verDetailDeltaSincePrev(String delta);

  /// No description provided for @verDetailTabRecipe.
  ///
  /// In es, this message translates to:
  /// **'Receta'**
  String get verDetailTabRecipe;

  /// No description provided for @verDetailTabHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial'**
  String get verDetailTabHistory;

  /// No description provided for @verDetailIngredientsTitle.
  ///
  /// In es, this message translates to:
  /// **'Ingredientes'**
  String get verDetailIngredientsTitle;

  /// No description provided for @verDetailYieldLabel.
  ///
  /// In es, this message translates to:
  /// **'Rinde {count}'**
  String verDetailYieldLabel(int count);

  /// No description provided for @verDetailOvenTitle.
  ///
  /// In es, this message translates to:
  /// **'Horno'**
  String get verDetailOvenTitle;

  /// No description provided for @verDetailHistorySummary.
  ///
  /// In es, this message translates to:
  /// **'promedio {rating}/5 · {defPct}% rotas'**
  String verDetailHistorySummary(String rating, String defPct);

  /// No description provided for @verDetailHistoryEmpty.
  ///
  /// In es, this message translates to:
  /// **'Esta versión todavía no tiene tandas terminadas.'**
  String get verDetailHistoryEmpty;

  /// No description provided for @verDetailGoodUnits.
  ///
  /// In es, this message translates to:
  /// **'{count} buenas'**
  String verDetailGoodUnits(int count);

  /// No description provided for @verDetailBatchLabel.
  ///
  /// In es, this message translates to:
  /// **'Tanda {number}'**
  String verDetailBatchLabel(int number);

  /// No description provided for @verDetailVoiceLabel.
  ///
  /// In es, this message translates to:
  /// **'Nota de voz · {seconds}s'**
  String verDetailVoiceLabel(int seconds);

  /// No description provided for @verDetailBakeThisCta.
  ///
  /// In es, this message translates to:
  /// **'Hornear esta'**
  String get verDetailBakeThisCta;

  /// No description provided for @verDetailDeleteCta.
  ///
  /// In es, this message translates to:
  /// **'Borrar versión'**
  String get verDetailDeleteCta;

  /// No description provided for @verDetailDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta versión?'**
  String get verDetailDeleteConfirmTitle;

  /// No description provided for @verDetailDeleteConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se eliminan ingredientes y etapas. No se puede deshacer.'**
  String get verDetailDeleteConfirmBody;

  /// No description provided for @verDetailDeleteKeep.
  ///
  /// In es, this message translates to:
  /// **'No, dejarla'**
  String get verDetailDeleteKeep;

  /// No description provided for @verDetailDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar'**
  String get verDetailDeleteConfirm;

  /// No description provided for @verDetailDeleteHasBatches.
  ///
  /// In es, this message translates to:
  /// **'Hay tandas con esta versión. No se puede borrar.'**
  String get verDetailDeleteHasBatches;

  /// No description provided for @verDetailDeleteLastVersion.
  ///
  /// In es, this message translates to:
  /// **'Es la única versión del producto. Crea otra antes de borrarla.'**
  String get verDetailDeleteLastVersion;

  /// No description provided for @verDetailDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Versión borrada'**
  String get verDetailDeletedSnack;

  /// No description provided for @verEditNewRecipeSub.
  ///
  /// In es, this message translates to:
  /// **'Primera receta de {product}'**
  String verEditNewRecipeSub(String product);

  /// No description provided for @verEditCloneBannerTitle.
  ///
  /// In es, this message translates to:
  /// **'Se guardará como nueva versión'**
  String get verEditCloneBannerTitle;

  /// No description provided for @verEditCloneBannerBody.
  ///
  /// In es, this message translates to:
  /// **'Como esta versión ya tiene tandas hechas, los cambios crean una nueva para no alterar el historial.'**
  String get verEditCloneBannerBody;

  /// No description provided for @verEditTitleLabel.
  ///
  /// In es, this message translates to:
  /// **'Qué cambia o nombre corto'**
  String get verEditTitleLabel;

  /// No description provided for @verEditTitleHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Más manteca o receta clásica'**
  String get verEditTitleHint;

  /// No description provided for @verEditAddIngredient.
  ///
  /// In es, this message translates to:
  /// **'Agregar ingrediente'**
  String get verEditAddIngredient;

  /// No description provided for @verEditYieldTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos salen?'**
  String get verEditYieldTitle;

  /// No description provided for @verEditYieldHint.
  ///
  /// In es, this message translates to:
  /// **'Rendimiento de la receta'**
  String get verEditYieldHint;

  /// No description provided for @verEditAddStage.
  ///
  /// In es, this message translates to:
  /// **'Agregar etapa'**
  String get verEditAddStage;

  /// No description provided for @verEditStageDefaultName.
  ///
  /// In es, this message translates to:
  /// **'Hornear'**
  String get verEditStageDefaultName;

  /// No description provided for @verEditStageDefaultTemp.
  ///
  /// In es, this message translates to:
  /// **'180° · bandeja del medio'**
  String get verEditStageDefaultTemp;

  /// No description provided for @verEditStageEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar etapa'**
  String get verEditStageEditTitle;

  /// No description provided for @verEditStageNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre de la etapa'**
  String get verEditStageNameLabel;

  /// No description provided for @verEditStageTempLabel.
  ///
  /// In es, this message translates to:
  /// **'Temperatura o nota'**
  String get verEditStageTempLabel;

  /// No description provided for @verEditRemoveStage.
  ///
  /// In es, this message translates to:
  /// **'Quitar etapa'**
  String get verEditRemoveStage;

  /// No description provided for @verEditKeypadQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto de {ingredient}?'**
  String verEditKeypadQuestion(String ingredient);

  /// No description provided for @verEditKeypadPriceHelper.
  ///
  /// In es, this message translates to:
  /// **'≈ {amount} CUP a precio de hoy'**
  String verEditKeypadPriceHelper(String amount);

  /// No description provided for @verEditRemovedSnack.
  ///
  /// In es, this message translates to:
  /// **'{ingredient} quitado'**
  String verEditRemovedSnack(String ingredient);

  /// No description provided for @verEditLiveCostPrefix.
  ///
  /// In es, this message translates to:
  /// **'Te va a costar'**
  String get verEditLiveCostPrefix;

  /// No description provided for @verEditLiveBatchCost.
  ///
  /// In es, this message translates to:
  /// **'{amount} la tanda\na precios de hoy'**
  String verEditLiveBatchCost(String amount);

  /// No description provided for @verEditSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar receta'**
  String get verEditSaveCta;

  /// No description provided for @verEditNeedIngredient.
  ///
  /// In es, this message translates to:
  /// **'Agrega al menos un ingrediente para guardar.'**
  String get verEditNeedIngredient;

  /// No description provided for @verEditPickSupplyTitle.
  ///
  /// In es, this message translates to:
  /// **'Elige un insumo'**
  String get verEditPickSupplyTitle;

  /// No description provided for @verEditCreateSupplyCta.
  ///
  /// In es, this message translates to:
  /// **'Crear nuevo insumo'**
  String get verEditCreateSupplyCta;

  /// No description provided for @verCompareTitle.
  ///
  /// In es, this message translates to:
  /// **'Comparar {product}'**
  String verCompareTitle(String product);

  /// No description provided for @verCompareRowCost.
  ///
  /// In es, this message translates to:
  /// **'Cuesta'**
  String get verCompareRowCost;

  /// No description provided for @verCompareRowCostHint.
  ///
  /// In es, this message translates to:
  /// **'por unidad'**
  String get verCompareRowCostHint;

  /// No description provided for @verCompareRowRating.
  ///
  /// In es, this message translates to:
  /// **'Gusta'**
  String get verCompareRowRating;

  /// No description provided for @verCompareRowRatingHint.
  ///
  /// In es, this message translates to:
  /// **'promedio'**
  String get verCompareRowRatingHint;

  /// No description provided for @verCompareRowDefective.
  ///
  /// In es, this message translates to:
  /// **'Rotas'**
  String get verCompareRowDefective;

  /// No description provided for @verCompareRowDefectiveHint.
  ///
  /// In es, this message translates to:
  /// **'de cada 100'**
  String get verCompareRowDefectiveHint;

  /// No description provided for @verCompareRowSellSpeed.
  ///
  /// In es, this message translates to:
  /// **'Se vende en'**
  String get verCompareRowSellSpeed;

  /// No description provided for @verCompareRowSellSpeedHint.
  ///
  /// In es, this message translates to:
  /// **'días'**
  String get verCompareRowSellSpeedHint;

  /// No description provided for @verCompareRowNotes.
  ///
  /// In es, this message translates to:
  /// **'Notas'**
  String get verCompareRowNotes;

  /// No description provided for @verCompareVerdict.
  ///
  /// In es, this message translates to:
  /// **'{code} gana en {wins} de {total} métricas.'**
  String verCompareVerdict(String code, int wins, int total);

  /// No description provided for @verCompareVerdictNote.
  ///
  /// In es, this message translates to:
  /// **'Ojo: «{note}».'**
  String verCompareVerdictNote(String note);

  /// No description provided for @prodEditTitleNew.
  ///
  /// In es, this message translates to:
  /// **'Producto nuevo'**
  String get prodEditTitleNew;

  /// No description provided for @prodEditTitleEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar producto'**
  String get prodEditTitleEdit;

  /// No description provided for @prodEditPhotoLabel.
  ///
  /// In es, this message translates to:
  /// **'Foto'**
  String get prodEditPhotoLabel;

  /// No description provided for @prodEditPhotoSourceTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar foto del producto'**
  String get prodEditPhotoSourceTitle;

  /// No description provided for @prodEditPhotoChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'Cambiar foto del producto'**
  String get prodEditPhotoChangeTitle;

  /// No description provided for @prodEditPhotoRemove.
  ///
  /// In es, this message translates to:
  /// **'Quitar foto'**
  String get prodEditPhotoRemove;

  /// No description provided for @prodEditPreviewHint.
  ///
  /// In es, this message translates to:
  /// **'Así se va a ver'**
  String get prodEditPreviewHint;

  /// No description provided for @prodEditUnnamed.
  ///
  /// In es, this message translates to:
  /// **'Sin nombre'**
  String get prodEditUnnamed;

  /// No description provided for @prodEditNoPrice.
  ///
  /// In es, this message translates to:
  /// **'Sin precio'**
  String get prodEditNoPrice;

  /// No description provided for @prodEditPreviewMeta.
  ///
  /// In es, this message translates to:
  /// **'{pricePart} · dura {days, plural, =1{1 día} other{{days} días}}'**
  String prodEditPreviewMeta(String pricePart, int days);

  /// No description provided for @prodEditNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get prodEditNameLabel;

  /// No description provided for @prodEditNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej: Galletas de coco'**
  String get prodEditNameHint;

  /// No description provided for @prodEditUnitQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo lo vendes?'**
  String get prodEditUnitQuestion;

  /// No description provided for @prodEditUnitPiece.
  ///
  /// In es, this message translates to:
  /// **'unidad'**
  String get prodEditUnitPiece;

  /// No description provided for @prodEditUnitSlice.
  ///
  /// In es, this message translates to:
  /// **'rebanada'**
  String get prodEditUnitSlice;

  /// No description provided for @prodEditUnitPack.
  ///
  /// In es, this message translates to:
  /// **'paquete'**
  String get prodEditUnitPack;

  /// No description provided for @prodEditShelfLifeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos días dura?'**
  String get prodEditShelfLifeTitle;

  /// No description provided for @prodEditShelfLifeHint.
  ///
  /// In es, this message translates to:
  /// **'Te avisamos antes de que se ponga viejo'**
  String get prodEditShelfLifeHint;

  /// No description provided for @prodEditPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio normal'**
  String get prodEditPriceLabel;

  /// No description provided for @prodEditPricePerUnit.
  ///
  /// In es, this message translates to:
  /// **'CUP por {unit}'**
  String prodEditPricePerUnit(String unit);

  /// No description provided for @prodEditPriceHint.
  ///
  /// In es, this message translates to:
  /// **'Cada lugar puede tener su propio precio.'**
  String get prodEditPriceHint;

  /// No description provided for @prodEditPriceKeypadTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A cuánto vendes cada {unit}?'**
  String prodEditPriceKeypadTitle(String unit);

  /// No description provided for @prodEditPriceKeypadSub.
  ///
  /// In es, this message translates to:
  /// **'Lo usamos para Vender y para calcular ganancia'**
  String get prodEditPriceKeypadSub;

  /// No description provided for @prodEditNextCta.
  ///
  /// In es, this message translates to:
  /// **'Seguir con la receta'**
  String get prodEditNextCta;

  /// No description provided for @prodEditSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get prodEditSaveCta;

  /// No description provided for @recipeReadySubtitle.
  ///
  /// In es, this message translates to:
  /// **'Receta guardada · rinde {yieldCount}'**
  String recipeReadySubtitle(int yieldCount);

  /// No description provided for @recipeReadyCostCardTitle.
  ///
  /// In es, this message translates to:
  /// **'Te cuesta hacerla'**
  String get recipeReadyCostCardTitle;

  /// No description provided for @recipeReadyPerUnitLabel.
  ///
  /// In es, this message translates to:
  /// **'Por unidad'**
  String get recipeReadyPerUnitLabel;

  /// No description provided for @recipeReadyPerBatchLabel.
  ///
  /// In es, this message translates to:
  /// **'Por tanda'**
  String get recipeReadyPerBatchLabel;

  /// No description provided for @recipeReadyBatchUnitsCaption.
  ///
  /// In es, this message translates to:
  /// **'CUP · {count} u'**
  String recipeReadyBatchUnitsCaption(int count);

  /// No description provided for @recipeReadyShowBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Ver de dónde sale'**
  String get recipeReadyShowBreakdown;

  /// No description provided for @recipeReadyHideBreakdown.
  ///
  /// In es, this message translates to:
  /// **'Ocultar de dónde sale'**
  String get recipeReadyHideBreakdown;

  /// No description provided for @recipeReadyExtrasRow.
  ///
  /// In es, this message translates to:
  /// **'Gas y bolsas'**
  String get recipeReadyExtrasRow;

  /// No description provided for @recipeReadyExtrasCaption.
  ///
  /// In es, this message translates to:
  /// **'Salen de tus gastos fijos por tanda (Ajustes).'**
  String get recipeReadyExtrasCaption;

  /// No description provided for @recipeReadySuggestedTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio sugerido'**
  String get recipeReadySuggestedTitle;

  /// No description provided for @recipeReadyResetSuggested.
  ///
  /// In es, this message translates to:
  /// **'Volver a {price}'**
  String recipeReadyResetSuggested(String price);

  /// No description provided for @recipeReadyMarginChip.
  ///
  /// In es, this message translates to:
  /// **'Ganar {pct}%'**
  String recipeReadyMarginChip(int pct);

  /// No description provided for @recipeReadyEntireBatchField.
  ///
  /// In es, this message translates to:
  /// **'Por tanda entera'**
  String get recipeReadyEntireBatchField;

  /// No description provided for @recipeReadyEarnPerUnit.
  ///
  /// In es, this message translates to:
  /// **'Ganas por unidad'**
  String get recipeReadyEarnPerUnit;

  /// No description provided for @recipeReadyEarnPerBatch.
  ///
  /// In es, this message translates to:
  /// **'Ganas por tanda'**
  String get recipeReadyEarnPerBatch;

  /// No description provided for @recipeReadyCostWord.
  ///
  /// In es, this message translates to:
  /// **'Costo'**
  String get recipeReadyCostWord;

  /// No description provided for @recipeReadyPctLoss.
  ///
  /// In es, this message translates to:
  /// **'Pierdes {pct}%'**
  String recipeReadyPctLoss(int pct);

  /// No description provided for @recipeReadyPctGain.
  ///
  /// In es, this message translates to:
  /// **'Ganas {pct}% sobre el costo'**
  String recipeReadyPctGain(int pct);

  /// No description provided for @recipeReadyLossWarning.
  ///
  /// In es, this message translates to:
  /// **'A este precio pierdes {amount} por cada unidad. Súbelo al menos a {minPrice}.'**
  String recipeReadyLossWarning(String amount, String minPrice);

  /// No description provided for @recipeReadyCustomNote.
  ///
  /// In es, this message translates to:
  /// **'Precio tuyo. El sugerido era {price}.'**
  String recipeReadyCustomNote(String price);

  /// No description provided for @recipeReadyAutoNote.
  ///
  /// In es, this message translates to:
  /// **'Cuando cambien los precios de los insumos, te avisamos si conviene ajustarlo.'**
  String get recipeReadyAutoNote;

  /// No description provided for @recipeReadyKeypadUnitTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A cuánto vendes cada una?'**
  String get recipeReadyKeypadUnitTitle;

  /// No description provided for @recipeReadyKeypadBatchTitle.
  ///
  /// In es, this message translates to:
  /// **'¿A cuánto vendes la tanda entera?'**
  String get recipeReadyKeypadBatchTitle;

  /// No description provided for @recipeReadySellCta.
  ///
  /// In es, this message translates to:
  /// **'Vender a {price} c/u'**
  String recipeReadySellCta(String price);

  /// No description provided for @supplyDetailLastPurchase.
  ///
  /// In es, this message translates to:
  /// **'Última compra: {price} / {unit} · {date}'**
  String supplyDetailLastPurchase(String price, String unit, String date);

  /// No description provided for @supplyDetailNoPurchasesSub.
  ///
  /// In es, this message translates to:
  /// **'Sin compras registradas · ref. {price} / {unit}'**
  String supplyDetailNoPurchasesSub(String price, String unit);

  /// No description provided for @supplyDetailEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar insumo'**
  String get supplyDetailEditTooltip;

  /// No description provided for @supplyDetailPriceHistory.
  ///
  /// In es, this message translates to:
  /// **'Historial de precio'**
  String get supplyDetailPriceHistory;

  /// No description provided for @supplyDetailNoChartData.
  ///
  /// In es, this message translates to:
  /// **'Anota compras de este insumo para ver cómo cambia su precio.'**
  String get supplyDetailNoChartData;

  /// No description provided for @supplyDetailBarCaption.
  ///
  /// In es, this message translates to:
  /// **'{date} · {price} / {unit} · {qty} {unit}'**
  String supplyDetailBarCaption(
    String date,
    String price,
    String unit,
    String qty,
  );

  /// No description provided for @supplyDetailUsedIn.
  ///
  /// In es, this message translates to:
  /// **'Se usa en'**
  String get supplyDetailUsedIn;

  /// No description provided for @supplyDetailUsedInSummary.
  ///
  /// In es, this message translates to:
  /// **'Se usa en {count, plural, =1{1 receta} other{{count} recetas}}'**
  String supplyDetailUsedInSummary(int count);

  /// No description provided for @supplyDetailNotUsedYet.
  ///
  /// In es, this message translates to:
  /// **'Todavía no aparece en ninguna receta.'**
  String get supplyDetailNotUsedYet;

  /// No description provided for @supplyDetailConversions.
  ///
  /// In es, this message translates to:
  /// **'Equivalencias'**
  String get supplyDetailConversions;

  /// No description provided for @supplyDetailNoConversions.
  ///
  /// In es, this message translates to:
  /// **'Sin equivalencias todavía. Útil si compras por {unit} y mides en tazas o gramos.'**
  String supplyDetailNoConversions(String unit);

  /// No description provided for @supplyDetailConversionPill.
  ///
  /// In es, this message translates to:
  /// **'1 {buyUnit} = {qty} {recipeUnit}'**
  String supplyDetailConversionPill(
    String buyUnit,
    String qty,
    String recipeUnit,
  );

  /// No description provided for @supplyDetailPurchases.
  ///
  /// In es, this message translates to:
  /// **'Compras'**
  String get supplyDetailPurchases;

  /// No description provided for @supplyDetailBuyCta.
  ///
  /// In es, this message translates to:
  /// **'Compré {name}'**
  String supplyDetailBuyCta(String name);

  /// No description provided for @supplyDetailUnitPriceLine.
  ///
  /// In es, this message translates to:
  /// **'{price} / {unit}'**
  String supplyDetailUnitPriceLine(String price, String unit);

  /// No description provided for @supplyEditTitleNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo insumo'**
  String get supplyEditTitleNew;

  /// No description provided for @supplyEditTitleEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar insumo'**
  String get supplyEditTitleEdit;

  /// No description provided for @supplyEditNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre'**
  String get supplyEditNameLabel;

  /// No description provided for @supplyEditNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Harina, Manteca, Azúcar'**
  String get supplyEditNameHint;

  /// No description provided for @supplyEditNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el insumo.'**
  String get supplyEditNameRequired;

  /// No description provided for @supplyEditBuyUnitTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cómo lo compras?'**
  String get supplyEditBuyUnitTitle;

  /// No description provided for @supplyEditRefPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio de referencia (CUP)'**
  String get supplyEditRefPriceLabel;

  /// No description provided for @supplyEditRefPriceHint.
  ///
  /// In es, this message translates to:
  /// **'Lo usaremos si aún no anotas compras'**
  String get supplyEditRefPriceHint;

  /// No description provided for @supplyEditKeypadPriceTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio por 1 {unit}'**
  String supplyEditKeypadPriceTitle(String unit);

  /// No description provided for @supplyEditYieldsTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto rinde en la receta?'**
  String get supplyEditYieldsTitle;

  /// No description provided for @supplyEditYieldsHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional · sirve para pasar de tazas o gramos al costo por {unit}.'**
  String supplyEditYieldsHint(String unit);

  /// No description provided for @supplyEditConvPrefix.
  ///
  /// In es, this message translates to:
  /// **'1 {buyUnit} ='**
  String supplyEditConvPrefix(String buyUnit);

  /// No description provided for @supplyEditAddConv.
  ///
  /// In es, this message translates to:
  /// **'Otra equivalencia'**
  String get supplyEditAddConv;

  /// No description provided for @supplyEditRemoveConvTooltip.
  ///
  /// In es, this message translates to:
  /// **'Quitar equivalencia'**
  String get supplyEditRemoveConvTooltip;

  /// No description provided for @supplyEditExampleHeader.
  ///
  /// In es, this message translates to:
  /// **'Si pagas {price} CUP por 1 {unit}:'**
  String supplyEditExampleHeader(String price, String unit);

  /// No description provided for @supplyEditExampleLine.
  ///
  /// In es, this message translates to:
  /// **'cada {recipeUnit} te cuesta ~{cost} CUP'**
  String supplyEditExampleLine(String recipeUnit, String cost);

  /// No description provided for @supplyEditExampleEmpty.
  ///
  /// In es, this message translates to:
  /// **'Agrega una equivalencia arriba para ver cuánto cuesta cada taza, cucharada o gramo.'**
  String get supplyEditExampleEmpty;

  /// No description provided for @supplyEditKeypadConvTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos {recipeUnit} trae 1 {buyUnit}?'**
  String supplyEditKeypadConvTitle(String recipeUnit, String buyUnit);

  /// No description provided for @supplyEditSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar insumo'**
  String get supplyEditSaveCta;

  /// No description provided for @placesTitle.
  ///
  /// In es, this message translates to:
  /// **'Lugares'**
  String get placesTitle;

  /// No description provided for @placesSummarySubtitle.
  ///
  /// In es, this message translates to:
  /// **'{units} u en la calle · {owed} CUP por cobrar'**
  String placesSummarySubtitle(int units, String owed);

  /// No description provided for @placesEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Aún no tienes lugares'**
  String get placesEmptyTitle;

  /// No description provided for @placesEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Agrega las bodegas, cafeterías o vecinos donde dejas unidades para seguir lo que deben y su frescura.'**
  String get placesEmptyBody;

  /// No description provided for @placesPayOnDelivery.
  ///
  /// In es, this message translates to:
  /// **'Al entregar'**
  String get placesPayOnDelivery;

  /// No description provided for @placesPayOnSettle.
  ///
  /// In es, this message translates to:
  /// **'Al cuadrar'**
  String get placesPayOnSettle;

  /// No description provided for @placesVisitToday.
  ///
  /// In es, this message translates to:
  /// **'Visita hoy'**
  String get placesVisitToday;

  /// No description provided for @placesVisitDaysAgo.
  ///
  /// In es, this message translates to:
  /// **'Hace {days, plural, =1{1 d} other{{days} d}}'**
  String placesVisitDaysAgo(int days);

  /// No description provided for @placesVisitNone.
  ///
  /// In es, this message translates to:
  /// **'Sin entregas aún'**
  String get placesVisitNone;

  /// No description provided for @placesBadgeOld.
  ///
  /// In es, this message translates to:
  /// **'Unidades viejas'**
  String get placesBadgeOld;

  /// No description provided for @placesBadgeCollect.
  ///
  /// In es, this message translates to:
  /// **'Cobrar'**
  String get placesBadgeCollect;

  /// No description provided for @placesMetricHas.
  ///
  /// In es, this message translates to:
  /// **'Tiene'**
  String get placesMetricHas;

  /// No description provided for @placesMetricOwed.
  ///
  /// In es, this message translates to:
  /// **'Por cobrar'**
  String get placesMetricOwed;

  /// No description provided for @placesMetricSells.
  ///
  /// In es, this message translates to:
  /// **'Vende'**
  String get placesMetricSells;

  /// No description provided for @placesNewButton.
  ///
  /// In es, this message translates to:
  /// **'Nuevo lugar'**
  String get placesNewButton;

  /// No description provided for @placeEditTitleNew.
  ///
  /// In es, this message translates to:
  /// **'Nuevo lugar'**
  String get placeEditTitleNew;

  /// No description provided for @placeEditTitleEdit.
  ///
  /// In es, this message translates to:
  /// **'Editar lugar'**
  String get placeEditTitleEdit;

  /// No description provided for @placeEditNameLabel.
  ///
  /// In es, this message translates to:
  /// **'Nombre del lugar'**
  String get placeEditNameLabel;

  /// No description provided for @placeEditNameHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. Cafetería La Esquina'**
  String get placeEditNameHint;

  /// No description provided for @placeEditNameRequired.
  ///
  /// In es, this message translates to:
  /// **'Escribe un nombre para el lugar.'**
  String get placeEditNameRequired;

  /// No description provided for @placeEditPhoneLabel.
  ///
  /// In es, this message translates to:
  /// **'Teléfono (opcional)'**
  String get placeEditPhoneLabel;

  /// No description provided for @placeEditPhoneHint.
  ///
  /// In es, this message translates to:
  /// **'Ej. +53 5234 8910'**
  String get placeEditPhoneHint;

  /// No description provided for @placeEditTypeLabel.
  ///
  /// In es, this message translates to:
  /// **'Tipo de lugar'**
  String get placeEditTypeLabel;

  /// No description provided for @placeEditTypeShop.
  ///
  /// In es, this message translates to:
  /// **'Cafetería o tienda'**
  String get placeEditTypeShop;

  /// No description provided for @placeEditTypeNeighbor.
  ///
  /// In es, this message translates to:
  /// **'Vecino o casa'**
  String get placeEditTypeNeighbor;

  /// No description provided for @placeEditWhenPaysLabel.
  ///
  /// In es, this message translates to:
  /// **'¿Cuándo te paga?'**
  String get placeEditWhenPaysLabel;

  /// No description provided for @placeEditPricesTitle.
  ///
  /// In es, this message translates to:
  /// **'Precios en este lugar'**
  String get placeEditPricesTitle;

  /// No description provided for @placeEditHomePrice.
  ///
  /// In es, this message translates to:
  /// **'En casa: {price}'**
  String placeEditHomePrice(String price);

  /// No description provided for @placeEditSameAsHome.
  ///
  /// In es, this message translates to:
  /// **'Igual que en casa'**
  String get placeEditSameAsHome;

  /// No description provided for @placeEditKeypadPriceTitle.
  ///
  /// In es, this message translates to:
  /// **'Precio de {product} aquí'**
  String placeEditKeypadPriceTitle(String product);

  /// No description provided for @placeEditSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar lugar'**
  String get placeEditSaveCta;

  /// No description provided for @placeDetailCallTooltip.
  ///
  /// In es, this message translates to:
  /// **'Copiar teléfono'**
  String get placeDetailCallTooltip;

  /// No description provided for @placeDetailPhoneCopied.
  ///
  /// In es, this message translates to:
  /// **'Teléfono copiado: {phone}'**
  String placeDetailPhoneCopied(String phone);

  /// No description provided for @placeDetailEditTooltip.
  ///
  /// In es, this message translates to:
  /// **'Editar lugar'**
  String get placeDetailEditTooltip;

  /// No description provided for @placeDetailOldTitle.
  ///
  /// In es, this message translates to:
  /// **'Hay unidades que llevan varios días aquí'**
  String get placeDetailOldTitle;

  /// No description provided for @placeDetailOldBringBack.
  ///
  /// In es, this message translates to:
  /// **'Traer de vuelta'**
  String get placeDetailOldBringBack;

  /// No description provided for @placeDetailOldSettle.
  ///
  /// In es, this message translates to:
  /// **'Cuadrar'**
  String get placeDetailOldSettle;

  /// No description provided for @placeDetailTileLeftYou.
  ///
  /// In es, this message translates to:
  /// **'Te dejó (mes)'**
  String get placeDetailTileLeftYou;

  /// No description provided for @placeDetailTileSells.
  ///
  /// In es, this message translates to:
  /// **'Vende'**
  String get placeDetailTileSells;

  /// No description provided for @placeDetailTileCameIn.
  ///
  /// In es, this message translates to:
  /// **'Entró (mes)'**
  String get placeDetailTileCameIn;

  /// No description provided for @placeDetailHasNow.
  ///
  /// In es, this message translates to:
  /// **'Tiene ahora'**
  String get placeDetailHasNow;

  /// No description provided for @placeDetailHasNowEmpty.
  ///
  /// In es, this message translates to:
  /// **'No tiene unidades pendientes en este momento.'**
  String get placeDetailHasNowEmpty;

  /// No description provided for @placeDetailAgeMeta.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =0{Hoy} =1{Hace 1 d} other{Hace {days} d}} · dura {shelf} d'**
  String placeDetailAgeMeta(int days, int shelf);

  /// No description provided for @placeDetailSuggestNext.
  ///
  /// In es, this message translates to:
  /// **'La próxima lleva ~{units} {product}'**
  String placeDetailSuggestNext(int units, String product);

  /// No description provided for @placeDetailSuggestTapHint.
  ///
  /// In es, this message translates to:
  /// **'Toca para preparar la entrega'**
  String get placeDetailSuggestTapHint;

  /// No description provided for @placeDetailSettlements.
  ///
  /// In es, this message translates to:
  /// **'Cuadres'**
  String get placeDetailSettlements;

  /// No description provided for @placeDetailSettlementsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no cerraste ningún cuadre aquí.'**
  String get placeDetailSettlementsEmpty;

  /// No description provided for @placeDetailHistSold.
  ///
  /// In es, this message translates to:
  /// **'Vendió {count}'**
  String placeDetailHistSold(int count);

  /// No description provided for @placeDetailHistLost.
  ///
  /// In es, this message translates to:
  /// **'Perdió {count}'**
  String placeDetailHistLost(int count);

  /// No description provided for @placeDetailHistReturned.
  ///
  /// In es, this message translates to:
  /// **'Volvieron {count}'**
  String placeDetailHistReturned(int count);

  /// No description provided for @placeDetailHistNoUnits.
  ///
  /// In es, this message translates to:
  /// **'Cobro de saldo'**
  String get placeDetailHistNoUnits;

  /// No description provided for @placeDetailBtnSettle.
  ///
  /// In es, this message translates to:
  /// **'Cuadrar'**
  String get placeDetailBtnSettle;

  /// No description provided for @placeDetailBtnDeliver.
  ///
  /// In es, this message translates to:
  /// **'Llevar'**
  String get placeDetailBtnDeliver;

  /// No description provided for @placeDetailBtnReturn.
  ///
  /// In es, this message translates to:
  /// **'Traer'**
  String get placeDetailBtnReturn;

  /// No description provided for @placeReturnTitle.
  ///
  /// In es, this message translates to:
  /// **'Traer de vuelta'**
  String get placeReturnTitle;

  /// No description provided for @placeReturnReturnedLabel.
  ///
  /// In es, this message translates to:
  /// **'Vuelven a casa'**
  String get placeReturnReturnedLabel;

  /// No description provided for @placeReturnLostLabel.
  ///
  /// In es, this message translates to:
  /// **'Se perdieron'**
  String get placeReturnLostLabel;

  /// No description provided for @placeReturnStillThere.
  ///
  /// In es, this message translates to:
  /// **'Siguen allá: {count} u'**
  String placeReturnStillThere(int count);

  /// No description provided for @placeReturnSummaryBack.
  ///
  /// In es, this message translates to:
  /// **'Vuelven a casa'**
  String get placeReturnSummaryBack;

  /// No description provided for @placeReturnSummaryLoss.
  ///
  /// In es, this message translates to:
  /// **'Pérdida'**
  String get placeReturnSummaryLoss;

  /// No description provided for @placeReturnConfirmCta.
  ///
  /// In es, this message translates to:
  /// **'Confirmar'**
  String get placeReturnConfirmCta;

  /// No description provided for @placeReturnSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Actualizamos las unidades de {place}'**
  String placeReturnSavedSnack(String place);

  /// No description provided for @placeReturnEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Nada para recoger aquí'**
  String get placeReturnEmptyTitle;

  /// No description provided for @placeReturnEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Este lugar no tiene unidades abiertas ahora mismo.'**
  String get placeReturnEmptyBody;

  /// No description provided for @timerLogChangeCta.
  ///
  /// In es, this message translates to:
  /// **'Anotar un cambio'**
  String get timerLogChangeCta;

  /// No description provided for @qcLogChangeTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Pasó algo durante el horneado?'**
  String get qcLogChangeTitle;

  /// No description provided for @qcLogChangeSub.
  ///
  /// In es, this message translates to:
  /// **'Anota cambios de ingredientes, gas o unidades'**
  String get qcLogChangeSub;

  /// No description provided for @qcLogChangeCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cambio anotado} other{{count} cambios anotados}}'**
  String qcLogChangeCount(int count);

  /// No description provided for @salesActionLoss.
  ///
  /// In es, this message translates to:
  /// **'Pérdida'**
  String get salesActionLoss;

  /// No description provided for @salesActionMixed.
  ///
  /// In es, this message translates to:
  /// **'Venta mixta'**
  String get salesActionMixed;

  /// No description provided for @saleOpenMixedLink.
  ///
  /// In es, this message translates to:
  /// **'¿Varios productos? Hacer venta mixta'**
  String get saleOpenMixedLink;

  /// No description provided for @batchDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Detalle de tanda'**
  String get batchDetailTitle;

  /// No description provided for @batchDetailBakedOn.
  ///
  /// In es, this message translates to:
  /// **'Horneada el {date} · {ago}'**
  String batchDetailBakedOn(String date, String ago);

  /// No description provided for @batchDetailAgoToday.
  ///
  /// In es, this message translates to:
  /// **'hoy'**
  String get batchDetailAgoToday;

  /// No description provided for @batchDetailAgoDays.
  ///
  /// In es, this message translates to:
  /// **'{days, plural, =1{hace 1 día} other{hace {days} días}}'**
  String batchDetailAgoDays(int days);

  /// No description provided for @batchDetailProfitSoFar.
  ///
  /// In es, this message translates to:
  /// **'Ganancia hasta ahora'**
  String get batchDetailProfitSoFar;

  /// No description provided for @batchDetailCosted.
  ///
  /// In es, this message translates to:
  /// **'Costó'**
  String get batchDetailCosted;

  /// No description provided for @batchDetailRealUnitCost.
  ///
  /// In es, this message translates to:
  /// **'{cost} c/u real'**
  String batchDetailRealUnitCost(String cost);

  /// No description provided for @batchDetailCameIn.
  ///
  /// In es, this message translates to:
  /// **'Entró'**
  String get batchDetailCameIn;

  /// No description provided for @batchDetailSoldCount.
  ///
  /// In es, this message translates to:
  /// **'{count} vendidas'**
  String batchDetailSoldCount(int count);

  /// No description provided for @batchDetailCostSummaryTitle.
  ///
  /// In es, this message translates to:
  /// **'Costó {total} · {unitCost} c/u real'**
  String batchDetailCostSummaryTitle(String total, String unitCost);

  /// No description provided for @batchDetailCostSummarySub.
  ///
  /// In es, this message translates to:
  /// **'receta: {recipeCost} c/u · {changes, plural, =0{sin cambios} =1{1 cambio} other{{changes} cambios}}'**
  String batchDetailCostSummarySub(String recipeCost, int changes);

  /// No description provided for @batchDetailWhereTitle.
  ///
  /// In es, this message translates to:
  /// **'Dónde están las {good} buenas'**
  String batchDetailWhereTitle(int good);

  /// No description provided for @batchDetailWhereOf.
  ///
  /// In es, this message translates to:
  /// **'de {expected}'**
  String batchDetailWhereOf(int expected);

  /// No description provided for @batchDetailSegSold.
  ///
  /// In es, this message translates to:
  /// **'Vendidas'**
  String get batchDetailSegSold;

  /// No description provided for @batchDetailSegPlaces.
  ///
  /// In es, this message translates to:
  /// **'En lugares'**
  String get batchDetailSegPlaces;

  /// No description provided for @batchDetailSegHome.
  ///
  /// In es, this message translates to:
  /// **'En casa'**
  String get batchDetailSegHome;

  /// No description provided for @batchDetailSegLost.
  ///
  /// In es, this message translates to:
  /// **'Perdidas'**
  String get batchDetailSegLost;

  /// No description provided for @batchDetailHowItWent.
  ///
  /// In es, this message translates to:
  /// **'Cómo salió'**
  String get batchDetailHowItWent;

  /// No description provided for @batchDetailCreateVersionCta.
  ///
  /// In es, this message translates to:
  /// **'Crear versión nueva con este cambio'**
  String get batchDetailCreateVersionCta;

  /// No description provided for @batchDetailMovementsTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimientos'**
  String get batchDetailMovementsTitle;

  /// No description provided for @batchDetailMovementsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Todavía no hay ventas, entregas ni pérdidas de esta tanda.'**
  String get batchDetailMovementsEmpty;

  /// No description provided for @batchDetailSellN.
  ///
  /// In es, this message translates to:
  /// **'Vender {count}'**
  String batchDetailSellN(int count);

  /// No description provided for @batchDetailRatingPill.
  ///
  /// In es, this message translates to:
  /// **'{rating} · {label}'**
  String batchDetailRatingPill(int rating, String label);

  /// No description provided for @batchDetailRating1.
  ///
  /// In es, this message translates to:
  /// **'Salió mal'**
  String get batchDetailRating1;

  /// No description provided for @batchDetailRating2.
  ///
  /// In es, this message translates to:
  /// **'Floja'**
  String get batchDetailRating2;

  /// No description provided for @batchDetailRating3.
  ///
  /// In es, this message translates to:
  /// **'Normal'**
  String get batchDetailRating3;

  /// No description provided for @batchDetailRating4.
  ///
  /// In es, this message translates to:
  /// **'Salió bien'**
  String get batchDetailRating4;

  /// No description provided for @batchDetailRating5.
  ///
  /// In es, this message translates to:
  /// **'Excelente'**
  String get batchDetailRating5;

  /// No description provided for @batchDetailPhotoPlaceholder.
  ///
  /// In es, this message translates to:
  /// **'Foto de la tanda {number}'**
  String batchDetailPhotoPlaceholder(int number);

  /// No description provided for @batchDetailLogLossTooltip.
  ///
  /// In es, this message translates to:
  /// **'Anotar pérdida'**
  String get batchDetailLogLossTooltip;

  /// No description provided for @batchDetailLogChangesTooltip.
  ///
  /// In es, this message translates to:
  /// **'Cambios y percances'**
  String get batchDetailLogChangesTooltip;

  /// No description provided for @batchDetailDeleteCta.
  ///
  /// In es, this message translates to:
  /// **'Borrar tanda'**
  String get batchDetailDeleteCta;

  /// No description provided for @batchDetailDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta tanda?'**
  String get batchDetailDeleteConfirmTitle;

  /// No description provided for @batchDetailDeleteConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'Se elimina el registro de la tanda. Si todavía estaba en el horno, los insumos vuelven al almacén.'**
  String get batchDetailDeleteConfirmBody;

  /// No description provided for @batchDetailDeleteKeep.
  ///
  /// In es, this message translates to:
  /// **'No, dejarla'**
  String get batchDetailDeleteKeep;

  /// No description provided for @batchDetailDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar'**
  String get batchDetailDeleteConfirm;

  /// No description provided for @batchDetailDeleteHasMovements.
  ///
  /// In es, this message translates to:
  /// **'Esta tanda tiene ventas, entregas o pérdidas. No se puede borrar.'**
  String get batchDetailDeleteHasMovements;

  /// No description provided for @batchDetailDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Tanda borrada'**
  String get batchDetailDeletedSnack;

  /// No description provided for @batchDetailRecalcCostCta.
  ///
  /// In es, this message translates to:
  /// **'Recalcular costo'**
  String get batchDetailRecalcCostCta;

  /// No description provided for @batchDetailRecalcCostTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Recalcular el costo de esta tanda?'**
  String get batchDetailRecalcCostTitle;

  /// No description provided for @batchDetailRecalcCostBody.
  ///
  /// In es, this message translates to:
  /// **'Corrige el costo si quedó inflado (por ejemplo gramos cobrados como libras). No borra ventas, entregas ni pérdidas.'**
  String get batchDetailRecalcCostBody;

  /// No description provided for @batchDetailRecalcCostConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, recalcular'**
  String get batchDetailRecalcCostConfirm;

  /// No description provided for @batchDetailRecalcCostKeep.
  ///
  /// In es, this message translates to:
  /// **'No, dejarlo'**
  String get batchDetailRecalcCostKeep;

  /// No description provided for @batchDetailRecalcCostSnack.
  ///
  /// In es, this message translates to:
  /// **'Costo corregido a {cost} CUP'**
  String batchDetailRecalcCostSnack(String cost);

  /// No description provided for @batchEventsTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Pasó algo?'**
  String get batchEventsTitle;

  /// No description provided for @batchEventsIntro.
  ///
  /// In es, this message translates to:
  /// **'Toca lo que cambió respecto de la receta. Cada ajuste muestra cuánto mueve el costo.'**
  String get batchEventsIntro;

  /// No description provided for @batchEventsIngTitle.
  ///
  /// In es, this message translates to:
  /// **'Usé más o menos de algo'**
  String get batchEventsIngTitle;

  /// No description provided for @batchEventsIngHint.
  ///
  /// In es, this message translates to:
  /// **'{name} · receta {qty}'**
  String batchEventsIngHint(String name, String qty);

  /// No description provided for @batchEventsIngDetail.
  ///
  /// In es, this message translates to:
  /// **'{sign} {name} a {price} por {unit}'**
  String batchEventsIngDetail(
    String sign,
    String name,
    String price,
    String unit,
  );

  /// No description provided for @batchEventsMoreWord.
  ///
  /// In es, this message translates to:
  /// **'Más'**
  String get batchEventsMoreWord;

  /// No description provided for @batchEventsLessWord.
  ///
  /// In es, this message translates to:
  /// **'Menos'**
  String get batchEventsLessWord;

  /// No description provided for @batchEventsBurnedTitle.
  ///
  /// In es, this message translates to:
  /// **'Se quemaron o rompieron'**
  String get batchEventsBurnedTitle;

  /// No description provided for @batchEventsBurnedHint.
  ///
  /// In es, this message translates to:
  /// **'Lo que costaron se reparte entre las buenas'**
  String get batchEventsBurnedHint;

  /// No description provided for @batchEventsBurnedDetail.
  ///
  /// In es, this message translates to:
  /// **'El costo de la tanda queda igual, pero salen menos'**
  String get batchEventsBurnedDetail;

  /// No description provided for @batchEventsOvenTitle.
  ///
  /// In es, this message translates to:
  /// **'Más tiempo de horno'**
  String get batchEventsOvenTitle;

  /// No description provided for @batchEventsOvenHint.
  ///
  /// In es, this message translates to:
  /// **'Gas: 10 CUP por minuto'**
  String get batchEventsOvenHint;

  /// No description provided for @batchEventsOvenDetail.
  ///
  /// In es, this message translates to:
  /// **'Se suma al gasto de gas de la tanda'**
  String get batchEventsOvenDetail;

  /// No description provided for @batchEventsPriceTitle.
  ///
  /// In es, this message translates to:
  /// **'Pagué otro precio'**
  String get batchEventsPriceTitle;

  /// No description provided for @batchEventsPriceHint.
  ///
  /// In es, this message translates to:
  /// **'{name} · guardado: {price} por {unit}'**
  String batchEventsPriceHint(String name, String price, String unit);

  /// No description provided for @batchEventsPriceDetail.
  ///
  /// In es, this message translates to:
  /// **'{qty} a {newPrice} en vez de {oldPrice}'**
  String batchEventsPriceDetail(String qty, String newPrice, String oldPrice);

  /// No description provided for @batchEventsYieldTitle.
  ///
  /// In es, this message translates to:
  /// **'Salieron más de las esperadas'**
  String get batchEventsYieldTitle;

  /// No description provided for @batchEventsYieldHint.
  ///
  /// In es, this message translates to:
  /// **'Esperabas {expected}'**
  String batchEventsYieldHint(int expected);

  /// No description provided for @batchEventsYieldDetail.
  ///
  /// In es, this message translates to:
  /// **'El mismo costo se reparte entre más unidades'**
  String get batchEventsYieldDetail;

  /// No description provided for @batchEventsRecipeBanner.
  ///
  /// In es, this message translates to:
  /// **'Si el cambio de ingredientes salió bien, guárdalo como receta nueva al revisar la tanda.'**
  String get batchEventsRecipeBanner;

  /// No description provided for @batchEventsUnitCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo por unidad'**
  String get batchEventsUnitCostLabel;

  /// No description provided for @batchEventsDeltaSame.
  ///
  /// In es, this message translates to:
  /// **'igual'**
  String get batchEventsDeltaSame;

  /// No description provided for @batchEventsDeltaUnit.
  ///
  /// In es, this message translates to:
  /// **'{delta} c/u'**
  String batchEventsDeltaUnit(String delta);

  /// No description provided for @batchEventsSummarySentence.
  ///
  /// In es, this message translates to:
  /// **'Tanda {total} CUP entre {units} buenas. Vendiendo a {price} ganas {gain} c/u.'**
  String batchEventsSummarySentence(
    String total,
    int units,
    String price,
    String gain,
  );

  /// No description provided for @batchEventsSaveCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{No pasó nada} =1{Guardar 1 cambio} other{Guardar {count} cambios}}'**
  String batchEventsSaveCount(int count);

  /// No description provided for @batchEventsSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Costo real de la tanda actualizado'**
  String get batchEventsSavedSnack;

  /// No description provided for @mixedSaleTitle.
  ///
  /// In es, this message translates to:
  /// **'Venta mixta'**
  String get mixedSaleTitle;

  /// No description provided for @mixedSaleSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Varias cosas, un solo pago'**
  String get mixedSaleSubtitle;

  /// No description provided for @mixedSaleWhatQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Qué se llevó?'**
  String get mixedSaleWhatQuestion;

  /// No description provided for @mixedSaleHomeAndPrice.
  ///
  /// In es, this message translates to:
  /// **'{home} en casa · {price} c/u'**
  String mixedSaleHomeAndPrice(int home, String price);

  /// No description provided for @mixedSaleTotalQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto te dio en total?'**
  String get mixedSaleTotalQuestion;

  /// No description provided for @mixedSaleDiffExact.
  ///
  /// In es, this message translates to:
  /// **'Justo a precio normal'**
  String get mixedSaleDiffExact;

  /// No description provided for @mixedSaleDiffDiscount.
  ///
  /// In es, this message translates to:
  /// **'Rebajaste {diff} (normal {normal})'**
  String mixedSaleDiffDiscount(String diff, String normal);

  /// No description provided for @mixedSaleDiffTip.
  ///
  /// In es, this message translates to:
  /// **'Te dio {diff} de más'**
  String mixedSaleDiffTip(String diff);

  /// No description provided for @mixedSaleSplitTitle.
  ///
  /// In es, this message translates to:
  /// **'Así se reparte'**
  String get mixedSaleSplitTitle;

  /// No description provided for @mixedSaleResetSplit.
  ///
  /// In es, this message translates to:
  /// **'Repartir de nuevo'**
  String get mixedSaleResetSplit;

  /// No description provided for @mixedSaleSplitHint.
  ///
  /// In es, this message translates to:
  /// **'Se reparte según tus precios. Si uno fue distinto, tócalo y el resto se acomoda.'**
  String get mixedSaleSplitHint;

  /// No description provided for @mixedSaleLineMath.
  ///
  /// In es, this message translates to:
  /// **'{units} × {per} c/u'**
  String mixedSaleLineMath(int units, String per);

  /// No description provided for @mixedSaleKeypadLineTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto fue por {product}?'**
  String mixedSaleKeypadLineTitle(String product);

  /// No description provided for @mixedSaleKeypadTotalHelper.
  ///
  /// In es, this message translates to:
  /// **'A precio normal serían {normal} CUP'**
  String mixedSaleKeypadTotalHelper(String normal);

  /// No description provided for @mixedSaleSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar · {units} u por {total}'**
  String mixedSaleSaveCta(int units, String total);

  /// No description provided for @mixedSaleSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Venta mixta guardada · {total} CUP'**
  String mixedSaleSavedSnack(String total);

  /// No description provided for @saleDetailTitle.
  ///
  /// In es, this message translates to:
  /// **'Venta'**
  String get saleDetailTitle;

  /// No description provided for @saleDetailEditTitle.
  ///
  /// In es, this message translates to:
  /// **'Editar venta'**
  String get saleDetailEditTitle;

  /// No description provided for @saleDetailMixedHeader.
  ///
  /// In es, this message translates to:
  /// **'Venta mixta · {units} u'**
  String saleDetailMixedHeader(int units);

  /// No description provided for @saleDetailMeta.
  ///
  /// In es, this message translates to:
  /// **'{when} · en casa · {method}'**
  String saleDetailMeta(String when, String method);

  /// No description provided for @saleDetailCameIn.
  ///
  /// In es, this message translates to:
  /// **'Te entró'**
  String get saleDetailCameIn;

  /// No description provided for @saleDetailPrice.
  ///
  /// In es, this message translates to:
  /// **'Precio'**
  String get saleDetailPrice;

  /// No description provided for @saleDetailPerUnit.
  ///
  /// In es, this message translates to:
  /// **'{price} c/u'**
  String saleDetailPerUnit(String price);

  /// No description provided for @saleDetailUnitsLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidades'**
  String get saleDetailUnitsLabel;

  /// No description provided for @saleDetailUnitPriceLabel.
  ///
  /// In es, this message translates to:
  /// **'Precio c/u'**
  String get saleDetailUnitPriceLabel;

  /// No description provided for @saleDetailTotalLabel.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get saleDetailTotalLabel;

  /// No description provided for @saleDetailYouEarned.
  ///
  /// In es, this message translates to:
  /// **'Ganaste'**
  String get saleDetailYouEarned;

  /// No description provided for @saleDetailFromBatches.
  ///
  /// In es, this message translates to:
  /// **'Salió de {summary}'**
  String saleDetailFromBatches(String summary);

  /// No description provided for @saleDetailEditHint.
  ///
  /// In es, this message translates to:
  /// **'Si cambias las unidades, las que sobran vuelven a la tanda más nueva.'**
  String get saleDetailEditHint;

  /// No description provided for @saleDetailDeleteCta.
  ///
  /// In es, this message translates to:
  /// **'Borrar'**
  String get saleDetailDeleteCta;

  /// No description provided for @saleDetailEditCta.
  ///
  /// In es, this message translates to:
  /// **'Editar'**
  String get saleDetailEditCta;

  /// No description provided for @saleDetailSaveEditCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar cambios'**
  String get saleDetailSaveEditCta;

  /// No description provided for @saleDetailDeleteConfirmTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Borrar esta venta?'**
  String get saleDetailDeleteConfirmTitle;

  /// No description provided for @saleDetailDeleteConfirmBody.
  ///
  /// In es, this message translates to:
  /// **'{units} unidades por {amount} CUP. Las unidades vuelven a sus tandas.'**
  String saleDetailDeleteConfirmBody(int units, String amount);

  /// No description provided for @saleDetailDeleteKeep.
  ///
  /// In es, this message translates to:
  /// **'No, dejarla'**
  String get saleDetailDeleteKeep;

  /// No description provided for @saleDetailDeleteConfirm.
  ///
  /// In es, this message translates to:
  /// **'Sí, borrar'**
  String get saleDetailDeleteConfirm;

  /// No description provided for @saleDetailUpdatedSnack.
  ///
  /// In es, this message translates to:
  /// **'Venta actualizada · {amount} CUP'**
  String saleDetailUpdatedSnack(String amount);

  /// No description provided for @saleDetailDeletedTitle.
  ///
  /// In es, this message translates to:
  /// **'Venta borrada'**
  String get saleDetailDeletedTitle;

  /// No description provided for @saleDetailDeletedBody.
  ///
  /// In es, this message translates to:
  /// **'Las {units} unidades volvieron a sus tandas.'**
  String saleDetailDeletedBody(int units);

  /// No description provided for @saleDetailDeletedSnack.
  ///
  /// In es, this message translates to:
  /// **'Venta borrada'**
  String get saleDetailDeletedSnack;

  /// No description provided for @lossTitle.
  ///
  /// In es, this message translates to:
  /// **'Pérdida'**
  String get lossTitle;

  /// No description provided for @lossSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Lo que no se pudo vender'**
  String get lossSubtitle;

  /// No description provided for @lossWhereQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Dónde estaban?'**
  String get lossWhereQuestion;

  /// No description provided for @lossWhereHome.
  ///
  /// In es, this message translates to:
  /// **'En casa'**
  String get lossWhereHome;

  /// No description provided for @lossWherePlace.
  ///
  /// In es, this message translates to:
  /// **'En un lugar'**
  String get lossWherePlace;

  /// No description provided for @lossWhatQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Qué se perdió?'**
  String get lossWhatQuestion;

  /// No description provided for @lossAvailThere.
  ///
  /// In es, this message translates to:
  /// **'{count} ahí'**
  String lossAvailThere(int count);

  /// No description provided for @lossNoneThere.
  ///
  /// In es, this message translates to:
  /// **'no hay'**
  String get lossNoneThere;

  /// No description provided for @lossHowMany.
  ///
  /// In es, this message translates to:
  /// **'¿Cuántos?'**
  String get lossHowMany;

  /// No description provided for @lossBatchAgeSub.
  ///
  /// In es, this message translates to:
  /// **'De T{batch} · hace {days} días · duran {shelf}'**
  String lossBatchAgeSub(int batch, int days, int shelf);

  /// No description provided for @lossOldestBatchSub.
  ///
  /// In es, this message translates to:
  /// **'De la tanda más vieja · {avail} ahí'**
  String lossOldestBatchSub(int avail);

  /// No description provided for @lossReasonQuestion.
  ///
  /// In es, this message translates to:
  /// **'¿Qué pasó?'**
  String get lossReasonQuestion;

  /// No description provided for @lossReasonBroken.
  ///
  /// In es, this message translates to:
  /// **'Se rompió'**
  String get lossReasonBroken;

  /// No description provided for @lossReasonBurned.
  ///
  /// In es, this message translates to:
  /// **'Se quemó'**
  String get lossReasonBurned;

  /// No description provided for @lossReasonStale.
  ///
  /// In es, this message translates to:
  /// **'Se puso viejo'**
  String get lossReasonStale;

  /// No description provided for @lossReasonGifted.
  ///
  /// In es, this message translates to:
  /// **'Lo regalé'**
  String get lossReasonGifted;

  /// No description provided for @lossReasonEaten.
  ///
  /// In es, this message translates to:
  /// **'Nos lo comimos'**
  String get lossReasonEaten;

  /// No description provided for @lossImpactCostPrefix.
  ///
  /// In es, this message translates to:
  /// **'Lo que te costaron.'**
  String get lossImpactCostPrefix;

  /// No description provided for @lossHintStale.
  ///
  /// In es, this message translates to:
  /// **'Lleva menos {product} la próxima vez.'**
  String lossHintStale(String product);

  /// No description provided for @lossHintBurned.
  ///
  /// In es, this message translates to:
  /// **'Quedará anotado en la tanda.'**
  String get lossHintBurned;

  /// No description provided for @lossHintDefault.
  ///
  /// In es, this message translates to:
  /// **'No cambia tu precio de venta.'**
  String get lossHintDefault;

  /// No description provided for @lossSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Anotar pérdida'**
  String get lossSaveCta;

  /// No description provided for @lossSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Pérdida anotada · {units} {product}'**
  String lossSavedSnack(int units, String product);

  /// No description provided for @lossEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'No hay unidades disponibles'**
  String get lossEmptyTitle;

  /// No description provided for @lossEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Cuando tengas stock en casa o en un lugar podrás anotar pérdidas aquí.'**
  String get lossEmptyBody;

  /// No description provided for @qcPhotoSourceTitle.
  ///
  /// In es, this message translates to:
  /// **'Agregar foto de la tanda'**
  String get qcPhotoSourceTitle;

  /// No description provided for @qcPhotoSourceCamera.
  ///
  /// In es, this message translates to:
  /// **'Tomar foto con cámara'**
  String get qcPhotoSourceCamera;

  /// No description provided for @qcPhotoSourceGallery.
  ///
  /// In es, this message translates to:
  /// **'Elegir de la galería'**
  String get qcPhotoSourceGallery;

  /// No description provided for @qcPhotoCameraUnavailable.
  ///
  /// In es, this message translates to:
  /// **'Este teléfono o simulador no tiene cámara disponible; abrimos tu galería.'**
  String get qcPhotoCameraUnavailable;

  /// No description provided for @qcPhotoPermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Activa el permiso de cámara o fotos en Ajustes del teléfono.'**
  String get qcPhotoPermissionDenied;

  /// No description provided for @qcVoicePermissionDenied.
  ///
  /// In es, this message translates to:
  /// **'Necesitas permitir el micrófono en Ajustes para grabar notas de voz.'**
  String get qcVoicePermissionDenied;

  /// No description provided for @qcVoiceUnavailable.
  ///
  /// In es, this message translates to:
  /// **'El micrófono no está disponible en este teléfono o simulador.'**
  String get qcVoiceUnavailable;

  /// No description provided for @alertsGroupShopping.
  ///
  /// In es, this message translates to:
  /// **'Para comprar'**
  String get alertsGroupShopping;

  /// No description provided for @alertsActionShoppingList.
  ///
  /// In es, this message translates to:
  /// **'Ver lista'**
  String get alertsActionShoppingList;

  /// No description provided for @suppliesTabWarehouse.
  ///
  /// In es, this message translates to:
  /// **'Almacén'**
  String get suppliesTabWarehouse;

  /// No description provided for @suppliesTabPrices.
  ///
  /// In es, this message translates to:
  /// **'Precios'**
  String get suppliesTabPrices;

  /// No description provided for @suppliesWarehouseLowBanner.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 insumo bajo del mínimo · Ver para comprar} other{{count} insumos bajos del mínimo · Ver para comprar}}'**
  String suppliesWarehouseLowBanner(int count);

  /// No description provided for @suppliesWarehouseStock.
  ///
  /// In es, this message translates to:
  /// **'Hay {qty} {unit}'**
  String suppliesWarehouseStock(String qty, String unit);

  /// No description provided for @suppliesWarehouseMin.
  ///
  /// In es, this message translates to:
  /// **'mín. {qty}'**
  String suppliesWarehouseMin(String qty);

  /// No description provided for @suppliesWarehouseNoMin.
  ///
  /// In es, this message translates to:
  /// **'sin mínimo'**
  String get suppliesWarehouseNoMin;

  /// No description provided for @suppliesWarehouseLowBadge.
  ///
  /// In es, this message translates to:
  /// **'Bajo'**
  String get suppliesWarehouseLowBadge;

  /// No description provided for @suppliesWarehouseShoppingBtn.
  ///
  /// In es, this message translates to:
  /// **'Lista para comprar'**
  String get suppliesWarehouseShoppingBtn;

  /// No description provided for @supplyDetailWarehouseTitle.
  ///
  /// In es, this message translates to:
  /// **'En tu almacén'**
  String get supplyDetailWarehouseTitle;

  /// No description provided for @supplyDetailInStock.
  ///
  /// In es, this message translates to:
  /// **'Hay {qty} {unit}'**
  String supplyDetailInStock(String qty, String unit);

  /// No description provided for @supplyDetailMinStockLabel.
  ///
  /// In es, this message translates to:
  /// **'Avisar cuando queden'**
  String get supplyDetailMinStockLabel;

  /// No description provided for @supplyDetailCountBtn.
  ///
  /// In es, this message translates to:
  /// **'Contar lo que hay'**
  String get supplyDetailCountBtn;

  /// No description provided for @supplyDetailCapacityTitle.
  ///
  /// In es, this message translates to:
  /// **'Te alcanza para hornear'**
  String get supplyDetailCapacityTitle;

  /// No description provided for @supplyDetailCapacityBatches.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{0 tandas} =1{1 tanda} other{~{count} tandas}}'**
  String supplyDetailCapacityBatches(int count);

  /// No description provided for @supplyDetailMovementsTitle.
  ///
  /// In es, this message translates to:
  /// **'Movimientos del almacén'**
  String get supplyDetailMovementsTitle;

  /// No description provided for @supplyDetailMovementsEmpty.
  ///
  /// In es, this message translates to:
  /// **'Aún no hay entradas ni salidas registradas.'**
  String get supplyDetailMovementsEmpty;

  /// No description provided for @supplyDetailMovementRem.
  ///
  /// In es, this message translates to:
  /// **'{date} · quedan {qty} {unit}'**
  String supplyDetailMovementRem(String date, String qty, String unit);

  /// No description provided for @purchaseStockPreview.
  ///
  /// In es, this message translates to:
  /// **'+{added} {unit} al almacén · tendrás {total} {unit}'**
  String purchaseStockPreview(String added, String unit, String total);

  /// No description provided for @purchaseQueueProgress.
  ///
  /// In es, this message translates to:
  /// **'Compra {current} de {total}'**
  String purchaseQueueProgress(int current, int total);

  /// No description provided for @purchaseSavedNextSnack.
  ///
  /// In es, this message translates to:
  /// **'{name} anotado · sigue el próximo'**
  String purchaseSavedNextSnack(String name);

  /// No description provided for @shoppingListTitle.
  ///
  /// In es, this message translates to:
  /// **'Para comprar'**
  String get shoppingListTitle;

  /// No description provided for @shoppingListSubtitle.
  ///
  /// In es, this message translates to:
  /// **'Lo que está por debajo del mínimo'**
  String get shoppingListSubtitle;

  /// No description provided for @shoppingListEmptyTitle.
  ///
  /// In es, this message translates to:
  /// **'Tienes de todo'**
  String get shoppingListEmptyTitle;

  /// No description provided for @shoppingListEmptyBody.
  ///
  /// In es, this message translates to:
  /// **'Ningún insumo está por debajo del mínimo que marcaste.'**
  String get shoppingListEmptyBody;

  /// No description provided for @shoppingListNeedLine.
  ///
  /// In es, this message translates to:
  /// **'Hay {current} {unit} · mínimo {min}'**
  String shoppingListNeedLine(String current, String unit, String min);

  /// No description provided for @shoppingListSuggestedBuy.
  ///
  /// In es, this message translates to:
  /// **'Comprar ~{qty} {unit}'**
  String shoppingListSuggestedBuy(String qty, String unit);

  /// No description provided for @shoppingListEstimatedTotal.
  ///
  /// In es, this message translates to:
  /// **'Estimado para comprar'**
  String get shoppingListEstimatedTotal;

  /// No description provided for @shoppingListSelectedCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Marca lo que compraste} =1{Anotar 1 compra} other{Anotar {count} compras}}'**
  String shoppingListSelectedCount(int count);

  /// No description provided for @shoppingListTipBody.
  ///
  /// In es, this message translates to:
  /// **'La cantidad sugerida alcanza para 3 tandas de lo que más haces. Toca un ítem para marcarlo como comprado.'**
  String get shoppingListTipBody;

  /// No description provided for @shoppingListItemsCount.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 cosa} other{{count} cosas}}'**
  String shoppingListItemsCount(int count);

  /// No description provided for @shoppingListCheckedOfTotal.
  ///
  /// In es, this message translates to:
  /// **'{selected} de {total} marcados'**
  String shoppingListCheckedOfTotal(int selected, int total);

  /// No description provided for @shoppingListUnitPriceAt.
  ///
  /// In es, this message translates to:
  /// **'a {price} /{unit}'**
  String shoppingListUnitPriceAt(String price, String unit);

  /// No description provided for @shoppingListUnitPriceEach.
  ///
  /// In es, this message translates to:
  /// **'a {price} c/u'**
  String shoppingListUnitPriceEach(String price);

  /// No description provided for @shoppingListShareTooltip.
  ///
  /// In es, this message translates to:
  /// **'Copiar lista'**
  String get shoppingListShareTooltip;

  /// No description provided for @shoppingListCopiedSnack.
  ///
  /// In es, this message translates to:
  /// **'Lista copiada para pegar en WhatsApp'**
  String get shoppingListCopiedSnack;

  /// No description provided for @shoppingListShareHeader.
  ///
  /// In es, this message translates to:
  /// **'Lista para comprar:'**
  String get shoppingListShareHeader;

  /// No description provided for @stockCountTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Cuánto hay de {name}?'**
  String stockCountTitle(String name);

  /// No description provided for @stockCountSubtitle.
  ///
  /// In es, this message translates to:
  /// **'La app cree que hay {qty} {unit}'**
  String stockCountSubtitle(String qty, String unit);

  /// No description provided for @stockCountMeasuredLabel.
  ///
  /// In es, this message translates to:
  /// **'Contaste ahora'**
  String get stockCountMeasuredLabel;

  /// No description provided for @stockCountExactDiff.
  ///
  /// In es, this message translates to:
  /// **'Coincide exacto con la app'**
  String get stockCountExactDiff;

  /// No description provided for @stockCountMoreDiff.
  ///
  /// In es, this message translates to:
  /// **'+{diff} {unit} más que la app'**
  String stockCountMoreDiff(String diff, String unit);

  /// No description provided for @stockCountLessDiff.
  ///
  /// In es, this message translates to:
  /// **'−{diff} {unit} menos que la app'**
  String stockCountLessDiff(String diff, String unit);

  /// No description provided for @stockCountReasonTitle.
  ///
  /// In es, this message translates to:
  /// **'¿Por qué hay diferencia?'**
  String get stockCountReasonTitle;

  /// No description provided for @stockCountReasonError.
  ///
  /// In es, this message translates to:
  /// **'Me equivoqué al anotar'**
  String get stockCountReasonError;

  /// No description provided for @stockCountReasonSpoiled.
  ///
  /// In es, this message translates to:
  /// **'Se echó a perder o derramó'**
  String get stockCountReasonSpoiled;

  /// No description provided for @stockCountReasonHome.
  ///
  /// In es, this message translates to:
  /// **'Lo usé para otra cosa en casa'**
  String get stockCountReasonHome;

  /// No description provided for @stockCountLossImpactNote.
  ///
  /// In es, this message translates to:
  /// **'Esta pérdida equivale a ~{amount} CUP y se descontará de tu ganancia real.'**
  String stockCountLossImpactNote(String amount);

  /// No description provided for @stockCountSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Guardar conteo'**
  String get stockCountSaveCta;

  /// No description provided for @stockCountSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Almacén actualizado · {qty} {unit}'**
  String stockCountSavedSnack(String qty, String unit);

  /// No description provided for @bakeIngWarehouseTitle.
  ///
  /// In es, this message translates to:
  /// **'Sale del almacén'**
  String get bakeIngWarehouseTitle;

  /// No description provided for @bakeIngWarehouseLine.
  ///
  /// In es, this message translates to:
  /// **'−{deduct} {unit} · queda {after} {unit}'**
  String bakeIngWarehouseLine(String deduct, String unit, String after);

  /// No description provided for @bakeIngShortageTitle.
  ///
  /// In es, this message translates to:
  /// **'Te falta algo en almacén, pero puedes hornear'**
  String get bakeIngShortageTitle;

  /// No description provided for @bakeIngShortageLine.
  ///
  /// In es, this message translates to:
  /// **'{name}: te faltan {short} {unit}'**
  String bakeIngShortageLine(String name, String short, String unit);

  /// No description provided for @notifLowStockTitle.
  ///
  /// In es, this message translates to:
  /// **'Queda poco de {names}'**
  String notifLowStockTitle(String names);

  /// No description provided for @notifLowStockBody.
  ///
  /// In es, this message translates to:
  /// **'Toca para ver tu lista para comprar.'**
  String get notifLowStockBody;

  /// No description provided for @suppliesLowTitleSingle.
  ///
  /// In es, this message translates to:
  /// **'Queda poca {name}.'**
  String suppliesLowTitleSingle(String name);

  /// No description provided for @suppliesLowTitleMany.
  ///
  /// In es, this message translates to:
  /// **'Quedan pocos {count} insumos.'**
  String suppliesLowTitleMany(int count);

  /// No description provided for @suppliesLowSubBatches.
  ///
  /// In es, this message translates to:
  /// **'Te alcanza para {count, plural, =0{0 tandas} =1{1 tanda} other{{count} tandas}} de {product}.'**
  String suppliesLowSubBatches(int count, String product);

  /// No description provided for @suppliesLowActionBtn.
  ///
  /// In es, this message translates to:
  /// **'Ver lista para comprar'**
  String get suppliesLowActionBtn;

  /// No description provided for @suppliesRowLowStatus.
  ///
  /// In es, this message translates to:
  /// **'Queda poco'**
  String get suppliesRowLowStatus;

  /// No description provided for @suppliesRowLowWithBatches.
  ///
  /// In es, this message translates to:
  /// **'Queda poco · alcanza para {count}'**
  String suppliesRowLowWithBatches(int count);

  /// No description provided for @suppliesRowEnoughBatches.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =0{Alcanza para 0 tandas} =1{Alcanza para 1 tanda} other{Alcanza para {count} tandas}}'**
  String suppliesRowEnoughBatches(int count);

  /// No description provided for @suppliesRowUnused.
  ///
  /// In es, this message translates to:
  /// **'No lo usan tus recetas activas'**
  String get suppliesRowUnused;

  /// No description provided for @suppliesRowMinLabel.
  ///
  /// In es, this message translates to:
  /// **'mínimo {qty} {unit}'**
  String suppliesRowMinLabel(String qty, String unit);

  /// No description provided for @supplyDetailHeroLabel.
  ///
  /// In es, this message translates to:
  /// **'En el almacén'**
  String get supplyDetailHeroLabel;

  /// No description provided for @supplyDetailWorthOnly.
  ///
  /// In es, this message translates to:
  /// **'vale {amount} CUP'**
  String supplyDetailWorthOnly(String amount);

  /// No description provided for @supplyDetailEquivAndWorth.
  ///
  /// In es, this message translates to:
  /// **'≈ {qty} {unit} · vale {amount} CUP'**
  String supplyDetailEquivAndWorth(String qty, String unit, String amount);

  /// No description provided for @supplyDetailMinTitle.
  ///
  /// In es, this message translates to:
  /// **'Avísame con menos de'**
  String get supplyDetailMinTitle;

  /// No description provided for @supplyDetailMinHintUsage.
  ///
  /// In es, this message translates to:
  /// **'Una tanda de {product} usa {qty} {unit}'**
  String supplyDetailMinHintUsage(String product, String qty, String unit);

  /// No description provided for @supplyDetailMovementsHeader.
  ///
  /// In es, this message translates to:
  /// **'Entró y salió'**
  String get supplyDetailMovementsHeader;

  /// No description provided for @supplyDetailChipBatches.
  ///
  /// In es, this message translates to:
  /// **'{count, plural, =1{1 tanda} other{{count} tandas}} {product}'**
  String supplyDetailChipBatches(int count, String product);

  /// No description provided for @supplyDetailMovementLeft.
  ///
  /// In es, this message translates to:
  /// **'quedó {qty} {unit}'**
  String supplyDetailMovementLeft(String qty, String unit);

  /// No description provided for @recordBatchTitle.
  ///
  /// In es, this message translates to:
  /// **'Ya lo hice'**
  String get recordBatchTitle;

  /// No description provided for @recordBatchIntro.
  ///
  /// In es, this message translates to:
  /// **'Anota una tanda que ya horneaste sin usar el temporizador. Calculamos el costo con la receta y descontamos el almacén.'**
  String get recordBatchIntro;

  /// No description provided for @recordBatchGoodUnitsLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidades buenas'**
  String get recordBatchGoodUnitsLabel;

  /// No description provided for @recordBatchGoodUnitsHint.
  ///
  /// In es, this message translates to:
  /// **'La receta rinde {yield} · ajusta a lo que hiciste'**
  String recordBatchGoodUnitsHint(int yield);

  /// No description provided for @recordBatchDefectiveLabel.
  ///
  /// In es, this message translates to:
  /// **'Unidades defectuosas'**
  String get recordBatchDefectiveLabel;

  /// No description provided for @recordBatchDefectiveHint.
  ///
  /// In es, this message translates to:
  /// **'Opcional · no cuentan para vender'**
  String get recordBatchDefectiveHint;

  /// No description provided for @recordBatchCostTitle.
  ///
  /// In es, this message translates to:
  /// **'Costo de esta tanda'**
  String get recordBatchCostTitle;

  /// No description provided for @recordBatchTotalCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Total'**
  String get recordBatchTotalCostLabel;

  /// No description provided for @recordBatchUnitCostLabel.
  ///
  /// In es, this message translates to:
  /// **'Costo por unidad buena'**
  String get recordBatchUnitCostLabel;

  /// No description provided for @recordBatchScaleNote.
  ///
  /// In es, this message translates to:
  /// **'Escala ×{mult} · {units} hechas en total'**
  String recordBatchScaleNote(String mult, int units);

  /// No description provided for @recordBatchShortageTitle.
  ///
  /// In es, this message translates to:
  /// **'Te falta algo en almacén, pero puedes registrar'**
  String get recordBatchShortageTitle;

  /// No description provided for @recordBatchWarehouseTitle.
  ///
  /// In es, this message translates to:
  /// **'Sale del almacén'**
  String get recordBatchWarehouseTitle;

  /// No description provided for @recordBatchSaveCta.
  ///
  /// In es, this message translates to:
  /// **'Registrar tanda'**
  String get recordBatchSaveCta;

  /// No description provided for @recordBatchSavedSnack.
  ///
  /// In es, this message translates to:
  /// **'Tanda registrada. Ya puedes venderla.'**
  String get recordBatchSavedSnack;

  /// No description provided for @recordBatchCta.
  ///
  /// In es, this message translates to:
  /// **'Ya lo hice'**
  String get recordBatchCta;

  /// No description provided for @bakeSelectRecordBatchCta.
  ///
  /// In es, this message translates to:
  /// **'Ya lo hice sin temporizador'**
  String get bakeSelectRecordBatchCta;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
