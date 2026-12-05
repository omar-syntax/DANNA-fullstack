// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import 'danna_image.dart';
import 'premium_surface.dart';

class PremiumCardHeader extends StatelessWidget {
  const PremiumCardHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final subtitleWidget = subtitle == null
        ? null
        : Text(
            subtitle!,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall,
          );
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleMedium,
              ),
              if (subtitleWidget != null) const SizedBox(height: AppSpacing.xs),
              ?subtitleWidget,
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

class HospitalFeatureCard extends StatelessWidget {
  const HospitalFeatureCard({
    super.key,
    required this.title,
    this.location,
    this.status,
    this.assetPath,
    this.networkUrl,
    this.onTap,
  });

  final String title;
  final String? location;
  final Widget? status;
  final String? assetPath;
  final String? networkUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = PremiumSurface(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (assetPath != null || networkUrl != null)
            AspectRatio(
              aspectRatio: DannaImageRatio.card,
              child: DannaImage(
                assetPath: assetPath,
                networkUrl: networkUrl,
                semanticLabel: title,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          PremiumCardHeader(title: title, subtitle: location),
          if (status != null) ...[
            const SizedBox(height: AppSpacing.sm),
            status!,
          ],
        ],
      ),
    );
    return onTap == null
        ? content
        : PremiumPressable(onTap: onTap!, child: content);
  }
}

class DoctorFeatureCard extends StatelessWidget {
  const DoctorFeatureCard({
    super.key,
    required this.name,
    required this.specialty,
    this.assetPath,
    this.networkUrl,
    this.verified = false,
    this.onTap,
  });

  final String name;
  final String specialty;
  final String? assetPath;
  final String? networkUrl;
  final bool verified;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = PremiumSurface(
      padding: const EdgeInsets.all(AppSpacing.md),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 72,
            height: 88,
            child: DannaImage(
              assetPath: assetPath,
              networkUrl: networkUrl,
              semanticLabel: name,
              borderRadius: AppSpacing.radiusMd,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: AppSpacing.xs),
                Text(specialty, style: Theme.of(context).textTheme.bodySmall),
                if (verified) ...[
                  const SizedBox(height: AppSpacing.sm),
                  const Icon(
                    Icons.verified_rounded,
                    size: AppSpacing.iconSm,
                    color: AppColors.primary,
                    semanticLabel: 'Verified',
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
    return onTap == null
        ? content
        : PremiumPressable(onTap: onTap!, child: content);
  }
}

class ProductFeatureCard extends StatelessWidget {
  const ProductFeatureCard({
    super.key,
    required this.title,
    this.price,
    this.assetPath,
    this.networkUrl,
    this.trailing,
    this.onTap,
  });

  final String title;
  final String? price;
  final String? assetPath;
  final String? networkUrl;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = PremiumSurface(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (assetPath != null || networkUrl != null)
            AspectRatio(
              aspectRatio: DannaImageRatio.square,
              child: DannaImage(
                assetPath: assetPath,
                networkUrl: networkUrl,
                semanticLabel: title,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          PremiumCardHeader(title: title, subtitle: price, trailing: trailing),
        ],
      ),
    );
    return onTap == null
        ? content
        : PremiumPressable(onTap: onTap!, child: content);
  }
}

class ArticleFeatureCard extends StatelessWidget {
  const ArticleFeatureCard({
    super.key,
    required this.title,
    this.source,
    this.updatedLabel,
    this.assetPath,
    this.networkUrl,
    this.onTap,
  });

  final String title;
  final String? source;
  final String? updatedLabel;
  final String? assetPath;
  final String? networkUrl;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final content = PremiumSurface(
      padding: const EdgeInsets.all(AppSpacing.sm),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (assetPath != null || networkUrl != null)
            AspectRatio(
              aspectRatio: DannaImageRatio.article,
              child: DannaImage(
                assetPath: assetPath,
                networkUrl: networkUrl,
                semanticLabel: title,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
          const SizedBox(height: AppSpacing.md),
          PremiumCardHeader(
            title: title,
            subtitle: [source, updatedLabel]
                .whereType<String>()
                .where((value) => value.isNotEmpty)
                .join(' · '),
          ),
        ],
      ),
    );
    return onTap == null
        ? content
        : PremiumPressable(onTap: onTap!, child: content);
  }
}

class CommunityPostCard extends StatelessWidget {
  const CommunityPostCard({
    super.key,
    required this.author,
    required this.body,
    this.avatarAsset,
    this.avatarUrl,
    this.postAsset,
    this.postUrl,
    this.actions,
    this.onTap,
  });

  final String author;
  final String body;
  final String? avatarAsset;
  final String? avatarUrl;
  final String? postAsset;
  final String? postUrl;
  final Widget? actions;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final hasAvatar = avatarAsset != null || avatarUrl != null;
    final content = PremiumSurface(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              hasAvatar
                  ? SizedBox(
                      width: 44,
                      height: 44,
                      child: DannaImage(
                        assetPath: avatarAsset,
                        networkUrl: avatarUrl,
                        semanticLabel: author,
                        borderRadius: AppSpacing.radiusPill,
                      ),
                    )
                  : CircleAvatar(
                      radius: 22,
                      backgroundColor: AppColors.primarySoft,
                      foregroundColor: AppColors.primaryDeep,
                      child: Text(
                        author.isEmpty ? '?' : author.characters.first,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                    ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Text(
                  author,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Text(body, style: Theme.of(context).textTheme.bodyMedium),
          if (postAsset != null || postUrl != null) ...[
            const SizedBox(height: AppSpacing.md),
            AspectRatio(
              aspectRatio: DannaImageRatio.article,
              child: DannaImage(
                assetPath: postAsset,
                networkUrl: postUrl,
                semanticLabel: body,
                borderRadius: AppSpacing.radiusMd,
              ),
            ),
          ],
          if (actions != null) ...[
            const SizedBox(height: AppSpacing.md),
            actions!,
          ],
        ],
      ),
    );
    return onTap == null
        ? content
        : PremiumPressable(onTap: onTap!, child: content);
  }
}
