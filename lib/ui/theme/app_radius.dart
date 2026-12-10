import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Radios y ángulos del sistema de diseño.
abstract final class AppRadius {
  static const double pill = 999;
  static const double key = 16;
  static const double card = 20;
  static const double hero = 24;
  static const double sheetTop = 28;

  static const double navTagTop = 14;
  static const double navTagBottom = 18;
  static const double navTagTiltRad = -3 * math.pi / 180;

  static const BorderRadius pillBorder = BorderRadius.all(
    Radius.circular(pill),
  );
  static const BorderRadius keyBorder = BorderRadius.all(Radius.circular(key));
  static const BorderRadius cardBorder = BorderRadius.all(
    Radius.circular(card),
  );
  static const BorderRadius heroBorder = BorderRadius.all(
    Radius.circular(hero),
  );
  static const BorderRadius sheetBorder = BorderRadius.vertical(
    top: Radius.circular(sheetTop),
  );
  static const BorderRadius navTagBorder = BorderRadius.vertical(
    top: Radius.circular(navTagTop),
    bottom: Radius.circular(navTagBottom),
  );
}
