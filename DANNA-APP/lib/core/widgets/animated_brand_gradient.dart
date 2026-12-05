// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

class AnimatedBrandGradient extends StatefulWidget {
  const AnimatedBrandGradient({
    super.key,
    required this.child,
    this.borderRadius = AppSpacing.radiusXxl,
    this.duration = const Duration(seconds: 12),
  });

  final Widget child;
  final double borderRadius;
  final Duration duration;

  @override
  State<AnimatedBrandGradient> createState() => _AnimatedBrandGradientState();
}

class _AnimatedBrandGradientState extends State<AnimatedBrandGradient>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(vsync: this, duration: widget.duration);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      return _GradientSurface(
        gradient: AppColors.deepGradient,
        borderRadius: widget.borderRadius,
        child: widget.child,
      );
    }

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _GradientSurface(
        gradient:
            LinearGradient.lerp(
              AppColors.deepGradient,
              AppColors.tealGradient,
              _controller.value,
            ) ??
            AppColors.deepGradient,
        borderRadius: widget.borderRadius,
        child: widget.child,
      ),
    );
  }
}

class _GradientSurface extends StatelessWidget {
  const _GradientSurface({
    required this.gradient,
    required this.borderRadius,
    required this.child,
  });

  final LinearGradient gradient;
  final double borderRadius;
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(borderRadius),
    child: DecoratedBox(
      decoration: BoxDecoration(gradient: gradient),
      child: child,
    ),
  );
}
