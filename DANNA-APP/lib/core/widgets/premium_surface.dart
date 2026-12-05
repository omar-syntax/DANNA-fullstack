// ignore_for_file: deprecated_member_use
import 'dart:ui';

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_decorations.dart';
import '../theme/app_motion.dart';
import '../theme/app_spacing.dart';

class PremiumSurface extends StatelessWidget {
  const PremiumSurface({
    super.key,
    required this.child,
    this.padding,
    this.margin,
    this.radius = AppSpacing.radiusLg,
    this.color,
    this.borderColor,
    this.shadow = true,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final surface =
        color ??
        (Theme.of(context).brightness == Brightness.dark
            ? AppColors.darkSurface
            : Colors.white);
    return Container(
      margin: margin,
      padding: padding,
      decoration: BoxDecoration(
        color: surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? Theme.of(context).colorScheme.outlineVariant,
        ),
        boxShadow: shadow ? AppDecorations.cardShadow : null,
      ),
      child: child,
    );
  }
}

class PremiumGlassSurface extends StatelessWidget {
  const PremiumGlassSurface({
    super.key,
    required this.child,
    this.radius = AppSpacing.radiusXxl,
    this.blur = 16,
    this.padding,
  });

  final Widget child;
  final double radius;
  final double blur;
  final EdgeInsetsGeometry? padding;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: reduceMotion
            ? ImageFilter.blur(sigmaX: 0, sigmaY: 0)
            : ImageFilter.blur(sigmaX: blur, sigmaY: blur),
        child: Container(
          padding: padding,
          decoration: AppDecorations.glass(
            radius: radius,
            color: Colors.white.withValues(alpha: 0.88),
            borderColor: Colors.white.withValues(alpha: 0.96),
          ),
          child: child,
        ),
      ),
    );
  }
}

class PremiumPressable extends StatefulWidget {
  const PremiumPressable({
    super.key,
    required this.child,
    required this.onTap,
    this.borderRadius = AppSpacing.radiusLg,
  });

  final Widget child;
  final VoidCallback onTap;
  final double borderRadius;

  @override
  State<PremiumPressable> createState() => _PremiumPressableState();
}

class _PremiumPressableState extends State<PremiumPressable> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    return GestureDetector(
      onTapDown: (_) => setState(() => _pressed = true),
      onTapCancel: () => setState(() => _pressed = false),
      onTapUp: (_) => setState(() => _pressed = false),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: _pressed && !reduceMotion ? 0.985 : 1,
        duration: AppMotion.effective(context, AppMotion.micro),
        curve: AppMotion.pressCurve,
        child: ClipRRect(
          borderRadius: BorderRadius.circular(widget.borderRadius),
          child: widget.child,
        ),
      ),
    );
  }
}
