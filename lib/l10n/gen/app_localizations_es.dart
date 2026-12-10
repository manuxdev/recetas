// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Spanish Castilian (`es`).
class AppLocalizationsEs extends AppLocalizations {
  AppLocalizationsEs([String locale = 'es']) : super(locale);

  @override
  String get appTitle => 'Recetas';

  @override
  String get tabHome => 'Inicio';

  @override
  String get tabBatches => 'Tandas';

  @override
  String get tabSales => 'Ventas';

  @override
  String get tabRecipes => 'Recetas';

  @override
  String get tabSupplies => 'Insumos';

  @override
  String get actionBake => 'Hornear';

  @override
  String get actionSell => 'Vender';

  @override
  String get actionDeliver => 'Llevar';

  @override
  String get actionBought => 'Compré';

  @override
  String get actionSave => 'Guardar';

  @override
  String get actionCancel => 'Cancelar';

  @override
  String get actionNotNow => 'Ahora no';

  @override
  String get actionConfirmDelete => 'Sí, borrar';

  @override
  String get actionKeepIt => 'No, dejarla';

  @override
  String get actionUndo => 'Deshacer';

  @override
  String get actionClose => 'Cerrar';

  @override
  String get actionDelete => 'Borrar';

  @override
  String get actionDone => 'Listo';

  @override
  String get actionBack => 'Atrás';

  @override
  String get actionDismiss => 'Descartar';

  @override
  String get actionIncrease => 'Más';

  @override
  String get actionDecrease => 'Menos';

  @override
  String get actionAddFiveMin => '+5 min';

  @override
  String get actionAddTwoMin => 'Le falta · +2 min';

  @override
  String get actionFinishNow => 'Ya está';

  @override
  String get actionReview => 'Revisar';

  @override
  String get actionReviewNow => 'Revisar ahora';

  @override
  String get actionRestore => 'Volver a mostrar';

  @override
  String get actionViewComponents => 'Ver componentes';

  @override
  String get actionChangeBatch => 'Cambiar tanda';

  @override
  String get actionContinue => 'Seguir';

  @override
  String get actionMinimize => 'Minimizar';

  @override
  String get unitShort => 'u';

  @override
  String get perUnitSuffix => 'c/u';

  @override
  String unitsShortCount(int count) {
    return '$count u';
  }

