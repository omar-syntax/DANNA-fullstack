// ignore: deprecated_member_use
import 'package:flutter/material.dart';

import 'package:cached_network_image/cached_network_image.dart';

import '../../../../core/models/hospital.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_decorations.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/utils/geo.dart';
import '../../../../core/widgets/availability_badge.dart';
import '../../../../l10n/generated/app_localizations.dart';

/// Reusable hospital summary card used by Home, Explore, Nearby and Saved.
class HospitalCard extends StatelessWidget {
  const HospitalCard({
    super.key,
    required this.hospital,
    this.onTap,
    this.distanceKm,
    this.compact = false,
    this.trailing,
  });

  final HospitalSummary hospital;
  final VoidCallback? onTap;
  final double? distanceKm;
  final bool compact;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context);
    final imageSize = compact ? 84.0 : 108.0;
    final location = hospital.locationLabel;
    final updated = hospital.latestAvailabilityUpdatedAt;

    return Semantics(
      button: onTap != null,
      label: <String>[
        hospital.name,
        if (location.isNotEmpty) location,
        if (hospital.rating != null) hospital.rating!.toStringAsFixed(1),
      ].join(', '),
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          border: Border.all(color: AppColors.border.withValues(alpha: 0.8)),
          boxShadow: AppDecorations.cardShadow,
        ),
        child: Material(
          color: Colors.transparent,
          borderRadius: BorderRadius.circular(AppSpacing.radiusXl),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Padding(
              padding: EdgeInsets.all(compact ? AppSpacing.md : AppSpacing.lg),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  _HospitalImage(
                    url: hospital.displayImageUrl,
                    size: imageSize,
                  ),
                  const SizedBox(width: AppSpacing.md),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        Text(
                          hospital.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: AppColors.navy,
                            fontWeight: FontWeight.w700,
                            height: 1.3,
                            fontSize: compact ? 15 : 17,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Wrap(
                          spacing: AppSpacing.sm,
                          runSpacing: 4,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: <Widget>[
                            AvailabilityBadge(
                              hospital: hospital,
                              compact: compact,
                            ),
                            if (hospital.rating != null)
                              _Rating(
                                rating: hospital.rating!,
                                count: hospital.reviewCount,
                              ),
                          ],
                        ),
                        if (location.isNotEmpty) ...<Widget>[
                          const SizedBox(height: 7),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.location_on_rounded,
                                size: 14,
                                color: AppColors.primary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  location,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                    height: 1.2,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                        if (distanceKm != null &&
                            distanceKm!.isFinite) ...<Widget>[
                          const SizedBox(height: 6),
                          _DistancePill(distance: Geo.formatKm(distanceKm!)),
                        ],
                        if (updated != null) ...<Widget>[
                          const SizedBox(height: 6),
                          Row(
                            children: <Widget>[
                              const Icon(
                                Icons.schedule_rounded,
                                size: 12,
                                color: AppColors.gray400,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  l10n.hospitalUpdated(
                                    MaterialLocalizations.of(context)
                                        .formatMediumDate(updated.toLocal()),
                                  ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: AppColors.onSurfaceMuted,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  trailing ??
                      Padding(
                        padding: const EdgeInsetsDirectional.only(top: 2),
                        child: Container(
                          width: 30,
                          height: 30,
                          decoration: BoxDecoration(
                            color: AppColors.primarySoft,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Directionality.of(context) == TextDirection.rtl
                                ? Icons.chevron_left_rounded
                                : Icons.chevron_right_rounded,
                            size: 20,
                            color: AppColors.primary,
                          ),
                        ),
                      ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Rating extends StatelessWidget {
  const _Rating({required this.rating, this.count});

  final double rating;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final countValue = count ?? 0;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
        border: Border.all(color: AppColors.gold.withValues(alpha: 0.35)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(Icons.star_rounded, size: 14, color: AppColors.gold),
          const SizedBox(width: 3),
          Flexible(
            child: Text(
              countValue > 0
                  ? '${rating.toStringAsFixed(1)} ($countValue)'
                  : rating.toStringAsFixed(1),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.labelSmall?.copyWith(
                color: AppColors.navy,
                fontWeight: FontWeight.w700,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _DistancePill extends StatelessWidget {
  const _DistancePill({required this.distance});

  final String distance;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(100),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          const Icon(
            Icons.near_me_rounded,
            size: 11,
            color: AppColors.primaryDeep,
          ),
          const SizedBox(width: 3),
          Text(
            distance,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(
              color: AppColors.primaryDeep,
              fontWeight: FontWeight.w700,
              fontSize: 10,
            ),
          ),
        ],
      ),
    );
  }
}

class _HospitalImage extends StatelessWidget {
  const _HospitalImage({required this.url, required this.size});

  final String? url;
  final double size;

  @override
  Widget build(BuildContext context) {
    final fallback = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: <Color>[AppColors.primarySoft, AppColors.accentSoft],
        ),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      ),
      child: const Icon(
        Icons.local_hospital_rounded,
        size: 34,
        color: AppColors.primary,
      ),
    );

    final imageUrl = url;
    if (imageUrl == null || imageUrl.isEmpty) return fallback;

    return ClipRRect(
      borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
      child: CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        memCacheWidth: (size * 3).round(),
        placeholder: (context, url) =>
            Container(width: size, height: size, color: AppColors.surfaceMuted),
        errorWidget: (context, url, error) => fallback,
      ),
    );
  }
}
