// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_community.dart';

String communityTopicLabel(AppLocalizations l10n, CommunityTopic topic) =>
    switch (topic) {
      CommunityTopic.newbornCare => l10n.communityTopicNewbornCare,
      CommunityTopic.feeding => l10n.communityTopicFeeding,
      CommunityTopic.sleep => l10n.communityTopicSleep,
      CommunityTopic.hospitals => l10n.communityTopicHospitals,
      CommunityTopic.tips => l10n.communityTopicTips,
    };

String communityPostAuthor(
  CommunityPost post,
  bool isArabic,
  AppLocalizations l10n,
) => post.isMine ? l10n.communityYou : post.author.resolve(isArabic);

String communityPostTime(
  CommunityPost post,
  bool isArabic,
  AppLocalizations l10n,
) => post.timeLabel.isEmpty
    ? l10n.communityJustNow
    : post.timeLabel.resolve(isArabic);

String communityCommentAuthor(
  CommunityComment comment,
  bool isArabic,
  AppLocalizations l10n,
) => comment.isMine ? l10n.communityYou : comment.author.resolve(isArabic);

const List<(Color, Color)> _avatarPalette = <(Color, Color)>[
  (AppColors.primarySoft, AppColors.primaryDeep),
  (AppColors.goldSoft, Color(0xFFA47714)),
  (AppColors.navySoft, AppColors.navy),
  (AppColors.accentSoft, AppColors.primaryDeep),
];

class CommunityAvatar extends StatelessWidget {
  const CommunityAvatar({super.key, required this.name, this.size = 44});

  final String name;
  final double size;

  @override
  Widget build(BuildContext context) {
    final trimmed = name.trim();
    final initial = trimmed.isEmpty
        ? '?'
        : trimmed.characters.first.toUpperCase();
    final index =
        trimmed.codeUnits.fold<int>(0, (sum, code) => sum + code) %
        _avatarPalette.length;
    final (Color background, Color foreground) = _avatarPalette[index];
    return Container(
      width: size,
      height: size,
      alignment: AlignmentDirectional.center,
      decoration: BoxDecoration(
        color: background,
        shape: BoxShape.circle,
        border: Border.all(color: foreground.withValues(alpha: 0.14)),
      ),
      child: Text(
        initial,
        style: Theme.of(context).textTheme.titleSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w800,
          fontSize: size * 0.36,
        ),
      ),
    );
  }
}

class CommunityTopicPill extends StatelessWidget {
  const CommunityTopicPill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(10, 4, 10, 4),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(
              Icons.tag_rounded,
              size: 12,
              color: AppColors.primaryDeep,
            ),
            const SizedBox(width: 4),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AppColors.primaryDeep,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class CommunitySamplePill extends StatelessWidget {
  const CommunitySamplePill({super.key, required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: AppColors.goldSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusPill),
      ),
      child: Padding(
        padding: const EdgeInsetsDirectional.fromSTEB(8, 3, 8, 3),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: const Color(0xFFA47714),
            fontWeight: FontWeight.w700,
            fontSize: 10,
          ),
        ),
      ),
    );
  }
}

class CommunityDemoNotice extends StatelessWidget {
  const CommunityDemoNotice({super.key, required this.text, this.icon});

  final String text;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(AppSpacing.radiusMd),
        border: Border.all(color: AppColors.accent.withValues(alpha: 0.25)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Icon(
            icon ?? Icons.info_outline_rounded,
            size: 16,
            color: AppColors.primaryDeep,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.labelSmall
                  ?.copyWith(color: AppColors.primaryDeep, height: 1.4),
            ),
          ),
        ],
      ),
    );
  }
}

class CommunityAction extends StatelessWidget {
  const CommunityAction({
    super.key,
    required this.icon,
    required this.label,
    required this.tooltip,
    required this.onTap,
    this.color,
  });

  final IconData icon;
  final String label;
  final String tooltip;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final foreground = color ?? AppColors.onSurfaceMuted;
    return Tooltip(
      message: tooltip,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        containedInkWell: true,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: AppSpacing.xs,
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 18, color: foreground),
              const SizedBox(width: 4),
              Text(
                label,
                style: Theme.of(context).textTheme.labelMedium
                    ?.copyWith(color: foreground, fontWeight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
