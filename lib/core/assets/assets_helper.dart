/// Centraliza las rutas de recursos estáticos y familias tipográficas
/// para evitar cadenas literales dispersas en la interfaz.
abstract final class AssetsHelper {
  static const String fontBricolageFamily = 'BricolageGrotesque';

  static String fontBricolagePath() => 'assets/fonts/BricolageGrotesque.ttf';

  static const String soundOvenBell = 'sounds/oven_bell.wav';
  static const String soundBakeryChime = 'sounds/bakery_chime.wav';
  static const String soundPantryJar = 'sounds/pantry_jar.wav';
  static const String soundOvenStart = 'sounds/oven_start.wav';
  static const String soundTimerPlus = 'sounds/timer_plus.wav';
  static const String soundCashRegister = 'sounds/cash_register.wav';
  static const String soundBasketBought = 'sounds/basket_bought.wav';
  static const String soundBatchSaved = 'sounds/batch_saved.wav';
  static const String soundPaperStamp = 'sounds/paper_stamp.wav';
  static const String soundLossSoftThud = 'sounds/loss_soft_thud.wav';
  static const String soundDoughPop = 'sounds/dough_pop.wav';
  static const String soundUndoWhoosh = 'sounds/undo_whoosh.wav';
}
