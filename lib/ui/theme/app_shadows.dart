import 'package:flutter/material.dart';

/// Sombras duras sin desenfoque usadas solo en superficies apretables.
abstract final class AppShadows {
  static const Offset hardOffset = Offset(3, 3);
  static const Offset hardOffsetLg = Offset(4, 4);

  static BoxShadow hard(Color color, {Offset offset = hardOffset}) {
    return BoxShadow(
      color: color,
      offset: offset,
      blurRadius: 0,
      spreadRadius: 0,
    );
  }

  static BoxShadow hardLg(Color color) => hard(color, offset: hardOffsetLg);
}
