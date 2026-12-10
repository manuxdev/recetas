// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Recetas';

  @override
  String get tabHome => 'Home';

  @override
  String get tabBatches => 'Batches';

  @override
  String get tabSales => 'Sales';

  @override
  String get tabRecipes => 'Recipes';

  @override
  String get tabSupplies => 'Supplies';

  @override
  String get actionBake => 'Bake';

  @override
  String get actionSell => 'Sell';

  @override
  String get actionDeliver => 'Deliver';

  @override
  String get actionBought => 'Bought';

  @override
  String get actionSave => 'Save';

  @override
  String get actionCancel => 'Cancel';

  @override
  String get actionNotNow => 'Not now';

  @override
  String get actionConfirmDelete => 'Yes, delete';

  @override
  String get actionKeepIt => 'No, keep it';

  @override
  String get actionUndo => 'Undo';

  @override
  String get actionClose => 'Close';

  @override
  String get actionDelete => 'Delete';

  @override
  String get actionDone => 'Done';

  @override
  String get actionBack => 'Back';

  @override
  String get actionDismiss => 'Dismiss';

  @override
  String get actionIncrease => 'More';

  @override
  String get actionDecrease => 'Less';

  @override
  String get actionAddFiveMin => '+5 min';

  @override
  String get actionAddTwoMin => 'Needs more · +2 min';

  @override
  String get actionFinishNow => 'Done now';

  @override
  String get actionReview => 'Review';

  @override
  String get actionReviewNow => 'Review now';

  @override
  String get actionRestore => 'Show again';

  @override
  String get actionViewComponents => 'View components';

  @override
  String get actionChangeBatch => 'Change batch';

  @override
  String get actionContinue => 'Continue';

  @override
  String get actionMinimize => 'Minimize';

  @override
  String get unitShort => 'u';

  @override
  String get perUnitSuffix => 'ea.';

  @override
  String unitsShortCount(int count) {
    return '$count u';
  }

  @override
  String unitsLeftAtHome(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count left at home',
      one: '1 left at home',
      zero: 'None left at home',
    );
    return '$_temp0';
  }

  @override
  String usdRateCaption(String usd, String rate, String date) {
    return '$usd · rate $rate on $date';
  }

  @override
  String get moneySpent => 'Spent';

  @override
  String get moneyReceived => 'Received';

  @override
  String get moneyProfit => 'Earned';

  @override
  String get moneyRealProfit => 'Real profit';

  @override
  String get moneyPocket => 'In pocket';

  @override
  String get periodWeek => 'Week';

  @override
  String get periodMonth => 'Month';

  @override
  String get ratingBad => 'Came out bad';

  @override
  String get ratingWeak => 'Weak';

  @override
  String get ratingNormal => 'Okay';

  @override
  String get ratingGood => 'Came out good';

  @override
  String get ratingGreat => 'Delicious!';

  @override
  String get timerDoneTitle => 'Ready!';

  @override
  String get timerDoneSubtitle => 'Check how the batch came out';

  @override
  String get emptyHomeTitle => 'You haven\'t baked yet';

  @override
  String get emptyHomeBody =>
      'Once you bake your first batch, you\'ll see what it cost and what you earned here.';

  @override
  String get emptyHomeCta => 'Bake your first';

  @override
  String get emptyBatchesTitle => 'The oven is cold';

  @override
  String get emptyBatchesBody =>
      'Every time you bake, the batch shows up here with its cost, quality and profit.';

  @override
  String get emptyBatchesCta => 'Bake your first';

  @override
  String get emptySalesTitle => 'No sales yet';

  @override
  String get emptySalesBody =>
      'Log each sale or drop-off to see what came in and what you really earned.';

  @override
  String get emptySalesCta => 'Log a sale';

  @override
  String get emptyRecipesTitle => 'No recipes yet';

  @override
  String get emptyRecipesBody =>
      'Add your products with ingredients and yield to calculate every batch instantly.';

  @override
  String get emptyRecipesCta => 'Create first recipe';

  @override
  String get emptySuppliesTitle => 'No supplies yet';

  @override
  String get emptySuppliesBody =>
      'Log flour, oil or sugar purchases to track their real prices over time.';

  @override
  String get emptySuppliesCta => 'Log first purchase';

  @override
  String get settingsTheme => 'Theme';

  @override
  String get themeSystem => 'Automatic';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get settingsHapticsTitle => 'Touch vibration';

  @override
  String get settingsHapticsSub =>
      'Gentle vibration when tapping buttons and cards';

  @override
  String get languageSystem => 'Automatic';

  @override
  String get languageEs => 'Español';

  @override
  String get languageEn => 'English';

  @override
  String get welcomeTagCost => 'Costs you';

  @override
  String get welcomeTagCostSample => '36 ea.';

  @override
  String get welcomeTagProfit => 'Real profit';

  @override
  String get welcomeTagProfitSample => '+4,850';

  @override
  String get welcomeTagOwed => 'To collect';

  @override
  String get welcomeTagOwedSample => '1,800';

  @override
  String get welcomeHeadline => 'Did I make money\nfrom what I bake?';

  @override
  String get welcomeBody =>
      'Log what you buy, bake and sell. The app tells you what each unit cost and what you really earned.';

  @override
  String get welcomeStartPrimary => 'Start with my first recipe';

  @override
  String get welcomeSeeHowItWorks => 'See how the app works';

  @override
  String get guideNext => 'Next';

  @override
  String get guideSkip => 'Skip';

  @override
  String get guideDone => 'Done';

  @override
  String get guideWelcomeTitle => 'You’re set — welcome to Recetas';

  @override
  String get guideWelcomeBody =>
      'You walked through Home, baking, sales, recipes, supplies and selling points. We clear the sample so the app is ready for your bakery. Replay any flow anytime in Settings → Guide.';

  @override
  String get guideWelcomePrimary => 'Start with my bakery';

  @override
  String get guideLoadingTitle => 'Getting the guide ready…';

  @override
  String get guideLoadingBody =>
      'We wait for the screen to load so we can point to each control calmly.';

  @override
  String get guideSkipConfirmTitle => 'Leave the guide?';

  @override
  String get guideSkipConfirmBody =>
      'Skipping closes the tour. You can clear the sample data or keep it to explore the app.';

  @override
  String get guideSkipConfirmClean => 'Clear sample and leave';

  @override
  String get guideSkipConfirmKeepSample => 'Leave and keep the sample';

  @override
  String get guideLoadSampleTitle => 'Load sample data?';

  @override
  String get guideLoadSampleBody =>
      'Your app is empty. We load a temporary sample just for the guide. When you finish (or clear the sample) it goes away; your future data won’t mix with this.';

  @override
  String get guideLoadSampleConfirm => 'Load sample';

  @override
  String get guideSettingsTitle => 'App guide';

  @override
  String get guideSettingsSub => 'Tour Home, bake, sales, recipes and supplies';

  @override
  String get guideSettingsSection => 'Guide';

  @override
  String get guideHubTitle => 'Guide';

  @override
  String get guideHubBody =>
      'Pick a flow to walk through it step by step in the app.';

  @override
  String get guideFlowHomeTitle => 'Home';

  @override
  String get guideFlowHomeSub =>
      'Profit, pocket, street stock and quick actions';

  @override
  String get guideFlowBakeTitle => 'Bake';

  @override
  String get guideFlowBakeSub => 'Oven batches, quality check and Bake button';

  @override
  String get guideFlowSalesTitle => 'Sales & collections';

  @override
  String get guideFlowSalesSub => 'Sell, deliver, settle and selling points';

  @override
  String get guideFlowRecipesTitle => 'Recipes';

  @override
  String get guideFlowRecipesSub => 'Products, unit cost and new recipe';

  @override
  String get guideFlowSuppliesTitle => 'Supplies & stock';

  @override
  String get guideFlowSuppliesSub => 'Prices, warehouse and purchases';

  @override
  String get guideFlowPlacesTitle => 'Selling points';

  @override
  String get guideFlowPlacesSub => 'Street stock and money owed';

  @override
  String get guideFlowComingSoon => 'Coming in a later version';

  @override
  String get guideFlowComingSoonBadge => 'Soon';

  @override
  String get guideHomeProfitTitle => 'Real profit';

  @override
  String get guideHomeProfitBody =>
      'This is what you truly kept from what you sold or lost in the period.';

  @override
  String get guideHomePocketTitle => 'In your pocket';

  @override
  String get guideHomePocketBody =>
      'Subtracts what you spent buying supplies in the period. It can dip when you restock.';

  @override
  String get guideHomeOnStreetTitle => 'Out on the street';

  @override
  String get guideHomeOnStreetBody =>
      'Units left at selling points that you have not settled yet.';

  @override
  String get guideHomeToCollectTitle => 'To collect';

  @override
  String get guideHomeToCollectBody =>
      'Money points still owe you. Tap to settle.';

  @override
  String get guideHomeQuickActionsTitle => 'Day shortcuts';

  @override
  String get guideHomeQuickActionsBody =>
      'Bake, sell, deliver to a point or log a purchase without leaving Home.';

  @override
  String get guideHomeAlertsTitle => 'Alerts';

  @override
  String get guideHomeAlertsBody =>
      'The bell gathers freshness, collections and tips so nothing slips by.';

  @override
  String get guideHomeSettingsTitle => 'Settings';

  @override
  String get guideHomeSettingsBody =>
      'USD rate, theme, language and this guide whenever you want to replay it.';

  @override
  String get guideBakeHeaderTitle => 'Batches';

  @override
  String get guideBakeHeaderBody =>
      'See what is in the oven, waiting for review, or finished.';

  @override
  String get guideBakeListTitle => 'By urgency';

  @override
  String get guideBakeListBody =>
      'Oven first, then quality checks, then batches ready to sell.';

  @override
  String get guideBakeFabTitle => 'Bake';

  @override
  String get guideBakeFabBody =>
      'Start a new batch: pick a recipe, scale ingredients and start the oven.';

  @override
  String get guideSalesHeaderTitle => 'Sales';

  @override
  String get guideSalesHeaderBody =>
      'Summary of what you sold today or this week.';

  @override
  String get guideSalesActionsTitle => 'Day moves';

  @override
  String get guideSalesActionsBody =>
      'Sell at home, deliver to a point, settle, mixed sale or log a loss.';

  @override
  String get guideSalesPlacesTitle => 'Selling points';

  @override
  String get guideSalesPlacesBody =>
      'Street stock and money owed. Tap to open each place.';

  @override
  String get guideSalesFabTitle => 'Sell';

  @override
  String get guideSalesFabBody =>
      'Quick sale: deduct home stock and log the payment right away.';

  @override
  String get guideRecipesHeaderTitle => 'Recipes';

  @override
  String get guideRecipesHeaderBody =>
      'Your products with today\'s cost. The calculator helps set price.';

  @override
  String get guideRecipesListTitle => 'Recipe book';

  @override
  String get guideRecipesListBody =>
      'Each card shows unit cost and margin. Open for versions and ingredients.';

  @override
  String get guideRecipesFabTitle => 'New recipe';

  @override
  String get guideRecipesFabBody =>
      'Create a product with ingredients, stages and expected yield.';

  @override
  String get guideSuppliesHeaderTitle => 'Supplies';

  @override
  String get guideSuppliesHeaderBody =>
      'Flour, butter and everything you buy to bake.';

  @override
  String get guideSuppliesModeTitle => 'Prices or warehouse';

  @override
  String get guideSuppliesModeBody =>
      'Prices tracks costs; Warehouse tracks remaining stock and low alerts.';

  @override
  String get guideSuppliesListTitle => 'Your list';

  @override
  String get guideSuppliesListBody =>
      'Tap a supply for purchases, conversions and movements.';

  @override
  String get guideSuppliesFabTitle => 'Bought';

  @override
  String get guideSuppliesFabBody =>
      'Log a purchase: updates price and adds to warehouse.';

  @override
  String get guidePlacesHeaderTitle => 'Places';

  @override
  String get guidePlacesHeaderBody =>
      'Each point where you leave stock: freshness, units and collections.';

  @override
  String get guidePlacesListTitle => 'Your points';

  @override
  String get guidePlacesListBody =>
      'Open a place to deliver, settle or bring stock back.';

  @override
  String get guidePlacesFabTitle => 'Deliver';

  @override
  String get guidePlacesFabBody => 'Move units from home to a selling point.';

  @override
  String get guideBakeSelectProductsTitle => 'Pick what to bake';

  @override
  String get guideBakeSelectProductsBody =>
      'Tap the product you are making. Below it you see how many units are left at home.';

  @override
  String get guideBakeSelectVersionTitle => 'Recipe version';

  @override
  String get guideBakeSelectVersionBody =>
      'Each version has its own cost and rating. The one marked as best comes preselected.';

  @override
  String get guideBakeSelectContinueTitle => 'Continue';

  @override
  String get guideBakeSelectContinueBody =>
      'With the version chosen, you move on to adjust ingredients and amounts.';

  @override
  String get guideBakeIngScaleTitle => 'How much to make';

  @override
  String get guideBakeIngScaleBody =>
      'Pick half, one batch, one and a half or double. Amounts adjust by themselves.';

  @override
  String get guideBakeIngLineTitle => 'Price of each supply';

  @override
  String get guideBakeIngLineBody =>
      'Tap the price to change it if you paid something different today. The cost updates right away.';

  @override
  String get guideBakeIngCostTitle => 'Live cost';

  @override
  String get guideBakeIngCostBody =>
      'Here you see what the batch costs and roughly what each unit costs.';

  @override
  String get guideBakeIngContinueTitle => 'On to the oven';

  @override
  String get guideBakeIngContinueBody =>
      'When prices look right, go to the last step: units and oven.';

  @override
  String get guideBakeOvenYieldTitle => 'Expected units';

  @override
  String get guideBakeOvenYieldBody =>
      'Count how many pieces you expect. This is used to work out the cost per unit.';

  @override
  String get guideBakeOvenStagesTitle => 'Oven stages';

  @override
  String get guideBakeOvenStagesBody =>
      'Adjust the minutes of each stage. The timer follows them one by one.';

  @override
  String get guideBakeOvenExtrasTitle => 'Extra costs';

  @override
  String get guideBakeOvenExtrasBody =>
      'Add gas, power, bags or other costs so the total is the real one.';

  @override
  String get guideBakeOvenStartTitle => 'Put it in the oven';

  @override
  String get guideBakeOvenStartBody =>
      'Start the batch and turn on the timer. We let you know when it is time to take it out.';

  @override
  String get guideQuickSaleProductTitle => 'What you sell';

  @override
  String get guideQuickSaleProductBody =>
      'Pick the product. Below it you see how many units you have at home.';

  @override
  String get guideQuickSaleQtyTitle => 'How many units';

  @override
  String get guideQuickSaleQtyBody =>
      'Use plus and minus, or tap the number to type it.';

  @override
  String get guideQuickSalePayTitle => 'Save the sale';

  @override
  String get guideQuickSalePayBody =>
      'Log the payment and deduct from home stock. You can undo it right away.';

  @override
  String get guideDeliverPlaceTitle => 'Where you are going';

  @override
  String get guideDeliverPlaceBody =>
      'Pick the selling point. Each place has its own prices.';

  @override
  String get guideDeliverProductsTitle => 'What you take';

  @override
  String get guideDeliverProductsBody =>
      'Set how many units of each product you leave and adjust the price if needed.';

  @override
  String get guideDeliverConfirmTitle => 'Confirm delivery';

  @override
  String get guideDeliverConfirmBody =>
      'Log what you left. It shows as \"On the street\" until you settle up.';

  @override
  String get guideProductVersionsTitle => 'Versions';

  @override
  String get guideProductVersionsBody =>
      'A recipe can have several versions. Tap one to open it or compare them.';

  @override
  String get guideProductBakeCtaTitle => 'Bake this product';

  @override
  String get guideProductBakeCtaBody =>
      'Start a batch with the best version. With no recipe yet, this is where you create the first one.';

  @override
  String get guidePurchaseQtyTitle => 'How much you bought';

  @override
  String get guidePurchaseQtyBody =>
      'Use plus and minus, or tap the number to type the amount.';

  @override
  String get guidePurchaseTotalTitle => 'Total paid';

  @override
  String get guidePurchaseTotalBody =>
      'Type how much you paid in total. We use it to get the price per unit.';

  @override
  String get guidePurchaseSaveTitle => 'Save purchase';

  @override
  String get guidePurchaseSaveBody =>
      'Adds the supply to the pantry and updates the cost of your recipes.';

  @override
  String get guidePlaceDetailStockTitle => 'What is there now';

  @override
  String get guidePlaceDetailStockBody =>
      'Units you have at this spot and how fresh they are.';

  @override
  String get guidePlaceDetailActionsTitle => 'Place actions';

  @override
  String get guidePlaceDetailActionsBody =>
      'Settle payments, take more goods or bring back what did not sell.';

  @override
  String get homeGreetingMorning => 'Good morning';

  @override
  String get homeGreetingAfternoon => 'Good afternoon';

  @override
  String get homeGreetingEvening => 'Good evening';

  @override
  String get homeQuestionTitle => 'Did I make money?';

  @override
  String get homeSampleBanner => 'Viewing sample data';

  @override
  String get homeClearSample => 'Clear sample';

  @override
  String get homeClearSampleConfirmTitle => 'Delete sample data?';

  @override
  String get homeClearSampleConfirmBody =>
      'Sample recipes, batches, sales and purchases will be removed so you can enter your own.';

  @override
  String get homeSampleCleared => 'Sample data cleared';

  @override
  String get homeOnStreetLabel => 'Out on street';

  @override
  String get homeToCollectLabel => 'To collect';

  @override
  String homeOvenStagePrefix(String stage) {
    return 'In the oven · $stage';
  }

  @override
  String homeHeroSummary(String usd, int batches, int sold) {
    String _temp0 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches batches',
      one: '1 batch',
    );
    return '$usd · $_temp0, $sold sold';
  }

  @override
  String get homePocketNoteStock =>
      'You bought ingredients for upcoming batches. Not a loss.';

  @override
  String get homePocketNoteLoss =>
      'This week some batches sold below what they cost to make.';

  @override
  String get homePocketNoteHealthy =>
      'After paying for this period\'s purchases, this is what stayed.';

  @override
  String get homePocketExplainTitle => 'Real profit vs. In pocket';

  @override
  String get homePocketExplainBody =>
      'Real profit subtracts only the cost of units you sold or lost.\n\nIn pocket subtracts all money spent buying ingredients during the period, so it can dip negative when you stock up.';

  @override
  String get homeBeforeBakeTitle => 'Before baking';

  @override
  String get homeSetupSuppliesTitle => 'Log your supplies & purchases';

  @override
  String get homeSetupSuppliesSub =>
      'Flour, butter, sugar and eggs with their prices';

  @override
  String get homeSetupRecipesTitle => 'Add your recipes';

  @override
  String get homeSetupRecipesSub => 'Ingredients and expected batch yield';

  @override
  String get homeComingSoon => 'Available in next phase (Sales & Purchases)';

  @override
  String get batchesFilterAll => 'All';

  @override
  String get batchesSectionOven => 'In the oven';

  @override
  String get batchesSectionReview => 'Needs review';

  @override
  String get batchesSectionDone => 'Finished';

  @override
  String batchesFinishedAgo(int minutes, int expected) {
    return 'Finished $minutes min ago · expected $expected';
  }

  @override
  String batchesRowSummary(int good, String unitCost) {
    return '$good good · $unitCost CUP ea.';
  }

  @override
  String get batchesStatusSoldOut => 'Sold out';

  @override
  String batchesStatusAtHome(int count) {
    return '$count at home';
  }

  @override
  String get batchesNoFilterMatches => 'No batches for this product yet.';

  @override
  String bakeStepIndicator(int step, int total) {
    return 'Bake · step $step of $total';
  }

  @override
  String get bakeSelectTitle => 'What are you baking?';

  @override
  String bakeSelectVersionsTitle(String product) {
    return '$product versions';
  }

  @override
  String get bakeSelectEmptyTitle => 'No recipes yet';

  @override
  String get bakeSelectEmptyBody =>
      'Add your first product with ingredients and yield so you can bake.';

  @override
  String get bakeVersionBestBadge => 'Best';

  @override
  String bakeVersionBatchCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches',
      one: '1 batch',
      zero: 'No batches',
    );
    return '$_temp0';
  }

  @override
  String bakeVersionLastMissed(String note) {
    return 'Last time missed: $note';
  }

  @override
  String bakeContinueWithVersion(String version) {
    return 'Continue with $version';
  }

  @override
  String get bakeIngredientsTitle => 'Ingredients';

  @override
  String bakeBatchSubtitle(String product, String version, int number) {
    return '$product · $version · Batch $number';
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
      'Prices from your last purchase. Tap any if it changed.';

  @override
  String get bakeAddExtraIngredient => 'Add one-off ingredient';

  @override
  String get bakeExtraIngredientName => 'Ingredient name';

  @override
  String get bakeExtraIngredientHint => 'e.g. Lemon zest';

  @override
  String get bakeExtraIngredientCostTitle => 'Cost for this batch';

  @override
  String get bakeIngredientsCostLabel => 'Ingredients cost';

  @override
  String bakeApproxUnitCost(String unitCost) {
    return '≈ $unitCost CUP ea.';
  }

  @override
  String bakePriceModalTitle(String supply) {
    return '$supply price';
  }

  @override
  String bakePriceModalSuffix(String unit) {
    return 'CUP per $unit';
  }

  @override
  String bakePriceSame(String price) {
    return 'Same as before ($price CUP)';
  }

  @override
  String bakePriceUp(int pct, String price) {
    return 'Up $pct% (was $price CUP)';
  }

  @override
  String bakePriceDown(int pct, String price) {
    return 'Down $pct% (was $price CUP)';
  }

  @override
  String get bakeOvenTitle => 'Baking & costs';

  @override
  String get bakeExpectedUnitsLabel => 'How many will come out?';

  @override
  String bakeExpectedUnitsHint(int count) {
    return 'Recipe yields $count';
  }

  @override
  String get bakeOvenSectionTitle => 'Oven';

  @override
  String bakeOvenSameAsBatch(int number) {
    return 'Same as batch $number';
  }

  @override
  String get bakeMinutesShort => 'min';

  @override
  String get bakeExtrasTitle => 'Other costs';

  @override
  String get bakeExtraGas => 'Gas';

  @override
  String get bakeExtraPower => 'Power';

  @override
  String get bakeExtraBags => 'Bags';

  @override
  String get bakeExtraTransport => 'Transport';

  @override
  String get bakeExtraOther => 'Other';

  @override
  String get bakeExtraOtherTitle => 'Other cost';

  @override
  String get bakeExtraOtherHint => 'e.g. Trays';

  @override
  String get bakeSummaryIngredients => 'Ingredients';

  @override
  String get bakeSummaryExtras => 'Other costs';

  @override
  String get bakeSummaryTotal => 'Batch cost';

  @override
  String bakeSummaryPerUnitLabel(int count) {
    return 'Per unit, if $count come out';
  }

  @override
  String bakeStartOvenCta(int minutes) {
    return 'Put in oven · $minutes min';
  }

  @override
  String get bakeAlarmNote => 'Rings even if you close the app';

  @override
  String timerStagePill(int current, int total, String name) {
    return 'Stage $current of $total · $name';
  }

  @override
  String timerNextStagePrefix(String name, int minutes) {
    return 'Next: $name ($minutes min)';
  }

  @override
  String get timerLastStageHint => 'Final baking stage';

  @override
  String timerAddedMinutes(int minutes) {
    return '+$minutes min';
  }

  @override
  String get timerBackgroundNotice =>
      'You can leave: we\'ll alert you when ready';

  @override
  String get timerCancelCta => 'Cancel batch';

  @override
  String get timerCancelConfirmTitle => 'Cancel this batch?';

  @override
  String timerCancelConfirmBody(String batch) {
    return 'Batch $batch is deleted and the supplies go back to storage since they weren\'t used.';
  }

  @override
  String get timerCancelConfirm => 'Yes, cancel';

  @override
  String get timerCancelKeep => 'Keep baking';

  @override
  String get timerCancelledSnack =>
      'Batch cancelled. Supplies went back to storage.';

  @override
  String get timerPausedNotice => 'Paused: no alert until you resume';

  @override
  String get timerPausedLabel => 'Paused';

  @override
  String get actionPauseTimer => 'Pause';

  @override
  String get actionResumeTimer => 'Resume';

  @override
  String get timerFinishedHeadline => 'Ready!';

  @override
  String timerFinishedBody(int number) {
    return 'Take them out and check how batch $number turned out';
  }

  @override
  String get qcTitle => 'How did it come out?';

  @override
  String get qcGoodLabel => 'Good';

  @override
  String get qcGoodHint => 'Came out well';

  @override
  String get qcDefectiveLabel => 'Defective';

  @override
  String get qcDefectiveHint => 'Broken or misshapen';

  @override
  String qcUnitCostSummary(int made, String unitCost) {
    return 'Made $made · real cost: $unitCost CUP ea.';
  }

  @override
  String get qcRatingTitle => 'How tasty were they?';

  @override
  String get qcLikedTitle => 'Worked well';

  @override
  String get qcMissedTitle => 'Missing';

  @override
  String get qcChipTexture => 'Texture';

  @override
  String get qcChipFlavor => 'Flavor';

  @override
  String get qcChipGolden => 'Golden';

  @override
  String get qcChipSize => 'Size';

  @override
  String get qcChipSugar => 'Sugar';

  @override
  String get qcChipOven => 'Oven';

  @override
  String get qcChipTime => 'Time';

  @override
  String get qcChipSalt => 'Salt';

  @override
  String get qcNextTryTitle => 'Next time try…';

  @override
  String get qcNextTryHint => 'e.g. 20 g more sugar';

  @override
  String get qcSugSugar => 'more sugar';

  @override
  String get qcSugOven => 'hotter oven';

  @override
  String get qcSugTime => 'more time';

  @override
  String get qcSugSalt => 'a pinch of salt';

  @override
  String get qcVoiceTitle => 'Voice note';

  @override
  String get qcVoiceIdle => 'Record with your voice';

  @override
  String get qcVoiceStop => 'Stop recording';

  @override
  String get qcVoicePlay => 'Play note';

  @override
  String get qcPhotoTitle => 'Photo';

  @override
  String get qcPhotoTake => 'Take photo';

  @override
  String qcPhotoCaption(int number) {
    return 'Batch $number photo';
  }

  @override
  String get qcPhotoRemove => 'Remove photo';

  @override
  String qcSaveAndClone(String nextCode, String note) {
    return 'Save & create $nextCode · $note';
  }

  @override
  String qcClonedSnack(String code) {
    return 'Saved & created version $code';
  }

  @override
  String get saleTitle => 'Sell';

  @override
  String saleSubtitleHome(String time) {
    return 'At home · today $time';
  }

  @override
  String saleAtHomeChip(int count) {
    return '$count at home';
  }

  @override
  String get saleHowMany => 'How many?';

  @override
  String saleOversellWarningTitle(int count) {
    return 'You only have $count at home.';
  }

  @override
  String get saleOversellWarningBody =>
      'Did you bake a batch without logging it or sell from a point?';

  @override
  String saleOversellLower(int count) {
    return 'Lower to $count';
  }

  @override
  String get saleOversellForce => 'Sell anyway';

  @override
  String get saleFromBatchesPrefix => 'From ';

  @override
  String get saleNoBatchSelected => 'No finished batch';

  @override
  String saleUnbackedUnits(int count) {
    return '$count unbacked';
  }

  @override
  String get saleChangeBatchTitle => 'Which batch goes first?';

  @override
  String get saleChangeBatchAuto => 'Automatic (oldest first)';

  @override
  String get salePriceLabel => 'Price';

  @override
  String get saleModePerUnit => 'Per unit';

  @override
  String get saleModeTotal => 'Total';

  @override
  String get salePerUnitInputSuffix => 'CUP ea.';

  @override
  String get saleTotalInputSuffix => 'CUP total';

  @override
  String get saleKeypadPerUnitTitle => 'How much per unit?';

  @override
  String get saleKeypadTotalTitle => 'How much did they pay total?';

  @override
  String saleMathPerUnit(int units, String unitPrice, String total) {
    return '$units × $unitPrice = $total CUP';
  }

  @override
  String saleMathTotal(String total, int units, String unitPrice) {
    return '$total ÷ $units = $unitPrice CUP ea.';
  }

  @override
  String get saleHowPaid => 'How did they pay?';

  @override
  String get salePayCash => 'Cash';

  @override
  String get salePayTransfer => 'Transfer';

  @override
  String get saleMoneyIn => 'You receive';

  @override
  String saleProfitGain(String amount) {
    return 'earn $amount';
  }

  @override
  String saleProfitLoss(String amount) {
    return 'lose $amount';
  }

  @override
  String get saleSaveCta => 'Save sale';

  @override
  String saleSavedSnack(String amount) {
    return 'Sale saved · $amount CUP';
  }

  @override
  String get saleNoCompletedTitle => 'Finish a batch first';

  @override
  String get saleNoCompletedBody =>
      'Bake and check at least one batch before logging sales.';

  @override
  String get deliverTitle => 'Deliver to a point';

  @override
  String get deliverWhereLabel => 'Where to?';

  @override
  String get deliverWhatLabel => 'What are you taking?';

  @override
  String get deliverNoStockTitle => 'Nothing at home to take';

  @override
  String get deliverNoStockBody =>
      'When you have units at home, you choose here how many to leave at the place.';

  @override
  String get deliverNoStockCta => 'Bake';

  @override
  String deliverRowSubtitle(int home, String price) {
    return '$home at home · $price ea. there';
  }

  @override
  String deliverPriceEditTitle(String product) {
    return '$product price there';
  }

  @override
  String get deliverPriceNote =>
      'Selling point price. Tap a row to adjust it for this drop-off.';

  @override
  String deliverSuggestionAction(int count, String product) {
    return 'Take $count $product';
  }

  @override
  String deliverSuggestionCopy(int sold, int delivered, int suggested) {
    return 'Last time sold $sold of $delivered. Suggested: $suggested.';
  }

  @override
  String get deliverIfAllSold => 'If all sell';

  @override
  String get deliverPayOnDelivery => 'Pays on delivery';

  @override
  String get deliverPayOnSettle => 'Pays when settling';

  @override
  String deliverConfirmCta(int count) {
    return 'Deliver $count u';
  }

  @override
  String deliverDoneHeadline(int count, String place) {
    return 'Delivered $count u to $place';
  }

  @override
  String get deliverReminderNote => 'In 3 days we\'ll remind you to settle';

  @override
  String deliverPlaceSubEmpty(String pay) {
    return '$pay · nothing left';
  }

  @override
  String deliverPlaceSubUnits(String pay, int count) {
    return '$pay · $count u there';
  }

  @override
  String get settleTitle => 'Settle';

  @override
  String settleSubtitleDays(String place, int days) {
    return '$place · delivered $days days ago';
  }

  @override
  String settleSubtitleNew(String place) {
    return '$place · pending balance';
  }

  @override
  String settleRowMeta(int count, String price) {
    return 'delivered $count · $price ea.';
  }

  @override
  String get settleSoldLabel => 'Sold';

  @override
  String get settleLostLabel => 'Lost / spoiled';

  @override
  String get settleLeftLabel => 'Left there';

  @override
  String get settleExpectedLabel => 'Expected cash';

  @override
  String settleIncludesPriorOwed(String amount) {
    return 'Includes $amount CUP prior balance';
  }

  @override
  String get settleReceivedQuestion => 'How much did you get?';

  @override
  String get settleDiffExact => 'Exact match';

  @override
  String settleDiffLess(String amount) {
    return '$amount short';
  }

  @override
  String settleDiffMore(String amount) {
    return '$amount extra';
  }

  @override
  String settleSuggestionText(
    int sold,
    int delivered,
    String product,
    int suggested,
  ) {
    return 'Sold $sold of $delivered $product. Next time take $suggested.';
  }

  @override
  String settleRestockCta(int count) {
    return 'Deliver $count again';
  }

  @override
  String settleCloseCta(int count) {
    return 'Close settlement · $count left there';
  }

  @override
  String settleSavedSnack(String place) {
    return 'Settlement saved · $place';
  }

  @override
  String get settleNothingOpenTitle => 'All settled up';

  @override
  String get settleNothingOpenBody =>
      'This selling point has no units or balance pending right now.';

  @override
  String get purchaseTitle => 'Bought';

  @override
  String get purchaseWhatLabel => 'What did you buy?';

  @override
  String get purchaseOtherButton => 'Other';

  @override
  String get purchaseHowMuchLabel => 'How much?';

  @override
  String get purchaseTotalPaidLabel => 'Total paid?';

  @override
  String purchaseUsdPocketNote(String usd) {
    return '$usd · out of pocket';
  }

  @override
  String get purchaseUnitResultTitle => 'Unit cost';

  @override
  String purchaseCupPerUnit(String unit) {
    return 'CUP per $unit';
  }

  @override
  String purchasePreviousRate(String price) {
    return 'was $price';
  }

  @override
  String purchaseDeltaUp(int pct) {
    return 'Up $pct%';
  }

  @override
  String purchaseDeltaDown(int pct) {
    return 'Down $pct%';
  }

  @override
  String get purchaseDeltaSame => 'Same';

  @override
  String purchaseImpactLine(String product, String version, String cost) {
    return '$product $version goes to $cost CUP ea.';
  }

  @override
  String get purchaseStampSaved => 'Saved';

  @override
  String get purchaseSaveCta => 'Save purchase';

  @override
  String purchaseSavedSnack(String supply, String price, String unit) {
    return '$supply at $price per $unit';
  }

  @override
  String purchaseKeypadTitle(String qty, String unit, String supply) {
    return 'How much for $qty $unit of $supply?';
  }

  @override
  String get purchaseEmptyTitle => 'Add your first supply';

  @override
  String get purchaseEmptyBody =>
      'Log flour, oil or sugar to track what you spent and price changes.';

  @override
  String get supplyNewTitle => 'New supply';

  @override
  String get supplyNewNameLabel => 'Name';

  @override
  String get supplyNewNameHint => 'e.g. Bread flour';

  @override
  String get supplyNewUnitLabel => 'Bought by';

  @override
  String supplyNewPriceLabel(String unit) {
    return 'Price per $unit';
  }

  @override
  String get salesPeriodToday => 'Today';

  @override
  String get salesPeriodWeek => 'Week';

  @override
  String get salesReceivedToday => 'Received today';

  @override
  String get salesReceivedWeek => 'Received this week';

  @override
  String salesUnitsAndProfit(int units, String profit) {
    return '$units sold · earn $profit';
  }

  @override
  String get salesActionSettle => 'Settle';

  @override
  String salesPlacesHeader(int count) {
    return 'Selling points · $count';
  }

  @override
  String salesPlacesSummary(int onStreet, String owed) {
    return '$onStreet u out · $owed to collect';
  }

  @override
  String get salesDayToday => 'Today';

  @override
  String get salesDayYesterday => 'Yesterday';

  @override
  String get salesDayEarlier => 'This week';

  @override
  String salesEmptyWithStock(int count, String product) {
    return 'You have $count $product at home. Log each sale to see what came in and what you earned.';
  }

  @override
  String get suppliesSortUp => 'Price up';

  @override
  String get suppliesSortRecent => 'Recent';

  @override
  String get suppliesSortAlpha => 'A–Z';

  @override
  String suppliesPriceAlertLead(String supplies) {
    return '$supplies went up.';
  }

  @override
  String get suppliesPriceAlertBody => ' Tap Bought if a market price changed.';

  @override
  String get suppliesAddNew => 'New supply';

  @override
  String get suppliesDeltaEqual => 'same';

  @override
  String suppliesDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: 'Yesterday',
      zero: 'Today',
    );
    return '$_temp0';
  }

  @override
  String get galleryTitle => 'Components';

  @override
  String get gallerySubtitle => 'Interactive catalog of components and theme';

  @override
  String get gallerySectionAppearance => 'Theme & language';

  @override
  String get gallerySectionButtons => 'Buttons & actions';

  @override
  String get gallerySectionCards => 'Cards & fields';

  @override
  String get gallerySectionStepper => 'Stepper − / +';

  @override
  String get gallerySectionChips => 'Chips & selector';

  @override
  String get gallerySectionMoney => 'Signed money';

  @override
  String get gallerySectionProducts => 'Product photo';

  @override
  String get gallerySectionTimer => 'Timer';

  @override
  String get gallerySectionAlerts => 'Alerts';

  @override
  String get gallerySectionSheets => 'Confirm, Undo & keypad';

  @override
  String get gallerySectionFaces => 'Face rating';

  @override
  String get gallerySectionEmpty => 'Empty state';

  @override
  String get galleryToggleProfitLoss => 'Toggle loss / profit';

  @override
  String get galleryOpenConfirm => 'Test confirm sheet';

  @override
  String get galleryOpenKeypad => 'Open keypad';

  @override
  String get galleryConfirmTitle => 'Delete this sale?';

  @override
  String get galleryConfirmBody =>
      '25 polvorones for 2,500 CUP. The units go back to the batch.';

  @override
  String get galleryDeletedSnack => 'Sale deleted';

  @override
  String get galleryDemoGood => 'Good';

  @override
  String get galleryDemoGoodHint => 'Came out right';

  @override
  String get galleryDemoDefective => 'Defective';

  @override
  String get galleryDemoDefectiveHint => 'Broken or misshapen';

  @override
  String get galleryDemoPayCash => 'Cash';

  @override
  String get galleryDemoPayTransfer => 'Transfer';

  @override
  String get galleryDemoLiked => 'What worked';

  @override
  String get galleryDemoMissed => 'What was missing';

  @override
  String get galleryDemoChipTexture => 'Texture';

  @override
  String get galleryDemoChipFlavor => 'Flavor';

  @override
  String get galleryDemoChipGolden => 'Golden';

  @override
  String get galleryDemoChipSugar => 'Sugar';

  @override
  String get galleryDemoChipOven => 'Oven';

  @override
  String get galleryDemoChipTime => 'Time';

  @override
  String get galleryDemoProduct1 => 'Polvorones';

  @override
  String get galleryDemoProduct2 => 'Pound cake';

  @override
  String get galleryDemoProduct3 => 'Bread';

  @override
  String get galleryDemoTimerStage => 'Stage 2 of 2 · Browning';

  @override
  String get galleryDemoTimerBatch => 'Polvorones · v3 · Batch 12';

  @override
  String get galleryDemoAlertFreshTitle => '8 pound cakes are 4 days old';

  @override
  String get galleryDemoAlertFreshBody => ' at Marta\'s shop.';

  @override
  String get galleryDemoAlertCollectTitle => '3 days ago you dropped off 20';

  @override
  String get galleryDemoAlertCollectBody => ' at Corner Café.';

  @override
  String get galleryDemoTextFieldLabel => 'Product name';

  @override
  String get galleryDemoTextFieldHint => 'e.g. Butter polvorones';

  @override
  String get galleryDemoAmountFieldLabel => 'Total price';

  @override
  String get galleryDemoKeypadTitle => 'How much did you receive?';

  @override
  String get gallerySectionLoading => 'Loading & waiting (L1–L7)';

  @override
  String get galleryDemoLoadingTitle => 'Reusable waiting states';

  @override
  String get galleryDemoLoadingSkeleton => 'Preview skeleton (L2)';

  @override
  String get galleryDemoLoadingDots => 'Simulate saving (L3)';

  @override
  String get galleryDemoLoadingStep => 'Preview stepped progress (L6)';

  @override
  String get galleryDemoLoadingError => 'Preview error & retry (L7)';

  @override
  String get galleryDemoLoadingReset => 'All done';

  @override
  String get loadingSaving => 'Saving';

  @override
  String get loadingSaved => 'Done';

  @override
  String get loadingRetry => 'Try again';

  @override
  String get loadingLoadErrorTitle => 'Could not load this right now';

  @override
  String get loadingLoadErrorBody => 'Try again in a moment.';

  @override
  String loadingStepOf(int current, int total) {
    return 'Step $current of $total';
  }

  @override
  String get loadingRecalculating => 'Recalculating...';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get settingsSectionMoney => 'Money & currency';

  @override
  String get settingsCurrencyTitle => 'Main currency';

  @override
  String get settingsCurrencySub => 'Cuban peso (CUP)';

  @override
  String get settingsUsdRateTitle => 'Dollar rate';

  @override
  String settingsUsdUpdated(String rate, String dateLabel) {
    return '1 USD = $rate CUP · $dateLabel';
  }

  @override
  String get settingsSectionExtras => 'Fixed baking extras';

  @override
  String get settingsExtrasHint =>
      'Auto-selected every time you put a batch in the oven.';

  @override
  String get settingsSectionAlerts => 'Alerts & alarms';

  @override
  String get settingsPermAlertsTitle => 'Screen alerts';

  @override
  String get settingsPermExactTitle => 'Exact oven alarm';

  @override
  String get settingsPermExactSub => 'Needed if your phone saves battery';

  @override
  String get settingsPermOn => 'On';

  @override
  String get settingsPermOff => 'Off';

  @override
  String get settingsSectionScreen => 'Display & language';

  @override
  String get settingsSectionData => 'Backup & data';

  @override
  String get settingsBackupTitle => 'Save backup on device';

  @override
  String get settingsBackupSub =>
      'Lightweight file with your recipes and numbers';

  @override
  String get settingsBackupStep1 => 'Gathering your recipes and supplies…';

  @override
  String get settingsBackupStep2 => 'Building backup file…';

  @override
  String get settingsBackupDone => 'Backup ready to save or share';

  @override
  String get settingsClearSampleTitle => 'Start clean (clear sample data)';

  @override
  String get settingsClearSampleSub => 'Removes demo records';

  @override
  String get settingsClearSampleConfirmTitle => 'Clear sample data?';

  @override
  String get settingsClearSampleConfirmBody =>
      'The sample is removed. If you had your own data before loading it, that data is restored automatically.';

  @override
  String get settingsClearSampleDone => 'Sample removed; your data is back';

  @override
  String get rateSheetTitle => 'Today\'s dollar rate';

  @override
  String get rateStepHint => 'Adjust with −10 / +10 or tap the number';

  @override
  String get ratePreviousTitle => 'Recent saved rates';

  @override
  String get rateSaveToday => 'Save today\'s rate';

  @override
  String rateSavedSnack(String rate) {
    return 'Rate updated to $rate CUP';
  }

  @override
  String get rateInvalid => 'Enter a number greater than zero';

  @override
  String get rateHistoryToday => 'Today';

  @override
  String get permTitle => 'We\'ll alert you when it comes out';

  @override
  String get permBody =>
      'So not a minute slips past, we need to show the alarm even if you close the app.';

  @override
  String get permStep1Title => 'Tap «Allow» on your phone';

  @override
  String get permStep1Body =>
      'That lets the alarm ring when a baking stage finishes.';

  @override
  String get permStep2Title => 'Only useful alerts';

  @override
  String get permStep2Body =>
      'Oven timer, pending collections, and slow batches. No ads.';

  @override
  String get permGrantCta => 'Enable alerts';

  @override
  String get permSkipCta => 'Not now';

  @override
  String get permGrantedTitle => 'Alerts enabled';

  @override
  String get permGrantedBody =>
      'You\'ll hear the oven even if your screen is locked.';

  @override
  String get permGrantedCta => 'Go to oven';

  @override
  String get permDeniedTitle => 'Alerts are off';

  @override
  String get permDeniedBody =>
      'While you stay on the timer screen you\'ll still see it. You can turn them on anytime in Settings.';

  @override
  String get permDeniedEnable => 'Turn on now';

  @override
  String get permDeniedContinue => 'Continue without alerts';

  @override
  String get alertsTitle => 'Alerts & tips';

  @override
  String alertsPendingCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count things to check',
      one: '1 thing to check',
      zero: 'All caught up',
    );
    return '$_temp0';
  }

  @override
  String get alertsGroupToday => 'To do today';

  @override
  String get alertsGroupTips => 'Tips';

  @override
  String get alertsGroupPrices => 'Prices';

  @override
  String get alertsEmptyTitle => 'All quiet today';

  @override
  String get alertsEmptyBody =>
      'No aging batches, pending collections, or big supply price jumps.';

  @override
  String get alertsActionReview => 'Review batch';

  @override
  String get alertsActionSettle => 'Settle now';

  @override
  String get alertsActionCalculator => 'Check price';

  @override
  String get alertsActionDeliver => 'Deliver';

  @override
  String get alertsActionSupply => 'Log purchase';

  @override
  String get reportsTitle => 'Reports';

  @override
  String get reportsThisWeek => 'This week';

  @override
  String get reportsThisMonth => 'This month';

  @override
  String get reportsLastMonth => 'Last month';

  @override
  String get reportsCompareExplainTitle => 'Why don\'t they match?';

  @override
  String get reportsRealExplain =>
      'Real profit = what you sold minus the cost of ingredients, extras, and waste.';

  @override
  String get reportsPocketExplain =>
      'Pocket = cash collected minus what you spent restocking supplies this period.';

  @override
  String get reportsDiffHealthy =>
      'The difference comes from stock bought for future batches or consignment cash still owed.';

  @override
  String get reportsDiffLoss => 'Costs exceeded sales during this period.';

  @override
  String get reportsByProduct => 'By product';

  @override
  String get reportsByBatch => 'By batch';

  @override
  String get reportsByPlace => 'By place';

  @override
  String reportsBatchRowTitle(String product, String code) {
    return '$product · $code';
  }

  @override
  String reportsUnitsCount(int count) {
    return '$count u.';
  }

  @override
  String get reportsEmptySection => 'No activity in this period yet.';

  @override
  String get calcTitle => 'Price calculator';

  @override
  String get calcPickRecipe => 'Recipe';

  @override
  String get calcCostPerUnit => 'Cost today per unit';

  @override
  String calcYieldNote(String version, int yieldCount) {
    return '$version · yields $yieldCount u.';
  }

  @override
  String get calcModePct => 'By profit %';

  @override
  String get calcModePrice => 'By final price';

  @override
  String get calcGainLabel => 'Target profit (%)';

  @override
  String get calcPriceLabel => 'Price per unit (CUP)';

  @override
  String get calcSellAtLabel => 'Sell at';

  @override
  String get calcYouEarnLabel => 'You earn';

  @override
  String calcPerUnit(String amount) {
    return '$amount per unit';
  }

  @override
  String calcPerBatch(int yieldCount, String amount) {
    return 'Per batch ($yieldCount u.): $amount';
  }

  @override
  String get calcLossNote => 'At this price you lose money on each unit.';

  @override
  String get calcRoundNote => 'Rounded to 5 CUP steps for easier change.';

  @override
  String calcUsePriceCta(String price) {
    return 'Use $price as selling price';
  }

  @override
  String calcPriceUpdatedSnack(String product) {
    return 'Selling price updated for $product';
  }

  @override
  String get calcEmptyTitle => 'No active recipes';

  @override
  String get calcEmptyBody =>
      'Create a recipe first to calculate a selling price.';

  @override
  String get recipesPriceButton => 'Price';

  @override
  String get recipesAddProductCta => 'Product';

  @override
  String recipesVersionsBatchesMeta(int versions, int batches) {
    String _temp0 = intl.Intl.pluralLogic(
      versions,
      locale: localeName,
      other: '$versions versions',
      one: '1 version',
      zero: 'No recipes yet',
    );
    String _temp1 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches batches',
      one: '1 batch',
      zero: 'no batches',
    );
    return '$_temp0 · $_temp1';
  }

  @override
  String recipesCostSellSummary(String cost, String price) {
    return 'Costs $cost · sell at $price';
  }

  @override
  String recipesMarginGainUnit(String amount) {
    return 'earn $amount ea.';
  }

  @override
  String get recipesMarginLowSuffix => ' · tight';

  @override
  String get prodDetailEditLabel => 'Edit product';

  @override
  String prodDetailMetaSummary(String unit, int days, int batches) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    String _temp1 = intl.Intl.pluralLogic(
      batches,
      locale: localeName,
      other: '$batches batches',
      one: '1 batch',
      zero: 'no batches',
    );
    return 'Per $unit · lasts $_temp0 · $_temp1';
  }

  @override
  String get prodDetailSellAt => 'Sell at';

  @override
  String prodDetailCostVersion(String code) {
    return 'Cost ($code)';
  }

  @override
  String get prodDetailEarnUnit => 'Earn ea.';

  @override
  String get prodDetailVersionsHeading => 'Versions';

  @override
  String get prodDetailPickHeading => 'Pick versions';

  @override
  String get prodDetailCompareAction => 'Compare';

  @override
  String get prodDetailNewVersionAction => 'New version';

  @override
  String get prodDetailBestTag => 'Best';

  @override
  String get prodDetailCompareHint =>
      'Pick 2 or 3 versions to compare side by side.';

  @override
  String prodDetailBakeCta(String code) {
    return 'Bake $code';
  }

  @override
  String get prodDetailCreateFirstRecipeCta => 'Create first recipe';

  @override
  String prodDetailCompareCta(int count) {
    return 'Compare $count';
  }

  @override
  String get prodDetailCompareMinCta => 'Pick at least 2';

  @override
  String prodDetailBatchesCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches',
      one: '1 batch',
      zero: 'No batches',
    );
    return '$_temp0';
  }

  @override
  String get verDetailEditTooltip => 'Edit version';

  @override
  String verDetailCreatedOn(String title, String date) {
    return '$title · created $date';
  }

  @override
  String get verDetailCostTodayLabel => 'Cost today, per unit';

  @override
  String verDetailCostUpNote(String supplies, String price, String margin) {
    return 'Went up due to $supplies. Selling at $price earns $margin ea.';
  }

  @override
  String verDetailCostSteadyNote(String price, String margin) {
    return 'Selling at $price earns $margin ea.';
  }

  @override
  String verDetailDeltaSincePrev(String delta) {
    return '$delta vs. previous purchases';
  }

  @override
  String get verDetailTabRecipe => 'Recipe';

  @override
  String get verDetailTabHistory => 'History';

  @override
  String get verDetailIngredientsTitle => 'Ingredients';

  @override
  String verDetailYieldLabel(int count) {
    return 'Yields $count';
  }

  @override
  String get verDetailOvenTitle => 'Oven';

  @override
  String verDetailHistorySummary(String rating, String defPct) {
    return 'avg $rating/5 · $defPct% broken';
  }

  @override
  String get verDetailHistoryEmpty =>
      'No finished batches for this version yet.';

  @override
  String verDetailGoodUnits(int count) {
    return '$count good';
  }

  @override
  String verDetailBatchLabel(int number) {
    return 'Batch $number';
  }

  @override
  String verDetailVoiceLabel(int seconds) {
    return 'Voice note · ${seconds}s';
  }

  @override
  String get verDetailBakeThisCta => 'Bake this';

  @override
  String get verDetailDeleteCta => 'Delete version';

  @override
  String get verDetailDeleteConfirmTitle => 'Delete this version?';

  @override
  String get verDetailDeleteConfirmBody =>
      'Ingredients and stages will be removed. This can’t be undone.';

  @override
  String get verDetailDeleteKeep => 'No, keep it';

  @override
  String get verDetailDeleteConfirm => 'Yes, delete';

  @override
  String get verDetailDeleteHasBatches =>
      'There are batches with this version. It can’t be deleted.';

  @override
  String get verDetailDeleteLastVersion =>
      'This is the product’s only version. Create another before deleting it.';

  @override
  String get verDetailDeletedSnack => 'Version deleted';

  @override
  String verEditNewRecipeSub(String product) {
    return 'First recipe for $product';
  }

  @override
  String get verEditCloneBannerTitle => 'Will save as a new version';

  @override
  String get verEditCloneBannerBody =>
      'Since this version already has baked batches, your changes create a new version so history stays intact.';

  @override
  String get verEditTitleLabel => 'What changed or short label';

  @override
  String get verEditTitleHint => 'e.g. More butter or classic recipe';

  @override
  String get verEditAddIngredient => 'Add ingredient';

  @override
  String get verEditYieldTitle => 'How many does it yield?';

  @override
  String get verEditYieldHint => 'Recipe yield';

  @override
  String get verEditAddStage => 'Add stage';

  @override
  String get verEditStageDefaultName => 'Bake';

  @override
  String get verEditStageDefaultTemp => '180° · middle rack';

  @override
  String get verEditStageEditTitle => 'Edit stage';

  @override
  String get verEditStageNameLabel => 'Stage name';

  @override
  String get verEditStageTempLabel => 'Temperature or note';

  @override
  String get verEditRemoveStage => 'Remove stage';

  @override
  String verEditKeypadQuestion(String ingredient) {
    return 'How much $ingredient?';
  }

  @override
  String verEditKeypadPriceHelper(String amount) {
    return '≈ $amount CUP at today\'s price';
  }

  @override
  String verEditRemovedSnack(String ingredient) {
    return '$ingredient removed';
  }

  @override
  String get verEditLiveCostPrefix => 'Estimated cost';

  @override
  String verEditLiveBatchCost(String amount) {
    return '$amount per batch\nat today\'s prices';
  }

  @override
  String get verEditSaveCta => 'Save recipe';

  @override
  String get verEditNeedIngredient =>
      'Add at least one ingredient before saving.';

  @override
  String get verEditPickSupplyTitle => 'Choose a supply';

  @override
  String get verEditCreateSupplyCta => 'Create new supply';

  @override
  String verCompareTitle(String product) {
    return 'Compare $product';
  }

  @override
  String get verCompareRowCost => 'Cost';

  @override
  String get verCompareRowCostHint => 'per unit';

  @override
  String get verCompareRowRating => 'Rating';

  @override
  String get verCompareRowRatingHint => 'average';

  @override
  String get verCompareRowDefective => 'Broken';

  @override
  String get verCompareRowDefectiveHint => 'per 100';

  @override
  String get verCompareRowSellSpeed => 'Sells in';

  @override
  String get verCompareRowSellSpeedHint => 'days';

  @override
  String get verCompareRowNotes => 'Notes';

  @override
  String verCompareVerdict(String code, int wins, int total) {
    return '$code wins in $wins of $total metrics.';
  }

  @override
  String verCompareVerdictNote(String note) {
    return 'Watch out: «$note».';
  }

  @override
  String get prodEditTitleNew => 'New product';

  @override
  String get prodEditTitleEdit => 'Edit product';

  @override
  String get prodEditPhotoLabel => 'Photo';

  @override
  String get prodEditPhotoSourceTitle => 'Add product photo';

  @override
  String get prodEditPhotoChangeTitle => 'Change product photo';

  @override
  String get prodEditPhotoRemove => 'Remove photo';

  @override
  String get prodEditPreviewHint => 'How it will look';

  @override
  String get prodEditUnnamed => 'Untitled';

  @override
  String get prodEditNoPrice => 'No price';

  @override
  String prodEditPreviewMeta(String pricePart, int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days',
      one: '1 day',
    );
    return '$pricePart · lasts $_temp0';
  }

  @override
  String get prodEditNameLabel => 'Name';

  @override
  String get prodEditNameHint => 'e.g. Coconut cookies';

  @override
  String get prodEditUnitQuestion => 'How do you sell it?';

  @override
  String get prodEditUnitPiece => 'piece';

  @override
  String get prodEditUnitSlice => 'slice';

  @override
  String get prodEditUnitPack => 'pack';

  @override
  String get prodEditShelfLifeTitle => 'How many days does it keep?';

  @override
  String get prodEditShelfLifeHint => 'We remind you before stock gets stale';

  @override
  String get prodEditPriceLabel => 'Regular price';

  @override
  String prodEditPricePerUnit(String unit) {
    return 'CUP per $unit';
  }

  @override
  String get prodEditPriceHint => 'Each selling place can have its own price.';

  @override
  String prodEditPriceKeypadTitle(String unit) {
    return 'How much per $unit?';
  }

  @override
  String get prodEditPriceKeypadSub =>
      'Used for quick sales and profit tracking';

  @override
  String get prodEditNextCta => 'Continue to recipe';

  @override
  String get prodEditSaveCta => 'Save changes';

  @override
  String recipeReadySubtitle(int yieldCount) {
    return 'Recipe saved · yields $yieldCount';
  }

  @override
  String get recipeReadyCostCardTitle => 'Your cost to make it';

  @override
  String get recipeReadyPerUnitLabel => 'Per unit';

  @override
  String get recipeReadyPerBatchLabel => 'Per batch';

  @override
  String recipeReadyBatchUnitsCaption(int count) {
    return 'CUP · $count u';
  }

  @override
  String get recipeReadyShowBreakdown => 'See cost breakdown';

  @override
  String get recipeReadyHideBreakdown => 'Hide cost breakdown';

  @override
  String get recipeReadyExtrasRow => 'Gas and bags';

  @override
  String get recipeReadyExtrasCaption =>
      'From your default baking extras (Settings).';

  @override
  String get recipeReadySuggestedTitle => 'Suggested price';

  @override
  String recipeReadyResetSuggested(String price) {
    return 'Reset to $price';
  }

  @override
  String recipeReadyMarginChip(int pct) {
    return 'Earn $pct%';
  }

  @override
  String get recipeReadyEntireBatchField => 'For entire batch';

  @override
  String get recipeReadyEarnPerUnit => 'You earn per unit';

  @override
  String get recipeReadyEarnPerBatch => 'You earn per batch';

  @override
  String get recipeReadyCostWord => 'Cost';

  @override
  String recipeReadyPctLoss(int pct) {
    return 'Lose $pct%';
  }

  @override
  String recipeReadyPctGain(int pct) {
    return 'Earn $pct% over cost';
  }

  @override
  String recipeReadyLossWarning(String amount, String minPrice) {
    return 'At this price you lose $amount per unit. Raise it to at least $minPrice.';
  }

  @override
  String recipeReadyCustomNote(String price) {
    return 'Custom price. Suggested was $price.';
  }

  @override
  String get recipeReadyAutoNote =>
      'When supply prices shift, we\'ll let you know if it helps to adjust.';

  @override
  String get recipeReadyKeypadUnitTitle => 'How much per unit?';

  @override
  String get recipeReadyKeypadBatchTitle => 'How much for the whole batch?';

  @override
  String recipeReadySellCta(String price) {
    return 'Sell at $price ea.';
  }

  @override
  String supplyDetailLastPurchase(String price, String unit, String date) {
    return 'Last buy: $price / $unit · $date';
  }

  @override
  String supplyDetailNoPurchasesSub(String price, String unit) {
    return 'No buys yet · ref. $price / $unit';
  }

  @override
  String get supplyDetailEditTooltip => 'Edit supply';

  @override
  String get supplyDetailPriceHistory => 'Price history';

  @override
  String get supplyDetailNoChartData =>
      'Record purchases of this supply to see how its price changes.';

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
  String get supplyDetailUsedIn => 'Used in';

  @override
  String supplyDetailUsedInSummary(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count recipes',
      one: '1 recipe',
    );
    return 'Used in $_temp0';
  }

  @override
  String get supplyDetailNotUsedYet => 'Not used in any recipe yet.';

  @override
  String get supplyDetailConversions => 'Equivalencies';

  @override
  String supplyDetailNoConversions(String unit) {
    return 'No equivalencies yet. Helpful if you buy by $unit and measure in cups or grams.';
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
  String get supplyDetailPurchases => 'Purchases';

  @override
  String supplyDetailBuyCta(String name) {
    return 'Bought $name';
  }

  @override
  String supplyDetailUnitPriceLine(String price, String unit) {
    return '$price / $unit';
  }

  @override
  String get supplyEditTitleNew => 'New supply';

  @override
  String get supplyEditTitleEdit => 'Edit supply';

  @override
  String get supplyEditNameLabel => 'Name';

  @override
  String get supplyEditNameHint => 'e.g. Flour, Butter, Sugar';

  @override
  String get supplyEditNameRequired => 'Enter a name for the supply.';

  @override
  String get supplyEditBuyUnitTitle => 'How do you buy it?';

  @override
  String get supplyEditRefPriceLabel => 'Reference price (CUP)';

  @override
  String get supplyEditRefPriceHint => 'Used until you log your first purchase';

  @override
  String supplyEditKeypadPriceTitle(String unit) {
    return 'Price per 1 $unit';
  }

  @override
  String get supplyEditYieldsTitle => 'How much does it yield in recipes?';

  @override
  String supplyEditYieldsHint(String unit) {
    return 'Optional · converts cups or grams into cost per $unit.';
  }

  @override
  String supplyEditConvPrefix(String buyUnit) {
    return '1 $buyUnit =';
  }

  @override
  String get supplyEditAddConv => 'Another equivalency';

  @override
  String get supplyEditRemoveConvTooltip => 'Remove equivalency';

  @override
  String supplyEditExampleHeader(String price, String unit) {
    return 'If you pay $price CUP for 1 $unit:';
  }

  @override
  String supplyEditExampleLine(String recipeUnit, String cost) {
    return 'each $recipeUnit costs ~$cost CUP';
  }

  @override
  String get supplyEditExampleEmpty =>
      'Add an equivalency above to see the cost per cup, spoon, or gram.';

  @override
  String supplyEditKeypadConvTitle(String recipeUnit, String buyUnit) {
    return 'How many $recipeUnit in 1 $buyUnit?';
  }

  @override
  String get supplyEditSaveCta => 'Save supply';

  @override
  String get placesTitle => 'Places';

  @override
  String placesSummarySubtitle(int units, String owed) {
    return '$units u out · $owed CUP to collect';
  }

  @override
  String get placesEmptyTitle => 'No places yet';

  @override
  String get placesEmptyBody =>
      'Add the shops, cafes, or neighbors where you drop batches to track owed cash and freshness.';

  @override
  String get placesPayOnDelivery => 'On delivery';

  @override
  String get placesPayOnSettle => 'On settlement';

  @override
  String get placesVisitToday => 'Visited today';

  @override
  String placesVisitDaysAgo(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days d ago',
      one: '1 d ago',
    );
    return '$_temp0';
  }

  @override
  String get placesVisitNone => 'No deliveries yet';

  @override
  String get placesBadgeOld => 'Aging units';

  @override
  String get placesBadgeCollect => 'Collect';

  @override
  String get placesMetricHas => 'Has';

  @override
  String get placesMetricOwed => 'To collect';

  @override
  String get placesMetricSells => 'Sells';

  @override
  String get placesNewButton => 'New place';

  @override
  String get placeEditTitleNew => 'New place';

  @override
  String get placeEditTitleEdit => 'Edit place';

  @override
  String get placeEditNameLabel => 'Place name';

  @override
  String get placeEditNameHint => 'e.g. Corner Cafe';

  @override
  String get placeEditNameRequired => 'Enter a name for the place.';

  @override
  String get placeEditPhoneLabel => 'Phone (optional)';

  @override
  String get placeEditPhoneHint => 'e.g. +53 5234 8910';

  @override
  String get placeEditTypeLabel => 'Place type';

  @override
  String get placeEditTypeShop => 'Cafe or shop';

  @override
  String get placeEditTypeNeighbor => 'Neighbor or home';

  @override
  String get placeEditWhenPaysLabel => 'When do they pay?';

  @override
  String get placeEditPricesTitle => 'Prices at this place';

  @override
  String placeEditHomePrice(String price) {
    return 'At home: $price';
  }

  @override
  String get placeEditSameAsHome => 'Same as home';

  @override
  String placeEditKeypadPriceTitle(String product) {
    return 'Price for $product here';
  }

  @override
  String get placeEditSaveCta => 'Save place';

  @override
  String get placeDetailCallTooltip => 'Copy phone';

  @override
  String placeDetailPhoneCopied(String phone) {
    return 'Phone copied: $phone';
  }

  @override
  String get placeDetailEditTooltip => 'Edit place';

  @override
  String get placeDetailOldTitle =>
      'Some units have been sitting here several days';

  @override
  String get placeDetailOldBringBack => 'Bring back';

  @override
  String get placeDetailOldSettle => 'Settle';

  @override
  String get placeDetailTileLeftYou => 'Profit (month)';

  @override
  String get placeDetailTileSells => 'Sells';

  @override
  String get placeDetailTileCameIn => 'Collected (mo.)';

  @override
  String get placeDetailHasNow => 'Currently has';

  @override
  String get placeDetailHasNowEmpty => 'No units on display right now.';

  @override
  String placeDetailAgeMeta(int days, int shelf) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days d ago',
      one: '1 d ago',
      zero: 'Today',
    );
    return '$_temp0 · keeps $shelf d';
  }

  @override
  String placeDetailSuggestNext(int units, String product) {
    return 'Next time bring ~$units $product';
  }

  @override
  String get placeDetailSuggestTapHint => 'Tap to prepare delivery';

  @override
  String get placeDetailSettlements => 'Settlements';

  @override
  String get placeDetailSettlementsEmpty => 'No settlements recorded here yet.';

  @override
  String placeDetailHistSold(int count) {
    return 'Sold $count';
  }

  @override
  String placeDetailHistLost(int count) {
    return 'Lost $count';
  }

  @override
  String placeDetailHistReturned(int count) {
    return 'Returned $count';
  }

  @override
  String get placeDetailHistNoUnits => 'Balance payment';

  @override
  String get placeDetailBtnSettle => 'Settle';

  @override
  String get placeDetailBtnDeliver => 'Deliver';

  @override
  String get placeDetailBtnReturn => 'Return';

  @override
  String get placeReturnTitle => 'Bring back';

  @override
  String get placeReturnReturnedLabel => 'Return home';

  @override
  String get placeReturnLostLabel => 'Lost / spoiled';

  @override
  String placeReturnStillThere(int count) {
    return 'Still there: $count u';
  }

  @override
  String get placeReturnSummaryBack => 'Back home';

  @override
  String get placeReturnSummaryLoss => 'Loss';

  @override
  String get placeReturnConfirmCta => 'Confirm';

  @override
  String placeReturnSavedSnack(String place) {
    return 'Updated units for $place';
  }

  @override
  String get placeReturnEmptyTitle => 'Nothing to pick up here';

  @override
  String get placeReturnEmptyBody =>
      'This place has no open units at the moment.';

  @override
  String get timerLogChangeCta => 'Log a change';

  @override
  String get qcLogChangeTitle => 'Did anything change while baking?';

  @override
  String get qcLogChangeSub =>
      'Log ingredient tweaks, extra oven time or losses';

  @override
  String qcLogChangeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes logged',
      one: '1 change logged',
    );
    return '$_temp0';
  }

  @override
  String get salesActionLoss => 'Loss';

  @override
  String get salesActionMixed => 'Mixed sale';

  @override
  String get saleOpenMixedLink => 'Multiple products? Make a mixed sale';

  @override
  String get batchDetailTitle => 'Batch detail';

  @override
  String batchDetailBakedOn(String date, String ago) {
    return 'Baked $date · $ago';
  }

  @override
  String get batchDetailAgoToday => 'today';

  @override
  String batchDetailAgoDays(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days days ago',
      one: '1 day ago',
    );
    return '$_temp0';
  }

  @override
  String get batchDetailProfitSoFar => 'Profit so far';

  @override
  String get batchDetailCosted => 'Cost';

  @override
  String batchDetailRealUnitCost(String cost) {
    return '$cost real/ea';
  }

  @override
  String get batchDetailCameIn => 'Revenue';

  @override
  String batchDetailSoldCount(int count) {
    return '$count sold';
  }

  @override
  String batchDetailCostSummaryTitle(String total, String unitCost) {
    return 'Cost $total · $unitCost real/ea';
  }

  @override
  String batchDetailCostSummarySub(String recipeCost, int changes) {
    String _temp0 = intl.Intl.pluralLogic(
      changes,
      locale: localeName,
      other: '$changes changes',
      one: '1 change',
      zero: 'no changes',
    );
    return 'recipe: $recipeCost/ea · $_temp0';
  }

  @override
  String batchDetailWhereTitle(int good) {
    return 'Where the $good good units are';
  }

  @override
  String batchDetailWhereOf(int expected) {
    return 'of $expected';
  }

  @override
  String get batchDetailSegSold => 'Sold';

  @override
  String get batchDetailSegPlaces => 'At places';

  @override
  String get batchDetailSegHome => 'At home';

  @override
  String get batchDetailSegLost => 'Lost';

  @override
  String get batchDetailHowItWent => 'How it came out';

  @override
  String get batchDetailCreateVersionCta =>
      'Create new version with this change';

  @override
  String get batchDetailMovementsTitle => 'Movements';

  @override
  String get batchDetailMovementsEmpty =>
      'No sales, deliveries or losses for this batch yet.';

  @override
  String batchDetailSellN(int count) {
    return 'Sell $count';
  }

  @override
  String batchDetailRatingPill(int rating, String label) {
    return '$rating · $label';
  }

  @override
  String get batchDetailRating1 => 'Went badly';

  @override
  String get batchDetailRating2 => 'Weak';

  @override
  String get batchDetailRating3 => 'Okay';

  @override
  String get batchDetailRating4 => 'Came out well';

  @override
  String get batchDetailRating5 => 'Excellent';

  @override
  String batchDetailPhotoPlaceholder(int number) {
    return 'Batch $number photo';
  }

  @override
  String get batchDetailLogLossTooltip => 'Log loss';

  @override
  String get batchDetailLogChangesTooltip => 'Changes & mishaps';

  @override
  String get batchDetailDeleteCta => 'Delete batch';

  @override
  String get batchDetailDeleteConfirmTitle => 'Delete this batch?';

  @override
  String get batchDetailDeleteConfirmBody =>
      'The batch record will be removed. If it was still baking, supplies return to stock.';

  @override
  String get batchDetailDeleteKeep => 'No, keep it';

  @override
  String get batchDetailDeleteConfirm => 'Yes, delete';

  @override
  String get batchDetailDeleteHasMovements =>
      'This batch has sales, deliveries, or losses. It can’t be deleted.';

  @override
  String get batchDetailDeletedSnack => 'Batch deleted';

  @override
  String get batchDetailRecalcCostCta => 'Recalculate cost';

  @override
  String get batchDetailRecalcCostTitle => 'Recalculate this batch’s cost?';

  @override
  String get batchDetailRecalcCostBody =>
      'Fixes an inflated cost (e.g. grams charged as pounds). Sales, deliveries, and losses stay.';

  @override
  String get batchDetailRecalcCostConfirm => 'Yes, recalculate';

  @override
  String get batchDetailRecalcCostKeep => 'No, keep it';

  @override
  String batchDetailRecalcCostSnack(String cost) {
    return 'Cost corrected to $cost CUP';
  }

  @override
  String get batchEventsTitle => 'Did anything change?';

  @override
  String get batchEventsIntro =>
      'Tap what changed from the recipe. Each adjustment shows its impact on unit cost.';

  @override
  String get batchEventsIngTitle => 'Used more or less of something';

  @override
  String batchEventsIngHint(String name, String qty) {
    return '$name · recipe $qty';
  }

  @override
  String batchEventsIngDetail(
    String sign,
    String name,
    String price,
    String unit,
  ) {
    return '$sign $name at $price per $unit';
  }

  @override
  String get batchEventsMoreWord => 'More';

  @override
  String get batchEventsLessWord => 'Less';

  @override
  String get batchEventsBurnedTitle => 'Burned or broken';

  @override
  String get batchEventsBurnedHint =>
      'Their cost is spread across the good units';

  @override
  String get batchEventsBurnedDetail =>
      'Batch cost stays the same, fewer good units';

  @override
  String get batchEventsOvenTitle => 'Extra oven time';

  @override
  String get batchEventsOvenHint => 'Gas: 10 CUP per minute';

  @override
  String get batchEventsOvenDetail => 'Added to this batch\'s gas cost';

  @override
  String get batchEventsPriceTitle => 'Paid a different price';

  @override
  String batchEventsPriceHint(String name, String price, String unit) {
    return '$name · saved: $price per $unit';
  }

  @override
  String batchEventsPriceDetail(String qty, String newPrice, String oldPrice) {
    return '$qty at $newPrice instead of $oldPrice';
  }

  @override
  String get batchEventsYieldTitle => 'Came out more than expected';

  @override
  String batchEventsYieldHint(int expected) {
    return 'Expected $expected';
  }

  @override
  String get batchEventsYieldDetail => 'Same cost spread across more units';

  @override
  String get batchEventsRecipeBanner =>
      'If the ingredient change worked well, save it as a new recipe when reviewing the batch.';

  @override
  String get batchEventsUnitCostLabel => 'Cost per unit';

  @override
  String get batchEventsDeltaSame => 'same';

  @override
  String batchEventsDeltaUnit(String delta) {
    return '$delta/ea';
  }

  @override
  String batchEventsSummarySentence(
    String total,
    int units,
    String price,
    String gain,
  ) {
    return 'Batch $total CUP across $units good units. Selling at $price earns $gain/ea.';
  }

  @override
  String batchEventsSaveCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Save $count changes',
      one: 'Save 1 change',
      zero: 'Nothing changed',
    );
    return '$_temp0';
  }

  @override
  String get batchEventsSavedSnack => 'Batch real cost updated';

  @override
  String get mixedSaleTitle => 'Mixed sale';

  @override
  String get mixedSaleSubtitle => 'Several items, one payment';

  @override
  String get mixedSaleWhatQuestion => 'What did they take?';

  @override
  String mixedSaleHomeAndPrice(int home, String price) {
    return '$home at home · $price/ea';
  }

  @override
  String get mixedSaleTotalQuestion => 'How much did they pay in total?';

  @override
  String get mixedSaleDiffExact => 'Right at regular price';

  @override
  String mixedSaleDiffDiscount(String diff, String normal) {
    return 'Discounted $diff (regular $normal)';
  }

  @override
  String mixedSaleDiffTip(String diff) {
    return 'Paid $diff extra';
  }

  @override
  String get mixedSaleSplitTitle => 'How it splits';

  @override
  String get mixedSaleResetSplit => 'Split again';

  @override
  String get mixedSaleSplitHint =>
      'Split by your prices. Tap any item to lock a custom amount and the rest adjusts.';

  @override
  String mixedSaleLineMath(int units, String per) {
    return '$units × $per/ea';
  }

  @override
  String mixedSaleKeypadLineTitle(String product) {
    return 'How much was $product?';
  }

  @override
  String mixedSaleKeypadTotalHelper(String normal) {
    return 'Regular price would be $normal CUP';
  }

  @override
  String mixedSaleSaveCta(int units, String total) {
    return 'Save · $units u for $total';
  }

  @override
  String mixedSaleSavedSnack(String total) {
    return 'Mixed sale saved · $total CUP';
  }

  @override
  String get saleDetailTitle => 'Sale';

  @override
  String get saleDetailEditTitle => 'Edit sale';

  @override
  String saleDetailMixedHeader(int units) {
    return 'Mixed sale · $units u';
  }

  @override
  String saleDetailMeta(String when, String method) {
    return '$when · at home · $method';
  }

  @override
  String get saleDetailCameIn => 'Received';

  @override
  String get saleDetailPrice => 'Price';

  @override
  String saleDetailPerUnit(String price) {
    return '$price/ea';
  }

  @override
  String get saleDetailUnitsLabel => 'Units';

  @override
  String get saleDetailUnitPriceLabel => 'Unit price';

  @override
  String get saleDetailTotalLabel => 'Total';

  @override
  String get saleDetailYouEarned => 'Profit';

  @override
  String saleDetailFromBatches(String summary) {
    return 'Taken from $summary';
  }

  @override
  String get saleDetailEditHint =>
      'If you change units, leftover units return to the newest batch.';

  @override
  String get saleDetailDeleteCta => 'Delete';

  @override
  String get saleDetailEditCta => 'Edit';

  @override
  String get saleDetailSaveEditCta => 'Save changes';

  @override
  String get saleDetailDeleteConfirmTitle => 'Delete this sale?';

  @override
  String saleDetailDeleteConfirmBody(int units, String amount) {
    return '$units units for $amount CUP. Units return to their batches.';
  }

  @override
  String get saleDetailDeleteKeep => 'No, keep it';

  @override
  String get saleDetailDeleteConfirm => 'Yes, delete';

  @override
  String saleDetailUpdatedSnack(String amount) {
    return 'Sale updated · $amount CUP';
  }

  @override
  String get saleDetailDeletedTitle => 'Sale deleted';

  @override
  String saleDetailDeletedBody(int units) {
    return 'The $units units returned to their batches.';
  }

  @override
  String get saleDetailDeletedSnack => 'Sale deleted';

  @override
  String get lossTitle => 'Loss';

  @override
  String get lossSubtitle => 'What couldn\'t be sold';

  @override
  String get lossWhereQuestion => 'Where were they?';

  @override
  String get lossWhereHome => 'At home';

  @override
  String get lossWherePlace => 'At a place';

  @override
  String get lossWhatQuestion => 'What was lost?';

  @override
  String lossAvailThere(int count) {
    return '$count there';
  }

  @override
  String get lossNoneThere => 'none';

  @override
  String get lossHowMany => 'How many?';

  @override
  String lossBatchAgeSub(int batch, int days, int shelf) {
    return 'From B$batch · ${days}d ago · keeps ${shelf}d';
  }

  @override
  String lossOldestBatchSub(int avail) {
    return 'From oldest batch · $avail there';
  }

  @override
  String get lossReasonQuestion => 'What happened?';

  @override
  String get lossReasonBroken => 'Broken';

  @override
  String get lossReasonBurned => 'Burned';

  @override
  String get lossReasonStale => 'Went stale';

  @override
  String get lossReasonGifted => 'Gave away';

  @override
  String get lossReasonEaten => 'We ate it';

  @override
  String get lossImpactCostPrefix => 'What they cost you.';

  @override
  String lossHintStale(String product) {
    return 'Bring fewer $product next time.';
  }

  @override
  String get lossHintBurned => 'Will stay logged on the batch.';

  @override
  String get lossHintDefault => 'Doesn\'t change your sale price.';

  @override
  String get lossSaveCta => 'Log loss';

  @override
  String lossSavedSnack(int units, String product) {
    return 'Loss logged · $units $product';
  }

  @override
  String get lossEmptyTitle => 'No available units';

  @override
  String get lossEmptyBody =>
      'Once you have stock at home or at a place you can log losses here.';

  @override
  String get qcPhotoSourceTitle => 'Add batch photo';

  @override
  String get qcPhotoSourceCamera => 'Take photo with camera';

  @override
  String get qcPhotoSourceGallery => 'Choose from gallery';

  @override
  String get qcPhotoCameraUnavailable =>
      'Camera unavailable here; opening your photo library instead.';

  @override
  String get qcPhotoPermissionDenied =>
      'Allow camera or photo access in device Settings.';

  @override
  String get qcVoicePermissionDenied =>
      'Microphone permission is needed to record voice notes.';

  @override
  String get qcVoiceUnavailable =>
      'Microphone is not available on this device or simulator.';

  @override
  String get alertsGroupShopping => 'Shopping list';

  @override
  String get alertsActionShoppingList => 'View list';

  @override
  String get suppliesTabWarehouse => 'Warehouse';

  @override
  String get suppliesTabPrices => 'Prices';

  @override
  String suppliesWarehouseLowBanner(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count supplies low · View shopping list',
      one: '1 supply low · View shopping list',
    );
    return '$_temp0';
  }

  @override
  String suppliesWarehouseStock(String qty, String unit) {
    return '$qty $unit in stock';
  }

  @override
  String suppliesWarehouseMin(String qty) {
    return 'min $qty';
  }

  @override
  String get suppliesWarehouseNoMin => 'no min';

  @override
  String get suppliesWarehouseLowBadge => 'Low';

  @override
  String get suppliesWarehouseShoppingBtn => 'Shopping list';

  @override
  String get supplyDetailWarehouseTitle => 'In your warehouse';

  @override
  String supplyDetailInStock(String qty, String unit) {
    return '$qty $unit left';
  }

  @override
  String get supplyDetailMinStockLabel => 'Alert me below';

  @override
  String get supplyDetailCountBtn => 'Count what\'s left';

  @override
  String get supplyDetailCapacityTitle => 'Enough to bake';

  @override
  String supplyDetailCapacityBatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '~$count batches',
      one: '1 batch',
      zero: '0 batches',
    );
    return '$_temp0';
  }

  @override
  String get supplyDetailMovementsTitle => 'Warehouse movements';

  @override
  String get supplyDetailMovementsEmpty =>
      'No warehouse movements recorded yet.';

  @override
  String supplyDetailMovementRem(String date, String qty, String unit) {
    return '$date · $qty $unit left';
  }

  @override
  String purchaseStockPreview(String added, String unit, String total) {
    return '+$added $unit to stock · you\'ll have $total $unit';
  }

  @override
  String purchaseQueueProgress(int current, int total) {
    return 'Purchase $current of $total';
  }

  @override
  String purchaseSavedNextSnack(String name) {
    return '$name saved · next item';
  }

  @override
  String get shoppingListTitle => 'Shopping list';

  @override
  String get shoppingListSubtitle => 'Items below your minimum';

  @override
  String get shoppingListEmptyTitle => 'Everything stocked';

  @override
  String get shoppingListEmptyBody =>
      'No supply is below the minimum level you set.';

  @override
  String shoppingListNeedLine(String current, String unit, String min) {
    return '$current $unit left · min $min';
  }

  @override
  String shoppingListSuggestedBuy(String qty, String unit) {
    return 'Buy ~$qty $unit';
  }

  @override
  String get shoppingListEstimatedTotal => 'Estimated total';

  @override
  String shoppingListSelectedCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Log $count purchases',
      one: 'Log 1 purchase',
      zero: 'Check off what you bought',
    );
    return '$_temp0';
  }

  @override
  String get shoppingListTipBody =>
      'Suggested amounts cover 3 batches of what you bake most. Tap an item to check it off as bought.';

  @override
  String shoppingListItemsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return '$_temp0';
  }

  @override
  String shoppingListCheckedOfTotal(int selected, int total) {
    return '$selected of $total checked';
  }

  @override
  String shoppingListUnitPriceAt(String price, String unit) {
    return 'at $price /$unit';
  }

  @override
  String shoppingListUnitPriceEach(String price) {
    return 'at $price each';
  }

  @override
  String get shoppingListShareTooltip => 'Copy list';

  @override
  String get shoppingListCopiedSnack => 'Shopping list copied to clipboard';

  @override
  String get shoppingListShareHeader => 'Shopping list:';

  @override
  String stockCountTitle(String name) {
    return 'How much $name is left?';
  }

  @override
  String stockCountSubtitle(String qty, String unit) {
    return 'App expects $qty $unit';
  }

  @override
  String get stockCountMeasuredLabel => 'You counted';

  @override
  String get stockCountExactDiff => 'Matches app count';

  @override
  String stockCountMoreDiff(String diff, String unit) {
    return '+$diff $unit more than app';
  }

  @override
  String stockCountLessDiff(String diff, String unit) {
    return '−$diff $unit less than app';
  }

  @override
  String get stockCountReasonTitle => 'Why the difference?';

  @override
  String get stockCountReasonError => 'I misrecorded earlier';

  @override
  String get stockCountReasonSpoiled => 'Spoiled or spilled';

  @override
  String get stockCountReasonHome => 'Used at home';

  @override
  String stockCountLossImpactNote(String amount) {
    return 'This loss is worth ~$amount CUP and will count against your real profit.';
  }

  @override
  String get stockCountSaveCta => 'Save count';

  @override
  String stockCountSavedSnack(String qty, String unit) {
    return 'Stock updated · $qty $unit';
  }

  @override
  String get bakeIngWarehouseTitle => 'Deducted from stock';

  @override
  String bakeIngWarehouseLine(String deduct, String unit, String after) {
    return '−$deduct $unit · $after $unit left';
  }

  @override
  String get bakeIngShortageTitle => 'Short in stock, you can still bake';

  @override
  String bakeIngShortageLine(String name, String short, String unit) {
    return '$name: short by $short $unit';
  }

  @override
  String notifLowStockTitle(String names) {
    return 'Running low on $names';
  }

  @override
  String get notifLowStockBody => 'Tap to open your shopping list.';

  @override
  String suppliesLowTitleSingle(String name) {
    return 'Running low on $name.';
  }

  @override
  String suppliesLowTitleMany(int count) {
    return '$count supplies are running low.';
  }

  @override
  String suppliesLowSubBatches(int count, String product) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches',
      one: '1 batch',
      zero: '0 batches',
    );
    return 'Enough for $_temp0 of $product.';
  }

  @override
  String get suppliesLowActionBtn => 'View shopping list';

  @override
  String get suppliesRowLowStatus => 'Running low';

  @override
  String suppliesRowLowWithBatches(int count) {
    return 'Running low · enough for $count';
  }

  @override
  String suppliesRowEnoughBatches(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Enough for $count batches',
      one: 'Enough for 1 batch',
      zero: 'Enough for 0 batches',
    );
    return '$_temp0';
  }

  @override
  String get suppliesRowUnused => 'Not used in active recipes';

  @override
  String suppliesRowMinLabel(String qty, String unit) {
    return 'min $qty $unit';
  }

  @override
  String get supplyDetailHeroLabel => 'In stock';

  @override
  String supplyDetailWorthOnly(String amount) {
    return 'worth $amount CUP';
  }

  @override
  String supplyDetailEquivAndWorth(String qty, String unit, String amount) {
    return '≈ $qty $unit · worth $amount CUP';
  }

  @override
  String get supplyDetailMinTitle => 'Alert me below';

  @override
  String supplyDetailMinHintUsage(String product, String qty, String unit) {
    return 'One batch of $product uses $qty $unit';
  }

  @override
  String get supplyDetailMovementsHeader => 'In & out';

  @override
  String supplyDetailChipBatches(int count, String product) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count batches',
      one: '1 batch',
    );
    return '$_temp0 $product';
  }

  @override
  String supplyDetailMovementLeft(String qty, String unit) {
    return '$qty $unit left';
  }

  @override
  String get recordBatchTitle => 'Already baked';

  @override
  String get recordBatchIntro =>
      'Log a batch you baked without the timer. We calculate cost from the recipe and deduct pantry stock.';

  @override
  String get recordBatchGoodUnitsLabel => 'Good units';

  @override
  String recordBatchGoodUnitsHint(int yield) {
    return 'Recipe yields $yield · set what you made';
  }

  @override
  String get recordBatchDefectiveLabel => 'Defective units';

  @override
  String get recordBatchDefectiveHint => 'Optional · not for sale';

  @override
  String get recordBatchCostTitle => 'Cost of this batch';

  @override
  String get recordBatchTotalCostLabel => 'Total';

  @override
  String get recordBatchUnitCostLabel => 'Cost per good unit';

  @override
  String recordBatchScaleNote(String mult, int units) {
    return 'Scale ×$mult · $units made in total';
  }

  @override
  String get recordBatchShortageTitle =>
      'Some pantry items are short, but you can still log it';

  @override
  String get recordBatchWarehouseTitle => 'Taken from pantry';

  @override
  String get recordBatchSaveCta => 'Log batch';

  @override
  String get recordBatchSavedSnack => 'Batch logged. You can sell it now.';

  @override
  String get recordBatchCta => 'Already baked';

  @override
  String get bakeSelectRecordBatchCta => 'Already baked (no timer)';
}
