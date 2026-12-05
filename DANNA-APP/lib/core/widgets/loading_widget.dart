// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Lightweight shimmer that respects the platform reduced-motion preference.
class ShimmerBox extends StatefulWidget {
  const ShimmerBox({
    super.key,
    required this.height,
    this.width = double.infinity,
    this.radius = AppSpacing.radiusSm,
  });

  final double height;
  final double width;
  final double radius;

  @override
  State<ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<ShimmerBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final base = AppColors.gray100;
    final highlight = Colors.white.withValues(alpha: 0.9);
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;

    return ClipRRect(
      borderRadius: BorderRadius.circular(widget.radius),
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, child) {
          if (reduceMotion) return child!;
          final value = _controller.value;
          return ShaderMask(
            blendMode: BlendMode.srcATop,
            shaderCallback: (bounds) => LinearGradient(
              begin: AlignmentDirectional.centerStart,
              end: AlignmentDirectional.centerEnd,
              colors: <Color>[base, highlight, base],
              stops: const <double>[0.15, 0.5, 0.85],
              transform: _SlideGradient(value),
            ).createShader(bounds),
            child: child,
          );
        },
        child: Container(
          height: widget.height,
          width: widget.width,
          color: base,
        ),
      ),
    );
  }
}

class _SlideGradient extends GradientTransform {
  const _SlideGradient(this.progress);

  final double progress;

  @override
  Matrix4 transform(Rect bounds, {TextDirection? textDirection}) {
    final dx = (progress * 2 - 0.5) * bounds.width;
    return Matrix4.translationValues(dx, 0, 0);
  }
}

class HospitalCardSkeleton extends StatelessWidget {
  const HospitalCardSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(AppSpacing.radiusLg),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          ShimmerBox(width: 92, height: 92, radius: AppSpacing.radiusMd),
          SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ShimmerBox(height: 12, width: 90),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(height: 16),
                SizedBox(height: AppSpacing.sm),
                ShimmerBox(height: 12, width: 150),
                SizedBox(height: AppSpacing.md),
                ShimmerBox(height: 12, width: 110),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class HospitalListSkeleton extends StatelessWidget {
  const HospitalListSkeleton({super.key, this.itemCount = 4});

  final int itemCount;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: List<Widget>.generate(
        itemCount,
        (_) => const Padding(
          padding: EdgeInsets.only(bottom: AppSpacing.md),
          child: HospitalCardSkeleton(),
        ),
      ),
    );
  }
}

/// Generic loading state used by search and details.
class LoadingWidget extends StatelessWidget {
  const LoadingWidget({
    super.key,
    this.message,
    this.list = false,
    this.itemCount = 4,
  });

  final String? message;
  final bool list;
  final int itemCount;

  @override
  Widget build(BuildContext context) {
    if (list) return HospitalListSkeleton(itemCount: itemCount);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const SizedBox(
            width: 34,
            height: 34,
            child: CircularProgressIndicator(strokeWidth: 2.6),
          ),
          if (message != null) ...<Widget>[
            const SizedBox(height: AppSpacing.lg),
            Text(
              message!,
              textAlign: TextAlign.center,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ],
        ],
      ),
    );
  }
}
