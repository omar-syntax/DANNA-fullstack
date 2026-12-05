// ignore_for_file: deprecated_member_use
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

abstract final class DannaImageRatio {
  static const double hero = 16 / 10;
  static const double card = 4 / 3;
  static const double portrait = 3 / 4;
  static const double square = 1;
  static const double article = 16 / 9;
}

class DannaImage extends StatelessWidget {
  const DannaImage({
    super.key,
    this.assetPath,
    this.networkUrl,
    this.semanticLabel,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.borderRadius = AppSpacing.radiusLg,
  });

  final String? assetPath;
  final String? networkUrl;
  final String? semanticLabel;
  final BoxFit fit;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: width,
      height: height,
      color: AppColors.surfaceMuted,
      alignment: AlignmentDirectional.center,
      child: Icon(
        Icons.image_outlined,
        size: 28,
        color: AppColors.primary.withValues(alpha: 0.42),
      ),
    );

    Widget image;
    if (assetPath != null) {
      image = Image.asset(
        assetPath!,
        fit: fit,
        width: width,
        height: height,
        semanticLabel: semanticLabel,
        excludeFromSemantics: semanticLabel == null,
      );
    } else if (networkUrl != null) {
      image = CachedNetworkImage(
        imageUrl: networkUrl!,
        fit: fit,
        width: width,
        height: height,
        fadeInDuration: Duration.zero,
        fadeOutDuration: Duration.zero,
        placeholder: (_, _) => placeholder,
        errorWidget: (_, _, _) => placeholder,
      );
    } else {
      image = placeholder;
    }

    return Semantics(
      image: true,
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(borderRadius),
        child: image,
      ),
    );
  }
}
