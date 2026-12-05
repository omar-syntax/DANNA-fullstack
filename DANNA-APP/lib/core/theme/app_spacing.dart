// ignore: deprecated_member_use
import 'package:flutter/material.dart';

abstract final class AppSpacing {
  static const double xxs = 2;
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
  static const double xxxl = 48;
  static const double display = 64;

  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 20;
  static const double radiusXl = 26;
  static const double radiusXxl = 34;
  static const double radiusPill = 999;
  static const double touchTarget = 48;
  static const double iconXs = 16;
  static const double iconSm = 20;
  static const double iconMd = 24;
  static const double iconLg = 32;

  static const double contentMaxWidth = 1160;
  static const double navigationMaxWidth = 760;
  static const double navigationBarHeight = 66;
  static const double navigationBottomGap = 16;

  static double floatingNavSpace(BuildContext context) {
    if (MediaQuery.viewInsetsOf(context).bottom > 0) return 0;
    final safeBottom = MediaQuery.viewPaddingOf(context).bottom;
    final bottomSpace = safeBottom > navigationBottomGap
        ? safeBottom
        : navigationBottomGap;
    return navigationBarHeight + bottomSpace;
  }

  static const EdgeInsets screenPadding = EdgeInsets.symmetric(
    horizontal: lg,
    vertical: xl,
  );
  static const EdgeInsets cardPadding = EdgeInsets.all(lg);
  static const EdgeInsets sectionPadding = EdgeInsets.only(bottom: xl);
}
