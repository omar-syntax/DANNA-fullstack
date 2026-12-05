// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'app_colors.dart';

/// Shared depth treatments. Shadows stay soft and blue-tinted so cards feel
/// light against the pale clinical background.
abstract final class AppDecorations {
  static const List<BoxShadow> cardShadow = <BoxShadow>[
    BoxShadow(color: Color(0x14102F50), blurRadius: 24, offset: Offset(0, 10)),
  ];

  static const List<BoxShadow> softShadow = <BoxShadow>[
    BoxShadow(color: Color(0x0F102F50), blurRadius: 16, offset: Offset(0, 6)),
  ];

  static const List<BoxShadow> floatingShadow = <BoxShadow>[
    BoxShadow(color: Color(0x24102F50), blurRadius: 30, offset: Offset(0, 14)),
    BoxShadow(color: Color(0x14FFFFFF), blurRadius: 2, offset: Offset(0, -1)),
  ];

  static BoxDecoration glass({
    double radius = 28,
    Color color = const Color(0xCCFFFFFF),
    Color borderColor = const Color(0xB3FFFFFF),
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: borderColor, width: 1),
    boxShadow: floatingShadow,
  );

  static BoxDecoration card({
    double radius = 20,
    Color color = Colors.white,
    bool shadow = true,
  }) => BoxDecoration(
    color: color,
    borderRadius: BorderRadius.circular(radius),
    border: Border.all(color: AppColors.border),
    boxShadow: shadow ? softShadow : null,
  );
}
