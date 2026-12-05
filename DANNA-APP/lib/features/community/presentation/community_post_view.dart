// ignore_for_file: deprecated_member_use
import 'package:flutter/material.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_spacing.dart';
import '../../../core/widgets/premium_surface.dart';
import '../../../l10n/generated/app_localizations.dart';
import '../data/demo_community.dart';
import 'community_widgets.dart';

/// Shared feed/detail presentation for a community post.
class CommunityPostView extends StatelessWidget {
  const CommunityPostView({
    super.key,
    required this.post,
    required this.isArabic,
    required this.l10n,
    required this.onLike,
    required this.onComment,
    required this.onShare,
    this.onTap,
    this.expanded = false,
  });

  final CommunityPost post;
  final bool isArabic;
  final AppLocalizations l10n;
  final VoidCallback onLike;
  final VoidCallback onComment;
  final VoidCallback onShare;
  final VoidCallback? onTap;
  final bool expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final author = communityPostAuthor(post, isArabic, l10n);
    final content = PremiumSurface(
      radius: AppSpacing.radiusLg,
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              CommunityAvatar(name: author),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: Text(
                            author,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              color: AppColors.navy,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        if (post.isSample) ...<Widget>[
                          const SizedBox(width: AppSpacing.xs),
                          CommunitySamplePill(label: l10n.communitySampleLabel),
                        ],
                      ],
                    ),
                    const SizedBox(height: 2),
                    Text(
                      communityPostTime(post, isArabic, l10n),
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: AppColors.onSurfaceMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.md),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: CommunityTopicPill(
              label: communityTopicLabel(l10n, post.topic),
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            post.body.resolve(isArabic),
            maxLines: expanded ? null : 4,
            overflow: expanded ? null : TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: AppColors.gray700,
              height: 1.55,
            ),
          ),
          const SizedBox(height: AppSpacing.md),
          const Divider(height: 1, color: AppColors.border),
          const SizedBox(height: AppSpacing.xs),
          Row(
            children: <Widget>[
              CommunityAction(
                icon: post.liked
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
                label: '${post.likes}',
                tooltip: post.liked ? l10n.communityUnlike : l10n.communityLike,
                color: post.liked ? AppColors.primary : null,
                onTap: onLike,
              ),
              const SizedBox(width: AppSpacing.xs),
              CommunityAction(
                icon: Icons.chat_bubble_outline_rounded,
                label: '${post.comments.length}',
                tooltip: l10n.communityComment,
                onTap: onComment,
              ),
              const Spacer(),
              IconButton(
                constraints: const BoxConstraints.tightFor(
                  width: 40,
                  height: 40,
                ),
                padding: EdgeInsets.zero,
                tooltip: l10n.communityShare,
                onPressed: onShare,
                icon: const Icon(
                  Icons.share_outlined,
                  size: 19,
                  color: AppColors.onSurfaceMuted,
                ),
              ),
            ],
          ),
        ],
      ),
    );
    if (onTap == null) return content;
    return PremiumPressable(
      borderRadius: AppSpacing.radiusLg,
      onTap: onTap!,
      child: content,
    );
  }
}
