// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

abstract final class AppMotion {
  static const Duration instant = Duration(milliseconds: 80);
  static const Duration micro = Duration(milliseconds: 160);
  static const Duration standard = Duration(milliseconds: 280);
  static const Duration emphasized = Duration(milliseconds: 380);
  static const Duration splash = Duration(milliseconds: 2100);

  static const Curve enterCurve = Curves.easeOutCubic;
  static const Curve moveCurve = Curves.easeInOutCubic;
  static const Curve pressCurve = Curves.easeOut;

  static Duration effective(BuildContext context, Duration motion) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return reduceMotion ? Duration.zero : motion;
  }

  static PageRouteBuilder<T> fadeThrough<T>({required Widget page}) {
    return PageRouteBuilder<T>(
      transitionDuration: standard,
      reverseTransitionDuration: standard,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final fade = CurvedAnimation(parent: animation, curve: enterCurve);
        return FadeTransition(opacity: fade, child: child);
      },
    );
  }

  static PageRouteBuilder<T> slideAndFade<T>({required Widget page}) {
    return PageRouteBuilder<T>(
      transitionDuration: standard,
      reverseTransitionDuration: emphasized,
      pageBuilder: (_, _, _) => page,
      transitionsBuilder: (_, animation, _, child) {
        final curved = CurvedAnimation(parent: animation, curve: enterCurve);
        final offset = Tween<Offset>(
          begin: const Offset(0.035, 0),
          end: Offset.zero,
        ).animate(curved);
        return SlideTransition(
          position: offset,
          child: FadeTransition(opacity: curved, child: child),
        );
      },
    );
  }
}

/// App-wide page transition: a soft fade with a short vertical lift, plus a
/// gentle dim of the page underneath while a new page is on top.
///
/// The motion is intentionally short and subtle so navigation feels polished
/// without becoming distracting. When the platform asks for reduced motion,
/// the child is returned untouched.
class DannaPageTransitionsBuilder extends PageTransitionsBuilder {
  const DannaPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return child;

    final enter = CurvedAnimation(
      parent: animation,
      curve: AppMotion.enterCurve,
      reverseCurve: Curves.easeInCubic,
    );
    final underneath = CurvedAnimation(
      parent: secondaryAnimation,
      curve: AppMotion.enterCurve,
    );

    return SlideTransition(
      position: Tween<Offset>(
        begin: const Offset(0, 0.035),
        end: Offset.zero,
      ).animate(enter),
      child: FadeTransition(
        opacity: Tween<double>(begin: 0, end: 1).animate(enter),
        child: FadeTransition(
          opacity: Tween<double>(begin: 1, end: 0.94).animate(underneath),
          child: child,
        ),
      ),
    );
  }
}