  @override
  String unitsLeftAtHome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Quedan $count en casa',
      one: 'Queda 1 en casa',
      zero: 'Sin unidades en casa',
    );
    return '$_temp0';
  }

  @override
  String usdRateCaption(String usd, String rate, String date) {
    return '$usd · tasa $rate del $date';
  }

  @override
  String get moneySpent => 'Gasté';

  @override
  String get moneyReceived => 'Me entró';

  @override
  String get moneyProfit => 'Gané';

  @override
  String get moneyRealProfit => 'Ganancia real';

  @override
  String get moneyPocket => 'Bolsillo';

  @override
  String get periodWeek => 'Semana';

  @override
  String get periodMonth => 'Mes';

  @override
  String get ratingBad => 'Salió mal';

  @override
  String get ratingWeak => 'Flojo';

  @override
  String get ratingNormal => 'Normal';

  @override
  String get ratingGood => 'Salió bien';

  @override
  String get ratingGreat => '¡Riquísimo!';

  @override
  String get timerDoneTitle => '¡Listo!';

  @override
  String get timerDoneSubtitle => 'Revisa cómo salió la tanda';

  @override
  String get emptyHomeTitle => 'Todavía no horneaste nada';

  @override
  String get emptyHomeBody =>
      'Cuando hagas tu primera tanda, aquí verás cuánto te costó y cuánto ganaste.';

  @override
  String get emptyHomeCta => 'Hornear la primera';

  @override
  String get emptyBatchesTitle => 'El horno está frío';

  @override
  String get emptyBatchesBody =>
      'Cada vez que hornees, la tanda aparecerá aquí con su costo, cómo salió y cuánto te dejó.';

  @override
  String get emptyBatchesCta => 'Hornear la primera';

  @override
  String get emptySalesTitle => 'Todavía no vendiste';

  @override
  String get emptySalesBody =>
      'Anota cada venta o entrega y verás cuánto te entra y cuánto ganas.';

  @override
  String get emptySalesCta => 'Anotar una venta';

  @override
  String get emptyRecipesTitle => 'Todavía no tienes recetas';

  @override
  String get emptyRecipesBody =>
      'Agrega tus productos con sus ingredientes y rendimiento para calcular cada tanda.';

  @override
  String get emptyRecipesCta => 'Crear primera receta';

  @override
  String get emptySuppliesTitle => 'Todavía no tienes insumos';

  @override
  String get emptySuppliesBody =>
      'Anota tus compras de harina, aceite o azúcar para seguir sus precios reales.';

  @override
  String get emptySuppliesCta => 'Anotar primera compra';

  @override
  String get settingsTheme => 'Tema';

  @override
  String get themeSystem => 'Automático';

  @override
  String get themeLight => 'Claro';

  @override
  String get themeDark => 'Oscuro';

  @override
  String get settingsLanguage => 'Idioma';

  @override
  String get settingsHapticsTitle => 'Vibración al tocar';

  @override
  String get settingsHapticsSub =>
      'Toque suave al presionar botones y tarjetas';

  @override
  String get languageSystem => 'Automático';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get welcomeTagCost => 'Te cuesta';

  @override
  String get welcomeTagCostSample => '36 c/u';

  @override
  String get welcomeTagProfit => 'Ganancia real';

  @override
  String get welcomeTagProfitSample => '+4.850';

  @override
  String get welcomeTagOwed => 'Por cobrar';

  @override
  String get welcomeTagOwedSample => '1.800';

  @override
  String get welcomeHeadline => '¿Gané plata\ncon lo que horneo?';

  @override
  String get welcomeBody =>
      'Anota lo que compras, horneas y vendes. La app te dice cuánto te cuesta cada uno y cuánto te queda de verdad.';

  @override
  String get welcomeStartPrimary => 'Empezar con mi primera receta';

  @override
  String get welcomeSeeHowItWorks => 'Ver cómo funciona la app';

  @override
  String get guideNext => 'Siguiente';

  @override
  String get guideSkip => 'Saltar';

  @override
  String get guideDone => 'Listo';

  @override
  String get guideWelcomeTitle => '¡Listo! Ya conoces Recetas';

  @override
  String get guideWelcomeBody =>
      'Recorriste Inicio, hornear, ventas, recetas, insumos y lugares. Borramos el ejemplo: ahora la app queda para tu panadería de verdad. Si quieres repetir un flujo, está en Ajustes → Guía.';

  @override
  String get guideWelcomePrimary => 'Empezar con mi panadería';

  @override
  String get guideLoadingTitle => 'Preparando la guía…';

  @override
  String get guideLoadingBody =>
      'Esperamos a que cargue la pantalla para señalar cada control con calma.';

  @override
  String get guideSkipConfirmTitle => '¿Salir de la guía?';

  @override
  String get guideSkipConfirmBody =>
      'Al saltar cierras el recorrido. Puedes borrar los datos de ejemplo o dejarlos para explorar la app.';

  @override
  String get guideSkipConfirmClean => 'Borrar ejemplo y salir';

  @override
  String get guideSkipConfirmKeepSample => 'Salir y dejar el ejemplo';

  @override
  String get guideLoadSampleTitle => '¿Cargar datos de ejemplo?';

  @override
  String get guideLoadSampleBody =>
      'Tu app está vacía. Cargamos un ejemplo temporal solo para la guía. Al terminar (o al borrar el ejemplo) se limpia; tus datos futuros no se mezclan con esto.';

  @override
  String get guideLoadSampleConfirm => 'Cargar ejemplo';

  @override
  String get guideSettingsTitle => 'Guía de la app';

  @override
  String get guideSettingsSub =>
      'Recorre Inicio, hornear, ventas, recetas e insumos';

  @override
  String get guideSettingsSection => 'Guía';

  @override
  String get guideHubTitle => 'Guía';

  @override
  String get guideHubBody =>
      'Elige un flujo para verlo paso a paso sobre la app.';

  @override
  String get guideFlowHomeTitle => 'Inicio';

  @override
  String get guideFlowHomeSub => 'Ganancia, bolsillo, calle y acciones rápidas';

  @override
  String get guideFlowBakeTitle => 'Hornear';

  @override
  String get guideFlowBakeSub => 'Tandas en el horno, revisión y botón Hornear';

  @override
  String get guideFlowSalesTitle => 'Ventas y cobros';

  @override
  String get guideFlowSalesSub => 'Vender, llevar, cuadrar y puntos de venta';

  @override
  String get guideFlowRecipesTitle => 'Recetas';

  @override
  String get guideFlowRecipesSub =>
      'Productos, costo por unidad y nueva receta';

  @override
  String get guideFlowSuppliesTitle => 'Insumos y almacén';

  @override
  String get guideFlowSuppliesSub => 'Precios, stock y compras';

  @override
  String get guideFlowPlacesTitle => 'Puntos de venta';

  @override
  String get guideFlowPlacesSub => 'Lo que hay en la calle y lo por cobrar';

  @override
  String get guideFlowComingSoon => 'Disponible en una próxima versión';

  @override
  String get guideFlowComingSoonBadge => 'Próximamente';

  @override
  String get guideHomeProfitTitle => 'Ganancia real';

  @override
  String get guideHomeProfitBody =>
      'Aquí ves cuánto te quedó de verdad con lo que vendiste o perdiste en el período.';

  @override
  String get guideHomePocketTitle => 'En el bolsillo';

  @override
  String get guideHomePocketBody =>
      'Resta lo que gastaste comprando insumos en el período. Puede bajar si estás abasteciendo el almacén.';

  @override
  String get guideHomeOnStreetTitle => 'En la calle';

  @override
  String get guideHomeOnStreetBody =>
      'Unidades que dejaste en puntos de venta y todavía no cuadraste.';

  @override
  String get guideHomeToCollectTitle => 'Por cobrar';

  @override
  String get guideHomeToCollectBody =>
      'Dinero que te deben en los puntos. Toca para ir a cuadrar.';

  @override
  String get guideHomeQuickActionsTitle => 'Atajos del día';

  @override
  String get guideHomeQuickActionsBody =>
      'Hornear, vender, llevar a un punto o anotar una compra sin salir de Inicio.';

  @override
  String get guideHomeAlertsTitle => 'Avisos';

  @override
  String get guideHomeAlertsBody =>
      'La campana junta frescura, cobros y tips para que no se te pase nada.';

  @override
  String get guideHomeSettingsTitle => 'Ajustes';

  @override
  String get guideHomeSettingsBody =>
      'Tasa del dólar, tema, idioma y esta guía cuando quieras repetirla.';

  @override
  String get guideBakeHeaderTitle => 'Tandas';

  @override
  String get guideBakeHeaderBody =>
      'Aquí ves lo que está en el horno, lo que falta revisar y lo terminado.';

  @override
  String get guideBakeListTitle => 'Por urgencia';

  @override
  String get guideBakeListBody =>
      'Primero el horno, luego calidad y al final las tandas listas para vender.';

  @override
  String get guideBakeFabTitle => 'Hornear';

  @override
  String get guideBakeFabBody =>
      'Empieza una tanda nueva: eliges la receta, escalas e ingredientes y enciendes el horno.';

  @override
  String get guideSalesHeaderTitle => 'Ventas';

  @override
  String get guideSalesHeaderBody =>
      'Resumen de lo vendido hoy o en la semana.';

  @override
  String get guideSalesActionsTitle => 'Movimientos del día';

  @override
  String get guideSalesActionsBody =>
      'Vender en casa, llevar a un punto, cuadrar cobros, venta mixta o anotar pérdida.';

  @override
  String get guideSalesPlacesTitle => 'Puntos de venta';

  @override
  String get guideSalesPlacesBody =>
      'Cuánto hay en la calle y cuánto te deben. Toca para ver cada lugar.';

  @override
  String get guideSalesFabTitle => 'Vender';

  @override
  String get guideSalesFabBody =>
      'Venta rápida: descuenta del stock de casa y anota el cobro al instante.';

  @override
  String get guideRecipesHeaderTitle => 'Recetas';

  @override
  String get guideRecipesHeaderBody =>
      'Tus productos con costo de hoy. La calculadora ayuda a fijar precio.';

  @override
  String get guideRecipesListTitle => 'Libro de recetas';

  @override
  String get guideRecipesListBody =>
      'Cada tarjeta muestra costo y ganancia por unidad. Entra para ver versiones e ingredientes.';

  @override
  String get guideRecipesFabTitle => 'Nueva receta';

  @override
  String get guideRecipesFabBody =>
      'Crea un producto con ingredientes, etapas y rendimiento esperado.';

  @override
  String get guideSuppliesHeaderTitle => 'Insumos';

  @override
  String get guideSuppliesHeaderBody =>
      'Harina, mantequilla y todo lo que compras para hornear.';

  @override
  String get guideSuppliesModeTitle => 'Precios o almacén';

  @override
  String get guideSuppliesModeBody =>
      'Precios mira costos; Almacén mira cuánto te queda y avisos de stock bajo.';

  @override
  String get guideSuppliesListTitle => 'Tu lista';

  @override
  String get guideSuppliesListBody =>
      'Toca un insumo para ver compras, equivalencias y movimientos.';

  @override
  String get guideSuppliesFabTitle => 'Compré';

  @override
  String get guideSuppliesFabBody =>
      'Anota una compra: actualiza precio y suma al almacén.';

  @override
  String get guidePlacesHeaderTitle => 'Lugares';

  @override
  String get guidePlacesHeaderBody =>
      'Cada punto donde dejas mercancía: frescura, stock y cobros.';

  @override
  String get guidePlacesListTitle => 'Tus puntos';

  @override
  String get guidePlacesListBody =>
      'Entra a un lugar para llevar, cuadrar o traer de vuelta.';

  @override
  String get guidePlacesFabTitle => 'Llevar';

  @override
  String get guidePlacesFabBody =>
      'Saca unidades de casa hacia un punto de venta.';

  @override
  String get guideBakeSelectProductsTitle => 'Elige qué hornear';

  @override
  String get guideBakeSelectProductsBody =>
      'Toca el producto que vas a preparar. Debajo ves cuántas unidades te quedan en casa.';

  @override
  String get guideBakeSelectVersionTitle => 'Versión de la receta';

  @override
  String get guideBakeSelectVersionBody =>
      'Cada versión tiene su costo y su puntuación. La marcada como mejor sale seleccionada.';

  @override
  String get guideBakeSelectContinueTitle => 'Continuar';

  @override
  String get guideBakeSelectContinueBody =>
      'Con la versión elegida pasas a ajustar ingredientes y cantidades.';

  @override
  String get guideBakeIngScaleTitle => 'Cuánto vas a hacer';

  @override
  String get guideBakeIngScaleBody =>
      'Elige la mitad, una tanda, una y media o el doble. Las cantidades se ajustan solas.';

  @override
  String get guideBakeIngLineTitle => 'Precio de cada insumo';

  @override
  String get guideBakeIngLineBody =>
      'Toca el precio para cambiarlo si hoy lo compraste distinto. El costo se recalcula al momento.';

  @override
  String get guideBakeIngCostTitle => 'Costo en vivo';

  @override
  String get guideBakeIngCostBody =>
      'Aquí ves cuánto te cuesta la tanda y cuánto sale cada unidad, más o menos.';

  @override
  String get guideBakeIngContinueTitle => 'Seguir al horno';

  @override
  String get guideBakeIngContinueBody =>
      'Cuando los precios estén bien, pasa al último paso: unidades y horno.';

  @override
  String get guideBakeOvenYieldTitle => 'Unidades esperadas';

  @override
  String get guideBakeOvenYieldBody =>
      'Cuenta cuántas piezas crees que van a salir. Con eso se calcula el costo por unidad.';

  @override
  String get guideBakeOvenStagesTitle => 'Etapas del horno';

  @override
  String get guideBakeOvenStagesBody =>
      'Ajusta los minutos de cada etapa. El temporizador las sigue una por una.';

  @override
  String get guideBakeOvenExtrasTitle => 'Gastos extra';

  @override
  String get guideBakeOvenExtrasBody =>
      'Suma gas, luz, bolsas u otros gastos para que el costo sea el real.';

  @override
  String get guideBakeOvenStartTitle => 'Meter al horno';

  @override
  String get guideBakeOvenStartBody =>
      'Empieza la tanda y activa el temporizador. Te avisamos cuando toque sacarla.';

  @override
  String get guideQuickSaleProductTitle => 'Qué vendes';

  @override
  String get guideQuickSaleProductBody =>
      'Elige el producto. Debajo ves cuántas unidades tienes en casa.';

  @override
  String get guideQuickSaleQtyTitle => 'Cuántas unidades';

  @override
  String get guideQuickSaleQtyBody =>
      'Usa más o menos, o toca el número para escribirlo.';

  @override
  String get guideQuickSalePayTitle => 'Guardar la venta';

  @override
  String get guideQuickSalePayBody =>
      'Anota el cobro y descuenta del stock de casa. Puedes deshacerlo al instante.';

  @override
  String get guideDeliverPlaceTitle => 'A dónde llevas';

  @override
  String get guideDeliverPlaceBody =>
      'Elige el punto de venta. Cada lugar tiene sus propios precios.';

  @override
  String get guideDeliverProductsTitle => 'Qué llevas';

  @override
  String get guideDeliverProductsBody =>
      'Pon cuántas unidades de cada producto dejas y ajusta el precio si hace falta.';

  @override
  String get guideDeliverConfirmTitle => 'Confirmar entrega';

  @override
  String get guideDeliverConfirmBody =>
      'Registra lo que dejaste. Pasa a «En la calle» hasta que cuadres.';

  @override
  String get guideProductVersionsTitle => 'Versiones';

  @override
  String get guideProductVersionsBody =>
      'Cada receta puede tener varias versiones. Toca una para verla o compáralas entre sí.';

  @override
  String get guideProductBakeCtaTitle => 'Hornear este producto';

  @override
  String get guideProductBakeCtaBody =>
      'Empieza una tanda con la mejor versión. Si no hay receta, aquí creas la primera.';

  @override
  String get guidePurchaseQtyTitle => 'Cuánto compraste';

  @override
  String get guidePurchaseQtyBody =>
      'Usa más o menos, o toca el número para escribir la cantidad.';

  @override
  String get guidePurchaseTotalTitle => 'Total pagado';

  @override
  String get guidePurchaseTotalBody =>
      'Escribe cuánto pagaste en total. Con eso sacamos el precio por unidad.';

  @override
  String get guidePurchaseSaveTitle => 'Guardar compra';

  @override
  String get guidePurchaseSaveBody =>
      'Suma el insumo al almacén y actualiza el costo de tus recetas.';

  @override
  String get guidePlaceDetailStockTitle => 'Lo que hay ahora';

  @override
  String get guidePlaceDetailStockBody =>
      'Unidades que tienes en este punto y qué tan frescas están.';

  @override
  String get guidePlaceDetailActionsTitle => 'Acciones del lugar';

  @override
  String get guidePlaceDetailActionsBody =>
      'Cuadra los cobros, lleva más mercancía o trae de vuelta lo que no se vendió.';

  @override
  String get homeGreetingMorning => 'Buen día';

  @override
  String get homeGreetingAfternoon => 'Buenas tardes';

  @override
  String get homeGreetingEvening => 'Buenas noches';

  @override
  String get homeQuestionTitle => '¿Gané plata?';

  @override
  String get homeSampleBanner => 'Viendo datos de ejemplo';

  @override
  String get homeClearSample => 'Borrar ejemplo';

  @override
  String get homeClearSampleConfirmTitle => '¿Borrar los datos de ejemplo?';

  @override
  String get homeClearSampleConfirmBody =>
      'Se limpiarán las recetas, tandas, ventas y compras de prueba para empezar con tus propios datos.';

  @override
  String get homeSampleCleared => 'Datos de ejemplo borrados';

  @override
  String get homeOnStreetLabel => 'En la calle';

  @override
  String get homeToCollectLabel => 'Por cobrar';

  @override
  String homeOvenStagePrefix(String stage) {
    return 'En el horno · $stage';
  }

  @override
  String homeHeroSummary(String usd, int batches, int sold) {
    String _temp0 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches tandas',
      one: '1 tanda',
    );
    return '$usd · $_temp0, $sold vendidas';
  }

  @override
  String get homePocketNoteStock =>
      'Compraste insumos para próximas tandas. No es pérdida.';

  @override
  String get homePocketNoteLoss =>
      'Esta semana vendiste por debajo de lo que costaron algunas tandas.';

  @override
  String get homePocketNoteHealthy =>
      'Después de pagar las compras del período, te quedó esto.';

  @override
  String get homePocketExplainTitle => 'Ganancia real vs. Bolsillo';

  @override
  String get homePocketExplainBody =>
      'Ganancia real resta solo lo que costaron las unidades que vendiste o perdiste.\n\nBolsillo resta toda la plata que gastaste comprando insumos en el período. Puede ser negativo si compraste harina para varias tandas futuras.';

  @override
  String get homeBeforeBakeTitle => 'Antes de hornear';

  @override
  String get homeSetupSuppliesTitle => 'Anotar tus insumos y compras';

  @override
  String get homeSetupSuppliesSub =>
      'Harina, manteca, azúcar y huevos con su precio';

  @override
  String get homeSetupRecipesTitle => 'Cargar tus recetas';

  @override
  String get homeSetupRecipesSub =>
      'Ingredientes y cuántas unidades rinde cada tanda';

  @override
  String get homeComingSoon =>
      'Disponible en la próxima fase (Ventas y Compras)';

  @override
  String get batchesFilterAll => 'Todas';

  @override
  String get batchesSectionOven => 'En el horno';

  @override
  String get batchesSectionReview => 'Falta revisar';

  @override
  String get batchesSectionDone => 'Terminadas';

  @override
  String batchesFinishedAgo(int minutes, int expected) {
    return 'Salió hace $minutes min · esperabas $expected';
  }

  @override
  String batchesRowSummary(int good, String unitCost) {
    return '$good buenas · $unitCost CUP c/u';
  }

  @override
  String get batchesStatusSoldOut => 'Vendida';

  @override
  String batchesStatusAtHome(int count) {
    return '$count en casa';
  }

  @override
  String get batchesNoFilterMatches =>
      'No hay tandas de este producto todavía.';

  @override
  String bakeStepIndicator(int step, int total) {
    return 'Hornear · paso $step de $total';
  }

  @override
  String get bakeSelectTitle => '¿Qué vas a hornear?';

  @override
  String bakeSelectVersionsTitle(String product) {
    return 'Versiones de $product';
  }

  @override
  String get bakeSelectEmptyTitle => 'Todavía no tienes recetas';

  @override
  String get bakeSelectEmptyBody =>
      'Agrega tu primer producto con ingredientes y rendimiento para poder hornear.';

  @override
  String get bakeVersionBestBadge => 'Mejor';

  @override
  String bakeVersionBatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tandas',
      one: '1 tanda',
      zero: 'Sin tandas',
    );
    return '$_temp0';
  }

  @override
  String bakeVersionLastMissed(String note) {
    return 'La última vez faltó: $note';
  }

  @override
  String bakeContinueWithVersion(String version) {
    return 'Seguir con $version';
  }

  @override
  String get bakeIngredientsTitle => 'Ingredientes';

  @override
  String bakeBatchSubtitle(String product, String version, int number) {
    return '$product · $version · Tanda $number';
  }

  @override
  String get bakeMultiplierHalf => '×½';

  @override
  String get bakeMultiplierOne => '×1';

  @override
  String get bakeMultiplierOneHalf => '×1½';

  @override
  String get bakeMultiplierDouble => '×2';

  @override
  String get bakePricesHint =>
      'Precios de tu última compra. Toca uno si cambió.';

  @override
  String get bakeAddExtraIngredient => 'Agregar ingrediente solo esta vez';

  @override
  String get bakeExtraIngredientName => 'Nombre del ingrediente';

  @override
  String get bakeExtraIngredientHint => 'Ej. Ralladura de limón';

  @override
  String get bakeExtraIngredientCostTitle => 'Costo para esta tanda';

  @override
  String get bakeIngredientsCostLabel => 'Costo de ingredientes';

  @override
  String bakeApproxUnitCost(String unitCost) {
    return '≈ $unitCost CUP c/u';
  }

  @override
  String bakePriceModalTitle(String supply) {
    return 'Precio de $supply';
  }

  @override
  String bakePriceModalSuffix(String unit) {
    return 'CUP por $unit';
  }

  @override
  String bakePriceSame(String price) {
    return 'Igual que antes ($price CUP)';
  }

  @override
  String bakePriceUp(int pct, String price) {
    return 'Subió $pct% (antes $price CUP)';
  }

  @override
  String bakePriceDown(int pct, String price) {
    return 'Bajó $pct% (antes $price CUP)';
  }

  @override
  String get bakeOvenTitle => 'Horneado y gastos';

  @override
  String get bakeExpectedUnitsLabel => '¿Cuántas van a salir?';

  @override
  String bakeExpectedUnitsHint(int count) {
    return 'La receta rinde $count';
  }

  @override
  String get bakeOvenSectionTitle => 'Horno';

  @override
  String bakeOvenSameAsBatch(int number) {
    return 'Igual que la tanda $number';
  }

  @override
  String get bakeMinutesShort => 'min';

  @override
  String get bakeExtrasTitle => 'Otros gastos';

  @override
  String get bakeExtraGas => 'Gas';

  @override
  String get bakeExtraPower => 'Luz';

  @override
  String get bakeExtraBags => 'Bolsas';

  @override
  String get bakeExtraTransport => 'Transporte';

  @override
  String get bakeExtraOther => 'Otro';

  @override
  String get bakeExtraOtherTitle => 'Otro gasto';

  @override
  String get bakeExtraOtherHint => 'Ej. Bandejas';

  @override
  String get bakeSummaryIngredients => 'Ingredientes';

  @override
  String get bakeSummaryExtras => 'Otros gastos';

  @override
  String get bakeSummaryTotal => 'Costo de la tanda';

  @override
  String bakeSummaryPerUnitLabel(int count) {
    return 'Por unidad, si salen $count';
  }

  @override
  String bakeStartOvenCta(int minutes) {
    return 'Meter al horno · $minutes min';
  }

  @override
  String get bakeAlarmNote => 'Suena aunque cierres la app';

  @override
  String timerStagePill(int current, int total, String name) {
    return 'Etapa $current de $total · $name';
  }

  @override
  String timerNextStagePrefix(String name, int minutes) {
    return 'Luego: $name ($minutes min)';
  }

  @override
  String get timerLastStageHint => 'Última etapa del horneado';

  @override
  String timerAddedMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String get timerBackgroundNotice => 'Puedes salir: te avisamos al terminar';

  @override
  String get timerCancelCta => 'Cancelar tanda';

  @override
  String get timerCancelConfirmTitle => '¿Cancelar esta tanda?';

  @override
  String timerCancelConfirmBody(String batch) {
    return 'Se borra la tanda $batch y los insumos vuelven al almacén porque no se usaron.';
  }

  @override
  String get timerCancelConfirm => 'Sí, cancelar';

  @override
  String get timerCancelKeep => 'Seguir horneando';

  @override
  String get timerCancelledSnack =>
      'Tanda cancelada. Los insumos volvieron al almacén.';

  @override
  String get timerPausedNotice => 'En pausa: no te avisamos hasta que sigas';

  @override
  String get timerPausedLabel => 'En pausa';

  @override
  String get actionPauseTimer => 'Pausar';

  @override
  String get actionResumeTimer => 'Seguir';

  @override
  String get timerFinishedHeadline => '¡Listo!';

  @override
  String timerFinishedBody(int number) {
    return 'Sácalos del horno y revisa cómo salió la tanda $number';
  }

  @override
  String get qcTitle => '¿Cómo salió?';

  @override
  String get qcGoodLabel => 'Buenas';

  @override
  String get qcGoodHint => 'Salieron bien';

  @override
  String get qcDefectiveLabel => 'Defectuosas';

  @override
  String get qcDefectiveHint => 'Rotas o feas';

  @override
  String qcUnitCostSummary(int made, String unitCost) {
    return 'Hechas $made · costo real: $unitCost CUP c/u';
  }

  @override
  String get qcRatingTitle => '¿Qué tal quedaron?';

  @override
  String get qcLikedTitle => 'Gustó';

  @override
  String get qcMissedTitle => 'Faltó';

  @override
  String get qcChipTexture => 'Textura';

  @override
  String get qcChipFlavor => 'Sabor';

  @override
  String get qcChipGolden => 'Dorado';

  @override
  String get qcChipSize => 'Tamaño';

  @override
  String get qcChipSugar => 'Azúcar';

  @override
  String get qcChipOven => 'Horno';

  @override
  String get qcChipTime => 'Tiempo';

  @override
  String get qcChipSalt => 'Sal';

  @override
  String get qcNextTryTitle => 'La próxima vez probar…';

  @override
  String get qcNextTryHint => 'Ej: 20 g más de azúcar';

  @override
  String get qcSugSugar => 'más azúcar';

  @override
  String get qcSugOven => 'horno más fuerte';

  @override
  String get qcSugTime => 'más tiempo';

  @override
  String get qcSugSalt => 'una pizca de sal';

  @override
  String get qcVoiceTitle => 'Nota de voz';

  @override
  String get qcVoiceIdle => 'Cuéntalo con tu voz';

  @override
  String get qcVoiceStop => 'Parar grabación';

  @override
  String get qcVoicePlay => 'Escuchar nota';

  @override
  String get qcPhotoTitle => 'Foto';

  @override
  String get qcPhotoTake => 'Sacar foto';

  @override
  String qcPhotoCaption(int number) {
    return 'Foto de la tanda $number';
  }

  @override
  String get qcPhotoRemove => 'Quitar foto';

  @override
  String qcSaveAndClone(String nextCode, String note) {
    return 'Guardar y crear $nextCode · $note';
  }

  @override
  String qcClonedSnack(String code) {
    return 'Guardado y creada versión $code';
  }

  @override
  String get saleTitle => 'Vender';

  @override
  String saleSubtitleHome(String time) {
    return 'En casa · hoy $time';
  }

  @override
  String saleAtHomeChip(int count) {
    return '$count en casa';
  }

  @override
  String get saleHowMany => '¿Cuántos?';

  @override
  String saleOversellWarningTitle(int count) {
    return 'Solo tienes $count en casa.';
  }

  @override
  String get saleOversellWarningBody =>
      '¿Hiciste una tanda sin anotar o vendiste de un lugar?';

  @override
  String saleOversellLower(int count) {
    return 'Bajar a $count';
  }

  @override
  String get saleOversellForce => 'Vender igual';

  @override
  String get saleFromBatchesPrefix => 'Sale de ';

  @override
  String get saleNoBatchSelected => 'Sin tanda terminada';

  @override
  String saleUnbackedUnits(int count) {
    return '$count sin tanda';
  }

  @override
  String get saleChangeBatchTitle => '¿De qué tanda sale primero?';

  @override
  String get saleChangeBatchAuto => 'Automático (la más vieja)';

  @override
  String get salePriceLabel => 'Precio';

  @override
  String get saleModePerUnit => 'Por unidad';

  @override
  String get saleModeTotal => 'Total';

  @override
  String get salePerUnitInputSuffix => 'CUP c/u';

  @override
  String get saleTotalInputSuffix => 'CUP en total';

  @override
  String get saleKeypadPerUnitTitle => '¿A cuánto cada uno?';

  @override
  String get saleKeypadTotalTitle => '¿Cuánto te dieron en total?';

  @override
  String saleMathPerUnit(int units, String unitPrice, String total) {
    return '$units × $unitPrice = $total CUP';
  }

  @override
  String saleMathTotal(String total, int units, String unitPrice) {
    return '$total ÷ $units = $unitPrice CUP c/u';
  }

  @override
  String get saleHowPaid => '¿Cómo te pagó?';

  @override
  String get salePayCash => 'Efectivo';

  @override
  String get salePayTransfer => 'Transferencia';

  @override
  String get saleMoneyIn => 'Te entra';

  @override
  String saleProfitGain(String amount) {
    return 'ganas $amount';
  }

  @override
  String saleProfitLoss(String amount) {
    return 'pierdes $amount';
  }

  @override
  String get saleSaveCta => 'Guardar venta';

  @override
  String saleSavedSnack(String amount) {
    return 'Venta guardada · $amount CUP';
  }

  @override
  String get saleNoCompletedTitle => 'Necesitas una tanda terminada';

  @override
  String get saleNoCompletedBody =>
      'Hornea y revisa al menos una tanda antes de anotar ventas.';

  @override
  String get deliverTitle => 'Llevar a un lugar';

  @override
  String get deliverWhereLabel => '¿A dónde?';

  @override
  String get deliverWhatLabel => '¿Qué llevas?';

  @override
  String get deliverNoStockTitle => 'No hay nada en casa para llevar';

  @override
  String get deliverNoStockBody =>
      'Cuando tengas unidades en casa, aquí eliges cuántas dejas en el lugar.';

  @override
  String get deliverNoStockCta => 'Hornear';

  @override
  String deliverRowSubtitle(int home, String price) {
    return '$home en casa · $price c/u allá';
  }

  @override
  String deliverPriceEditTitle(String product) {
    return 'Precio de $product allá';
  }

  @override
  String get deliverPriceNote =>
      'Precio de este lugar. Toca una fila si quieres cambiarlo para esta entrega.';

  @override
  String deliverSuggestionAction(int count, String product) {
    return 'Llevar $count $product';
  }

  @override
  String deliverSuggestionCopy(int sold, int delivered, int suggested) {
    return 'La última vez vendió $sold de $delivered. Sugerimos llevar $suggested.';
  }

  @override
  String get deliverIfAllSold => 'Si vende todo';

  @override
  String get deliverPayOnDelivery => 'Te paga hoy al entregar';

  @override
  String get deliverPayOnSettle => 'Cobras al cuadrar';

  @override
  String deliverConfirmCta(int count) {
    return 'Llevar $count u';
  }

  @override
  String deliverDoneHeadline(int count, String place) {
    return 'Llevaste $count u a $place';
  }

  @override
  String get deliverReminderNote => 'En 3 días te recordamos pasar a cuadrar';

  @override
  String deliverPlaceSubEmpty(String pay) {
    return '$pay · no tiene nada';
  }

  @override
  String deliverPlaceSubUnits(String pay, int count) {
    return '$pay · tiene $count u';
  }

  @override
  String get settleTitle => 'Cuadre';

  @override
  String settleSubtitleDays(String place, int days) {
    return '$place · llevaste hace $days días';
  }

  @override
  String settleSubtitleNew(String place) {
    return '$place · saldo pendiente';
  }

  @override
  String settleRowMeta(int count, String price) {
    return 'llevaste $count · $price c/u';
  }

  @override
  String get settleSoldLabel => 'Vendidas';

  @override
  String get settleLostLabel => 'Se perdieron';

  @override
  String get settleLeftLabel => 'Quedan allá';

  @override
  String get settleExpectedLabel => 'Te tienen que dar';

  @override
  String settleIncludesPriorOwed(String amount) {
    return 'Incluye $amount CUP pendientes de antes';
  }

  @override
  String get settleReceivedQuestion => '¿Cuánto te dieron?';

  @override
  String get settleDiffExact => 'Justo, cuadra';

  @override
  String settleDiffLess(String amount) {
    return 'Te dieron $amount menos';
  }

  @override
  String settleDiffMore(String amount) {
    return 'Te dieron $amount de más';
  }

  @override
  String settleSuggestionText(
    int sold,
    int delivered,
    String product,
    int suggested,
  ) {
    return 'Vendió $sold de $delivered $product. La próxima lleva $suggested.';
  }

  @override
  String settleRestockCta(int count) {
    return 'Volver a llevar $count';
  }

  @override
  String settleCloseCta(int count) {
    return 'Cerrar cuadre · $count quedan allá';
  }

  @override
  String settleSavedSnack(String place) {
    return 'Cuadre guardado · $place';
  }

  @override
  String get settleNothingOpenTitle => 'Todo está cuadrado';

  @override
  String get settleNothingOpenBody =>
      'Este lugar no tiene unidades ni cobros pendientes por ahora.';

  @override
  String get purchaseTitle => 'Compré';

  @override
  String get purchaseWhatLabel => '¿Qué compraste?';

  @override
  String get purchaseOtherButton => 'Otro';

  @override
  String get purchaseHowMuchLabel => '¿Cuánto?';

  @override
  String get purchaseTotalPaidLabel => '¿Cuánto pagaste en total?';

  @override
  String purchaseUsdPocketNote(String usd) {
    return '$usd · sale del bolsillo';
  }

  @override
  String get purchaseUnitResultTitle => 'Te salió a';

  @override
  String purchaseCupPerUnit(String unit) {
    return 'CUP por $unit';
  }

  @override
  String purchasePreviousRate(String price) {
    return 'antes $price';
  }

  @override
  String purchaseDeltaUp(int pct) {
    return 'Subió $pct%';
  }

  @override
  String purchaseDeltaDown(int pct) {
    return 'Bajó $pct%';
  }

  @override
  String get purchaseDeltaSame => 'Igual';

  @override
  String purchaseImpactLine(String product, String version, String cost) {
    return '$product $version pasan a $cost CUP c/u';
  }

  @override
  String get purchaseStampSaved => 'Guardado';

  @override
  String get purchaseSaveCta => 'Guardar compra';

  @override
  String purchaseSavedSnack(String supply, String price, String unit) {
    return '$supply a $price por $unit';
  }

  @override
  String purchaseKeypadTitle(String qty, String unit, String supply) {
    return '¿Cuánto pagaste por $qty $unit de $supply?';
  }

  @override
  String get purchaseEmptyTitle => 'Agrega tu primer insumo';

  @override
  String get purchaseEmptyBody =>
      'Anota harina, aceite o azúcar para registrar lo que gastaste y seguir su precio.';

  @override
  String get supplyNewTitle => 'Nuevo insumo';

  @override
  String get supplyNewNameLabel => 'Nombre';

  @override
  String get supplyNewNameHint => 'Ej. Harina de trigo';

  @override
  String get supplyNewUnitLabel => 'Se compra por';

  @override
  String supplyNewPriceLabel(String unit) {
    return 'Precio por $unit';
  }

  @override
  String get salesPeriodToday => 'Hoy';

  @override
  String get salesPeriodWeek => 'Semana';

  @override
  String get salesReceivedToday => 'Me entró hoy';

  @override
  String get salesReceivedWeek => 'Me entró esta semana';

  @override
  String salesUnitsAndProfit(int units, String profit) {
    return '$units vendidas · ganas $profit';
  }

  @override
  String get salesActionSettle => 'Cuadrar';

  @override
  String salesPlacesHeader(int count) {
    return 'Lugares · $count';
  }

  @override
  String salesPlacesSummary(int onStreet, String owed) {
    return '$onStreet u en la calle · $owed por cobrar';
  }

  @override
  String get salesDayToday => 'Hoy';

  @override
  String get salesDayYesterday => 'Ayer';

  @override
  String get salesDayEarlier => 'Esta semana';

  @override
  String salesEmptyWithStock(int count, String product) {
    return 'Tienes $count $product en casa. Anota cada venta y verás cuánto te entra y cuánto ganas.';
  }

  @override
  String get suppliesSortUp => 'Subió';

  @override
  String get suppliesSortRecent => 'Reciente';

  @override
  String get suppliesSortAlpha => 'A–Z';

  @override
  String suppliesPriceAlertLead(String supplies) {
    return '$supplies subieron.';
  }

  @override
  String get suppliesPriceAlertBody =>
      ' Toca Compré si cambió algún precio en el mercado.';

  @override
  String get suppliesAddNew => 'Nuevo insumo';

  @override
  String get suppliesDeltaEqual => 'igual';

  @override
  String suppliesDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hace $days días',
      one: 'Ayer',
      zero: 'Hoy',
    );
    return '$_temp0';
  }

  @override
  String get galleryTitle => 'Componentes';

  @override
  String get gallerySubtitle => 'Catálogo interactivo de piezas y tema';

  @override
  String get gallerySectionAppearance => 'Tema e idioma';

  @override
  String get gallerySectionButtons => 'Botones y acciones';

  @override
  String get gallerySectionCards => 'Tarjetas y campos';

  @override
  String get gallerySectionStepper => 'Stepper − / +';

  @override
  String get gallerySectionChips => 'Chips y selector';

  @override
  String get gallerySectionMoney => 'Plata con signo';

  @override
  String get gallerySectionProducts => 'Foto de producto';

  @override
  String get gallerySectionTimer => 'Temporizador';

  @override
  String get gallerySectionAlerts => 'Avisos';

  @override
  String get gallerySectionSheets => 'Confirmación, Deshacer y teclado';

  @override
  String get gallerySectionFaces => 'Calificación con caras';

  @override
  String get gallerySectionEmpty => 'Estado vacío';

  @override
  String get galleryToggleProfitLoss => 'Probar pérdida / ganancia';

  @override
  String get galleryOpenConfirm => 'Probar confirmación';

  @override
  String get galleryOpenKeypad => 'Abrir teclado';

  @override
  String get galleryConfirmTitle => '¿Borrar esta venta?';

  @override
  String get galleryConfirmBody =>
      '25 polvorones por 2.500 CUP. Las unidades vuelven a la tanda.';

  @override
  String get galleryDeletedSnack => 'Venta borrada';

  @override
  String get galleryDemoGood => 'Buenas';

  @override
  String get galleryDemoGoodHint => 'Salieron bien';

  @override
  String get galleryDemoDefective => 'Defectuosas';

  @override
  String get galleryDemoDefectiveHint => 'Rotas o feas';

  @override
  String get galleryDemoPayCash => 'Efectivo';

  @override
  String get galleryDemoPayTransfer => 'Transferencia';

  @override
  String get galleryDemoLiked => 'Qué gustó';

  @override
  String get galleryDemoMissed => 'Qué faltó';

  @override
  String get galleryDemoChipTexture => 'Textura';

  @override
  String get galleryDemoChipFlavor => 'Sabor';

  @override
  String get galleryDemoChipGolden => 'Dorado';

  @override
  String get galleryDemoChipSugar => 'Azúcar';

  @override
  String get galleryDemoChipOven => 'Horno';

  @override
  String get galleryDemoChipTime => 'Tiempo';

  @override
  String get galleryDemoProduct1 => 'Polvorones';

  @override
  String get galleryDemoProduct2 => 'Panqué';

  @override
  String get galleryDemoProduct3 => 'Pan';

  @override
  String get galleryDemoTimerStage => 'Etapa 2 de 2 · Dorar';

  @override
  String get galleryDemoTimerBatch => 'Polvorones · v3 · Tanda 12';

  @override
  String get galleryDemoAlertFreshTitle => '8 panqués con 4 días';

  @override
  String get galleryDemoAlertFreshBody => ' en Bodega de Marta.';

  @override
  String get galleryDemoAlertCollectTitle => 'Hace 3 días llevaste 20';

  @override
  String get galleryDemoAlertCollectBody => ' a Cafetería La Esquina.';

  @override
  String get galleryDemoTextFieldLabel => 'Nombre del producto';

  @override
  String get galleryDemoTextFieldHint => 'Ej. Polvorones de mantequilla';

  @override
  String get galleryDemoAmountFieldLabel => 'Precio total';

  @override
  String get galleryDemoKeypadTitle => '¿Cuánto recibiste?';

  @override
  String get gallerySectionLoading => 'Cargas y espera (L1–L7)';

  @override
  String get galleryDemoLoadingTitle => 'Estados de espera reutilizables';

  @override
  String get galleryDemoLoadingSkeleton => 'Probar skeleton (L2)';

  @override
  String get galleryDemoLoadingDots => 'Simular guardado (L3)';

  @override
  String get galleryDemoLoadingStep => 'Probar progreso por pasos (L6)';

  @override
  String get galleryDemoLoadingError => 'Probar error y reintento (L7)';

  @override
  String get galleryDemoLoadingReset => 'Todo listo';

  @override
  String get loadingSaving => 'Guardando';

  @override
  String get loadingSaved => 'Listo';

  @override
  String get loadingRetry => 'Reintentar';

  @override
  String get loadingLoadErrorTitle => 'No pudimos cargar esto ahora';

  @override
  String get loadingLoadErrorBody => 'Inténtalo de nuevo en un momento.';

  @override
  String loadingStepOf(int current, int total) {
    return 'Paso $current de $total';
  }

  @override
  String get loadingRecalculating => 'Recalculando...';

  @override
  String get settingsTitle => 'Ajustes';

  @override
  String get settingsSectionMoney => 'Plata y moneda';

  @override
  String get settingsCurrencyTitle => 'Moneda principal';

  @override
  String get settingsCurrencySub => 'Peso cubano (CUP)';

  @override
  String get settingsUsdRateTitle => 'Tasa del dólar';

  @override
  String settingsUsdUpdated(String rate, String dateLabel) {
    return '1 USD = $rate CUP · $dateLabel';
  }

  @override
  String get settingsSectionExtras => 'Gastos fijos del horneado';

  @override
  String get settingsExtrasHint =>
      'Se marcan solos cada vez que metes una tanda al horno.';

  @override
  String get settingsSectionAlerts => 'Avisos y alarmas';

  @override
  String get settingsPermAlertsTitle => 'Avisos en pantalla';

  @override
  String get settingsPermExactTitle => 'Alarma de horno al segundo';

  @override
  String get settingsPermExactSub => 'Necesario si tu teléfono ahorra batería';

  @override
  String get settingsPermOn => 'Activado';

  @override
  String get settingsPermOff => 'Desactivado';

  @override
  String get settingsSectionScreen => 'Pantalla e idioma';

  @override
  String get settingsSectionData => 'Copia y datos';

  @override
  String get settingsBackupTitle => 'Guardar copia en el teléfono';

  @override
  String get settingsBackupSub => 'Archivo ligero con tus recetas y cuentas';

  @override
  String get settingsBackupStep1 => 'Juntando tus recetas e insumos…';

  @override
  String get settingsBackupStep2 => 'Armando copia de seguridad…';

  @override
  String get settingsBackupDone => 'Copia lista para compartir o guardar';

  @override
  String get settingsClearSampleTitle => 'Empezar limpio (borrar ejemplos)';

  @override
  String get settingsClearSampleSub => 'Quita los datos de prueba';

  @override
  String get settingsClearSampleConfirmTitle => '¿Borrar los datos de ejemplo?';

  @override
  String get settingsClearSampleConfirmBody =>
      'Se quita el ejemplo. Si tenías datos propios antes de cargarlo, se restauran automáticamente.';

  @override
  String get settingsClearSampleDone =>
      'Ejemplo quitado; tus datos están de vuelta';

  @override
  String get rateSheetTitle => 'Tasa del dólar de hoy';

  @override
  String get rateStepHint => 'Ajusta con −10 / +10 o toca el número';

  @override
  String get ratePreviousTitle => 'Últimas tasas guardadas';

  @override
  String get rateSaveToday => 'Guardar tasa de hoy';

  @override
  String rateSavedSnack(String rate) {
    return 'Tasa actualizada a $rate CUP';
  }

  @override
  String get rateInvalid => 'Pon un número mayor a cero';

  @override
  String get rateHistoryToday => 'Hoy';

  @override
  String get permTitle => 'Te avisamos cuando salga del horno';

  @override
  String get permBody =>
      'Para que no se pase ni un minuto, necesitamos mostrarte la alarma incluso si cierras la app.';

  @override
  String get permStep1Title => 'Tocarás «Permitir» en tu teléfono';

  @override
  String get permStep1Body =>
      'Así suena el aviso cuando termina una etapa del horneado.';

  @override
  String get permStep2Title => 'Solo avisos que te sirven';

  @override
  String get permStep2Body =>
      'Horno, cobros pendientes y días sin rotar pan. Nada de publicidad.';

  @override
  String get permGrantCta => 'Activar avisos';

  @override
  String get permSkipCta => 'Ahora no';

  @override
  String get permGrantedTitle => 'Avisos activados';

  @override
  String get permGrantedBody =>
      'Ya puedes escuchar el horno aunque bloquees el teléfono.';

  @override
  String get permGrantedCta => 'Seguir al horno';

  @override
  String get permDeniedTitle => 'Avisos apagados';

  @override
  String get permDeniedBody =>
      'Mientras esté encendido dentro del temporizador lo verás en pantalla. Puedes activarlos luego en Ajustes.';

  @override
  String get permDeniedEnable => 'Activar ahora';

  @override
  String get permDeniedContinue => 'Seguir sin avisos';

  @override
  String get alertsTitle => 'Avisos y consejos';

  @override
  String alertsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cosas por mirar',
      one: '1 cosa por mirar',
      zero: 'Todo al día',
    );
    return '$_temp0';
  }

  @override
  String get alertsGroupToday => 'Para hacer hoy';

  @override
  String get alertsGroupTips => 'Consejos';

  @override
  String get alertsGroupPrices => 'Precios';

  @override
  String get alertsEmptyTitle => 'Todo tranquilo por hoy';

  @override
  String get alertsEmptyBody =>
      'No hay tandas viejas, cobros pendientes ni subidas fuertes de insumos.';

  @override
  String get alertsActionReview => 'Revisar tanda';

  @override
  String get alertsActionSettle => 'Liquidar ahora';

  @override
  String get alertsActionCalculator => 'Ver precio';

  @override
  String get alertsActionDeliver => 'Llevar pan';

  @override
  String get alertsActionSupply => 'Anotar compra';

  @override
  String get reportsTitle => 'Reportes';

  @override
  String get reportsThisWeek => 'Esta semana';

  @override
  String get reportsThisMonth => 'Este mes';

  @override
  String get reportsLastMonth => 'Mes pasado';

  @override
  String get reportsCompareExplainTitle => '¿Por qué no coinciden?';

  @override
  String get reportsRealExplain =>
      'Ganancia real = lo que vendiste menos lo que costaron tus ingredientes, extras y mermas.';

  @override
  String get reportsPocketExplain =>
      'Bolsillo = plata que cobraste menos lo que gastaste comprando insumos este período.';

  @override
  String get reportsDiffHealthy =>
      'La diferencia viene de compras para stock futuro o plata que todavía te deben en consigna.';

  @override
  String get reportsDiffLoss => 'En este período costó más de lo que entró.';

  @override
  String get reportsByProduct => 'Por producto';

  @override
  String get reportsByBatch => 'Por tanda';

  @override
  String get reportsByPlace => 'Por lugar';

  @override
  String reportsBatchRowTitle(String product, String code) {
    return '$product · $code';
  }

  @override
  String reportsUnitsCount(int count) {
    return '$count u.';
  }

  @override
  String get reportsEmptySection =>
      'Todavía no hay movimientos en este período.';

  @override
  String get calcTitle => 'Calculadora de precio';

  @override
  String get calcPickRecipe => 'Receta';

  @override
  String get calcCostPerUnit => 'Costo hoy por unidad';

  @override
  String calcYieldNote(String version, int yieldCount) {
    return '$version · rinde $yieldCount u.';
  }

  @override
  String get calcModePct => 'Por ganancia %';

  @override
  String get calcModePrice => 'Por precio final';

  @override
  String get calcGainLabel => 'Ganancia que quieres (%)';

  @override
  String get calcPriceLabel => 'Precio por unidad (CUP)';

  @override
  String get calcSellAtLabel => 'Vender a';

  @override
  String get calcYouEarnLabel => 'Ganas';

  @override
  String calcPerUnit(String amount) {
    return '$amount por unidad';
  }

  @override
  String calcPerBatch(int yieldCount, String amount) {
    return 'Por tanda ($yieldCount u.): $amount';
  }

  @override
  String get calcLossNote => 'Con ese precio pierdes plata en cada unidad.';

  @override
  String get calcRoundNote =>
      'Redondeado a múltiplos de 5 CUP para dar cambio fácil.';

  @override
  String calcUsePriceCta(String price) {
    return 'Usar $price como precio de venta';
  }

  @override
  String calcPriceUpdatedSnack(String product) {
    return 'Precio actualizado para $product';
  }

  @override
  String get calcEmptyTitle => 'Sin recetas activas';

  @override
  String get calcEmptyBody =>
      'Crea una receta primero para calcular tu precio de venta.';

  @override
  String get recipesPriceButton => 'Precio';

  @override
  String get recipesAddProductCta => 'Producto';

  @override
  String recipesVersionsBatchesMeta(int versions, int batches) {
    String _temp0 = intl.Intl.pluralLogic(
      versions,
      locale: localeName,
      other: '$versions versiones',
      one: '1 versión',
      zero: 'Sin recetas aún',
    );
    String _temp1 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches tandas',
      one: '1 tanda',
      zero: 'sin tandas',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String recipesCostSellSummary(String cost, String price) {
    return 'Cuesta $cost · vendes a $price';
  }

  @override
  String recipesMarginGainUnit(String amount) {
    return 'ganas $amount c/u';
  }

  @override
  String get recipesMarginLowSuffix => ' · poco';

  @override
  String get prodDetailEditLabel => 'Editar producto';

  @override
  String prodDetailMetaSummary(String unit, int days, int batches) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    String _temp1 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches tandas',
      one: '1 tanda',
      zero: 'sin tandas',
    );
    return 'Por $unit · dura $_temp0 · $_temp1';
  }

  @override
  String get prodDetailSellAt => 'Vendes a';

  @override
  String prodDetailCostVersion(String code) {
    return 'Cuesta ($code)';
  }

  @override
  String get prodDetailEarnUnit => 'Ganas c/u';

  @override
  String get prodDetailVersionsHeading => 'Versiones';

  @override
  String get prodDetailPickHeading => 'Elige cuáles';

  @override
  String get prodDetailCompareAction => 'Comparar';

  @override
  String get prodDetailNewVersionAction => 'Nueva versión';

  @override
  String get prodDetailBestTag => 'Mejor';

  @override
  String get prodDetailCompareHint =>
      'Elige 2 o 3 versiones para verlas lado a lado.';

  @override
  String prodDetailBakeCta(String code) {
    return 'Hornear $code';
  }

  @override
  String get prodDetailCreateFirstRecipeCta => 'Crear primera receta';

  @override
  String prodDetailCompareCta(int count) {
    return 'Comparar $count';
  }

  @override
  String get prodDetailCompareMinCta => 'Elige al menos 2';

  @override
  String prodDetailBatchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tandas',
      one: '1 tanda',
      zero: 'Sin tandas',
    );
    return '$_temp0';
  }

  @override
  String get verDetailEditTooltip => 'Editar versión';

  @override
  String verDetailCreatedOn(String title, String date) {
    return '$title · creada el $date';
  }

  @override
  String get verDetailCostTodayLabel => 'Cuesta hoy, por unidad';

  @override
  String verDetailCostUpNote(String supplies, String price, String margin) {
    return 'Subió por $supplies. Vendiendo a $price ganas $margin c/u.';
  }

  @override
  String verDetailCostSteadyNote(String price, String margin) {
    return 'Vendiendo a $price ganas $margin c/u.';
  }

  @override
  String verDetailDeltaSincePrev(String delta) {
    return '$delta frente a compras previas';
  }

  @override
  String get verDetailTabRecipe => 'Receta';

  @override
  String get verDetailTabHistory => 'Historial';

  @override
  String get verDetailIngredientsTitle => 'Ingredientes';

  @override
  String verDetailYieldLabel(int count) {
    return 'Rinde $count';
  }

  @override
  String get verDetailOvenTitle => 'Horno';

  @override
  String verDetailHistorySummary(String rating, String defPct) {
    return 'promedio $rating/5 · $defPct% rotas';
  }

  @override
  String get verDetailHistoryEmpty =>
      'Esta versión todavía no tiene tandas terminadas.';

  @override
  String verDetailGoodUnits(int count) {
    return '$count buenas';
  }

  @override
  String verDetailBatchLabel(int number) {
    return 'Tanda $number';
  }

  @override
  String verDetailVoiceLabel(int seconds) {
    return 'Nota de voz · ${seconds}s';
  }

  @override
  String get verDetailBakeThisCta => 'Hornear esta';

  @override
  String get verDetailDeleteCta => 'Borrar versión';

  @override
  String get verDetailDeleteConfirmTitle => '¿Borrar esta versión?';

  @override
  String get verDetailDeleteConfirmBody =>
      'Se eliminan ingredientes y etapas. No se puede deshacer.';

  @override
  String get verDetailDeleteKeep => 'No, dejarla';

  @override
  String get verDetailDeleteConfirm => 'Sí, borrar';

  @override
  String get verDetailDeleteHasBatches =>
      'Hay tandas con esta versión. No se puede borrar.';

  @override
  String get verDetailDeleteLastVersion =>
      'Es la única versión del producto. Crea otra antes de borrarla.';

  @override
  String get verDetailDeletedSnack => 'Versión borrada';

  @override
  String verEditNewRecipeSub(String product) {
    return 'Primera receta de $product';
  }

  @override
  String get verEditCloneBannerTitle => 'Se guardará como nueva versión';

  @override
  String get verEditCloneBannerBody =>
      'Como esta versión ya tiene tandas hechas, los cambios crean una nueva para no alterar el historial.';

  @override
  String get verEditTitleLabel => 'Qué cambia o nombre corto';

  @override
  String get verEditTitleHint => 'Ej. Más manteca o receta clásica';

  @override
  String get verEditAddIngredient => 'Agregar ingrediente';

  @override
  String get verEditYieldTitle => '¿Cuántos salen?';

  @override
  String get verEditYieldHint => 'Rendimiento de la receta';

  @override
  String get verEditAddStage => 'Agregar etapa';

  @override
  String get verEditStageDefaultName => 'Hornear';

  @override
  String get verEditStageDefaultTemp => '180° · bandeja del medio';

  @override
  String get verEditStageEditTitle => 'Editar etapa';

  @override
  String get verEditStageNameLabel => 'Nombre de la etapa';

  @override
  String get verEditStageTempLabel => 'Temperatura o nota';

  @override
  String get verEditRemoveStage => 'Quitar etapa';

  @override
  String verEditKeypadQuestion(String ingredient) {
    return '¿Cuánto de $ingredient?';
  }

  @override
  String verEditKeypadPriceHelper(String amount) {
    return '≈ $amount CUP a precio de hoy';
  }

  @override
  String verEditRemovedSnack(String ingredient) {
    return '$ingredient quitado';
  }

  @override
  String get verEditLiveCostPrefix => 'Te va a costar';

  @override
  String verEditLiveBatchCost(String amount) {
    return '$amount la tanda\na precios de hoy';
  }

  @override
  String get verEditSaveCta => 'Guardar receta';

  @override
  String get verEditNeedIngredient =>
      'Agrega al menos un ingrediente para guardar.';

  @override
  String get verEditPickSupplyTitle => 'Elige un insumo';

  @override
  String get verEditCreateSupplyCta => 'Crear nuevo insumo';

  @override
  String verCompareTitle(String product) {
    return 'Comparar $product';
  }

  @override
  String get verCompareRowCost => 'Cuesta';

  @override
  String get verCompareRowCostHint => 'por unidad';

  @override
  String get verCompareRowRating => 'Gusta';

  @override
  String get verCompareRowRatingHint => 'promedio';

  @override
  String get verCompareRowDefective => 'Rotas';

  @override
  String get verCompareRowDefectiveHint => 'de cada 100';

  @override
  String get verCompareRowSellSpeed => 'Se vende en';

  @override
  String get verCompareRowSellSpeedHint => 'días';

  @override
  String get verCompareRowNotes => 'Notas';

  @override
  String verCompareVerdict(String code, int wins, int total) {
    return '$code gana en $wins de $total métricas.';
  }

  @override
  String verCompareVerdictNote(String note) {
    return 'Ojo: «$note».';
  }

  @override
  String get prodEditTitleNew => 'Producto nuevo';

  @override
  String get prodEditTitleEdit => 'Editar producto';

  @override
  String get prodEditPhotoLabel => 'Foto';

  @override
  String get prodEditPhotoSourceTitle => 'Agregar foto del producto';

  @override
  String get prodEditPhotoChangeTitle => 'Cambiar foto del producto';

  @override
  String get prodEditPhotoRemove => 'Quitar foto';

  @override
  String get prodEditPreviewHint => 'Así se va a ver';

  @override
  String get prodEditUnnamed => 'Sin nombre';

  @override
  String get prodEditNoPrice => 'Sin precio';

  @override
  String prodEditPreviewMeta(String pricePart, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days días',
      one: '1 día',
    );
    return '$pricePart · dura $_temp0';
  }

  @override
  String get prodEditNameLabel => 'Nombre';

  @override
  String get prodEditNameHint => 'Ej: Galletas de coco';

  @override
  String get prodEditUnitQuestion => '¿Cómo lo vendes?';

  @override
  String get prodEditUnitPiece => 'unidad';

  @override
  String get prodEditUnitSlice => 'rebanada';

  @override
  String get prodEditUnitPack => 'paquete';

  @override
  String get prodEditShelfLifeTitle => '¿Cuántos días dura?';

  @override
  String get prodEditShelfLifeHint => 'Te avisamos antes de que se ponga viejo';

  @override
  String get prodEditPriceLabel => 'Precio normal';

  @override
  String prodEditPricePerUnit(String unit) {
    return 'CUP por $unit';
  }

  @override
  String get prodEditPriceHint => 'Cada lugar puede tener su propio precio.';

  @override
  String prodEditPriceKeypadTitle(String unit) {
    return '¿A cuánto vendes cada $unit?';
  }

  @override
  String get prodEditPriceKeypadSub =>
      'Lo usamos para Vender y para calcular ganancia';

  @override
  String get prodEditNextCta => 'Seguir con la receta';

  @override
  String get prodEditSaveCta => 'Guardar cambios';

  @override
  String recipeReadySubtitle(int yieldCount) {
    return 'Receta guardada · rinde $yieldCount';
  }

  @override
  String get recipeReadyCostCardTitle => 'Te cuesta hacerla';

  @override
  String get recipeReadyPerUnitLabel => 'Por unidad';

  @override
  String get recipeReadyPerBatchLabel => 'Por tanda';

  @override
  String recipeReadyBatchUnitsCaption(int count) {
    return 'CUP · $count u';
  }

  @override
  String get recipeReadyShowBreakdown => 'Ver de dónde sale';

  @override
  String get recipeReadyHideBreakdown => 'Ocultar de dónde sale';

  @override
  String get recipeReadyExtrasRow => 'Gas y bolsas';

  @override
  String get recipeReadyExtrasCaption =>
      'Salen de tus gastos fijos por tanda (Ajustes).';

  @override
  String get recipeReadySuggestedTitle => 'Precio sugerido';

  @override
  String recipeReadyResetSuggested(String price) {
    return 'Volver a $price';
  }

  @override
  String recipeReadyMarginChip(int pct) {
    return 'Ganar $pct%';
  }

  @override
  String get recipeReadyEntireBatchField => 'Por tanda entera';

  @override
  String get recipeReadyEarnPerUnit => 'Ganas por unidad';

  @override
  String get recipeReadyEarnPerBatch => 'Ganas por tanda';

  @override
  String get recipeReadyCostWord => 'Costo';

  @override
  String recipeReadyPctLoss(int pct) {
    return 'Pierdes $pct%';
  }

  @override
  String recipeReadyPctGain(int pct) {
    return 'Ganas $pct% sobre el costo';
  }

  @override
  String recipeReadyLossWarning(String amount, String minPrice) {
    return 'A este precio pierdes $amount por cada unidad. Súbelo al menos a $minPrice.';
  }

  @override
  String recipeReadyCustomNote(String price) {
    return 'Precio tuyo. El sugerido era $price.';
  }

  @override
  String get recipeReadyAutoNote =>
      'Cuando cambien los precios de los insumos, te avisamos si conviene ajustarlo.';

  @override
  String get recipeReadyKeypadUnitTitle => '¿A cuánto vendes cada una?';

  @override
  String get recipeReadyKeypadBatchTitle => '¿A cuánto vendes la tanda entera?';

  @override
  String recipeReadySellCta(String price) {
    return 'Vender a $price c/u';
  }

  @override
  String supplyDetailLastPurchase(String price, String unit, String date) {
    return 'Última compra: $price / $unit · $date';
  }

  @override
  String supplyDetailNoPurchasesSub(String price, String unit) {
    return 'Sin compras registradas · ref. $price / $unit';
  }

  @override
  String get supplyDetailEditTooltip => 'Editar insumo';

  @override
  String get supplyDetailPriceHistory => 'Historial de precio';

  @override
  String get supplyDetailNoChartData =>
      'Anota compras de este insumo para ver cómo cambia su precio.';

  @override
  String supplyDetailBarCaption(
    String date,
    String price,
    String unit,
    String qty,
  ) {
    return '$date · $price / $unit · $qty $unit';
  }

  @override
  String get supplyDetailUsedIn => 'Se usa en';

  @override
  String supplyDetailUsedInSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recetas',
      one: '1 receta',
    );
    return 'Se usa en $_temp0';
  }

  @override
  String get supplyDetailNotUsedYet => 'Todavía no aparece en ninguna receta.';

  @override
  String get supplyDetailConversions => 'Equivalencias';

  @override
  String supplyDetailNoConversions(String unit) {
    return 'Sin equivalencias todavía. Útil si compras por $unit y mides en tazas o gramos.';
  }

  @override
  String supplyDetailConversionPill(
    String buyUnit,
    String qty,
    String recipeUnit,
  ) {
    return '1 $buyUnit = $qty $recipeUnit';
  }

  @override
  String get supplyDetailPurchases => 'Compras';

  @override
  String supplyDetailBuyCta(String name) {
    return 'Compré $name';
  }

  @override
  String supplyDetailUnitPriceLine(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get supplyEditTitleNew => 'Nuevo insumo';

  @override
  String get supplyEditTitleEdit => 'Editar insumo';

  @override
  String get supplyEditNameLabel => 'Nombre';

  @override
  String get supplyEditNameHint => 'Ej. Harina, Manteca, Azúcar';

  @override
  String get supplyEditNameRequired => 'Escribe un nombre para el insumo.';

  @override
  String get supplyEditBuyUnitTitle => '¿Cómo lo compras?';

  @override
  String get supplyEditRefPriceLabel => 'Precio de referencia (CUP)';

  @override
  String get supplyEditRefPriceHint => 'Lo usaremos si aún no anotas compras';

  @override
  String supplyEditKeypadPriceTitle(String unit) {
    return 'Precio por 1 $unit';
  }

  @override
  String get supplyEditYieldsTitle => '¿Cuánto rinde en la receta?';

  @override
  String supplyEditYieldsHint(String unit) {
    return 'Opcional · sirve para pasar de tazas o gramos al costo por $unit.';
  }

  @override
  String supplyEditConvPrefix(String buyUnit) {
    return '1 $buyUnit =';
  }

  @override
  String get supplyEditAddConv => 'Otra equivalencia';

  @override
  String get supplyEditRemoveConvTooltip => 'Quitar equivalencia';

  @override
  String supplyEditExampleHeader(String price, String unit) {
    return 'Si pagas $price CUP por 1 $unit:';
  }

  @override
  String supplyEditExampleLine(String recipeUnit, String cost) {
    return 'cada $recipeUnit te cuesta ~$cost CUP';
  }

  @override
  String get supplyEditExampleEmpty =>
      'Agrega una equivalencia arriba para ver cuánto cuesta cada taza, cucharada o gramo.';

  @override
  String supplyEditKeypadConvTitle(String recipeUnit, String buyUnit) {
    return '¿Cuántos $recipeUnit trae 1 $buyUnit?';
  }

  @override
  String get supplyEditSaveCta => 'Guardar insumo';

  @override
  String get placesTitle => 'Lugares';

  @override
  String placesSummarySubtitle(int units, String owed) {
    return '$units u en la calle · $owed CUP por cobrar';
  }

  @override
  String get placesEmptyTitle => 'Aún no tienes lugares';

  @override
  String get placesEmptyBody =>
      'Agrega las bodegas, cafeterías o vecinos donde dejas unidades para seguir lo que deben y su frescura.';

  @override
  String get placesPayOnDelivery => 'Al entregar';

  @override
  String get placesPayOnSettle => 'Al cuadrar';

  @override
  String get placesVisitToday => 'Visita hoy';

  @override
  String placesVisitDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days d',
      one: '1 d',
    );
    return 'Hace $_temp0';
  }

  @override
  String get placesVisitNone => 'Sin entregas aún';

  @override
  String get placesBadgeOld => 'Unidades viejas';

  @override
  String get placesBadgeCollect => 'Cobrar';

  @override
  String get placesMetricHas => 'Tiene';

  @override
  String get placesMetricOwed => 'Por cobrar';

  @override
  String get placesMetricSells => 'Vende';

  @override
  String get placesNewButton => 'Nuevo lugar';

  @override
  String get placeEditTitleNew => 'Nuevo lugar';

  @override
  String get placeEditTitleEdit => 'Editar lugar';

  @override
  String get placeEditNameLabel => 'Nombre del lugar';

  @override
  String get placeEditNameHint => 'Ej. Cafetería La Esquina';

  @override
  String get placeEditNameRequired => 'Escribe un nombre para el lugar.';

  @override
  String get placeEditPhoneLabel => 'Teléfono (opcional)';

  @override
  String get placeEditPhoneHint => 'Ej. +53 5234 8910';

  @override
  String get placeEditTypeLabel => 'Tipo de lugar';

  @override
  String get placeEditTypeShop => 'Cafetería o tienda';

  @override
  String get placeEditTypeNeighbor => 'Vecino o casa';

  @override
  String get placeEditWhenPaysLabel => '¿Cuándo te paga?';

  @override
  String get placeEditPricesTitle => 'Precios en este lugar';

  @override
  String placeEditHomePrice(String price) {
    return 'En casa: $price';
  }

  @override
  String get placeEditSameAsHome => 'Igual que en casa';

  @override
  String placeEditKeypadPriceTitle(String product) {
    return 'Precio de $product aquí';
  }

  @override
  String get placeEditSaveCta => 'Guardar lugar';

  @override
  String get placeDetailCallTooltip => 'Copiar teléfono';

  @override
  String placeDetailPhoneCopied(String phone) {
    return 'Teléfono copiado: $phone';
  }

  @override
  String get placeDetailEditTooltip => 'Editar lugar';

  @override
  String get placeDetailOldTitle => 'Hay unidades que llevan varios días aquí';

  @override
  String get placeDetailOldBringBack => 'Traer de vuelta';

  @override
  String get placeDetailOldSettle => 'Cuadrar';

  @override
  String get placeDetailTileLeftYou => 'Te dejó (mes)';

  @override
  String get placeDetailTileSells => 'Vende';

  @override
  String get placeDetailTileCameIn => 'Entró (mes)';

  @override
  String get placeDetailHasNow => 'Tiene ahora';

  @override
  String get placeDetailHasNowEmpty =>
      'No tiene unidades pendientes en este momento.';

  @override
  String placeDetailAgeMeta(int days, int shelf) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Hace $days d',
      one: 'Hace 1 d',
      zero: 'Hoy',
    );
    return '$_temp0 · dura $shelf d';
  }

  @override
  String placeDetailSuggestNext(int units, String product) {
    return 'La próxima lleva ~$units $product';
  }

  @override
  String get placeDetailSuggestTapHint => 'Toca para preparar la entrega';

  @override
  String get placeDetailSettlements => 'Cuadres';

  @override
  String get placeDetailSettlementsEmpty =>
      'Todavía no cerraste ningún cuadre aquí.';

  @override
  String placeDetailHistSold(int count) {
    return 'Vendió $count';
  }

  @override
  String placeDetailHistLost(int count) {
    return 'Perdió $count';
  }

  @override
  String placeDetailHistReturned(int count) {
    return 'Volvieron $count';
  }

  @override
  String get placeDetailHistNoUnits => 'Cobro de saldo';

  @override
  String get placeDetailBtnSettle => 'Cuadrar';

  @override
  String get placeDetailBtnDeliver => 'Llevar';

  @override
  String get placeDetailBtnReturn => 'Traer';

  @override
  String get placeReturnTitle => 'Traer de vuelta';

  @override
  String get placeReturnReturnedLabel => 'Vuelven a casa';

  @override
  String get placeReturnLostLabel => 'Se perdieron';

  @override
  String placeReturnStillThere(int count) {
    return 'Siguen allá: $count u';
  }

  @override
  String get placeReturnSummaryBack => 'Vuelven a casa';

  @override
  String get placeReturnSummaryLoss => 'Pérdida';

  @override
  String get placeReturnConfirmCta => 'Confirmar';

  @override
  String placeReturnSavedSnack(String place) {
    return 'Actualizamos las unidades de $place';
  }

  @override
  String get placeReturnEmptyTitle => 'Nada para recoger aquí';

  @override
  String get placeReturnEmptyBody =>
      'Este lugar no tiene unidades abiertas ahora mismo.';

  @override
  String get timerLogChangeCta => 'Anotar un cambio';

  @override
  String get qcLogChangeTitle => '¿Pasó algo durante el horneado?';

  @override
  String get qcLogChangeSub => 'Anota cambios de ingredientes, gas o unidades';

  @override
  String qcLogChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cambios anotados',
      one: '1 cambio anotado',
    );
    return '$_temp0';
  }

  @override
  String get salesActionLoss => 'Pérdida';

  @override
  String get salesActionMixed => 'Venta mixta';

  @override
  String get saleOpenMixedLink => '¿Varios productos? Hacer venta mixta';

  @override
  String get batchDetailTitle => 'Detalle de tanda';

  @override
  String batchDetailBakedOn(String date, String ago) {
    return 'Horneada el $date · $ago';
  }

  @override
  String get batchDetailAgoToday => 'hoy';

  @override
  String batchDetailAgoDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'hace $days días',
      one: 'hace 1 día',
    );
    return '$_temp0';
  }

  @override
  String get batchDetailProfitSoFar => 'Ganancia hasta ahora';

  @override
  String get batchDetailCosted => 'Costó';

  @override
  String batchDetailRealUnitCost(String cost) {
    return '$cost c/u real';
  }

  @override
  String get batchDetailCameIn => 'Entró';

  @override
  String batchDetailSoldCount(int count) {
    return '$count vendidas';
  }

  @override
  String batchDetailCostSummaryTitle(String total, String unitCost) {
    return 'Costó $total · $unitCost c/u real';
  }

  @override
  String batchDetailCostSummarySub(String recipeCost, int changes) {
    String _temp0 = intl.Intl.pluralLogic(
      changes,
      locale: localeName,
      other: '$changes cambios',
      one: '1 cambio',
      zero: 'sin cambios',
    );
    return 'receta: $recipeCost c/u · $_temp0';
  }

  @override
  String batchDetailWhereTitle(int good) {
    return 'Dónde están las $good buenas';
  }

  @override
  String batchDetailWhereOf(int expected) {
    return 'de $expected';
  }

  @override
  String get batchDetailSegSold => 'Vendidas';

  @override
  String get batchDetailSegPlaces => 'En lugares';

  @override
  String get batchDetailSegHome => 'En casa';

  @override
  String get batchDetailSegLost => 'Perdidas';

  @override
  String get batchDetailHowItWent => 'Cómo salió';

  @override
  String get batchDetailCreateVersionCta =>
      'Crear versión nueva con este cambio';

  @override
  String get batchDetailMovementsTitle => 'Movimientos';

  @override
  String get batchDetailMovementsEmpty =>
      'Todavía no hay ventas, entregas ni pérdidas de esta tanda.';

  @override
  String batchDetailSellN(int count) {
    return 'Vender $count';
  }

  @override
  String batchDetailRatingPill(int rating, String label) {
    return '$rating · $label';
  }

  @override
  String get batchDetailRating1 => 'Salió mal';

  @override
  String get batchDetailRating2 => 'Floja';

  @override
  String get batchDetailRating3 => 'Normal';

  @override
  String get batchDetailRating4 => 'Salió bien';

  @override
  String get batchDetailRating5 => 'Excelente';

  @override
  String batchDetailPhotoPlaceholder(int number) {
    return 'Foto de la tanda $number';
  }

  @override
  String get batchDetailLogLossTooltip => 'Anotar pérdida';

  @override
  String get batchDetailLogChangesTooltip => 'Cambios y percances';

  @override
  String get batchDetailDeleteCta => 'Borrar tanda';

  @override
  String get batchDetailDeleteConfirmTitle => '¿Borrar esta tanda?';

  @override
  String get batchDetailDeleteConfirmBody =>
      'Se elimina el registro de la tanda. Si todavía estaba en el horno, los insumos vuelven al almacén.';

  @override
  String get batchDetailDeleteKeep => 'No, dejarla';

  @override
  String get batchDetailDeleteConfirm => 'Sí, borrar';

  @override
  String get batchDetailDeleteHasMovements =>
      'Esta tanda tiene ventas, entregas o pérdidas. No se puede borrar.';

  @override
  String get batchDetailDeletedSnack => 'Tanda borrada';

  @override
  String get batchDetailRecalcCostCta => 'Recalcular costo';

  @override
  String get batchDetailRecalcCostTitle =>
      '¿Recalcular el costo de esta tanda?';

  @override
  String get batchDetailRecalcCostBody =>
      'Corrige el costo si quedó inflado (por ejemplo gramos cobrados como libras). No borra ventas, entregas ni pérdidas.';

  @override
  String get batchDetailRecalcCostConfirm => 'Sí, recalcular';

  @override
  String get batchDetailRecalcCostKeep => 'No, dejarlo';

  @override
  String batchDetailRecalcCostSnack(String cost) {
    return 'Costo corregido a $cost CUP';
  }

  @override
  String get batchEventsTitle => '¿Pasó algo?';

  @override
  String get batchEventsIntro =>
      'Toca lo que cambió respecto de la receta. Cada ajuste muestra cuánto mueve el costo.';

  @override
  String get batchEventsIngTitle => 'Usé más o menos de algo';

  @override
  String batchEventsIngHint(String name, String qty) {
    return '$name · receta $qty';
  }

  @override
  String batchEventsIngDetail(
    String sign,
    String name,
    String price,
    String unit,
  ) {
    return '$sign $name a $price por $unit';
  }

  @override
  String get batchEventsMoreWord => 'Más';

  @override
  String get batchEventsLessWord => 'Menos';

  @override
  String get batchEventsBurnedTitle => 'Se quemaron o rompieron';

  @override
  String get batchEventsBurnedHint =>
      'Lo que costaron se reparte entre las buenas';

  @override
  String get batchEventsBurnedDetail =>
      'El costo de la tanda queda igual, pero salen menos';

  @override
  String get batchEventsOvenTitle => 'Más tiempo de horno';

  @override
  String get batchEventsOvenHint => 'Gas: 10 CUP por minuto';

  @override
  String get batchEventsOvenDetail => 'Se suma al gasto de gas de la tanda';

  @override
  String get batchEventsPriceTitle => 'Pagué otro precio';

  @override
  String batchEventsPriceHint(String name, String price, String unit) {
    return '$name · guardado: $price por $unit';
  }

  @override
  String batchEventsPriceDetail(String qty, String newPrice, String oldPrice) {
    return '$qty a $newPrice en vez de $oldPrice';
  }

  @override
  String get batchEventsYieldTitle => 'Salieron más de las esperadas';

  @override
  String batchEventsYieldHint(int expected) {
    return 'Esperabas $expected';
  }

  @override
  String get batchEventsYieldDetail =>
      'El mismo costo se reparte entre más unidades';

  @override
  String get batchEventsRecipeBanner =>
      'Si el cambio de ingredientes salió bien, guárdalo como receta nueva al revisar la tanda.';

  @override
  String get batchEventsUnitCostLabel => 'Costo por unidad';

  @override
  String get batchEventsDeltaSame => 'igual';

  @override
  String batchEventsDeltaUnit(String delta) {
    return '$delta c/u';
  }

  @override
  String batchEventsSummarySentence(
    String total,
    int units,
    String price,
    String gain,
  ) {
    return 'Tanda $total CUP entre $units buenas. Vendiendo a $price ganas $gain c/u.';
  }

  @override
  String batchEventsSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Guardar $count cambios',
      one: 'Guardar 1 cambio',
      zero: 'No pasó nada',
    );
    return '$_temp0';
  }

  @override
  String get batchEventsSavedSnack => 'Costo real de la tanda actualizado';

  @override
  String get mixedSaleTitle => 'Venta mixta';

  @override
  String get mixedSaleSubtitle => 'Varias cosas, un solo pago';

  @override
  String get mixedSaleWhatQuestion => '¿Qué se llevó?';

  @override
  String mixedSaleHomeAndPrice(int home, String price) {
    return '$home en casa · $price c/u';
  }

  @override
  String get mixedSaleTotalQuestion => '¿Cuánto te dio en total?';

  @override
  String get mixedSaleDiffExact => 'Justo a precio normal';

  @override
  String mixedSaleDiffDiscount(String diff, String normal) {
    return 'Rebajaste $diff (normal $normal)';
  }

  @override
  String mixedSaleDiffTip(String diff) {
    return 'Te dio $diff de más';
  }

  @override
  String get mixedSaleSplitTitle => 'Así se reparte';

  @override
  String get mixedSaleResetSplit => 'Repartir de nuevo';

  @override
  String get mixedSaleSplitHint =>
      'Se reparte según tus precios. Si uno fue distinto, tócalo y el resto se acomoda.';

  @override
  String mixedSaleLineMath(int units, String per) {
    return '$units × $per c/u';
  }

  @override
  String mixedSaleKeypadLineTitle(String product) {
    return '¿Cuánto fue por $product?';
  }

  @override
  String mixedSaleKeypadTotalHelper(String normal) {
    return 'A precio normal serían $normal CUP';
  }

  @override
  String mixedSaleSaveCta(int units, String total) {
    return 'Guardar · $units u por $total';
  }

  @override
  String mixedSaleSavedSnack(String total) {
    return 'Venta mixta guardada · $total CUP';
  }

  @override
  String get saleDetailTitle => 'Venta';

  @override
  String get saleDetailEditTitle => 'Editar venta';

  @override
  String saleDetailMixedHeader(int units) {
    return 'Venta mixta · $units u';
  }

  @override
  String saleDetailMeta(String when, String method) {
    return '$when · en casa · $method';
  }

  @override
  String get saleDetailCameIn => 'Te entró';

  @override
  String get saleDetailPrice => 'Precio';

  @override
  String saleDetailPerUnit(String price) {
    return '$price c/u';
  }

  @override
  String get saleDetailUnitsLabel => 'Unidades';

  @override
  String get saleDetailUnitPriceLabel => 'Precio c/u';

  @override
  String get saleDetailTotalLabel => 'Total';

  @override
  String get saleDetailYouEarned => 'Ganaste';

  @override
  String saleDetailFromBatches(String summary) {
    return 'Salió de $summary';
  }

  @override
  String get saleDetailEditHint =>
      'Si cambias las unidades, las que sobran vuelven a la tanda más nueva.';

  @override
  String get saleDetailDeleteCta => 'Borrar';

  @override
  String get saleDetailEditCta => 'Editar';

  @override
  String get saleDetailSaveEditCta => 'Guardar cambios';

  @override
  String get saleDetailDeleteConfirmTitle => '¿Borrar esta venta?';

  @override
  String saleDetailDeleteConfirmBody(int units, String amount) {
    return '$units unidades por $amount CUP. Las unidades vuelven a sus tandas.';
  }

  @override
  String get saleDetailDeleteKeep => 'No, dejarla';

  @override
  String get saleDetailDeleteConfirm => 'Sí, borrar';

  @override
  String saleDetailUpdatedSnack(String amount) {
    return 'Venta actualizada · $amount CUP';
  }

  @override
  String get saleDetailDeletedTitle => 'Venta borrada';

  @override
  String saleDetailDeletedBody(int units) {
    return 'Las $units unidades volvieron a sus tandas.';
  }

  @override
  String get saleDetailDeletedSnack => 'Venta borrada';

  @override
  String get lossTitle => 'Pérdida';

  @override
  String get lossSubtitle => 'Lo que no se pudo vender';

  @override
  String get lossWhereQuestion => '¿Dónde estaban?';

  @override
  String get lossWhereHome => 'En casa';

  @override
  String get lossWherePlace => 'En un lugar';

  @override
  String get lossWhatQuestion => '¿Qué se perdió?';

  @override
  String lossAvailThere(int count) {
    return '$count ahí';
  }

  @override
  String get lossNoneThere => 'no hay';

  @override
  String get lossHowMany => '¿Cuántos?';

  @override
  String lossBatchAgeSub(int batch, int days, int shelf) {
    return 'De T$batch · hace $days días · duran $shelf';
  }

  @override
  String lossOldestBatchSub(int avail) {
    return 'De la tanda más vieja · $avail ahí';
  }

  @override
  String get lossReasonQuestion => '¿Qué pasó?';

  @override
  String get lossReasonBroken => 'Se rompió';

  @override
  String get lossReasonBurned => 'Se quemó';

  @override
  String get lossReasonStale => 'Se puso viejo';

  @override
  String get lossReasonGifted => 'Lo regalé';

  @override
  String get lossReasonEaten => 'Nos lo comimos';

  @override
  String get lossImpactCostPrefix => 'Lo que te costaron.';

  @override
  String lossHintStale(String product) {
    return 'Lleva menos $product la próxima vez.';
  }

  @override
  String get lossHintBurned => 'Quedará anotado en la tanda.';

  @override
  String get lossHintDefault => 'No cambia tu precio de venta.';

  @override
  String get lossSaveCta => 'Anotar pérdida';

  @override
  String lossSavedSnack(int units, String product) {
    return 'Pérdida anotada · $units $product';
  }

  @override
  String get lossEmptyTitle => 'No hay unidades disponibles';

  @override
  String get lossEmptyBody =>
      'Cuando tengas stock en casa o en un lugar podrás anotar pérdidas aquí.';

  @override
  String get qcPhotoSourceTitle => 'Agregar foto de la tanda';

  @override
  String get qcPhotoSourceCamera => 'Tomar foto con cámara';

  @override
  String get qcPhotoSourceGallery => 'Elegir de la galería';

  @override
  String get qcPhotoCameraUnavailable =>
      'Este teléfono o simulador no tiene cámara disponible; abrimos tu galería.';

  @override
  String get qcPhotoPermissionDenied =>
      'Activa el permiso de cámara o fotos en Ajustes del teléfono.';

  @override
  String get qcVoicePermissionDenied =>
      'Necesitas permitir el micrófono en Ajustes para grabar notas de voz.';

  @override
  String get qcVoiceUnavailable =>
      'El micrófono no está disponible en este teléfono o simulador.';

  @override
  String get alertsGroupShopping => 'Para comprar';

  @override
  String get alertsActionShoppingList => 'Ver lista';

  @override
  String get suppliesTabWarehouse => 'Almacén';

  @override
  String get suppliesTabPrices => 'Precios';

  @override
  String suppliesWarehouseLowBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count insumos bajos del mínimo · Ver para comprar',
      one: '1 insumo bajo del mínimo · Ver para comprar',
    );
    return '$_temp0';
  }

  @override
  String suppliesWarehouseStock(String qty, String unit) {
    return 'Hay $qty $unit';
  }

  @override
  String suppliesWarehouseMin(String qty) {
    return 'mín. $qty';
  }

  @override
  String get suppliesWarehouseNoMin => 'sin mínimo';

  @override
  String get suppliesWarehouseLowBadge => 'Bajo';

  @override
  String get suppliesWarehouseShoppingBtn => 'Lista para comprar';

  @override
  String get supplyDetailWarehouseTitle => 'En tu almacén';

  @override
  String supplyDetailInStock(String qty, String unit) {
    return 'Hay $qty $unit';
  }

  @override
  String get supplyDetailMinStockLabel => 'Avisar cuando queden';

  @override
  String get supplyDetailCountBtn => 'Contar lo que hay';

  @override
  String get supplyDetailCapacityTitle => 'Te alcanza para hornear';

  @override
  String supplyDetailCapacityBatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count tandas',
      one: '1 tanda',
      zero: '0 tandas',
    );
    return '$_temp0';
  }

  @override
  String get supplyDetailMovementsTitle => 'Movimientos del almacén';

  @override
  String get supplyDetailMovementsEmpty =>
      'Aún no hay entradas ni salidas registradas.';

  @override
  String supplyDetailMovementRem(String date, String qty, String unit) {
    return '$date · quedan $qty $unit';
  }

  @override
  String purchaseStockPreview(String added, String unit, String total) {
    return '+$added $unit al almacén · tendrás $total $unit';
  }

  @override
  String purchaseQueueProgress(int current, int total) {
    return 'Compra $current de $total';
  }

  @override
  String purchaseSavedNextSnack(String name) {
    return '$name anotado · sigue el próximo';
  }

  @override
  String get shoppingListTitle => 'Para comprar';

  @override
  String get shoppingListSubtitle => 'Lo que está por debajo del mínimo';

  @override
  String get shoppingListEmptyTitle => 'Tienes de todo';

  @override
  String get shoppingListEmptyBody =>
      'Ningún insumo está por debajo del mínimo que marcaste.';

  @override
  String shoppingListNeedLine(String current, String unit, String min) {
    return 'Hay $current $unit · mínimo $min';
  }

  @override
  String shoppingListSuggestedBuy(String qty, String unit) {
    return 'Comprar ~$qty $unit';
  }

  @override
  String get shoppingListEstimatedTotal => 'Estimado para comprar';

  @override
  String shoppingListSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Anotar $count compras',
      one: 'Anotar 1 compra',
      zero: 'Marca lo que compraste',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListTipBody =>
      'La cantidad sugerida alcanza para 3 tandas de lo que más haces. Toca un ítem para marcarlo como comprado.';

  @override
  String shoppingListItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cosas',
      one: '1 cosa',
    );
    return '$_temp0';
  }

  @override
  String shoppingListCheckedOfTotal(int selected, int total) {
    return '$selected de $total marcados';
  }

  @override
  String shoppingListUnitPriceAt(String price, String unit) {
    return 'a $price /$unit';
  }

  @override
  String shoppingListUnitPriceEach(String price) {
    return 'a $price c/u';
  }

  @override
  String get shoppingListShareTooltip => 'Copiar lista';

  @override
  String get shoppingListCopiedSnack => 'Lista copiada para pegar en WhatsApp';

  @override
  String get shoppingListShareHeader => 'Lista para comprar:';

  @override
  String stockCountTitle(String name) {
    return '¿Cuánto hay de $name?';
  }

  @override
  String stockCountSubtitle(String qty, String unit) {
    return 'La app cree que hay $qty $unit';
  }

  @override
  String get stockCountMeasuredLabel => 'Contaste ahora';

  @override
  String get stockCountExactDiff => 'Coincide exacto con la app';

  @override
  String stockCountMoreDiff(String diff, String unit) {
    return '+$diff $unit más que la app';
  }

  @override
  String stockCountLessDiff(String diff, String unit) {
    return '−$diff $unit menos que la app';
  }

  @override
  String get stockCountReasonTitle => '¿Por qué hay diferencia?';

  @override
  String get stockCountReasonError => 'Me equivoqué al anotar';

  @override
  String get stockCountReasonSpoiled => 'Se echó a perder o derramó';

  @override
  String get stockCountReasonHome => 'Lo usé para otra cosa en casa';

  @override
  String stockCountLossImpactNote(String amount) {
    return 'Esta pérdida equivale a ~$amount CUP y se descontará de tu ganancia real.';
  }

  @override
  String get stockCountSaveCta => 'Guardar conteo';

  @override
  String stockCountSavedSnack(String qty, String unit) {
    return 'Almacén actualizado · $qty $unit';
  }

  @override
  String get bakeIngWarehouseTitle => 'Sale del almacén';

  @override
  String bakeIngWarehouseLine(String deduct, String unit, String after) {
    return '−$deduct $unit · queda $after $unit';
  }

  @override
  String get bakeIngShortageTitle =>
      'Te falta algo en almacén, pero puedes hornear';

  @override
  String bakeIngShortageLine(String name, String short, String unit) {
    return '$name: te faltan $short $unit';
  }

  @override
  String notifLowStockTitle(String names) {
    return 'Queda poco de $names';
  }

  @override
  String get notifLowStockBody => 'Toca para ver tu lista para comprar.';

  @override
  String suppliesLowTitleSingle(String name) {
    return 'Queda poca $name.';
  }

  @override
  String suppliesLowTitleMany(int count) {
    return 'Quedan pocos $count insumos.';
  }

  @override
  String suppliesLowSubBatches(int count, String product) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tandas',
      one: '1 tanda',
      zero: '0 tandas',
    );
    return 'Te alcanza para $_temp0 de $product.';
  }

  @override
  String get suppliesLowActionBtn => 'Ver lista para comprar';

  @override
  String get suppliesRowLowStatus => 'Queda poco';

  @override
  String suppliesRowLowWithBatches(int count) {
    return 'Queda poco · alcanza para $count';
  }

  @override
  String suppliesRowEnoughBatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Alcanza para $count tandas',
      one: 'Alcanza para 1 tanda',
      zero: 'Alcanza para 0 tandas',
    );
    return '$_temp0';
  }

  @override
  String get suppliesRowUnused => 'No lo usan tus recetas activas';

  @override
  String suppliesRowMinLabel(String qty, String unit) {
    return 'mínimo $qty $unit';
  }

  @override
  String get supplyDetailHeroLabel => 'En el almacén';

  @override
  String supplyDetailWorthOnly(String amount) {
    return 'vale $amount CUP';
  }

  @override
  String supplyDetailEquivAndWorth(String qty, String unit, String amount) {
    return '≈ $qty $unit · vale $amount CUP';
  }

  @override
  String get supplyDetailMinTitle => 'Avísame con menos de';

  @override
  String supplyDetailMinHintUsage(String product, String qty, String unit) {
    return 'Una tanda de $product usa $qty $unit';
  }

  @override
  String get supplyDetailMovementsHeader => 'Entró y salió';

  @override
  String supplyDetailChipBatches(int count, String product) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tandas',
      one: '1 tanda',
    );
    return '$_temp0 $product';
  }

  @override
  String supplyDetailMovementLeft(String qty, String unit) {
    return 'quedó $qty $unit';
  }

  @override
  String get recordBatchTitle => 'Ya lo hice';

  @override
  String get recordBatchIntro =>
      'Anota una tanda que ya horneaste sin usar el temporizador. Calculamos el costo con la receta y descontamos el almacén.';

  @override
  String get recordBatchGoodUnitsLabel => 'Unidades buenas';

  @override
  String recordBatchGoodUnitsHint(int yield) {
    return 'La receta rinde $yield · ajusta a lo que hiciste';
  }

  @override
  String get recordBatchDefectiveLabel => 'Unidades defectuosas';

  @override
  String get recordBatchDefectiveHint => 'Opcional · no cuentan para vender';

  @override
  String get recordBatchCostTitle => 'Costo de esta tanda';

  @override
  String get recordBatchTotalCostLabel => 'Total';

  @override
  String get recordBatchUnitCostLabel => 'Costo por unidad buena';

  @override
  String recordBatchScaleNote(String mult, int units) {
    return 'Escala ×$mult · $units hechas en total';
  }

  @override
  String get recordBatchShortageTitle =>
      'Te falta algo en almacén, pero puedes registrar';

  @override
  String get recordBatchWarehouseTitle => 'Sale del almacén';

  @override
  String get recordBatchSaveCta => 'Registrar tanda';

  @override
  String get recordBatchSavedSnack => 'Tanda registrada. Ya puedes venderla.';

  @override
  String get recordBatchCta => 'Ya lo hice';

  @override
  String get bakeSelectRecordBatchCta => 'Ya lo hice sin temporizador';
}
